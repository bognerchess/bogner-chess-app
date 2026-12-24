// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/models/stage_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:flutter/foundation.dart';

/// A game as the server stores it, without its moves: a row of the library.
///
/// [toString] leaves the names out, so that logging one does not leak
/// personal data.
@immutable
/// What the engine found in one of the user's games.
@immutable
class EngineReview {
  const EngineReview({required this.mistakes, required this.blunders});

  final int mistakes;
  final int blunders;

  /// Mistakes and blunders together: what the badges count.
  int get total => mistakes + blunders;

  @override
  bool operator ==(Object other) =>
      other is EngineReview &&
      other.mistakes == mistakes &&
      other.blunders == blunders;

  @override
  int get hashCode => Object.hash(mistakes, blunders);
}

/// Teacher comments on one of the user's games (TEACH-23).
enum TeacherCommentsState { none, read, unread }

class GameSummary {
  const GameSummary({
    required this.id,
    required this.playerColor,
    required this.result,
    required this.hasAnalysis,
    this.clientGameId,
    this.whiteName,
    this.blackName,
    this.opponentName,
    this.whiteRating,
    this.blackRating,
    this.playedDate,
    this.eventName,
    this.timeControlTag,
    this.plyCount,
    this.createdAt,
    this.playedAt,
    this.engineReview,
    this.accuracy,
    this.workflow,
    this.isBotGame = false,
    this.teacherComments = TeacherCommentsState.none,
  });

  /// The server's id of the game.
  final String id;

  /// The idempotency key the app sent when it created the game; null for a
  /// game that was entered on the web.
  final String? clientGameId;

  final String? whiteName;
  final String? blackName;

  /// As stored by the server. Usually, but not necessarily, the name of the
  /// side that is not [playerColor].
  final String? opponentName;

  final int? whiteRating;
  final int? blackRating;

  /// The side the user played. A colour this build does not know reads as
  /// white, which is what the server assumes as well.
  final PlayerColor playerColor;

  /// `ONGOING` and values this build does not know read as
  /// [GameResult.unknown].
  final GameResult result;

  final GameDate? playedDate;
  final String? eventName;

  /// The time control in PGN tag syntax ("600+5"), as the server stores it.
  final String? timeControlTag;

  /// Number of half moves. Only known when the moves were fetched
  /// ([GameDetail]); the list does not carry them.
  final int? plyCount;

  final DateTime? createdAt;

  /// When the game ended; known for games the server fetched from
  /// Chess.com or Lichess, and orders the games of one day.
  final DateTime? playedAt;

  /// The user's mistakes and blunders once the engine analysis of the game
  /// is done (with or without the coach); null before.
  final EngineReview? engineReview;

  /// Both players' accuracy once the engine analysis is done; null before.
  final GameAccuracy? accuracy;

  /// True once the coach's document can be fetched. An analysis by the engine
  /// alone does not set it; [engineReview] and [workflow] tell of that one.
  final bool hasAnalysis;

  /// Where the staged pipeline of this game stood the last time this device
  /// looked. Null for a game nothing has ever analysed on this device, and
  /// for a row written by a build before this one: the server's list does not
  /// carry it, only `gameAnalysisWorkflow` does, so it is written by the
  /// workflow tracker and cached next to the game.
  final GameWorkflowSummary? workflow;

  /// Played against a bot in the app.
  final bool isBotGame;

  /// Whether a teacher published comments on the game, and whether the
  /// user opened the latest ones.
  final TeacherCommentsState teacherComments;

  /// [timeControlTag] the way players write it ("10+5").
  TimeControl? get timeControl => TimeControl.fromPgnTag(timeControlTag);

  /// The facts besides the moves, as the metadata form edits them.
  GameMetadata get metadata => GameMetadata(
    whiteName: whiteName,
    blackName: blackName,
    playerColor: playerColor,
    result: result,
    playedDate: playedDate,
    eventName: eventName,
    timeControl: timeControl,
    whiteRating: whiteRating,
    blackRating: blackRating,
  );

  /// The name to show for the other side.
  String? get displayOpponentName =>
      opponentName ??
      (playerColor == PlayerColor.white ? blackName : whiteName);

  @override
  String toString() =>
      'GameSummary($id, ${playerColor.name}, ${result.pgn}, '
      'analysis: $hasAnalysis, pipeline: ${workflow?.states.length ?? 0})';
}

