// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/speech/speech_engine.dart';
import 'package:flutter/services.dart';

/// A recogniser in the iOS app, behind a method channel and an event channel
/// with one protocol (`ios/Runner/SpeechHandler.swift`,
/// `ios/Runner/VoskHandler.swift`).
class NativeSpeechEngine implements SpeechEngine {
  NativeSpeechEngine({required this.channel, required this.events});

  /// Vosk, bundled with the app: nothing leaves the app, only the
  /// microphone permission is needed, and the phrases are a grammar.
  NativeSpeechEngine.vosk()
    : this(
        channel: const MethodChannel('com.bognerchess.mobile/vosk'),
        events: const EventChannel('com.bognerchess.mobile/vosk_events'),
      );

  /// Apple's recogniser, on the device only: a language without on-device
  /// support is unavailable rather than sent to Apple's servers. iOS still
  /// shows its own prompt for speech recognition.
  NativeSpeechEngine.apple()
    : this(
        channel: const MethodChannel('com.bognerchess.mobile/speech'),
        events: const EventChannel('com.bognerchess.mobile/speech_events'),
      );

  final MethodChannel channel;
  final EventChannel events;

  /// The native event stream of each channel, subscribed once for the life
  /// of the app. Subscribing again for every utterance raced with the
  /// cancellation of the previous one, which could silence the new stream.
  static final Map<String, Stream<Object?>> _shared = {};

  /// Cancelled in [dispose].
  // ignore: cancel_subscriptions
  StreamSubscription<Object?>? _subscription;

  /// The utterance the events belong to, and its number: events of an
  /// earlier one (Vosk numbers them) are dropped.
  StreamController<SpeechHypothesis>? _current;
  static int _utterances = 0;
  int _utterance = 0;

  void _ensureSubscribed() {
    _subscription ??= _shared
        .putIfAbsent(
          events.name,
          () => events.receiveBroadcastStream().asBroadcastStream(),
        )
        .listen(
          _onEvent,
          onError: (Object _) {
            _current?.addError(const SpeechFailure(SpeechFailureKind.failed));
            unawaited(_close());
          },
        );
  }

  void _onEvent(Object? event) {
    final controller = _current;
    if (controller == null || event is! Map) return;
    final id = event['id'];
    if (id is int && id != _utterance) return;
    switch (event['type']) {
      case 'partial' || 'final':
        final alternatives = [
          for (final a in (event['alternatives'] as List?) ?? const [])
            if (a is String) a,
        ];
        final isFinal = event['type'] == 'final';
        controller.add(SpeechHypothesis(alternatives, isFinal: isFinal));
        if (isFinal) unawaited(_close());
      case 'error':
        controller.addError(SpeechFailure(_kindOf(event['code'])));
        unawaited(_close());
      case 'cancelled':
        unawaited(_close());
    }
  }

  /// Stops listening to the native events; the engine is not used again.
  Future<void> dispose() async {
    await _close();
    await _subscription?.cancel();
    _subscription = null;
  }

  @override
  Future<SpeechSupport> support(String localeId) async {
    final answer = await channel.invokeMethod<String>('support', {
      'locale': localeId,
    });
    return switch (answer) {
      'available' => SpeechSupport.available,
      'languageUnavailable' => SpeechSupport.languageUnavailable,
      _ => SpeechSupport.unsupported,
    };
  }

  @override
  Future<SpeechPermission> requestPermission() async {
    final answer = await channel.invokeMethod<String>('requestPermission');
    return switch (answer) {
      'granted' => SpeechPermission.granted,
      'restricted' => SpeechPermission.restricted,
      _ => SpeechPermission.denied,
    };
  }

  @override
  Stream<SpeechHypothesis> listen(SpeechRequest request) {
    _ensureSubscribed();
    unawaited(_close());
    final controller = StreamController<SpeechHypothesis>();
    _current = controller;
    _utterance = ++_utterances;
    unawaited(
      channel
          .invokeMethod<void>('start', {
            'locale': request.localeId,
            'phrases': request.phrases,
            'id': _utterance,
          })
          .catchError((Object error) {
            if (identical(_current, controller)) {
              controller.addError(
                SpeechFailure(
                  error is PlatformException
                      ? _kindOf(error.code)
                      : SpeechFailureKind.failed,
                ),
              );
              unawaited(_close());
            }
          }),
    );
    return controller.stream;
  }

  @override
  Future<void> stop() => channel.invokeMethod<void>('stop');

  @override
  Future<void> cancel() async {
    await channel.invokeMethod<void>('cancel');
    await _close();
  }

  Future<void> _close() async {
    final controller = _current;
    _current = null;
    if (controller != null && !controller.isClosed) await controller.close();
  }

  static SpeechFailureKind _kindOf(Object? code) => switch (code) {
    'permission' => SpeechFailureKind.permission,
    'unavailable' => SpeechFailureKind.unavailable,
    'noSpeech' => SpeechFailureKind.noSpeech,
    'audio' => SpeechFailureKind.audio,
    _ => SpeechFailureKind.failed,
  };
}
