// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/tactics.graphql.dart';
import 'package:bogner_chess/core/api/models/opening_puzzle_models.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/opening_puzzle_models.dart';

/// General tactics: Lichess puzzles by theme and rating, not from the
/// student's games.
class TacticsApi {
  TacticsApi(this._executor);

  final ApiExecutor _executor;

  /// Up to [first] puzzles in random order, of any of [themes] (all when
  /// empty) and rated between [minRating] and [maxRating]; solved ones are
  /// left out. Throws an `ApiError`.
  Future<List<OpeningPuzzle>> puzzles({
    List<String> themes = const [],
    int? minRating,
    int? maxRating,
    int first = 20,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyTacticsPuzzles,
      operationName: 'MyTacticsPuzzles',
      variables: Variables$Query$MyTacticsPuzzles(
        themes: themes.isEmpty ? null : themes,
        minRating: minRating,
        maxRating: maxRating,
        first: first,
      ).toJson(),
      parse: Query$MyTacticsPuzzles.fromJson,
    );
    return [
      for (final p in data.myTacticsPuzzles)
        OpeningPuzzle(
          id: p.id,
          fen: p.fen,
          moves: p.movesUci,
          rating: p.rating,
          themes: p.themes,
        ),
    ];
  }

  /// Multiple choice: the moves to pick for every move the solver makes in
  /// the puzzle [puzzleId], three each in the order to show. The server
  /// works them out once and keeps them. Null for an unknown puzzle. Throws
  /// an `ApiError`.
  Future<List<List<TacticsChoice>>?> choices(String puzzleId) async {
    final data = await _executor.query(
      document: documentNodeQueryTacticsChoices,
      operationName: 'TacticsChoices',
      variables: Variables$Query$TacticsChoices(puzzleId: puzzleId).toJson(),
      parse: Query$TacticsChoices.fromJson,
    );
    final steps = data.tacticsChoices;
    if (steps == null) return null;
    return [
      for (final step in steps)
        [
          for (final c in step.choices)
            TacticsChoice(
              moveUci: c.moveUci,
              right: c.right,
              replyUci: c.replyUci,
            ),
        ],
    ];
  }

  /// The student's tactics rating (1500 before the first result), streak
  /// and record. Throws an `ApiError`.
  Future<TacticsStanding> standing() async {
    final data = await _executor.query(
      document: documentNodeQueryMyTacticsStanding,
      operationName: 'MyTacticsStanding',
      variables: const {},
      parse: Query$MyTacticsStanding.fromJson,
    );
    final s = data.myTacticsStanding;
    return TacticsStanding(
      rating: s.rating,
      streak: s.streak,
      bestStreak: s.bestStreak,
      timeSpent: Duration(seconds: s.timeSpentSeconds),
    );
  }

  /// The student's solved tactics puzzles, the latest first: [first] of
  /// them after the page cursor [after]. Throws an `ApiError`.
  Future<SolvedPuzzlePage> solved({int first = 20, String? after}) async {
    final data = await _executor.query(
      document: documentNodeQueryMySolvedTacticsPuzzles,
      operationName: 'MySolvedTacticsPuzzles',
      variables: Variables$Query$MySolvedTacticsPuzzles(
        first: first,
        after: after,
      ).toJson(),
      parse: Query$MySolvedTacticsPuzzles.fromJson,
    );
    final connection = data.mySolvedTacticsPuzzles;
    return SolvedPuzzlePage(
      items: [
        for (final p
            in connection?.nodes ??
                const <
                  Query$MySolvedTacticsPuzzles$mySolvedTacticsPuzzles$nodes
                >[])
          SolvedPuzzle(
            puzzle: OpeningPuzzle(
              id: p.puzzleId,
              fen: p.fen,
              moves: p.movesUci,
              rating: p.rating,
              themes: p.themes,
            ),
            clean: p.clean,
            solvedAt: p.solvedAt,
            timeSpent: p.timeSpentMs == null
                ? null
                : Duration(milliseconds: p.timeSpentMs!),
          ),
      ],
      next: connection?.pageInfo.hasNextPage ?? false
          ? connection?.pageInfo.endCursor
          : null,
    );
  }
}
