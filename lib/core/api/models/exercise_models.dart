// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/api/models/progress_models.dart';
import 'package:bogner_chess/core/game/game_date.dart';
import 'package:flutter/foundation.dart';

/// One of the student's own mistakes as a position to solve: the position
/// before [ply], the student to move, [bestSan] the solution.
@immutable
class MistakeExercise {
  const MistakeExercise({
    required this.gameId,
    required this.ply,
    required this.moveNumber,
    required this.white,
    required this.pattern,
    required this.blunder,
    required this.playedSan,
    required this.bestSan,
    required this.movesPgn,
    this.startingFen,
    this.peersFound,
    this.opponentName,
    this.playedDate,
    this.box,
    this.due = false,
  });

  final String gameId;
  final int ply;
  final int moveNumber;

  /// The student had White; the side to move.
  final bool white;
  final MistakePattern pattern;
  final bool blunder;

  /// The move played in the game.
  final String playedSan;

  /// The engine's better move.
  final String bestSan;

  /// The game's moves without headers; the first `ply - 1` lead to the
  /// position.
  final String movesPgn;
  final String? startingFen;
  final bool? peersFound;
  final String? opponentName;
  final GameDate? playedDate;

  /// The spaced-repetition box, 0 to 4; null for a position never tried.
  final int? box;

  /// Tried before and due again now.
  final bool due;
}

/// How one exercise went, for the repetition.
enum ExerciseResult {
  solvedFirstTry,
  solved,
  revealed,

  /// A wrong move, sent as soon as it is played; a later solve of the same
  /// try is not sent.
  missed,
}

/// How far the student is with the exercises of one scope.
@immutable
class ExerciseProgressSummary {
  const ExerciseProgressSummary({
    required this.total,
    required this.fresh,
    required this.due,
    required this.mastered,
    this.practised = 0,
    this.practisedToday = 0,
    this.nextDueAt,
  });

  final int total;

  /// Never tried.
  final int fresh;
  final int due;
  final int mastered;

  /// Tried at least once.
  final int practised;

  /// Tried since midnight, local time.
  final int practisedToday;

  /// When the next tried position is due again; null when one is due now or
  /// none was tried.
  final DateTime? nextDueAt;
}

/// The engine's verdict on a move played in an exercise.
@immutable
class ExerciseMoveCheck {
  const ExerciseMoveCheck({
    required this.accepted,
    required this.asGood,
    this.lineUci = const [],
  });

  /// Good enough to solve the exercise.
  final bool accepted;

  /// As good as the engine's own move (best or good), not just good enough.
  final bool asGood;

  /// After an accepted move, how the game goes on (UCI, the opponent's reply
  /// first, ending on the student's move); empty otherwise.
  final List<String> lineUci;
}

/// A saved exercise result: when the position is due again, and the points
/// it gave in [lane] (null, 0 when it gave none).
@immutable
class ExerciseRecorded {
  const ExerciseRecorded({this.dueAt, this.lane, this.points = 0});

  final DateTime? dueAt;
  final RewardLane? lane;
  final double points;
}
