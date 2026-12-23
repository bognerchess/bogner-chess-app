// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/speech/speech_engine.dart';
import 'package:bogner_chess/core/speech/speech_providers.dart';
import 'package:bogner_chess/core/speech/spoken_moves.dart';
import 'package:bogner_chess/features/entry/domain/entry_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum VoicePhase {
  /// The microphone is off.
  off,

  /// Checking support and permission.
  starting,
  listening,

  /// Waiting for the user: a choice between moves, or an overwrite question.
  waiting,
}

/// Why the last utterance did not become a move.
enum VoiceProblem {
  notUnderstood,
  noSpeech,
  permission,
  unavailable,
  audio,
  failed,
}

@immutable
class VoiceEntryState {
  const VoiceEntryState({
    this.phase = VoicePhase.off,
    this.heard = '',
    this.playedSan,
    this.undone = false,
    this.choices = const [],
    this.problem,
    this.pendingOverwrite,
    this.latency,
  });

  final VoicePhase phase;

  /// What the recogniser wrote, live while listening, then the final text.
  final String heard;

  /// The move the last utterance played.
  final String? playedSan;

  /// The last utterance took a move back.
  final bool undone;

  /// After a played move: the other moves it could have been. Without one:
  /// the moves to choose from.
  final List<SpokenCandidate> choices;
  final VoiceProblem? problem;

  /// A move that would cut off the rest of the line; the screen asks.
  final SpokenCandidate? pendingOverwrite;

  /// From the last words heard (or the start, without any) to the final
  /// result: how quickly the recogniser answers once the speaking stopped.
  final Duration? latency;

  bool get active => phase != VoicePhase.off;

  VoiceEntryState withLatency(Duration? latency) => VoiceEntryState(
    phase: phase,
    heard: heard,
    playedSan: playedSan,
    undone: undone,
    choices: choices,
    problem: problem,
    pendingOverwrite: pendingOverwrite,
    latency: latency,
  );

  /// Nothing played, the user picks one of [choices].
  bool get needsChoice => playedSan == null && choices.isNotEmpty;

  /// Whether there is anything to show.
  bool get visible =>
      active || heard.isNotEmpty || problem != null || playedSan != null;
}

/// Spoken moves on the entry board, one per utterance, in a row: after a
/// move the microphone listens for the next one until the user turns it
/// off or stops speaking.
final voiceEntryProvider = NotifierProvider.autoDispose
    .family<VoiceEntryController, VoiceEntryState, String?>(
      VoiceEntryController.new,
    );

const _log = Log('voice-entry');

class VoiceEntryController extends Notifier<VoiceEntryState> {
  VoiceEntryController(this.draftId);

  /// The entry screen's draft, as for [entryControllerProvider].
  final String? draftId;

  StreamSubscription<SpeechHypothesis>? _subscription;
  SpokenLanguage _language = SpokenLanguage.en;
  int _silentUtterances = 0;
  final Stopwatch _clock = Stopwatch();
  Duration? _latency;
  Duration _lastWords = Duration.zero;

  late SpeechEngine _engine;
  EntryController get _entry =>
      ref.read(entryControllerProvider(draftId).notifier);

