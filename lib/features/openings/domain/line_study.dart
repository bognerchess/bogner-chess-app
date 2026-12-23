// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Learning one line: first gone through with the coach's notes, then
/// played once from memory. Its new moves then go into the repetition.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/opening_trainer_api.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The line [line] of the repertoire [trainer].
typedef LineKey = ({TrainerKey trainer, int line});

/// One line to learn, with its notes, cards and record.
final openingLineProvider = FutureProvider.autoDispose
    .family<OpeningLineDetail, LineKey>(
      (ref, key) => ref
          .watch(openingTrainerApiProvider)
          .line(
            white: key.trainer.white,
            line: key.line,
            language: key.trainer.language,
          ),
      retry: (_, _) => null,
    );

/// The positions along [line]: the start, then after each move; null when a
/// move does not replay (never expected: chess-ai builds lines legally).
List<Position>? positionsOf(OpeningLine line) {
  final positions = <Position>[Chess.initial];
  for (final m in line.moves) {
    final move = Move.parse(m.uci);
    if (move == null || !positions.last.isLegal(move)) return null;
    positions.add(positions.last.play(move));
  }
  return positions;
}

enum LinePhase {
  /// Going through the line with the coach's notes.
  study,

  /// Playing it once from memory.
  check,

  /// Played through; its new moves are in the repetition.
  done,
}

@immutable
class LineStudyState {
  const LineStudyState({
    this.phase = LinePhase.study,
    this.ply = 0,
    this.wrong = false,
    this.mistakes = 0,
    this.saved = false,
  });

  final LinePhase phase;

  /// Moves of the line on the board.
  final int ply;

  /// Checking: the last try was wrong; the arrow shows the move.
  final bool wrong;

  /// Wrong moves in this check.
  final int mistakes;

  /// The line's new moves were sent to the repetition.
  final bool saved;

  LineStudyState copyWith({
    LinePhase? phase,
    int? ply,
    bool? wrong,
    int? mistakes,
    bool? saved,
  }) => LineStudyState(
    phase: phase ?? this.phase,
    ply: ply ?? this.ply,
    wrong: wrong ?? this.wrong,
    mistakes: mistakes ?? this.mistakes,
    saved: saved ?? this.saved,
  );
}

final lineStudyProvider = NotifierProvider.autoDispose
    .family<LineStudy, LineStudyState, LineKey>(LineStudy.new);

class LineStudy extends Notifier<LineStudyState> {
  LineStudy(this.key);

  final LineKey key;

  /// How long the opponent's reply waits, so the student sees their move.
  static const Duration replyAfter = Duration(milliseconds: 500);

  static const _log = Log('line-study');

  Timer? _reply;

  // Read, not watched: a reload of the line must not restart it.
  OpeningLineDetail? get _detail => ref.read(openingLineProvider(key)).value;

  OpeningLine? get _line => _detail?.line;

  bool _ownAt(OpeningLine line, int ply) =>
      ply < line.moves.length && line.moves[ply].card != null;

  @override
  LineStudyState build() {
    ref.onDispose(() => _reply?.cancel());
    return const LineStudyState();
  }

  /// Studying: one move on.
  void forward() {
    final line = _line;
    if (line == null || state.phase != LinePhase.study) return;
    if (state.ply < line.moves.length) {
      state = state.copyWith(ply: state.ply + 1);
    }
  }

  /// Studying: one move back.
  void back() {
    if (state.phase != LinePhase.study || state.ply == 0) return;
    state = state.copyWith(ply: state.ply - 1);
  }

  /// Back to the start of the line, to play it from memory.
  void startCheck() {
    final line = _line;
    if (line == null) return;
    _reply?.cancel();
    state = LineStudyState(phase: LinePhase.check, saved: state.saved);
    _replyIfDue(line);
  }

  /// Checking: the student's [move].
  void play(NormalMove move) {
    final line = _line;
    if (line == null ||
        state.phase != LinePhase.check ||
        !_ownAt(line, state.ply)) {
      return;
    }
    final positions = positionsOf(line);
    if (positions == null) return;
    final position = positions[state.ply];
    final expected = Move.parse(line.moves[state.ply].uci)! as NormalMove;
    if (position.normalizeMove(move) != position.normalizeMove(expected)) {
      state = state.copyWith(
        wrong: true,
        mistakes: state.mistakes + (state.wrong ? 0 : 1),
      );
      return;
    }
    state = state.copyWith(ply: state.ply + 1, wrong: false);
    _replyIfDue(line);
  }

  /// Plays the opponent's move after a moment, or finishes the line.
  void _replyIfDue(OpeningLine line) {
    if (state.ply >= line.moves.length) {
      _finish();
      return;
    }
    if (_ownAt(line, state.ply)) return;
    final ply = state.ply;
    _reply?.cancel();
    _reply = Timer(ply == 0 ? Duration.zero : replyAfter, () {
      if (!ref.mounted || state.phase != LinePhase.check || state.ply != ply) {
        return;
      }
      state = state.copyWith(ply: ply + 1);
      _replyIfDue(line);
    });
  }

  /// Moves of this line the server has recorded as learned in this session.
  final Set<String> _recorded = {};
  bool _saving = false;

  /// The line is played through: its new moves go into the repetition,
  /// once.
  void _finish() {
    final detail = _detail;
    final line = _line;
    if (detail == null || line == null) return;
    state = state.copyWith(phase: LinePhase.done);
    // Played once more: the moves are already in, or on their way.
    if (state.saved || _saving) return;
    final fresh = [
      for (final card in detail.cards)
        if (card.isNew && !_recorded.contains(card.key)) card,
    ];
    if (fresh.isEmpty) {
      state = state.copyWith(saved: true);
      return;
    }
    _saving = true;
    final api = ref.read(openingTrainerApiProvider);
    unawaited(() async {
      var failed = false;
      for (final card in fresh) {
        try {
          await api.record(
            white: key.trainer.white,
            key: card.key,
            result: OpeningCardResult.learned,
          );
          _recorded.add(card.key);
        } on ApiError catch (error) {
          // The move stays new; playing the line through again sends it.
          failed = true;
          _log.warning('recording a learned move failed', error: error);
        }
      }
      _saving = false;
      if (ref.mounted) {
        // Saved only once the server has every move: a failure is tried
        // again with the next run through the line.
        if (!failed) state = state.copyWith(saved: true);
        ref
          ..invalidate(rewardsProvider)
          ..invalidate(dailyQuestsProvider)
          ..invalidate(openingTrainingStatusProvider);
      }
    }());
  }
}
