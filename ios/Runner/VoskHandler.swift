// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import AVFoundation
import Flutter

/// Vosk (Kaldi) for spoken moves, entirely inside the app: the models are
/// bundled (`VoskModels/<lang>`), nothing goes to Apple or anywhere else,
/// and only the microphone permission is needed.
///
/// Same protocol as `SpeechHandler`: methods `support`, `requestPermission`,
/// `start {locale, phrases, id}`, `stop`, `cancel`; events `partial`/`final`
/// with `alternatives`, `error` with a code, `cancelled`, each with the `id`
/// of the utterance (`start`) it belongs to. Vosk takes `phrases` as a
/// grammar: it can only answer with one of them (or nothing).
///
/// Between moves the microphone stays open: a `start` while it runs only
/// swaps the recogniser for one with the new grammar, and the audio of the
/// last moment (`preroll`) is fed to it first, so a move said right after the
/// previous one is not cut off. Without a new `start` the microphone closes
/// after `idleTimeout`; `cancel` closes it at once.
final class VoskHandler: NSObject, FlutterStreamHandler {
  static let channelName = "com.bognerchess.mobile/vosk"
  static let eventsChannelName = "com.bognerchess.mobile/vosk_events"
  static let shared = VoskHandler()

  private static let waitForSpeech: TimeInterval = 6.0
  private static let maxDuration: TimeInterval = 12.0
  private static let idleTimeout: TimeInterval = 4.0
  /// Seconds of audio kept while no recogniser listens, fed to the next one.
  private static let preroll = 0.6
  private static let alternatives: Int32 = 5

  private var sink: FlutterEventSink?
  private var audio = AVAudioEngine()
  private var sampleRate: Double = 0
  private var audioRunning = false
  /// Vosk is not thread-safe: model loading and decoding run on this queue.
  private let queue = DispatchQueue(label: "com.bognerchess.mobile.vosk")

  // Only touched on `queue`.
  private var models: [String: OpaquePointer] = [:]
  private var recognizer: OpaquePointer?
  private var recognizerId = 0
  private var lastPartial = ""
  private var pending: [Float] = []

  // Main thread.
  private var utterance = 0
  private var running = false
  private var heardSomething = false
  private var waitTimer: Timer?
  private var maxTimer: Timer?
  private var idleTimer: Timer?

