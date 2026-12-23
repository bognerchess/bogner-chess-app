// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// One endgame drill played out against the tablebase: the student moves,
/// the server grades the move and answers with the opponent's best reply.
/// A move that throws the result can be taken back and tried again.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/endgame_drills_api.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The endgame trainer: topics, drills and their boxes.
final endgameTrainerProvider = FutureProvider.autoDispose<EndgameTrainer>(
  (ref) => ref.watch(endgameDrillsApiProvider).trainer(),
);

/// A drill as the session's key: compares by value.
typedef DrillKey = ({String key, String fen, EndgameGoal goal});

enum DrillStatus {
  /// The student to move.
  yourMove,

  /// The move is with the server.
  thinking,

  /// The move threw the result; it can be taken back.
  thrown,

  /// The play-out is over.
  over,
}

@immutable
class DrillState {
  const DrillState({
    required this.position,
    this.status = DrillStatus.yourMove,
    this.lastMove,
    this.movesPlayed = 0,
    this.thrownMoves = 0,
    this.before,
    this.bestMoves = const [],
    this.outcome,
    this.success,
    this.failed = false,
  });

  final Position position;
  final DrillStatus status;
  final NormalMove? lastMove;

  /// The student's moves in this attempt.
  final int movesPlayed;

  /// Thrown moves since the drill was opened.
  final int thrownMoves;

  /// The position before the thrown move, to try again from.
  final Position? before;

  /// After a thrown move: the moves that kept the result (UCI).
  final List<String> bestMoves;
  final EndgameOutcome? outcome;
  final bool? success;

  /// The last move could not be checked.
  final bool failed;

  DrillState copyWith({
    Position? position,
    DrillStatus? status,
    NormalMove? lastMove,
    int? movesPlayed,
    int? thrownMoves,
    Position? before,
    List<String>? bestMoves,
    EndgameOutcome? outcome,
    bool? success,
    bool failed = false,
  }) => DrillState(
    position: position ?? this.position,
    status: status ?? this.status,
    lastMove: lastMove ?? this.lastMove,
    movesPlayed: movesPlayed ?? this.movesPlayed,
    thrownMoves: thrownMoves ?? this.thrownMoves,
    before: before ?? this.before,
    bestMoves: bestMoves ?? this.bestMoves,
    outcome: outcome ?? this.outcome,
    success: success ?? this.success,
    failed: failed,
  );
}

final endgameDrillSessionProvider = NotifierProvider.autoDispose
    .family<EndgameDrillSession, DrillState, DrillKey>(EndgameDrillSession.new);

class EndgameDrillSession extends Notifier<DrillState> {
  EndgameDrillSession(this.drill);

  final DrillKey drill;

  static const _log = Log('endgame-drill');

  /// The opponent's reply waits at least this long, for the student to see
  /// their own move first.
  static const Duration replyDelay = Duration(milliseconds: 350);

  Position get _start => Chess.fromSetup(Setup.parseFen(drill.fen));

  @override
  DrillState build() => DrillState(position: _start);

  /// The student's [move]: graded, then the reply goes on the board.
  Future<void> play(NormalMove move) async {
    final now = state;
    if (now.status != DrillStatus.yourMove) return;
    final before = now.position;
    final normal = before.normalizeMove(move) as NormalMove;
    if (!before.isLegal(normal)) return;
    state = now.copyWith(
      status: DrillStatus.thinking,
      position: before.play(normal),
      lastMove: normal,
    );
    final waited = Future<void>.delayed(replyDelay);
    final EndgameMoveResult answer;
    try {
      answer = await ref
          .read(endgameDrillsApiProvider)
          .move(
            fen: before.fen,
            moveUci: normal.uci,
            goal: drill.goal,
            movesPlayed: now.movesPlayed,
          );
    } on ApiError catch (error) {
      _log.warning('endgame move failed', error: error);
      if (!ref.mounted) return;
      state = DrillState(
        position: before,
        lastMove: now.lastMove,
        movesPlayed: now.movesPlayed,
        thrownMoves: now.thrownMoves,
        failed: true,
      );
      return;
    }
    if (!ref.mounted) return;

    if (!answer.kept) {
      if (now.thrownMoves == 0) _record(EndgameDrillResult.thrown);
      state = state.copyWith(
        status: DrillStatus.thrown,
        before: before,
        bestMoves: answer.bestMoves,
        thrownMoves: now.thrownMoves + 1,
      );
      return;
    }
    if (answer.replyUci == null) {
      _finish(answer, movesPlayed: now.movesPlayed + 1);
      return;
    }
    await waited;
    if (!ref.mounted || state.status != DrillStatus.thinking) return;
    final parsed = Move.parse(answer.replyUci!);
    if (parsed is! NormalMove || !state.position.isLegal(parsed)) {
      // An answer the board cannot play: back to the student's move, with
      // the retry the failed state offers.
      _log.warning('endgame reply not playable');
      state = DrillState(
        position: before,
        lastMove: now.lastMove,
        movesPlayed: now.movesPlayed,
        thrownMoves: now.thrownMoves,
        failed: true,
      );
      return;
    }
    final reply = parsed;
    final after = state.position.play(reply);
    state = state.copyWith(
      status: DrillStatus.yourMove,
      position: after,
      lastMove: reply,
      movesPlayed: now.movesPlayed + 1,
    );
    if (answer.outcome != null) {
      _finish(answer, movesPlayed: now.movesPlayed + 1);
    }
  }

  void _finish(EndgameMoveResult answer, {required int movesPlayed}) {
    final success = answer.success ?? false;
    state = state.copyWith(
      status: DrillStatus.over,
      movesPlayed: movesPlayed,
      outcome: answer.outcome,
      success: success,
    );
    if (success) {
      _record(
        state.thrownMoves == 0
            ? EndgameDrillResult.clean
            : EndgameDrillResult.afterRetry,
      );
    }
  }

  /// After a thrown move: back to the position before it.
  void tryAgain() {
    final before = state.before;
    if (state.status != DrillStatus.thrown || before == null) return;
    state = DrillState(
      position: before,
      movesPlayed: state.movesPlayed,
      thrownMoves: state.thrownMoves,
    );
  }

  /// Back to the start position; thrown moves still count.
  void restart() {
    if (state.status == DrillStatus.thinking) return;
    state = DrillState(position: _start, thrownMoves: state.thrownMoves);
  }

  /// A failure only means the box does not move; it never stops the drill.
  void _record(EndgameDrillResult result) {
    // The container, not this session's ref: "Next drill" replaces the
    // screen, and the session may be gone when the server has answered.
    final container = ref.container;
    unawaited(() async {
      try {
        await container
            .read(endgameDrillsApiProvider)
            .record(drill.key, result);
        // The drill's box moved, and a drill gives points and counts for
        // the daily quests. Here rather than where the screen was pushed
        // from: a push that is replaced never completes for its caller.
        container
          ..invalidate(endgameTrainerProvider)
          ..invalidate(rewardsProvider)
          ..invalidate(dailyQuestsProvider);
      } on ApiError catch (error) {
        _log.warning('recording a drill failed', error: error);
      }
    }());
  }
}
