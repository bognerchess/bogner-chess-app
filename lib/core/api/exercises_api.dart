// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/exercises.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/exercise_models.dart';
import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/api/scalars.dart';
import 'package:bogner_chess/core/game/game_scope.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/exercise_models.dart';

/// The student's own mistakes as positions to solve.
class ExercisesApi {
  ExercisesApi(this._executor);

  final ApiExecutor _executor;

  /// Mistakes and blunders of [scope], the costliest first; only [pattern]
  /// when set. Throws an `ApiError`.
  /// How far the student is with the exercises of [scope]. Throws an
  /// `ApiError`.
  Future<ExerciseProgressSummary> progress(
    GameScope scope, {
    required DateTime today,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyExerciseProgress,
      operationName: 'MyExerciseProgress',
      variables: Variables$Query$MyExerciseProgress(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
        since: today,
      ).toJson(),
      parse: Query$MyExerciseProgress.fromJson,
    );
    final p = data.myExerciseProgress;
    return ExerciseProgressSummary(
      total: p.total,
      fresh: p.$new,
      due: p.due,
      mastered: p.mastered,
      practised: p.practised,
      practisedToday: p.practisedSince,
      nextDueAt: p.nextDueAt,
    );
  }

  /// Records how the exercise at [ply] of [gameId] went; returns when it is
  /// due again and what it gave. Throws an `ApiError`.
  Future<ExerciseRecorded> record(
    String gameId,
    int ply,
    ExerciseResult result,
  ) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRecordExerciseResult,
      operationName: 'RecordExerciseResult',
      variables: Variables$Mutation$RecordExerciseResult(
        input: Input$RecordExerciseResultInput(
          chessGameId: gameId,
          ply: ply,
          utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
          result: switch (result) {
            ExerciseResult.solvedFirstTry =>
              Enum$ExerciseResult.SOLVED_FIRST_TRY,
            ExerciseResult.solved => Enum$ExerciseResult.SOLVED,
            ExerciseResult.revealed => Enum$ExerciseResult.REVEALED,
            ExerciseResult.missed => Enum$ExerciseResult.MISSED,
          },
        ),
      ).toJson(),
      parse: Mutation$RecordExerciseResult.fromJson,
    );
    final payload = data.recordExerciseResult;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final progress = payload.exerciseProgress;
    final reward = progress?.lastReward;
    return ExerciseRecorded(
      dueAt: progress?.dueAt,
      lane: reward == null ? null : rewardLaneOf(reward.lane),
      points: reward?.points ?? 0,
    );
  }

  Future<List<MistakeExercise>> exercises(
    GameScope scope, {
    MistakePattern? pattern,
    int first = 20,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyExercises,
      operationName: 'MyExercises',
      variables: Variables$Query$MyExercises(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
        pattern: pattern?.key,
        first: first,
      ).toJson(),
      parse: Query$MyExercises.fromJson,
    );
    return [
      for (final e in data.myExercises)
        if (e.color case 'white' || 'black')
          MistakeExercise(
            gameId: e.chessGameId,
            ply: e.ply,
            moveNumber: e.moveNumber,
            white: e.color == 'white',
            pattern: MistakePattern.of(e.pattern),
            blunder: e.severity == 'blunder',
            playedSan: e.playedSan,
            bestSan: e.bestSan,
            movesPgn: e.movesPgn,
            startingFen: e.startingFen,
            peersFound: e.peersFound,
            opponentName: e.opponentName,
            playedDate: localDateFromJson(e.playedDate),
            box: e.box,
            due: e.due,
          ),
    ];
  }

  /// Whether [uci] in the position before [ply] of [gameId] is as good as
  /// the engine's move; null when the server has no such exercise. Throws an
  /// `ApiError`.
  Future<ExerciseMoveCheck?> checkMove(
    String gameId,
    int ply,
    String uci,
  ) async {
    final data = await _executor.query(
      document: documentNodeQueryCheckExerciseMove,
      operationName: 'CheckExerciseMove',
      variables: Variables$Query$CheckExerciseMove(
        chessGameId: gameId,
        ply: ply,
        moveUci: uci,
      ).toJson(),
      parse: Query$CheckExerciseMove.fromJson,
    );
    final check = data.checkExerciseMove;
    if (check == null) return null;
    return ExerciseMoveCheck(
      accepted: check.accepted,
      asGood: check.classification == 'best' || check.classification == 'good',
      lineUci: check.lineUci,
    );
  }
}
