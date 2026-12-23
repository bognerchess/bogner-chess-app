// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/game_prep.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/exercise_models.dart';
import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/api/teaching_api.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';

/// Game prep: the user's prep files, their drill, and the opponents with the
/// games imported for them. Every method throws an `ApiError`.
class GamePrepApi {
  GamePrepApi(this._executor);

  final ApiExecutor _executor;

  /// The preps, the next games first.
  Future<List<GamePrep>> list({bool includeArchived = false}) async {
    final data = await _executor.query(
      document: documentNodeQueryMyGamePreps,
      operationName: 'MyGamePreps',
      variables: Variables$Query$MyGamePreps(includeArchived: includeArchived)
          .toJson(),
      parse: Query$MyGamePreps.fromJson,
    );
    return [for (final prep in data.myGamePreps) prepOf(prep)];
  }

  /// One prep with its drill progress; null when it is gone.
  Future<GamePrep?> get(String id) async {
    final data = await _executor.query(
      document: documentNodeQueryGamePrep,
      operationName: 'GamePrep',
      variables: Variables$Query$GamePrep(id: id).toJson(),
      parse: Query$GamePrep.fromJson,
    );
    final prep = data.gamePrep;
    if (prep == null) return null;
    return prepOf(
      prep,
      progress: [
        for (final p
            in prep.progress ?? const <Fragment$GamePrepPositionFields>[])
          progressOf(p),
      ],
    );
  }

