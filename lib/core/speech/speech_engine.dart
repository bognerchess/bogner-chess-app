// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

/// Speech recognition on the device, behind one interface so that the engine
/// can be swapped: Apple's recogniser today, Vosk later if it hears chess
/// moves better. Nothing here may send audio off the device.
abstract interface class SpeechEngine {
  /// Whether [localeId] (e.g. `de-DE`) can be recognised on this device
  /// without a network.
  Future<SpeechSupport> support(String localeId);

  /// Asks for the microphone and for speech recognition. Shows the system
  /// prompts the first time only.
  Future<SpeechPermission> requestPermission();

  /// One utterance: hypotheses as they come, then one with
  /// [SpeechHypothesis.isFinal], after which the stream closes. It ends by
  /// itself after a short pause in speaking. Errors arrive as a
  /// [SpeechFailure] on the stream.
  Stream<SpeechHypothesis> listen(SpeechRequest request);

  /// Ends the utterance now; the final hypothesis still arrives.
  Future<void> stop();

  /// Ends the utterance and drops it; the stream closes without a result.
  Future<void> cancel();
}

enum SpeechSupport {
  available,

  /// The device has a recogniser, but not one for this language that works
  /// without a network.
  languageUnavailable,

  /// No speech recognition on this platform (yet).
  unsupported,
}

enum SpeechPermission { granted, denied, restricted }

/// What to listen for.
@immutable
class SpeechRequest {
  const SpeechRequest({required this.localeId, this.phrases = const []});

  /// BCP-47, e.g. `de-DE`.
  final String localeId;

  /// The spoken forms the answer is probably among, e.g. `springer f drei`.
  /// A free recogniser takes them as hints; a grammar recogniser (Vosk) as
  /// the only answers it may give.
  final List<String> phrases;
}

/// What the recogniser thinks was said, most likely first.
@immutable
class SpeechHypothesis {
  const SpeechHypothesis(this.alternatives, {required this.isFinal});

  final List<String> alternatives;
  final bool isFinal;

  String get best => alternatives.isEmpty ? '' : alternatives.first;
}

enum SpeechFailureKind {
  /// Microphone or speech recognition not allowed.
  permission,

  /// The language or the recogniser is not available right now.
  unavailable,

  /// Nothing was said before the recogniser gave up.
  noSpeech,

  /// The microphone could not be opened (e.g. a call is going on).
  audio,
  failed,
}

class SpeechFailure implements Exception {
  const SpeechFailure(this.kind, [this.detail]);

  final SpeechFailureKind kind;
  final String? detail;

  @override
  String toString() => 'SpeechFailure(${kind.name})';
}

/// For platforms without a recogniser: says so, never listens.
class UnsupportedSpeechEngine implements SpeechEngine {
  const UnsupportedSpeechEngine();

  @override
  Future<SpeechSupport> support(String localeId) async =>
      SpeechSupport.unsupported;

  @override
  Future<SpeechPermission> requestPermission() async =>
      SpeechPermission.restricted;

  @override
  Stream<SpeechHypothesis> listen(SpeechRequest request) =>
      Stream.error(const SpeechFailure(SpeechFailureKind.unavailable));

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}