/// A game with its moves.
@immutable
class GameDetail extends GameSummary {
  const GameDetail({
    required super.id,
    required super.playerColor,
    required super.result,
    required super.hasAnalysis,
    required this.pgn,
    super.clientGameId,
    super.whiteName,
    super.blackName,
    super.opponentName,
    super.whiteRating,
    super.blackRating,
    super.playedDate,
    super.eventName,
    super.timeControlTag,
    super.plyCount,
    super.createdAt,
    super.playedAt,
    super.engineReview,
    super.accuracy,
    super.workflow,
    super.isBotGame,
    super.teacherComments,
    this.startingFen,
    this.site,
    this.round,
    this.opening,
  });

  /// The PGN as it was imported.
  final String pgn;

  /// The same game with [workflow] attached. The server's game types carry no
  /// pipeline, so this is how the cached one is put back on a fresh fetch.
  GameDetail withWorkflow(GameWorkflowSummary? workflow) => GameDetail(
    id: id,
    playerColor: playerColor,
    result: result,
    hasAnalysis: hasAnalysis,
    pgn: pgn,
    clientGameId: clientGameId,
    whiteName: whiteName,
    blackName: blackName,
    opponentName: opponentName,
    whiteRating: whiteRating,
    blackRating: blackRating,
    playedDate: playedDate,
    eventName: eventName,
    timeControlTag: timeControlTag,
    plyCount: plyCount,
    createdAt: createdAt,
    playedAt: playedAt,
    engineReview: engineReview,
    workflow: workflow,
    isBotGame: isBotGame,
    teacherComments: teacherComments,
    startingFen: startingFen,
    site: site,
    round: round,
    accuracy: accuracy,
    opening: opening,
  );

  /// Null for the standard starting position.
  final String? startingFen;
  final String? site;
  final String? round;
  final GameOpeningInfo? opening;
}

/// Both players' accuracy in a game, 0 to 100.
@immutable
class GameAccuracy {
  const GameAccuracy({required this.white, required this.black});

  final double white;
  final double black;

  double of(PlayerColor color) => color == PlayerColor.white ? white : black;
}

/// The opening a game went into, from its engine analysis.
@immutable
class GameOpeningInfo {
  const GameOpeningInfo({
    required this.name,
    required this.theoryPlies,
    this.eco,
    this.leftTheoryBy,
  });

  /// The deepest named position of the book, in English.
  final String name;
  final String? eco;

  /// Half-moves from the start that were book moves.
  final int theoryPlies;

  /// Who played the first move out of the book; null when the game never
  /// left it.
  final PlayerColor? leftTheoryBy;
}

/// One page of the library, newest game first.
@immutable
class GamesPage {
  const GamesPage({
    required this.games,
    required this.totalCount,
    required this.hasNextPage,
    this.endCursor,
  });

  final List<GameSummary> games;

  /// All games that match the filter, not only the ones on this page.
  final int totalCount;
  final bool hasNextPage;

  /// Pass it as `after` to get the next page.
  final String? endCursor;
}

/// How a game got into the app.
enum ImportSource { board, pgn, share, bot }

/// What `GamesApi.import` came to.
sealed class ImportOutcome {
  const ImportOutcome();
}

/// Stored. Also the answer when the same `clientGameId` was stored before.
final class GameImported extends ImportOutcome {
  const GameImported(this.game);
  final GameSummary game;
}

/// The server could not replay the moves.
final class ImportPgnInvalid extends ImportOutcome {
  const ImportPgnInvalid({this.moveNumber, this.san});

  /// The first move that is not legal, when the server could tell.
  final int? moveNumber;
  final String? san;
}

final class ImportRateLimited extends ImportOutcome {
  const ImportRateLimited(this.retryAfter);
  final Duration retryAfter;
}

/// Anything else. The submit queue retries when [error] is retryable.
final class ImportFailed extends ImportOutcome {
  const ImportFailed(this.error);
  final ApiError error;
}

/// What `GamesApi.delete` came to.
sealed class UpdateGameOutcome {
  const UpdateGameOutcome();
}

final class GameUpdated extends UpdateGameOutcome {
  const GameUpdated(this.game);
  final GameSummary game;
}

/// The game has an analysis, which speaks to the side the user played, so
/// the colour stays.
final class UpdateGameColorLocked extends UpdateGameOutcome {
  const UpdateGameColorLocked();
}

final class UpdateGameFailed extends UpdateGameOutcome {
  const UpdateGameFailed(this.error);
  final ApiError error;
}

sealed class DeleteGameOutcome {
  const DeleteGameOutcome();
}

/// Gone; also when the game did not exist any more.
final class GameDeleted extends DeleteGameOutcome {
  const GameDeleted();
}

final class DeleteGameFailed extends DeleteGameOutcome {
  const DeleteGameFailed(this.error);
  final ApiError error;
}
