// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/speech/native_speech_engine.dart';
import 'package:bogner_chess/core/speech/speech_engine.dart';
import 'package:bogner_chess/core/storage/preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The recogniser of this platform: Vosk, unless the user picked Apple's to
/// compare. Swap the engine here.
final speechEngineProvider = Provider<SpeechEngine>((ref) {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
    return const UnsupportedSpeechEngine();
  }
  final engine = ref.watch(speechUseAppleProvider)
      ? NativeSpeechEngine.apple()
      : NativeSpeechEngine.vosk();
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
});

/// Preferences key of [speechUseAppleProvider].
const String kSpeechUseAppleKey = 'speech.useApple';

const _log = Log('speech.settings');

/// Apple's recogniser instead of Vosk: off by default, kept across launches.
final speechUseAppleProvider = NotifierProvider<SpeechUseAppleNotifier, bool>(
  SpeechUseAppleNotifier.new,
);

class SpeechUseAppleNotifier extends Notifier<bool> {
  bool _changedByUser = false;

  @override
  bool build() {
    unawaited(_load());
    return false;
  }

  Future<void> _load() async {
    try {
      final stored = await ref
          .read(preferencesProvider)
          .getBool(kSpeechUseAppleKey);
      if (stored != null && !_changedByUser && ref.mounted) state = stored;
    } on Object catch (error) {
      _log.warning('could not read $kSpeechUseAppleKey: $error');
    }
  }

  Future<void> set({required bool enabled}) async {
    _changedByUser = true;
    state = enabled;
    try {
      await ref.read(preferencesProvider).setBool(kSpeechUseAppleKey, enabled);
    } on Object catch (error) {
      _log.warning('could not write $kSpeechUseAppleKey: $error');
    }
  }
}