  @override
  VoiceEntryState build() {
    final engine = _engine = ref.watch(speechEngineProvider);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(engine.cancel().catchError((Object _) {}));
    });
    return const VoiceEntryState();
  }

  /// Turns the microphone on or off. [languageCode] is the app's language.
  Future<void> toggle(String languageCode) async {
    if (state.active) {
      await stop();
      return;
    }
    _language = SpokenLanguage.of(languageCode);
    _silentUtterances = 0;
    state = const VoiceEntryState(phase: VoicePhase.starting);
    try {
      final support = await _engine.support(_language.localeId);
      if (!ref.mounted) return;
      if (support != SpeechSupport.available) {
        state = const VoiceEntryState(problem: VoiceProblem.unavailable);
        return;
      }
      final permission = await _engine.requestPermission();
      if (!ref.mounted) return;
      if (permission != SpeechPermission.granted) {
        state = const VoiceEntryState(problem: VoiceProblem.permission);
        return;
      }
    } on Object catch (error, stack) {
      _log.warning('speech not ready', error: error, stackTrace: stack);
      if (ref.mounted) {
        state = const VoiceEntryState(problem: VoiceProblem.failed);
      }
      return;
    }
    _listen();
  }

  Future<void> stop() async {
    final subscription = _subscription;
    _subscription = null;
    state = VoiceEntryState(
      heard: state.heard,
      playedSan: state.playedSan,
      undone: state.undone,
    );
    // The microphone closes at once; the subscription follows.
    await Future.wait([
      _engine.cancel().catchError((Object _) {}),
      if (subscription != null) subscription.cancel(),
    ]);
  }

  /// One of [VoiceEntryState.choices]: replaces the move the last utterance
  /// played, or plays it when nothing was played.
  void choose(SpokenCandidate candidate) {
    final replacing = state.playedSan != null;
    if (replacing) _entry.undo();
    _play(candidate, overwrite: replacing, keepListening: state.active);
  }

  /// The user's answer to [VoiceEntryState.pendingOverwrite].
  void resolveOverwrite({required bool replace}) {
    final pending = state.pendingOverwrite;
    if (pending == null) return;
    if (replace) {
      _play(pending, overwrite: true, keepListening: true);
    } else {
      state = VoiceEntryState(heard: state.heard);
    }
  }

  /// Listens for the next utterance. What the last one did stays on screen
  /// until the next words come in.
  void _listen() {
    final position = ref.read(entryControllerProvider(draftId)).game.position;
    final spoken = SpokenMoves(position, _language);
    state = VoiceEntryState(
      phase: VoicePhase.listening,
      heard: state.heard,
      playedSan: state.playedSan,
      undone: state.undone,
      // The choices stay tappable while the next words are heard.
      choices: state.choices,
      problem: state.problem == VoiceProblem.notUnderstood
          ? state.problem
          : null,
      latency: state.latency,
    );
    _clock
      ..reset()
      ..start();
    _lastWords = Duration.zero;
    unawaited(_subscription?.cancel());
    _subscription = _engine
        .listen(
          SpeechRequest(localeId: _language.localeId, phrases: spoken.phrases),
        )
        .listen(
          (hypothesis) {
            if (!ref.mounted) return;
            if (!hypothesis.isFinal) {
              _lastWords = _clock.elapsed;
              // A whole move already heard: no need to wait for the pause.
              if (spoken.complete(hypothesis.best) != null) {
                _onFinal(spoken, hypothesis);
                return;
              }
              state = VoiceEntryState(
                phase: VoicePhase.listening,
                heard: hypothesis.best,
                playedSan: state.playedSan,
                choices: state.choices,
              );
              return;
            }
            _onFinal(spoken, hypothesis);
          },
          onError: (Object error) {
            if (!ref.mounted) return;
            final kind = error is SpeechFailure
                ? error.kind
                : SpeechFailureKind.failed;
            _onFailure(kind);
          },
          cancelOnError: true,
        );
  }

  void _onFinal(SpokenMoves spoken, SpeechHypothesis hypothesis) {
    _latency = _clock.elapsed - _lastWords;
    _readFinal(spoken, hypothesis);
    if (ref.mounted) state = state.withLatency(_latency);
  }

  void _readFinal(SpokenMoves spoken, SpeechHypothesis hypothesis) {
    final heard = hypothesis.best;
    if (heard.trim().isEmpty) {
      _onFailure(SpeechFailureKind.noSpeech);
      return;
    }
    _silentUtterances = 0;
    switch (spoken.match(hypothesis.alternatives)) {
      case SpokenUndo():
        _entry.undo();
        state = VoiceEntryState(heard: heard, undone: true);
        _listen();
      case SpokenNothing():
        state = VoiceEntryState(
          heard: heard,
          problem: VoiceProblem.notUnderstood,
        );
        _listen();
      case final SpokenMoveMatch match:
        if (match.certain) {
          state = VoiceEntryState(heard: heard);
          _play(
            match.best,
            others: match.candidates.skip(1).toList(),
            keepListening: true,
          );
        } else {
          // Offer the moves, and keep listening: saying it again works too.
          state = VoiceEntryState(heard: heard, choices: match.candidates);
          _listen();
        }
    }
  }

  void _play(
    SpokenCandidate candidate, {
    List<SpokenCandidate> others = const [],
    bool overwrite = false,
    required bool keepListening,
  }) {
    final heard = state.heard;
    switch (_entry.play(candidate.move, overwrite: overwrite)) {
      case EntryPlayOutcome.played:
        state = VoiceEntryState(
          heard: heard,
          playedSan: candidate.san,
          choices: others,
        );
        if (keepListening) _listen();
      case EntryPlayOutcome.needsConfirmation:
        state = VoiceEntryState(
          phase: VoicePhase.waiting,
          heard: heard,
          pendingOverwrite: candidate,
        );
      case EntryPlayOutcome.rejected:
        state = VoiceEntryState(
          heard: heard,
          problem: VoiceProblem.notUnderstood,
        );
    }
  }

  void _onFailure(SpeechFailureKind kind) {
    final problem = switch (kind) {
      SpeechFailureKind.noSpeech => VoiceProblem.noSpeech,
      SpeechFailureKind.permission => VoiceProblem.permission,
      SpeechFailureKind.unavailable => VoiceProblem.unavailable,
      SpeechFailureKind.audio => VoiceProblem.audio,
      SpeechFailureKind.failed => VoiceProblem.failed,
    };
    // A short pause between moves is normal; two empty utterances in a row
    // mean the user is done.
    if (problem == VoiceProblem.noSpeech && ++_silentUtterances < 2) {
      _listen();
      return;
    }
    state = VoiceEntryState(
      heard: state.heard,
      playedSan: state.playedSan,
      choices: state.choices,
      problem: problem,
    );
  }
}
