// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/contact_games.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/live_socket.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/api/teaching_api.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/monotonic_clock.dart';

const _log = Log('api.play');

/// Play: daily and live games between contacts. The server referees; the
/// app sends a move in UCI with the ply it was made on and shows what comes
/// back. Live games change over the subscriptions of [_live].
class ContactGamesApi {
  ContactGamesApi(this._executor, {this._live, MonotonicClock? monotonic})
    : _monotonic = monotonic ?? _zero;

  final ApiExecutor _executor;
  final LiveSubscriptions? _live;
  final MonotonicClock _monotonic;

  static Duration _zero() => Duration.zero;

  LiveSubscriptions get _socket =>
      _live ?? (throw StateError('ContactGamesApi without a live socket'));

  ContactGame _of(Fragment$ContactGameFields game) =>
      contactGameOf(game, receivedAt: _monotonic());

  /// Whether the live socket is up; [LiveSocketState.idle] while nothing is
  /// subscribed.
  LiveSocketState get liveState => _live?.state ?? LiveSocketState.idle;

  Stream<LiveSocketState> get liveStates =>
      _live?.states ?? const Stream.empty();

  /// After every (re)connect of the live socket: reload what is shown.
  Stream<void> get liveConnected => _live?.connected ?? const Stream.empty();

  /// Asks for a new live socket at once: a request got no answer, so the
  /// socket is likely dead too.
  void reconnectLive() => _live?.reconnectNow();

  /// Every change of one game, as the full game; null when it is gone.
  /// Nothing arrives on subscribe: load [game] on every [liveConnected].
  /// [urgent] for a live game: its socket is checked every few seconds.
  Stream<ContactGame?> gameUpdates(String id, {bool urgent = false}) => _socket
      .subscribe(
        document: documentNodeSubscriptionContactGameUpdated,
        operationName: 'ContactGameUpdated',
        variables: Variables$Subscription$ContactGameUpdated(gameId: id)
            .toJson(),
        urgent: urgent,
      )
      .expand((data) {
        try {
          final game = Subscription$ContactGameUpdated.fromJson(data)
              .contactGameUpdated;
          return [if (game == null) null else _of(game)];
        } on Object catch (e) {
          _log.error('ContactGameUpdated: unexpected shape (${e.runtimeType})');
          return const <ContactGame?>[];
        }
      });

  /// The user's challenge events, daily and live.
  Stream<ContactGameEvent> events() => _socket
      .subscribe(
        document: documentNodeSubscriptionMyContactGameEvents,
        operationName: 'MyContactGameEvents',
      )
      .expand((data) {
        try {
          final event = Subscription$MyContactGameEvents.fromJson(data)
              .myContactGameEvents;
          return [
            ContactGameEvent(
              switch (event.kind) {
                Enum$ContactGamePersonEventKind.CHALLENGE_RECEIVED =>
                  ContactGameEventKind.received,
                Enum$ContactGamePersonEventKind.CHALLENGE_ACCEPTED =>
                  ContactGameEventKind.accepted,
                Enum$ContactGamePersonEventKind.CHALLENGE_DECLINED =>
                  ContactGameEventKind.declined,
                Enum$ContactGamePersonEventKind.CHALLENGE_CANCELLED =>
                  ContactGameEventKind.cancelled,
                Enum$ContactGamePersonEventKind.CHALLENGE_EXPIRED =>
                  ContactGameEventKind.expired,
                Enum$ContactGamePersonEventKind.$unknown =>
                  ContactGameEventKind.unknown,
              },
              switch (event.game) {
                final game? => _of(game),
                null => null,
              },
            ),
          ];
        } on Object catch (e) {
          _log.error(
            'MyContactGameEvents: unexpected shape (${e.runtimeType})',
          );
          return const <ContactGameEvent>[];
        }
      });

  /// The open games and challenges in the order of the Play list (the user's
  /// move, their move, incoming, outgoing); with [includeEnded] then the
  /// games and challenges that ended in the last 7 days, newest first.
  Future<List<ContactGame>> myGames({bool includeEnded = false}) async {
    final data = await _executor.query(
      document: documentNodeQueryMyContactGames,
      operationName: 'MyContactGames',
      variables: Variables$Query$MyContactGames(includeEnded: includeEnded)
          .toJson(),
      parse: Query$MyContactGames.fromJson,
    );
    return [for (final game in data.myContactGames) _of(game)];
  }