  /// Creates [draft] or changes the prep with `draft.id`. Throws
  /// [PrepPgnInvalid] when a move of the lines is not legal.
  Future<GamePrep> save(GamePrepDraft draft) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSaveGamePrep,
      operationName: 'SaveGamePrep',
      variables: Variables$Mutation$SaveGamePrep(
        input: Input$SaveGamePrepInput(
          id: draft.id,
          title: draft.title,
          color: playerColorToWire(draft.color),
          gameDate: draft.gameDate?.toIso(),
          opponentId: draft.opponentId,
          opponentName: draft.opponentName,
          opponentRating: draft.opponentRating,
          notes: draft.notes,
          pgn: draft.pgn,
        ),
      ).toJson(),
      parse: Mutation$SaveGamePrep.fromJson,
    );
    final payload = data.saveGamePrep;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      if (error.typename == 'PgnInvalidError') {
        throw PrepPgnInvalid(
          moveNumber: error.integer('moveNumber'),
          san: error.string('san'),
        );
      }
      throw error.toRejected();
    }
    final prep = payload.mobileGamePrep;
    if (prep == null) throw emptyPayload('SaveGamePrep');
    return prepOf(prep);
  }

  /// The AI coach prepares the user against [opponentId]. The prep comes back
  /// at once with [PrepAiStatus.preparing] and gets its lines within a few
  /// minutes. A refusal is an `ApiRejected` with the server's type:
  /// `RateLimitedError` (three a day, with `retryAfter`),
  /// `AiConsentRequiredError` or `EmailNotVerifiedError`.
  Future<GamePrep> requestAi({
    required String opponentId,
    required PlayerColor color,
    String? title,
    GameDate? gameDate,
    String? language,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRequestAiGamePrep,
      operationName: 'RequestAiGamePrep',
      variables: Variables$Mutation$RequestAiGamePrep(
        input: Input$RequestAiGamePrepInput(
          opponentId: opponentId,
          color: playerColorToWire(color),
          title: title,
          gameDate: gameDate?.toIso(),
          language: language,
        ),
      ).toJson(),
      parse: Mutation$RequestAiGamePrep.fromJson,
    );
    final payload = data.requestAiGamePrep;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final prep = payload.mobileGamePrep;
    if (prep == null) throw emptyPayload('RequestAiGamePrep');
    return prepOf(prep);
  }

  /// The AI coach adds to the user's prep [id]: it comes back at once with
  /// [PrepAiStatus.preparing] and cannot be changed until the coach merged its
  /// lines in. The user's moves and notes stay. Refusals as [requestAi]; a
  /// coach's prep or one the coach works on already is a `BusinessError`.
  Future<GamePrep> requestAiUpdate(String id, {String? language}) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRequestAiGamePrepUpdate,
      operationName: 'RequestAiGamePrepUpdate',
      variables: Variables$Mutation$RequestAiGamePrepUpdate(
        input: Input$RequestAiGamePrepUpdateInput(
          gamePrepId: id,
          language: language,
        ),
      ).toJson(),
      parse: Mutation$RequestAiGamePrepUpdate.fromJson,
    );
    final payload = data.requestAiGamePrepUpdate;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final prep = payload.mobileGamePrep;
    if (prep == null) throw emptyPayload('RequestAiGamePrepUpdate');
    return prepOf(prep);
  }

  /// Puts a prep away after the game, or back into the list.
  Future<GamePrep> archive(String id, {required bool archived}) async {
    final data = await _executor.mutate(
      document: documentNodeMutationArchiveGamePrep,
      operationName: 'ArchiveGamePrep',
      variables: Variables$Mutation$ArchiveGamePrep(
        input: Input$ArchiveGamePrepInput(id: id, archived: archived),
      ).toJson(),
      parse: Mutation$ArchiveGamePrep.fromJson,
    );
    final payload = data.archiveGamePrep;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final prep = payload.mobileGamePrep;
    if (prep == null) throw emptyPayload('ArchiveGamePrep');
    return prepOf(prep);
  }

  /// Deletes a prep with its drill history.
  Future<void> delete(String id) async {
    final data = await _executor.mutate(
      document: documentNodeMutationDeleteGamePrep,
      operationName: 'DeleteGamePrep',
      variables: Variables$Mutation$DeleteGamePrep(
        input: Input$DeleteGamePrepInput(id: id),
      ).toJson(),
      parse: Mutation$DeleteGamePrep.fromJson,
    );
    final error = MutationError.firstOf(
      data.deleteGamePrep.errors?.map((e) => e.toJson()),
    );
    if (error != null) throw error.toRejected();
  }

  /// One move of the drill. [fen] is the position before the move.
  Future<PrepMoveProgress> recordMove({
    required String prepId,
    required String fen,
    required String moveUci,
    required ExerciseResult result,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRecordGamePrepMove,
      operationName: 'RecordGamePrepMove',
      variables: Variables$Mutation$RecordGamePrepMove(
        input: Input$RecordGamePrepMoveInput(
          gamePrepId: prepId,
          fen: fen,
          moveUci: moveUci,
          result: switch (result) {
            ExerciseResult.solvedFirstTry =>
              Enum$ExerciseResult.SOLVED_FIRST_TRY,
            ExerciseResult.solved => Enum$ExerciseResult.SOLVED,
            ExerciseResult.revealed => Enum$ExerciseResult.REVEALED,
            ExerciseResult.missed => Enum$ExerciseResult.MISSED,
          },
          utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
        ),
      ).toJson(),
      parse: Mutation$RecordGamePrepMove.fromJson,
    );
    final payload = data.recordGamePrepMove;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final progress = payload.mobileGamePrepPosition;
    if (progress == null) throw emptyPayload('RecordGamePrepMove');
    return progressOf(progress);
  }

  /// The user's opponent records, by last name.
  Future<List<Opponent>> opponents() async {
    final result = <Opponent>[];
    String? after;
    do {
      final data = await _executor.query(
        document: documentNodeQueryMyOpponents,
        operationName: 'MyOpponents',
        variables: Variables$Query$MyOpponents(after: after).toJson(),
        parse: Query$MyOpponents.fromJson,
      );
      final page = data.myOpponents;
      if (page == null) break;
      result.addAll([
        for (final o in page.nodes ?? const <Fragment$OpponentFields>[])
          _opponentOf(o),
      ]);
      after = page.pageInfo.hasNextPage ? page.pageInfo.endCursor : null;
    } while (after != null && result.length < 1000);
    return result;
  }

  /// A new opponent record, from FIDE or typed in.
  Future<Opponent> createOpponent({
    required String firstName,
    required String lastName,
    int? fideId,
    String? title,
    String? federation,
    int? standardRating,
    int? rapidRating,
    int? blitzRating,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationCreateOpponent,
      operationName: 'CreateOpponent',
      variables: Variables$Mutation$CreateOpponent(
        input: Input$CreateOpponentInput(
          fideId: fideId,
          firstName: firstName,
          lastName: lastName,
          fideTitle: title,
          federation: federation,
          standardRating: standardRating,
          rapidRating: rapidRating,
          blitzRating: blitzRating,
          category: Enum$OpponentCategory.OPPONENT,
        ),
      ).toJson(),
      parse: Mutation$CreateOpponent.fromJson,
    );
    final payload = data.createOpponent;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final opponent = payload.opponent;
    if (opponent == null) throw emptyPayload('CreateOpponent');
    return _opponentOf(opponent);
  }

  /// How many games of an opponent are imported; null for an unknown one.
  Future<OpponentGameCounts?> opponentGames(String opponentId) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpponentGames,
      operationName: 'MyOpponentGames',
      variables: Variables$Query$MyOpponentGames(opponentId: opponentId)
          .toJson(),
      parse: Query$MyOpponentGames.fromJson,
    );
    final counts = data.myOpponentGames;
    return counts == null ? null : _countsOf(counts);
  }

  /// Adds games of an opponent, at most 500 per call; a game already there
  /// is skipped.
  Future<OpponentGameCounts> importOpponentGames(
    String opponentId,
    List<OpponentGameDraft> games,
  ) async {
    final data = await _executor.mutate(
      document: documentNodeMutationImportOpponentGames,
      operationName: 'ImportOpponentGames',
      variables: Variables$Mutation$ImportOpponentGames(
        input: Input$ImportOpponentGamesInput(
          opponentId: opponentId,
          games: [
            for (final game in games)
              Input$OpponentGameInput(
                color: playerColorToWire(game.color),
                moves: game.moves,
                result: game.result,
                playedOn: game.playedOn?.toIso(),
                event: game.event,
              ),
          ],
        ),
      ).toJson(),
      parse: Mutation$ImportOpponentGames.fromJson,
    );
    final payload = data.importOpponentGames;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final counts = payload.mobileOpponentGames;
    if (counts == null) throw emptyPayload('ImportOpponentGames');
    return _countsOf(counts);
  }

  /// The opening tree of an opponent with [color] (their side); null for an
  /// unknown opponent.
  Future<OpponentTree?> opponentTree(
    String opponentId,
    PlayerColor color,
  ) async {
    final data = await _executor.query(
      document: documentNodeQueryOpponentTree,
      operationName: 'OpponentTree',
      variables: Variables$Query$OpponentTree(
        opponentId: opponentId,
        color: playerColorToWire(color),
      ).toJson(),
      parse: Query$OpponentTree.fromJson,
    );
    final tree = data.opponentTree;
    if (tree == null) return null;
    return OpponentTree(
      color: playerColorOf(tree.color),
      games: tree.games,
      skipped: tree.skipped,
      positions: {
        for (final position in tree.positions)
          OpponentTree.fenKey(position.fen): [
            for (final move in position.moves)
              OpponentTreeMove(
                uci: move.uci,
                san: move.san,
                games: move.games,
                score: move.score,
                scored: move.scored,
              ),
          ],
      },
    );
  }

  /// A prep from its fragment; also used for a student's preps (TeachingApi).
  static GamePrep prepOf(
    Fragment$GamePrepFields prep, {
    List<PrepMoveProgress>? progress,
  }) => GamePrep(
    id: prep.id,
    title: prep.title,
    color: playerColorOf(prep.color),
    gameDate: GameDate.tryParseIso(prep.gameDate),
    opponentId: prep.opponentId,
    opponentName: prep.opponentName,
    opponentRating: prep.opponentRating,
    source: switch (prep.source) {
      Enum$GamePrepSource.AI => PrepSource.ai,
      Enum$GamePrepSource.COACH => PrepSource.coach,
      // An unknown source is not the user's own: read-only.
      Enum$GamePrepSource.$unknown => PrepSource.coach,
      Enum$GamePrepSource.STUDENT => PrepSource.student,
      Enum$GamePrepSource.TEACHER => PrepSource.teacher,
    },
    author: switch (prep.author) {
      final author? => TeachingApi.playerOf(author),
      null => null,
    },
    sharedAt: prep.sharedAt,
    seenAt: prep.seenAt,
    notes: prep.notes,
    pgn: prep.pgn,
    nodes: prep.nodes,
    version: prep.version,
    archivedAt: prep.archivedAt,
    createdAt: prep.createdAt,
    updatedAt: prep.updatedAt,
    progress: progress,
    aiStatus: switch (prep.aiStatus) {
      null => null,
      Enum$GamePrepAiStatus.PREPARING => PrepAiStatus.preparing,
      Enum$GamePrepAiStatus.READY => PrepAiStatus.ready,
      // An unknown state is not one the screen can wait for.
      Enum$GamePrepAiStatus.FAILED ||
      Enum$GamePrepAiStatus.$unknown => PrepAiStatus.failed,
    },
  );

  /// One move's drill progress from its fragment.
  static PrepMoveProgress progressOf(Fragment$GamePrepPositionFields p) =>
      PrepMoveProgress(
        fen: p.fen,
        moveUci: p.moveUci,
        attempts: p.attempts,
        misses: p.misses,
        streak: p.streak,
        known: p.known,
        lastResult: switch (p.lastResult) {
          Enum$ExerciseResult.SOLVED_FIRST_TRY => ExerciseResult.solvedFirstTry,
          Enum$ExerciseResult.SOLVED => ExerciseResult.solved,
          Enum$ExerciseResult.REVEALED => ExerciseResult.revealed,
          Enum$ExerciseResult.MISSED ||
          Enum$ExerciseResult.$unknown => ExerciseResult.missed,
        },
        lastAttemptAt: p.lastAttemptAt,
      );

  static Opponent _opponentOf(Fragment$OpponentFields o) => Opponent(
    id: o.id,
    fideId: o.fideId,
    firstName: o.firstName,
    lastName: o.lastName,
    title: o.fideTitle,
    federation: o.federation,
    standardRating: o.standardRating,
    rapidRating: o.rapidRating,
    blitzRating: o.blitzRating,
  );

  static OpponentGameCounts _countsOf(Fragment$OpponentGamesFields c) =>
      OpponentGameCounts(
        opponentId: c.opponentId,
        white: c.white,
        black: c.black,
        lastPlayedOn: GameDate.tryParseIso(c.lastPlayedOn),
        added: c.added,
      );
}
