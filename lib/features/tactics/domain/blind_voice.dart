// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/speech/speech_engine.dart';
import 'package:bogner_chess/core/speech/speech_providers.dart';
import 'package:bogner_chess/core/speech/spoken_moves.dart';
import 'package:bogner_chess/features/entry/domain/voice_entry.dart'
    show VoiceProblem;
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

@immutable
class BlindVoiceState {
  const BlindVoiceState({
    this.micOn = false,
    this.listening = false,
    this.heard = '',
    this.problem,
    this.choices = const [],
  });

  /// The user wants to speak: every hidden position listens at once.
  final bool micOn;
  final bool listening;
  final String heard;
  final VoiceProblem? problem;

  /// Moves that fit what was heard equally well; a tap plays one.
  final List<SpokenCandidate> choices;

  BlindVoiceState copyWith({
    bool? micOn,
    bool? listening,
    String? heard,
    VoiceProblem? Function()? problem,
    List<SpokenCandidate>? choices,
  }) => BlindVoiceState(
    micOn: micOn ?? this.micOn,
    listening: listening ?? this.listening,
    heard: heard ?? this.heard,
    problem: problem == null ? this.problem : problem(),
    choices: choices ?? this.choices,
  );
}

/// The microphone of the blind puzzles: it listens for one move in the
/// position the board no longer shows and hands it to [listen]'s callback.
final blindVoiceProvider =
    NotifierProvider.autoDispose<BlindVoiceController, BlindVoiceState>(
      BlindVoiceController.new,
    );

const _log = Log('blind-voice');

class BlindVoiceController extends Notifier<BlindVoiceState> {
  late SpeechEngine _engine;
  StreamSubscription<SpeechHypothesis>? _subscription;
  SpokenLanguage _language = SpokenLanguage.en;
  Position? _position;
  void Function(NormalMove move)? _onMove;

  @override
  BlindVoiceState build() {
    final engine = _engine = ref.watch(speechEngineProvider);
    ref.onDispose(() {
      unawaited(_subscription?.cancel());
      unawaited(engine.cancel().catchError((Object _) {}));
    });
    return const BlindVoiceState();
  }

  /// Turns the microphone on: asks for it once. [languageCode] is the app's
  /// language. False when speech cannot be used; the problem says why.
  Future<bool> enable(String languageCode) async {
    if (state.micOn) return true;
    _language = SpokenLanguage.of(languageCode);
    try {
      final support = await _engine.support(_language.localeId);
      if (!ref.mounted) return false;
      if (support != SpeechSupport.available) {
        state = state.copyWith(problem: () => VoiceProblem.unavailable);
        return false;
      }
      final permission = await _engine.requestPermission();
      if (!ref.mounted) return false;
      if (permission != SpeechPermission.granted) {
        state = state.copyWith(problem: () => VoiceProblem.permission);
        return false;
      }
    } on Object catch (error, stack) {
      _log.warning('speech not ready', error: error, stackTrace: stack);
      if (ref.mounted) {
        state = state.copyWith(problem: () => VoiceProblem.failed);
      }
      return false;
    }
    state = state.copyWith(micOn: true, problem: () => null);
    if (_position != null) _listen();
    return true;
  }

  /// Turns the microphone off.
  Future<void> disable() async {
    await _stop();
    if (ref.mounted) state = state.copyWith(micOn: false, listening: false);
  }

  /// Waits for a move in [position]: spoken while the microphone is on, a
  /// chosen candidate, or typed ([typed]). [onMove] gets it once.
  void listen(Position position, void Function(NormalMove move) onMove) {
    if (_position == position && _onMove == onMove) return;
    _position = position;
    _onMove = onMove;
    state = state.copyWith(heard: '', choices: const [], problem: () => null);
    if (state.micOn) _listen();
  }

  /// No move is wanted now: the microphone stays on, but does not listen.
  void pause() {
    if (_position == null) return;
    _position = null;
    _onMove = null;
    unawaited(_stop());
    state = state.copyWith(listening: false, choices: const []);
  }

  /// A candidate tapped after an unclear word.
  void choose(SpokenCandidate candidate) => _play(candidate.move);

