// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/endgames.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/models/endgame_models.dart';
import 'package:bogner_chess/core/api/models/opening_models.dart';
import 'package:bogner_chess/core/api/models/page.dart';
import 'package:bogner_chess/core/api/scalars.dart';
import 'package:bogner_chess/core/game/game_scope.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/endgame_models.dart';
export 'package:bogner_chess/core/api/models/page.dart';

/// The endgames of the signed-in user's analysed games, one scope at a
/// time: the server counts, a topic's games come a page at a time.
class EndgamesApi {
  EndgamesApi(this._executor);

  final ApiExecutor _executor;

  /// The page size of a topic's games.
  static const int pageSize = 20;

  /// The topics of [scope]. Throws an `ApiError`.
  Future<EndgameSourceSummary> myEndgames(GameScope scope) async {
    final data = await _executor.query(
      document: documentNodeQueryMyEndgames,
      operationName: 'MyEndgames',
      variables: Variables$Query$MyEndgames(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
      ).toJson(),
      parse: Query$MyEndgames.fromJson,
    );
    final s = data.myEndgames;
    return EndgameSourceSummary(
      games: s.games,
      pending: s.pending,
      topics: [
        for (final topic in s.topics)
          EndgameTopic(
            topic: topic.topic,
            games: topic.games,
            kept: topic.kept,
            winning: topic.winning,
            converted: topic.converted,
            level: topic.level,
            held: topic.held,
            losing: topic.losing,
            saved: topic.saved,
            gamesWithErrors: topic.gamesWithErrors,
            latestFen: topic.latestFen,
            latestWhite: switch (topic.latestColor) {
              'white' => true,
              'black' => false,
              _ => null,
            },
          ),
      ],
    );
  }

  /// The games of [scope] that reached [topic], the latest first, one page
  /// after [after]. Throws an `ApiError`.
  Future<ResultPage<EndgameGame>> games(
    GameScope scope,
    String topic, {
    String? after,
    int first = pageSize,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyEndgameGames,
      operationName: 'MyEndgameGames',
      variables: Variables$Query$MyEndgameGames(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
        topic: topic,
        first: first,
        after: after,
      ).toJson(),
      parse: Query$MyEndgameGames.fromJson,
    );
    EndgameValue value(Enum$EndgameValue value) => switch (value) {
      Enum$EndgameValue.WIN => EndgameValue.win,
      Enum$EndgameValue.LOSS => EndgameValue.loss,
      Enum$EndgameValue.DRAW || Enum$EndgameValue.$unknown => EndgameValue.draw,
    };
    final c = data.myEndgameGames;
    return ResultPage(
      items: [
        for (final game
            in c?.nodes ?? const <Query$MyEndgameGames$myEndgameGames$nodes>[])
          if (game.color case 'white' || 'black')
            EndgameGame(
              gameId: game.chessGameId,
              playedDate: localDateFromJson(game.playedDate),
              opponentName: game.opponentName,
              result: switch (game.result) {
                Enum$OpeningGameResult.WIN => OpeningResult.win,
                Enum$OpeningGameResult.DRAW => OpeningResult.draw,
                Enum$OpeningGameResult.LOSS => OpeningResult.loss,
                Enum$OpeningGameResult.UNFINISHED ||
                Enum$OpeningGameResult.$unknown => OpeningResult.unfinished,
              },
              white: game.color == 'white',
              entryPly: game.entryPly,
              exitPly: game.exitPly,
              entryFen: game.entryFen,
              entryValue: value(game.entryValue),
              exitValue: value(game.exitValue),
              exact: game.gradedBy == 'tablebase',
              errorPlies: [...game.errorPlies],
            ),
      ],
      hasNextPage: c?.pageInfo.hasNextPage ?? false,
      endCursor: c?.pageInfo.endCursor,
      totalCount: c?.totalCount,
    );
  }
}
