// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The rules of the two playable step types, without any widget: a targets
/// round and a line to find.
library;

import 'package:bogner_chess/features/courses/domain/course_models.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';

/// What a move did in a [TargetsGame].
enum TargetsOutcome {
  /// Played; targets are left.
  moved,

  /// Played and a target reached.
  reached,

  /// The last target reached.
  done,

  /// It would check the other king: not here, the piece goes back.
  check,

  /// Too many moves: the round starts again.
  tooMany,
}

/// A round of a [TargetsStep]: the side to move moves again and again, the
/// other side never; every target square must be visited.
@immutable
class TargetsGame {
  const TargetsGame._({
    required this.step,
    required this.position,
    required this.left,
    required this.moves,
    this.lastMove,
  });

  factory TargetsGame.start(TargetsStep step) => TargetsGame._(
    step: step,
    position: step.start,
    left: step.targets,
    moves: 0,
  );

  final TargetsStep step;
  final Position position;

  /// Target squares not visited yet.
  final Set<Square> left;
  final int moves;
  final NormalMove? lastMove;

  bool get done => left.isEmpty;

  /// [move] played: the game after it and what happened. A move that checks
  /// the other king leaves the game as it is.
  (TargetsGame, TargetsOutcome) play(NormalMove move) {
    final normal = position.normalizeMove(move) as NormalMove;
    final after = position.play(normal);
    if (after.isCheck) return (this, TargetsOutcome.check);
    final next = TargetsGame._(
      step: step,
      position: _sameSideToMove(after, position.turn),
      left: {...left}..remove(normal.to),
      moves: moves + 1,
      lastMove: normal,
    );
    if (next.done) return (next, TargetsOutcome.done);
    final max = step.maxMoves;
    if (max != null && next.moves >= max) {
      return (TargetsGame.start(step), TargetsOutcome.tooMany);
    }
    return (
      next,
      next.left.length < left.length
          ? TargetsOutcome.reached
          : TargetsOutcome.moved,
    );
  }

  /// [position] with [side] to move again and no en passant square.
  static Position _sameSideToMove(Position position, Side side) {
    final fields = position.fen.split(' ');
    fields[1] = side == Side.white ? 'w' : 'b';
    fields[3] = '-';
    return Chess.fromSetup(Setup.parseFen(fields.join(' ')));
  }
}

/// What a move did in a [MovesGame].
enum MovesOutcome {
  /// Right, and the opponent's reply follows.
  right,

  /// Right, and the line is complete.
  done,

  /// Not the move.
  wrong,
}

/// A [MovesStep] in progress.
@immutable
class MovesGame {
  const MovesGame._({
    required this.step,
    required this.position,
    required this.index,
    this.lastMove,
  });

  factory MovesGame.start(MovesStep step) =>
      MovesGame._(step: step, position: step.start, index: 0);

  final MovesStep step;
  final Position position;

  /// The next move of the solution.
  final int index;
  final NormalMove? lastMove;

  bool get done => index >= step.solution.length;

  /// The student's next move of the solution.
  NormalMove? get expected => done ? null : step.solution[index];

  /// The opponent's reply waiting after a right move.
  NormalMove? get reply => !done && index.isOdd ? step.solution[index] : null;

  (MovesGame, MovesOutcome) play(NormalMove move) {
    final expected = this.expected;
    if (expected == null || index.isOdd) return (this, MovesOutcome.wrong);
    final normal = position.normalizeMove(move) as NormalMove;
    final after = position.play(normal);
    if (normal != position.normalizeMove(expected) && !after.isCheckmate) {
      return (this, MovesOutcome.wrong);
    }
    final next = MovesGame._(
      step: step,
      position: after,
      index: after.isCheckmate ? step.solution.length : index + 1,
      lastMove: normal,
    );
    return (next, next.done ? MovesOutcome.done : MovesOutcome.right);
  }

  /// The opponent's reply played.
  MovesGame replied() {
    final reply = this.reply;
    if (reply == null) return this;
    return MovesGame._(
      step: step,
      position: position.play(reply),
      index: index + 1,
      lastMove: reply,
    );
  }
}
