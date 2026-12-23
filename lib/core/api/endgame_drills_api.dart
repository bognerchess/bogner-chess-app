// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/endgame_drills.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/endgame_models.dart';
import 'package:bogner_chess/core/api/models/opening_puzzle_models.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/endgame_models.dart';

/// How a drill attempt went, for its repetition box.
enum EndgameDrillResult {
  /// Played to the goal without a thrown move: up a box.
  clean,

  /// Played to the goal after a thrown move: the box stays.
  afterRetry,

  /// A move threw it, sent at once so leaving still counts: the box stays.
  thrown,
}

/// The endgame trainer: drills against the tablebase and puzzles per topic.
class EndgameDrillsApi {
  EndgameDrillsApi(this._executor);

  final ApiExecutor _executor;

  /// Throws an `ApiError`.
  Future<EndgameTrainer> trainer() async {
    final data = await _executor.query(
      document: documentNodeQueryMyEndgameDrills,
      operationName: 'MyEndgameDrills',
      parse: Query$MyEndgameDrills.fromJson,
    );
    final trainer = data.myEndgameDrills;
    return EndgameTrainer(
      holdMoves: trainer.holdMoves,
      topics: [
        for (final topic in trainer.topics)
          EndgameDrillTopic(
            topic: topic.topic,
            puzzleTheme: topic.puzzleTheme,
            due: topic.due,
            drills: [
              for (final drill in topic.drills)
                EndgameDrill(
                  key: drill.key,
                  fen: drill.fen,
                  goal: _goal(drill.goal),
                  box: drill.box,
                  attempts: drill.attempts,
                  solved: drill.solved,
                  dueAt: drill.dueAt,
                  isDue: drill.isDue,
                ),
            ],
          ),
      ],
    );
  }

  /// The student's [moveUci] in [fen], the student to move; [movesPlayed]
  /// counts their moves before it. Throws an `ApiError`.
  Future<EndgameMoveResult> move({
    required String fen,
    required String moveUci,
    required EndgameGoal goal,
    required int movesPlayed,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryEndgameMove,
      operationName: 'EndgameMove',
      variables: Variables$Query$EndgameMove(
        fen: fen,
        moveUci: moveUci,
        goal: switch (goal) {
          EndgameGoal.mate => Enum$EndgameGoal.MATE,
          EndgameGoal.win => Enum$EndgameGoal.WIN,
          EndgameGoal.draw => Enum$EndgameGoal.DRAW,
        },
        movesPlayed: movesPlayed,
      ).toJson(),
      parse: Query$EndgameMove.fromJson,
    );
    final answer = data.endgameMove;
    return EndgameMoveResult(
      kept: answer.kept,
      bestMoves: answer.bestMoves,
      replyUci: answer.replyUci,
      fen: answer.fen,
      outcome: switch (answer.outcome) {
        null => null,
        Enum$EndgameOutcome.CHECKMATE => EndgameOutcome.checkmate,
        Enum$EndgameOutcome.CONVERTED => EndgameOutcome.converted,
        Enum$EndgameOutcome.HELD => EndgameOutcome.held,
        Enum$EndgameOutcome.DRAW => EndgameOutcome.draw,
        Enum$EndgameOutcome.MATED => EndgameOutcome.mated,
        Enum$EndgameOutcome.LOST ||
        Enum$EndgameOutcome.$unknown => EndgameOutcome.lost,
      },
      success: answer.success,
    );
  }

  /// Records how drill [key] went. Throws an `ApiError`.
  Future<void> record(String key, EndgameDrillResult result) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRecordEndgameDrill,
      operationName: 'RecordEndgameDrill',
      variables: Variables$Mutation$RecordEndgameDrill(
        input: Input$RecordEndgameDrillInput(
          key: key,
          utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
          result: switch (result) {
            EndgameDrillResult.clean => Enum$ExerciseResult.SOLVED_FIRST_TRY,
            EndgameDrillResult.afterRetry => Enum$ExerciseResult.SOLVED,
            EndgameDrillResult.thrown => Enum$ExerciseResult.MISSED,
          },
        ),
      ).toJson(),
      parse: Mutation$RecordEndgameDrill.fromJson,
    );
    final payload = data.recordEndgameDrill;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
  }

  /// Puzzles of [topic] not solved yet, those never tried first. Throws an
  /// `ApiError`.
  Future<List<OpeningPuzzle>> puzzles(String topic, {int first = 20}) async {
    final data = await _executor.query(
      document: documentNodeQueryMyEndgamePuzzles,
      operationName: 'MyEndgamePuzzles',
      variables: Variables$Query$MyEndgamePuzzles(
        topic: topic,
        first: first,
      ).toJson(),
      parse: Query$MyEndgamePuzzles.fromJson,
    );
    return [
      for (final p in data.myEndgamePuzzles)
        OpeningPuzzle(id: p.id, fen: p.fen, moves: p.movesUci, tried: p.tried),
    ];
  }
}

EndgameGoal _goal(Enum$EndgameGoal goal) => switch (goal) {
  Enum$EndgameGoal.MATE => EndgameGoal.mate,
  Enum$EndgameGoal.WIN => EndgameGoal.win,
  Enum$EndgameGoal.DRAW || Enum$EndgameGoal.$unknown => EndgameGoal.draw,
};
