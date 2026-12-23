// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/openings.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/api/models/opening_models.dart';
import 'package:bogner_chess/core/api/models/page.dart';
import 'package:bogner_chess/core/api/scalars.dart';
import 'package:bogner_chess/core/game/game_scope.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/opening_models.dart';
export 'package:bogner_chess/core/api/models/page.dart';

/// The openings of the signed-in user's analysed games.
class OpeningsApi {
  OpeningsApi(this._executor);

  final ApiExecutor _executor;

  /// The page size of an opening's games.
  static const int pageSize = 20;

  /// The openings of [scope]; every analysed game for null (what the opening
  /// trainer is built from). Throws an `ApiError`.
  Future<OpeningSourceSummary> myOpenings(GameScope? scope) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpenings,
      operationName: 'MyOpenings',
      variables: Variables$Query$MyOpenings(
        source: scope == null
            ? Enum$MistakeGameSource.ALL
            : mistakeGameSourceOf(scope),
        account: scope?.account,
      ).toJson(),
      parse: Query$MyOpenings.fromJson,
    );
    final source = data.myOpenings;
    return OpeningSourceSummary(
      source: switch (source.source) {
        Enum$MistakeGameSource.ALL => MistakeSource.all,
        Enum$MistakeGameSource.OWN => MistakeSource.own,
        Enum$MistakeGameSource.CHESS_COM => MistakeSource.chessCom,
        Enum$MistakeGameSource.LICHESS => MistakeSource.lichess,
        Enum$MistakeGameSource.$unknown => MistakeSource.unknown,
      },
      account: source.account,
      games: source.games,
      openings: [
        for (final opening in source.openings)
          if (opening.color case 'white' || 'black')
            OpeningSummary(
              name: opening.name,
              white: opening.color == 'white',
              wins: opening.wins,
              draws: opening.draws,
              losses: opening.losses,
              recentGames: opening.recentGames,
              accuracy: opening.accuracy,
              theoryPlies: opening.theoryPlies,
              mistakes: opening.mistakes,
              games: opening.games,
              ecoRange: opening.ecoRange,
              leftTheoryFirst: opening.leftTheoryFirst,
            ),
      ],
    );
  }

  /// The games of the opening [family] played with [white] in [scope] (every
  /// game for null), the latest first, one page after [after]. Throws an
  /// `ApiError`.
  Future<ResultPage<OpeningGame>> openingGames(
    GameScope? scope, {
    required String family,
    required bool white,
    String? after,
    int first = pageSize,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpeningGames,
      operationName: 'MyOpeningGames',
      variables: Variables$Query$MyOpeningGames(
        source: scope == null
            ? Enum$MistakeGameSource.ALL
            : mistakeGameSourceOf(scope),
        account: scope?.account,
        family: family,
        color: white ? 'white' : 'black',
        first: first,
        after: after,
      ).toJson(),
      parse: Query$MyOpeningGames.fromJson,
    );
    final c = data.myOpeningGames;
    return ResultPage(
      items: [
        for (final game
            in c?.nodes ?? const <Query$MyOpeningGames$myOpeningGames$nodes>[])
          OpeningGame(
            gameId: game.chessGameId,
            openingName: game.openingName,
            eco: game.eco,
            playedDate: localDateFromJson(game.playedDate),
            opponentName: game.opponentName,
            result: switch (game.result) {
              Enum$OpeningGameResult.WIN => OpeningResult.win,
              Enum$OpeningGameResult.DRAW => OpeningResult.draw,
              Enum$OpeningGameResult.LOSS => OpeningResult.loss,
              Enum$OpeningGameResult.UNFINISHED ||
              Enum$OpeningGameResult.$unknown => OpeningResult.unfinished,
            },
            theoryPlies: game.theoryPlies,
            leftTheoryWhite: switch (game.leftTheoryColor) {
              'white' => true,
              'black' => false,
              _ => null,
            },
            accuracy: game.accuracy,
            mistakes: game.mistakes,
          ),
      ],
      hasNextPage: c?.pageInfo.hasNextPage ?? false,
      endCursor: c?.pageInfo.endCursor,
      totalCount: c?.totalCount,
    );
  }
}
