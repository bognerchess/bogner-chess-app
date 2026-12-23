// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/mistakes.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/api/models/page.dart';
import 'package:bogner_chess/core/api/scalars.dart';
import 'package:bogner_chess/core/game/game_scope.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/mistake_models.dart';
export 'package:bogner_chess/core/api/models/page.dart';

/// The signed-in user's mistakes, one scope at a time: the server counts,
/// the app shows; the lists come a page at a time.
class MistakesApi {
  MistakesApi(this._executor);

  final ApiExecutor _executor;

  /// The page size of the move and game lists.
  static const int pageSize = 20;

  /// The summary of [scope], of one [pace] or all. Throws an `ApiError`.
  Future<MistakeSummary> summary(
    GameScope scope, {
    TimeControlKind? pace,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyMistakeSummary,
      operationName: 'MyMistakeSummary',
      variables: Variables$Query$MyMistakeSummary(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
        pace: pace?.wireName,
      ).toJson(),
      parse: Query$MyMistakeSummary.fromJson,
    );
    final s = data.myMistakeSummary;
    return MistakeSummary(
      gamesAnalysed: s.gamesAnalysed,
      mistakes: s.mistakes,
      cleanGames: s.cleanGames,
      oneMistakeGames: s.oneMistakeGames,
      fewMistakesGames: s.fewMistakesGames,
      manyMistakesGames: s.manyMistakesGames,
      streak: s.streak,
      bestStreak: s.bestStreak,
      recentAverage: s.recentAverage,
      earlierAverage: s.earlierAverage,
      paces: [for (final p in s.paces) TimeControlKind.fromWireName(p)],
      patterns: [
        for (final p in s.patterns)
          MistakePatternSummary(
            key: p.pattern,
            pattern: MistakePattern.of(p.pattern),
            count: p.count,
            blunders: p.blunders,
            winPctLost: p.winPctLost,
            peersFound: p.peersFound,
            games: p.games,
          ),
      ],
      circumstances: {
        for (final c in s.circumstances)
          ?MistakeCircumstance.of(c.circumstance): c.count,
      },
      recentGames: [
        for (final g in s.recentGames)
          MistakeGame(
            gameId: g.chessGameId,
            playedDate: localDateFromJson(g.playedDate),
            playedAt: g.playedAt,
            timeControl: TimeControl.fromPgnTag(g.timeControl),
            opponentName: g.opponentName,
            mistakes: g.mistakes,
            blunders: g.blunders,
          ),
      ],
    );
  }

  /// The moves of the kind [pattern] (its server key) in [scope], the latest first, one page after
  /// [after]. Throws an `ApiError`.
  Future<ResultPage<MistakeExample>> examples(
    GameScope scope,
    String pattern, {
    TimeControlKind? pace,
    String? after,
    int first = pageSize,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyMistakeExamples,
      operationName: 'MyMistakeExamples',
      variables: Variables$Query$MyMistakeExamples(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
        pace: pace?.wireName,
        pattern: pattern,
        first: first,
        after: after,
      ).toJson(),
      parse: Query$MyMistakeExamples.fromJson,
    );
    final c = data.myMistakeExamples;
    return ResultPage(
      items: [
        for (final e
            in c?.nodes ??
                const <Query$MyMistakeExamples$myMistakeExamples$nodes>[])
          MistakeExample(
            gameId: e.chessGameId,
            ply: e.ply,
            moveNumber: e.moveNumber,
            white: e.color == 'white',
            san: e.san,
            bestSan: e.bestSan,
            blunder: e.severity == 'blunder',
            winPctLoss: e.winPctLoss,
            circumstances: [
              for (final value in e.circumstances)
                ?MistakeCircumstance.of(value),
            ],
            peersFound: e.peersFound,
            opponentName: e.opponentName,
            playedDate: localDateFromJson(e.playedDate),
            playedAt: e.playedAt,
            timeControl: TimeControl.fromPgnTag(e.timeControl),
          ),
      ],
      hasNextPage: c?.pageInfo.hasNextPage ?? false,
      endCursor: c?.pageInfo.endCursor,
      totalCount: c?.totalCount,
    );
  }

  /// The analysed games of [scope], the latest first, one page after
  /// [after]. Throws an `ApiError`.
  Future<ResultPage<MistakeGame>> games(
    GameScope scope, {
    TimeControlKind? pace,
    String? after,
    int first = pageSize,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyMistakeGames,
      operationName: 'MyMistakeGames',
      variables: Variables$Query$MyMistakeGames(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
        pace: pace?.wireName,
        first: first,
        after: after,
      ).toJson(),
      parse: Query$MyMistakeGames.fromJson,
    );
    final c = data.myMistakeGames;
    return ResultPage(
      items: [
        for (final g
            in c?.nodes ?? const <Query$MyMistakeGames$myMistakeGames$nodes>[])
          MistakeGame(
            gameId: g.chessGameId,
            playedDate: localDateFromJson(g.playedDate),
            playedAt: g.playedAt,
            timeControl: TimeControl.fromPgnTag(g.timeControl),
            opponentName: g.opponentName,
            mistakes: g.mistakes,
            blunders: g.blunders,
          ),
      ],
      hasNextPage: c?.pageInfo.hasNextPage ?? false,
      endCursor: c?.pageInfo.endCursor,
      totalCount: c?.totalCount,
    );
  }
}