  /// A move typed as SAN, in English or the reader's letters ([locale]), or
  /// as UCI. False when it is not a legal move here.
  bool typed(String text, Locale locale) {
    final position = _position;
    if (position == null) return false;
    final move = parseTypedMove(position, text, locale);
    if (move == null) return false;
    _play(move);
    return true;
  }

  void _play(NormalMove move) {
    final onMove = _onMove;
    pause();
    onMove?.call(move);
  }

  Future<void> _stop() async {
    final subscription = _subscription;
    _subscription = null;
    await Future.wait([
      _engine.cancel().catchError((Object _) {}),
      if (subscription != null) subscription.cancel(),
    ]);
  }

  void _listen() {
    final position = _position;
    if (position == null || !state.micOn) return;
    final spoken = SpokenMoves(position, _language);
    state = state.copyWith(listening: true);
    unawaited(_subscription?.cancel());
    _subscription = _engine
        .listen(
          SpeechRequest(localeId: _language.localeId, phrases: spoken.phrases),
        )
        .listen(
          (hypothesis) {
            if (!ref.mounted || _position != position) return;
            if (!hypothesis.isFinal) {
              state = state.copyWith(heard: hypothesis.best);
              if (spoken.complete(hypothesis.best) != null) {
                _onFinal(spoken, hypothesis);
              }
              return;
            }
            _onFinal(spoken, hypothesis);
          },
          onError: (Object error) {
            if (!ref.mounted || _position != position) return;
            final kind = error is SpeechFailure
                ? error.kind
                : SpeechFailureKind.failed;
            // Thinking is silence too: listen again, without limit while
            // the position is hidden.
            if (kind == SpeechFailureKind.noSpeech) {
              _listen();
              return;
            }
            state = state.copyWith(
              listening: false,
              micOn: false,
              problem: () => switch (kind) {
                SpeechFailureKind.noSpeech => VoiceProblem.noSpeech,
                SpeechFailureKind.permission => VoiceProblem.permission,
                SpeechFailureKind.unavailable => VoiceProblem.unavailable,
                SpeechFailureKind.audio => VoiceProblem.audio,
                SpeechFailureKind.failed => VoiceProblem.failed,
              },
            );
          },
          cancelOnError: true,
        );
  }

  void _onFinal(SpokenMoves spoken, SpeechHypothesis hypothesis) {
    final heard = hypothesis.best;
    switch (spoken.match(hypothesis.alternatives)) {
      case SpokenUndo():
      case SpokenNothing():
        state = state.copyWith(
          heard: heard,
          problem: () => VoiceProblem.notUnderstood,
        );
        _listen();
      case final SpokenMoveMatch match:
        if (match.certain) {
          state = state.copyWith(heard: heard);
          _play(match.best.move);
        } else {
          state = state.copyWith(
            heard: heard,
            choices: match.candidates,
            problem: () => null,
          );
          _listen();
        }
    }
  }
}

/// The legal move of [position] that [text] names: SAN with English piece
/// letters or those of [locale] (check signs optional), or UCI.
NormalMove? parseTypedMove(Position position, String text, Locale locale) {
  String plain(String san) => san.replaceAll(RegExp('[+#!?]'), '').trim();
  final wanted = plain(text).replaceAll('0', 'O');
  if (wanted.isEmpty) return null;
  for (final move in position.legalMovesList) {
    final san = position.makeSan(move).$2;
    final names = {
      plain(san),
      plain(localizeSan(san, locale)),
      move.uci,
      // A king move onto the rook is castling: its UCI as most write it.
      position.normalizeMove(move).uci,
    };
    if (names.contains(wanted)) return move;
  }
  return null;
}

extension on Position {
  /// Every legal move, a promotion once per piece.
  List<NormalMove> get legalMovesList => [
    for (final MapEntry(key: from, value: targets) in legalMoves.entries)
      for (final to in targets.squares)
        if (board.roleAt(from) == Role.pawn &&
            (to.rank == Rank.first || to.rank == Rank.eighth))
          for (final role in const [
            Role.queen,
            Role.rook,
            Role.bishop,
            Role.knight,
          ])
            NormalMove(from: from, to: to, promotion: role)
        else
          NormalMove(from: from, to: to),
  ];
}
