// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import AVFoundation
import Flutter
import Speech

/// Apple's speech recogniser for spoken moves (`lib/core/speech/apple_speech_engine.dart`).
///
/// - On the device only: `requiresOnDeviceRecognition` is always set, and a
///   language without on-device support answers `languageUnavailable`. No
///   audio leaves the phone.
/// - One utterance per `start`: partial results while speaking, then a final
///   one after a short pause (`silence`), or after `maxDuration`. Events on
///   the event channel: `{type: partial|final, alternatives: [String]}`,
///   `{type: error, code: permission|unavailable|noSpeech|audio|failed}`,
///   `{type: cancelled}`.
/// - `phrases` from Dart become `contextualStrings`, hints the recogniser
///   prefers.
final class SpeechHandler: NSObject, FlutterStreamHandler {
  static let channelName = "com.bognerchess.mobile/speech"
  static let eventsChannelName = "com.bognerchess.mobile/speech_events"
  static let shared = SpeechHandler()

  /// A pause this long after the last word ends the utterance.
  private static let silence: TimeInterval = 1.0
  /// Without any word this long, the utterance ends as "no speech".
  private static let waitForSpeech: TimeInterval = 6.0
  private static let maxDuration: TimeInterval = 12.0
  private static let maxHints = 100

  private var sink: FlutterEventSink?
  private let audio = AVAudioEngine()
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var silenceTimer: Timer?
  private var maxTimer: Timer?
  private var heardSomething = false
  private var finished = true

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in shared.handle(call, result: result) }
    let events = FlutterEventChannel(name: eventsChannelName, binaryMessenger: registrar.messenger())
    events.setStreamHandler(shared)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "support":
      let locale = Locale(identifier: args["locale"] as? String ?? "en-US")
      guard let recognizer = SFSpeechRecognizer(locale: locale) else {
        result("languageUnavailable")
        return
      }
      result(recognizer.supportsOnDeviceRecognition ? "available" : "languageUnavailable")
    case "requestPermission":
      requestPermission { result($0) }
    case "start":
      let locale = Locale(identifier: args["locale"] as? String ?? "en-US")
      let phrases = args["phrases"] as? [String] ?? []
      if let code = start(locale: locale, phrases: phrases) {
        result(FlutterError(code: code, message: nil, details: nil))
      } else {
        result(nil)
      }
    case "stop":
      request?.endAudio()
      stopAudio()
      result(nil)
    case "cancel":
      finish(event: ["type": "cancelled"], cancel: true)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func requestPermission(_ done: @escaping (String) -> Void) {
    SFSpeechRecognizer.requestAuthorization { status in
      guard status == .authorized else {
        DispatchQueue.main.async { done(status == .restricted ? "restricted" : "denied") }
        return
      }
      AVAudioSession.sharedInstance().requestRecordPermission { granted in
        DispatchQueue.main.async { done(granted ? "granted" : "denied") }
      }
    }
  }

  /// Returns an error code, or nil when listening started.
  private func start(locale: Locale, phrases: [String]) -> String? {
    finish(event: nil, cancel: true)
    guard SFSpeechRecognizer.authorizationStatus() == .authorized,
      AVAudioSession.sharedInstance().recordPermission == .granted
    else { return "permission" }
    guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable,
      recognizer.supportsOnDeviceRecognition
    else { return "unavailable" }

    let request = SFSpeechAudioBufferRecognitionRequest()
    request.requiresOnDeviceRecognition = true
    request.shouldReportPartialResults = true
    request.taskHint = .search
    request.contextualStrings = Array(phrases.prefix(Self.maxHints))
    if #available(iOS 16, *) { request.addsPunctuation = false }

    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
      try session.setActive(true, options: .notifyOthersOnDeactivation)
      let input = audio.inputNode
      let format = input.outputFormat(forBus: 0)
      guard format.sampleRate > 0 else { return "audio" }
      input.removeTap(onBus: 0)
      input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak request] buffer, _ in
        request?.append(buffer)
      }
      audio.prepare()
      try audio.start()
    } catch {
      stopAudio()
      return "audio"
    }

    self.request = request
    heardSomething = false
    finished = false
    task = recognizer.recognitionTask(with: request) { [weak self] result, error in
      DispatchQueue.main.async { self?.onResult(result, error: error) }
    }
    restartSilenceTimer(after: Self.waitForSpeech)
    maxTimer = Timer.scheduledTimer(withTimeInterval: Self.maxDuration, repeats: false) {
      [weak self] _ in
      self?.endUtterance()
    }
    return nil
  }

  private func onResult(_ result: SFSpeechRecognitionResult?, error: Error?) {
    guard !finished else { return }
    if let result {
      let alternatives = result.transcriptions.map { $0.formattedString }
      if !alternatives.allSatisfy({ $0.isEmpty }) { heardSomething = true }
      if result.isFinal {
        finish(event: ["type": "final", "alternatives": alternatives], cancel: false)
        return
      }
      sink?(["type": "partial", "alternatives": alternatives])
      restartSilenceTimer(after: Self.silence)
      return
    }
    if error != nil {
      finish(
        event: ["type": "error", "code": heardSomething ? "failed" : "noSpeech"], cancel: false)
    }
  }

  private func restartSilenceTimer(after interval: TimeInterval) {
    silenceTimer?.invalidate()
    silenceTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) {
      [weak self] _ in
      self?.endUtterance()
    }
  }

  /// No more audio; the recogniser sends its final result, or an error when
  /// nothing was said.
  private func endUtterance() {
    silenceTimer?.invalidate()
    maxTimer?.invalidate()
    request?.endAudio()
    stopAudio()
  }

  private func stopAudio() {
    if audio.isRunning { audio.stop() }
    audio.inputNode.removeTap(onBus: 0)
  }

  private func finish(event: [String: Any]?, cancel: Bool) {
    let wasRunning = !finished
    finished = true
    silenceTimer?.invalidate()
    maxTimer?.invalidate()
    if cancel { task?.cancel() }
    task = nil
    request = nil
    stopAudio()
    if wasRunning {
      try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    if let event, wasRunning || event["type"] as? String != "cancelled" { sink?(event) }
  }
}