  /// One game or challenge in any status; null when it is not the user's.
  Future<ContactGame?> game(String id) async {
    final data = await _executor.query(
      document: documentNodeQueryContactGame,
      operationName: 'ContactGame',
      variables: Variables$Query$ContactGame(id: id).toJson(),
      parse: Query$ContactGame.fromJson,
    );
    return switch (data.contactGame) {
      final game? => _of(game),
      null => null,
    };
  }

  /// The Play badge, counted on the server.
  Future<ContactGameBadge> badge() async {
    final data = await _executor.query(
      document: documentNodeQueryContactGameBadge,
      operationName: 'ContactGameBadge',
      variables: const {},
      parse: Query$ContactGameBadge.fromJson,
    );
    final badge = data.contactGameBadge;
    return ContactGameBadge(
      myTurn: badge.myTurn,
      incomingChallenges: badge.incomingChallenges,
      total: badge.total,
    );
  }

  /// Challenges a contact to a daily game ([daysPerMove] 1, 3 or 7) or a
  /// live game ([timeControl]), exactly one of the two; the user's [color].
  /// Throws an `ApiError` (`ApiRejected` with the server's key).
  Future<ContactGame> challenge({
    required String playerRef,
    int? daysPerMove,
    ContactTimeControl? timeControl,
    required ContactGameColor color,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationChallengeContact,
      operationName: 'ChallengeContact',
      variables: Variables$Mutation$ChallengeContact(
        input: Input$ChallengeContactInput(
          playerRef: playerRef,
          daysPerMove: daysPerMove,
          timeControl: switch (timeControl) {
            ContactTimeControl.blitz3x2 =>
              Enum$ContactGameTimeControl.BLITZ_3_2,
            ContactTimeControl.blitz5x0 =>
              Enum$ContactGameTimeControl.BLITZ_5_0,
            ContactTimeControl.rapid10x0 =>
              Enum$ContactGameTimeControl.RAPID_10_0,
            ContactTimeControl.rapid15x10 =>
              Enum$ContactGameTimeControl.RAPID_15_10,
            ContactTimeControl.classical30x0 =>
              Enum$ContactGameTimeControl.CLASSICAL_30_0,
            ContactTimeControl.classical30x20 =>
              Enum$ContactGameTimeControl.CLASSICAL_30_20,
            null => null,
          },
          color: switch (color) {
            ContactGameColor.white => Enum$ContactGameColorChoice.WHITE,
            ContactGameColor.black => Enum$ContactGameColorChoice.BLACK,
            ContactGameColor.random => Enum$ContactGameColorChoice.RANDOM,
          },
        ),
      ).toJson(),
      parse: Mutation$ChallengeContact.fromJson,
    );
    final payload = data.challengeContact;
    return _gameOrThrow(
      'ChallengeContact',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  /// Accepts or declines a challenge to the user.
  Future<ContactGame> respondChallenge(
    String gameId, {
    required bool accept,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRespondChallenge,
      operationName: 'RespondChallenge',
      variables: Variables$Mutation$RespondChallenge(
        input: Input$RespondChallengeInput(gameId: gameId, accept: accept),
      ).toJson(),
      parse: Mutation$RespondChallenge.fromJson,
    );
    final payload = data.respondChallenge;
    return _gameOrThrow(
      'RespondChallenge',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  /// Withdraws the user's open challenge.
  Future<ContactGame> cancelChallenge(String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationCancelChallenge,
      operationName: 'CancelChallenge',
      variables: Variables$Mutation$CancelChallenge(
        input: Input$CancelChallengeInput(gameId: gameId),
      ).toJson(),
      parse: Mutation$CancelChallenge.fromJson,
    );
    final payload = data.cancelChallenge;
    return _gameOrThrow(
      'CancelChallenge',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  /// The user's move [uci] on [ply]. Throws [IllegalContactMove],
  /// [StaleContactMove] or an `ApiError`.
  Future<ContactGame> move(
    String gameId, {
    required String uci,
    required int ply,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationMakeContactGameMove,
      operationName: 'MakeContactGameMove',
      variables: Variables$Mutation$MakeContactGameMove(
        input: Input$MakeContactGameMoveInput(
          gameId: gameId,
          uci: uci,
          ply: ply,
        ),
      ).toJson(),
      parse: Mutation$MakeContactGameMove.fromJson,
    );
    final payload = data.makeContactGameMove;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    switch (error?.typename) {
      case 'IllegalMoveError':
        throw IllegalContactMove(error!.string('uci') ?? uci);
      case 'StalePlyError':
        throw StaleContactMove(error!.integer('currentPly') ?? ply);
    }
    return _gameOrThrow(
      'MakeContactGameMove',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  /// Offers a draw (accepts the other side's open offer).
  Future<ContactGame> offerDraw(String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationOfferDraw,
      operationName: 'OfferDraw',
      variables: Variables$Mutation$OfferDraw(
        input: Input$OfferDrawInput(gameId: gameId),
      ).toJson(),
      parse: Mutation$OfferDraw.fromJson,
    );
    final payload = data.offerDraw;
    return _gameOrThrow(
      'OfferDraw',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  /// Accepts or declines the other side's draw offer.
  Future<ContactGame> respondDrawOffer(
    String gameId, {
    required bool accept,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRespondDrawOffer,
      operationName: 'RespondDrawOffer',
      variables: Variables$Mutation$RespondDrawOffer(
        input: Input$RespondDrawOfferInput(gameId: gameId, accept: accept),
      ).toJson(),
      parse: Mutation$RespondDrawOffer.fromJson,
    );
    final payload = data.respondDrawOffer;
    return _gameOrThrow(
      'RespondDrawOffer',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  Future<ContactGame> resign(String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationResignContactGame,
      operationName: 'ResignContactGame',
      variables: Variables$Mutation$ResignContactGame(
        input: Input$ResignContactGameInput(gameId: gameId),
      ).toJson(),
      parse: Mutation$ResignContactGame.fromJson,
    );
    final payload = data.resignContactGame;
    return _gameOrThrow(
      'ResignContactGame',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  Future<ContactGame> abort(String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationAbortContactGame,
      operationName: 'AbortContactGame',
      variables: Variables$Mutation$AbortContactGame(
        input: Input$AbortContactGameInput(gameId: gameId),
      ).toJson(),
      parse: Mutation$AbortContactGame.fromJson,
    );
    final payload = data.abortContactGame;
    return _gameOrThrow(
      'AbortContactGame',
      payload.mobileContactGame,
      payload.errors?.map((e) => e.toJson()),
    );
  }

  ContactGame _gameOrThrow(
    String operation,
    Fragment$ContactGameFields? game,
    Iterable<Map<String, dynamic>>? errors,
  ) {
    final error = MutationError.firstOf(errors);
    if (error != null) throw error.toRejected();
    if (game == null) throw emptyPayload(operation);
    return _of(game);
  }

  /// The generated game as the domain model; [receivedAt] is the monotonic
  /// time it arrived, which the live clock counts from.
  static ContactGame contactGameOf(
    Fragment$ContactGameFields g, {
    Duration receivedAt = Duration.zero,
  }) => ContactGame(
    id: g.id,
    status: switch (g.status) {
      Enum$ContactGameStatus.CHALLENGED => ContactGameStatus.challenged,
      Enum$ContactGameStatus.DECLINED => ContactGameStatus.declined,
      Enum$ContactGameStatus.CANCELLED => ContactGameStatus.cancelled,
      Enum$ContactGameStatus.EXPIRED => ContactGameStatus.expired,
      Enum$ContactGameStatus.ACTIVE => ContactGameStatus.active,
      Enum$ContactGameStatus.FINISHED => ContactGameStatus.finished,
      Enum$ContactGameStatus.ABORTED => ContactGameStatus.aborted,
      Enum$ContactGameStatus.$unknown => ContactGameStatus.unknown,
    },
    challengedByMe: g.challengedByMe,
    opponent: switch (g.opponent) {
      final player? => TeachingApi.playerOf(player),
      null => null,
    },
    colorChoice: switch (g.colorChoice) {
      Enum$ContactGameColorChoice.WHITE => ContactGameColor.white,
      Enum$ContactGameColorChoice.BLACK => ContactGameColor.black,
      Enum$ContactGameColorChoice.RANDOM ||
      Enum$ContactGameColorChoice.$unknown => ContactGameColor.random,
    },
    myColor: switch (g.myColor) {
      final color? when color != Enum$ChessGamePlayerColor.$unknown =>
        playerColorOf(color),
      _ => null,
    },
    daysPerMove: g.daysPerMove,
    isLive: g.isLive,
    timeControl: switch (g.timeControl) {
      Enum$ContactGameTimeControl.BLITZ_3_2 => ContactTimeControl.blitz3x2,
      Enum$ContactGameTimeControl.BLITZ_5_0 => ContactTimeControl.blitz5x0,
      Enum$ContactGameTimeControl.RAPID_10_0 => ContactTimeControl.rapid10x0,
      Enum$ContactGameTimeControl.RAPID_15_10 => ContactTimeControl.rapid15x10,
      Enum$ContactGameTimeControl.CLASSICAL_30_0 =>
        ContactTimeControl.classical30x0,
      Enum$ContactGameTimeControl.CLASSICAL_30_20 =>
        ContactTimeControl.classical30x20,
      Enum$ContactGameTimeControl.$unknown || null => null,
    },
    liveClock: switch (g.liveClock) {
      final clock? => LiveClock(
        initialMs: clock.initialMs,
        incrementMs: clock.incrementMs,
        whiteRemainingMs: clock.whiteRemainingMs,
        blackRemainingMs: clock.blackRemainingMs,
        runningSide: switch (clock.runningSide) {
          final side? when side != Enum$ChessGamePlayerColor.$unknown =>
            playerColorOf(side),
          _ => null,
        },
        firstMoveMsLeft: clock.firstMoveMsLeft,
        receivedAt: receivedAt,
      ),
      null => null,
    },
    ply: g.ply,
    movesUci: g.movesUci,
    movesSan: g.movesSan,
    fen: g.fen,
    whiteToMove: g.sideToMove != Enum$ChessGamePlayerColor.BLACK,
    isMyTurn: g.isMyTurn,
    deadlineAt: g.deadlineAt,
    drawOffer: switch (g.drawOffer) {
      Enum$ContactGameDrawOfferState.OFFERED_BY_ME =>
        DrawOfferState.offeredByMe,
      Enum$ContactGameDrawOfferState.OFFERED_TO_ME =>
        DrawOfferState.offeredToMe,
      Enum$ContactGameDrawOfferState.NONE ||
      Enum$ContactGameDrawOfferState.$unknown => DrawOfferState.none,
    },
    canOfferDraw: g.canOfferDraw,
    canAbort: g.canAbort,
    result: switch (g.result) {
      final result? => gameResultOf(result),
      null => null,
    },
    myOutcome: switch (g.myOutcome) {
      Enum$ContactGameOutcome.WIN => ContactGameOutcome.win,
      Enum$ContactGameOutcome.LOSS => ContactGameOutcome.loss,
      Enum$ContactGameOutcome.DRAW => ContactGameOutcome.draw,
      Enum$ContactGameOutcome.$unknown || null => null,
    },
    endReason: switch (g.endReason) {
      Enum$ContactGameEndReason.CHECKMATE => ContactGameEndReason.checkmate,
      Enum$ContactGameEndReason.STALEMATE => ContactGameEndReason.stalemate,
      Enum$ContactGameEndReason.RESIGNATION => ContactGameEndReason.resignation,
      Enum$ContactGameEndReason.TIMEOUT => ContactGameEndReason.timeout,
      Enum$ContactGameEndReason.AGREEMENT => ContactGameEndReason.agreement,
      Enum$ContactGameEndReason.REPETITION => ContactGameEndReason.repetition,
      Enum$ContactGameEndReason.FIFTY_MOVES => ContactGameEndReason.fiftyMoves,
      Enum$ContactGameEndReason.INSUFFICIENT_MATERIAL =>
        ContactGameEndReason.insufficientMaterial,
      Enum$ContactGameEndReason.ABORTED => ContactGameEndReason.aborted,
      Enum$ContactGameEndReason.$unknown => ContactGameEndReason.unknown,
      null => null,
    },
    endedByMe: g.endedByMe,
    myChessGameId: g.myChessGameId,
    challengedAt: g.challengedAt,
    challengeExpiresAt: g.challengeExpiresAt,
    startedAt: g.startedAt,
    lastMoveAt: g.lastMoveAt,
    endedAt: g.endedAt,
  );
}
