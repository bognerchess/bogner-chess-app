// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/generated/operations/fragments.graphql.dart';
import 'package:bogner_chess/core/api/generated/operations/games.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/models/game_models.dart';
import 'package:bogner_chess/core/api/scalars.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:dartchess/dartchess.dart' show PgnGame;

GameSummary gameSummaryOf(Fragment$GameFields game) => GameSummary(
  id: game.id,
  clientGameId: _text(game.clientGameId),
  whiteName: _text(game.whitePlayerName),
  blackName: _text(game.blackPlayerName),
  opponentName: _text(game.opponentName),
  whiteRating: game.whiteElo,
  blackRating: game.blackElo,
  playerColor: playerColorOf(game.playerColor),
  result: gameResultOf(game.result),
  playedDate: localDateFromJson(game.playedDate),
  eventName: _text(game.eventName),
  timeControlTag: _text(game.timeControl),
  createdAt: game.created,
  playedAt: game.playedAt,
  engineReview: switch (game.engineReview) {
    null => null,
    final review => EngineReview(
      mistakes: review.mistakes,
      blunders: review.blunders,
    ),
  },
  accuracy: switch (game.accuracy) {
    null => null,
    final a => GameAccuracy(white: a.white, black: a.black),
  },
  hasAnalysis: game.hasAnalysis,
  isBotGame: game.isBotGame,
  teacherComments: switch (game.teacherComments) {
    Enum$TeacherCommentsState.NEW => TeacherCommentsState.unread,
    Enum$TeacherCommentsState.READ => TeacherCommentsState.read,
    _ => TeacherCommentsState.none,
  },
);

GameDetail gameDetailOf(Query$GameById$myChessGameById game) {
  final summary = gameSummaryOf(game);
  return GameDetail(
    id: summary.id,
    clientGameId: summary.clientGameId,
    whiteName: summary.whiteName,
    blackName: summary.blackName,
    opponentName: summary.opponentName,
    whiteRating: summary.whiteRating,
    blackRating: summary.blackRating,
    playerColor: summary.playerColor,
    result: summary.result,
    playedDate: summary.playedDate,
    eventName: summary.eventName,
    timeControlTag: summary.timeControlTag,
    createdAt: summary.createdAt,
    playedAt: summary.playedAt,
    engineReview: summary.engineReview,
    hasAnalysis: summary.hasAnalysis,
    // The server's game types carry no workflow; `gameAnalysisWorkflow` is
    // its own query, and the tracker is what caches what it says.
    workflow: summary.workflow,
    isBotGame: summary.isBotGame,
    teacherComments: summary.teacherComments,
    plyCount: plyCountOf(game.rawPgn),
    pgn: game.rawPgn,
    startingFen: _text(game.startingFen),
    site: _text(game.site),
    round: _text(game.round),
    accuracy: summary.accuracy,
    opening: switch (game.opening) {
      null => null,
      final o => GameOpeningInfo(
        name: o.name,
        eco: _text(o.eco),
        theoryPlies: o.theoryPlies,
        leftTheoryBy: switch (o.leftTheoryBy) {
          'white' => PlayerColor.white,
          'black' => PlayerColor.black,
          _ => null,
        },
      ),
    },
  );
}

/// Half moves of the main line; null when the PGN cannot be read.
int? plyCountOf(String pgn) {
  try {
    return PgnGame.parsePgn(pgn).moves.mainline().length;
  } on Object {
    return null;
  }
}

/// The PGN that `importMobileGame` receives: the tag pairs of [metadata],
/// then [movetext]. A result token is appended unless the movetext ends with
/// one already.
String buildImportPgn(GameMetadata metadata, String movetext) {
  final buffer = StringBuffer();
  for (final MapEntry(:key, :value) in metadata.toPgnHeaders().entries) {
    final escaped = value.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
    buffer.writeln('[$key "$escaped"]');
  }
  buffer.writeln();
  final moves = movetext.trim();
  buffer.write(moves);
  if (!_endsWithResult.hasMatch(moves)) {
    buffer.write(
      moves.isEmpty ? metadata.result.pgn : ' ${metadata.result.pgn}',
    );
  }
  buffer.writeln();
  return buffer.toString();
}

final RegExp _endsWithResult = RegExp(r'(^|\s)(1-0|0-1|1/2-1/2|\*)$');

String? _text(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