  static func register(with registrar: FlutterPluginRegistrar) {
    vosk_set_log_level(-1)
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

  /// `de-DE` -> the bundled model directory `VoskModels/de`
  /// (`tool/vosk/fetch_models.sh` puts it into `ios/Vosk/VoskModels`).
  private static func modelPath(_ locale: String) -> String? {
    let lang = String(locale.prefix(2)).lowercased()
    guard let resources = Bundle.main.resourcePath else { return nil }
    let path = "\(resources)/VoskModels/\(lang)"
    return FileManager.default.fileExists(atPath: path + "/am/final.mdl") ? path : nil
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "support":
      result(Self.modelPath(args["locale"] as? String ?? "") == nil ? "languageUnavailable" : "available")
    case "requestPermission":
      AVAudioSession.sharedInstance().requestRecordPermission { granted in
        DispatchQueue.main.async { result(granted ? "granted" : "denied") }
      }
    case "start":
      start(
        locale: args["locale"] as? String ?? "",
        phrases: args["phrases"] as? [String] ?? [],
        id: args["id"] as? Int ?? 0,
        result: result)
    case "stop":
      endUtterance()
      result(nil)
    case "cancel":
      let wasRunning = running
      endRecognizer()
      closeMicrophone()
      if wasRunning { send(["type": "cancelled"]) }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func send(_ event: [String: Any]) {
    var event = event
    event["id"] = utterance
    sink?(event)
  }

  private func start(locale: String, phrases: [String], id: Int, result: @escaping FlutterResult) {
    endRecognizer()
    guard AVAudioSession.sharedInstance().recordPermission == .granted else {
      result(FlutterError(code: "permission", message: nil, details: nil))
      return
    }
    guard let path = Self.modelPath(locale) else {
      result(FlutterError(code: "unavailable", message: nil, details: nil))
      return
    }
    if let code = openMicrophone() {
      result(FlutterError(code: code, message: nil, details: nil))
      return
    }
    idleTimer?.invalidate()
    utterance = id
    running = true
    heardSomething = false
    let grammar = (try? JSONSerialization.data(withJSONObject: phrases + ["[unk]"]))
      .flatMap { String(data: $0, encoding: .utf8) } ?? "[\"[unk]\"]"
    let rate = Float(sampleRate)
    queue.async { [weak self] in
      guard let self else { return }
      let model = self.loadModel(path)
      let recognizer = model.flatMap { vosk_recognizer_new_grm($0, rate, grammar) }
      if let recognizer {
        vosk_recognizer_set_max_alternatives(recognizer, Self.alternatives)
        self.recognizer = recognizer
        self.recognizerId = id
        self.lastPartial = ""
        // What was said while no recogniser listened, e.g. right after the
        // last move: the new one hears it first.
        let preroll = self.pending
        self.pending = []
        if !preroll.isEmpty { self.feed(preroll) }
      }
      DispatchQueue.main.async {
        guard self.running, self.utterance == id else { return }
        guard recognizer != nil else {
          self.running = false
          result(FlutterError(code: model == nil ? "unavailable" : "failed", message: nil, details: nil))
          return
        }
        result(nil)
        self.waitTimer = Timer.scheduledTimer(withTimeInterval: Self.waitForSpeech, repeats: false) {
          [weak self] _ in
          if self?.heardSomething == false { self?.endUtterance() }
        }
        self.maxTimer = Timer.scheduledTimer(withTimeInterval: Self.maxDuration, repeats: false) {
          [weak self] _ in self?.endUtterance()
        }
      }
    }
  }

  /// Opens the microphone unless it is open already. Returns an error code.
  private func openMicrophone() -> String? {
    if audioRunning { return nil }
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.record, mode: .measurement, options: [.duckOthers])
      try session.setActive(true, options: .notifyOthersOnDeactivation)
    } catch {
      vlog("audio session: \(error.localizedDescription)")
      return "audio"
    }
    // Vosk is told the microphone's real sample rate and resamples itself.
    audio = AVAudioEngine()
    let input = audio.inputNode
    let format = input.outputFormat(forBus: 0)
    guard format.sampleRate > 0, format.channelCount > 0 else {
      vlog("no microphone input: \(format.description)")
      closeMicrophone()
      return "audio"
    }
    sampleRate = format.sampleRate
    input.removeTap(onBus: 0)
    input.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, _ in
      self?.enqueue(buffer)
    }
    audio.prepare()
    do {
      try audio.start()
    } catch {
      vlog("audio engine: \(error.localizedDescription)")
      closeMicrophone()
      return "audio"
    }
    audioRunning = true
    vlog("microphone open: \(format.description)")
    return nil
  }

  private func closeMicrophone() {
    idleTimer?.invalidate()
    if audio.isRunning { audio.stop() }
    audio.inputNode.removeTap(onBus: 0)
    audioRunning = false
    queue.async { [weak self] in self?.pending = [] }
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }

  /// Runs on `queue`. A model is loaded once and kept for the life of the app.
  private func loadModel(_ path: String) -> OpaquePointer? {
    if let model = models[path] { return model }
    guard let model = vosk_model_new(path) else {
      vlog("model did not load: \(path)")
      return nil
    }
    models[path] = model
    return model
  }

  /// The first channel as floats on the 16-bit scale Kaldi expects.
  private func enqueue(_ buffer: AVAudioPCMBuffer) {
    guard let channel = buffer.floatChannelData?[0], buffer.frameLength > 0 else { return }
    let count = Int(buffer.frameLength)
    var samples = [Float](repeating: 0, count: count)
    for i in 0..<count { samples[i] = channel[i] * 32767 }
    let keep = Int(sampleRate * Self.preroll)
    queue.async { [weak self] in
      guard let self else { return }
      if self.recognizer == nil {
        self.pending.append(contentsOf: samples)
        if self.pending.count > keep { self.pending.removeFirst(self.pending.count - keep) }
      } else {
        self.feed(samples)
      }
    }
  }

  /// Runs on `queue`.
  private func feed(_ samples: [Float]) {
    guard let recognizer else { return }
    let id = recognizerId
    let ended = samples.withUnsafeBufferPointer {
      vosk_recognizer_accept_waveform_f(recognizer, $0.baseAddress, Int32($0.count))
    }
    if ended == 1 {
      let json = String(cString: vosk_recognizer_result(recognizer))
      dropRecognizer()
      DispatchQueue.main.async { self.finish(with: json, id: id) }
      return
    }
    let partial = Self.text(of: String(cString: vosk_recognizer_partial_result(recognizer)), key: "partial")
    if !partial.isEmpty, partial != lastPartial {
      lastPartial = partial
      DispatchQueue.main.async {
        guard self.running, self.utterance == id else { return }
        self.heardSomething = true
        self.send(["type": "partial", "alternatives": [partial]])
      }
    }
  }

  /// No more speech expected: the final result now. The microphone stays open.
  private func endUtterance() {
    guard running else { return }
    let id = utterance
    queue.async { [weak self] in
      guard let self, let recognizer = self.recognizer, self.recognizerId == id else { return }
      let json = String(cString: vosk_recognizer_final_result(recognizer))
      self.dropRecognizer()
      DispatchQueue.main.async { self.finish(with: json, id: id) }
    }
  }

  private func finish(with json: String, id: Int) {
    guard running, utterance == id else { return }
    running = false
    waitTimer?.invalidate()
    maxTimer?.invalidate()
    let alternatives = Self.alternatives(of: json)
    if alternatives.isEmpty {
      send(["type": "error", "code": "noSpeech"])
    } else {
      send(["type": "final", "alternatives": alternatives])
    }
    // The next move usually follows at once; otherwise let the microphone go.
    idleTimer?.invalidate()
    idleTimer = Timer.scheduledTimer(withTimeInterval: Self.idleTimeout, repeats: false) {
      [weak self] _ in
      guard let self, !self.running else { return }
      self.closeMicrophone()
    }
  }

  /// Ends the current utterance without a result; the microphone stays as it is.
  private func endRecognizer() {
    running = false
    waitTimer?.invalidate()
    maxTimer?.invalidate()
    queue.async { [weak self] in self?.dropRecognizer() }
  }

  /// Runs on `queue`.
  private func dropRecognizer() {
    guard let recognizer else { return }
    self.recognizer = nil
    vosk_recognizer_free(recognizer)
  }

  /// `{"alternatives": [{"text": ...}, ...]}` or `{"text": ...}`, without
  /// empty texts and the unknown-word marker.
  private static func alternatives(of json: String) -> [String] {
    guard let data = json.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return [] }
    var texts: [String] = []
    if let list = object["alternatives"] as? [[String: Any]] {
      texts = list.compactMap { $0["text"] as? String }
    } else if let text = object["text"] as? String {
      texts = [text]
    }
    var seen = Set<String>()
    return texts
      .map { $0.replacingOccurrences(of: "[unk]", with: "").trimmingCharacters(in: .whitespaces) }
      .filter { !$0.isEmpty && seen.insert($0).inserted }
  }

  private static func text(of json: String, key: String) -> String {
    guard let data = json.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    else { return "" }
    return (object[key] as? String ?? "").replacingOccurrences(of: "[unk]", with: "")
      .trimmingCharacters(in: .whitespaces)
  }
}

/// One line in the device log about the microphone and Vosk; never what was said.
private func vlog(_ message: String) {
  NSLog("[vosk] %@", message)
}
