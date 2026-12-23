// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/opening_puzzles.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/opening_puzzle_models.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/opening_puzzle_models.dart';

/// Tactics from games of the student's openings.
class OpeningPuzzlesApi {
  OpeningPuzzlesApi(this._executor);

  final ApiExecutor _executor;

  /// Puzzles of [openings] (opening names of one family) not solved yet,
  /// those never tried first, only those [white]'s side solves. Throws an
  /// `ApiError`.
  Future<List<OpeningPuzzle>> puzzles(
    List<String> openings, {
    required bool white,
    int first = 20,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpeningPuzzles,
      operationName: 'MyOpeningPuzzles',
      variables: Variables$Query$MyOpeningPuzzles(
        openings: openings,
        first: first,
        color: white ? Enum$OpeningColor.WHITE : Enum$OpeningColor.BLACK,
      ).toJson(),
      parse: Query$MyOpeningPuzzles.fromJson,
    );
    return [
      for (final p in data.myOpeningPuzzles)
        OpeningPuzzle(
          id: p.id,
          fen: p.fen,
          moves: p.movesUci,
          opening: p.opening,
          tried: p.tried,
        ),
    ];
  }

  /// Records how puzzle [id] went, [time] after it was on the board. [score]
  /// is the share of the line read correctly, for [PuzzleTrainer.voice].
  /// Returns what a tactics trainer result gave; null for the other
  /// trainers. Throws an `ApiError`.
  Future<PuzzleScore?> record(
    String id, {
    required bool solved,
    required int wrongMoves,
    required bool solutionShown,
    PuzzleTrainer? trainer,
    Duration? time,
    double? score,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSubmitPuzzleAttempt,
      operationName: 'SubmitPuzzleAttempt',
      variables: Variables$Mutation$SubmitPuzzleAttempt(
        input: Input$SubmitPuzzleAttemptInput(
          puzzleId: id,
          solved: solved,
          failedAttempts: wrongMoves,
          hintUsed: solutionShown,
          timeSpentMs: time?.inMilliseconds,
          trainer: switch (trainer) {
            PuzzleTrainer.tactics => Enum$PuzzleTrainer.TACTICS,
            PuzzleTrainer.opening => Enum$PuzzleTrainer.OPENING,
            PuzzleTrainer.endgame => Enum$PuzzleTrainer.ENDGAME,
            PuzzleTrainer.voice => Enum$PuzzleTrainer.VOICE,
            PuzzleTrainer.choice => Enum$PuzzleTrainer.CHOICE,
            null => null,
          },
          score: score,
          utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
        ),
      ).toJson(),
      parse: Mutation$SubmitPuzzleAttempt.fromJson,
    );
    final payload = data.submitPuzzleAttempt;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    return switch (payload.chessPuzzleAttempt?.tacticsScore) {
      final s? => PuzzleScore(
        strengthPoints: s.strengthPoints,
        tacticsRating: s.tacticsRating,
        streakFactor: s.streakFactor,
        streak: s.streak,
        bestStreak: s.bestStreak,
      ),
      null => null,
    };
  }
}
