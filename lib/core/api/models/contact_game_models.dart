// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:flutter/foundation.dart';

/// Where a daily game against a contact stands. It starts as a challenge and
/// keeps its id when it is accepted.
enum ContactGameStatus {
  challenged,
  declined,
  cancelled,
  expired,
  active,
  finished,
  aborted,

  /// A status of a newer server; shown as ended.
  unknown,
}

/// The challenger's colour as asked for.
enum ContactGameColor { white, black, random }

/// The draw offer of an active game, seen from the user.
enum DrawOfferState { none, offeredByMe, offeredToMe }

/// Why a game ended.
enum ContactGameEndReason {
  checkmate,
  stalemate,
  resignation,
  timeout,
  agreement,
  repetition,
  fiftyMoves,
  insufficientMaterial,
  aborted,

  /// A reason of a newer server; the result line then shows no reason.
  unknown,
}

/// The result of a finished game for the user.
enum ContactGameOutcome { win, loss, draw }

/// A live game's preset: minutes each and seconds added per move.
enum ContactTimeControl {
  blitz3x2(3, 2, ContactTimeCategory.blitz),
  blitz5x0(5, 0, ContactTimeCategory.blitz),
  rapid10x0(10, 0, ContactTimeCategory.rapid),
  rapid15x10(15, 10, ContactTimeCategory.rapid),
  classical30x0(30, 0, ContactTimeCategory.classical),
  classical30x20(30, 20, ContactTimeCategory.classical);

  const ContactTimeControl(this.minutes, this.incrementSeconds, this.category);

  final int minutes;
  final int incrementSeconds;
  final ContactTimeCategory category;
}

enum ContactTimeCategory { blitz, rapid, classical }

/// The server's clock of a live game as it arrived. [receivedAt] is the
/// monotonic time of arrival (`monotonicClockProvider`): the remaining times
/// are as of then, and only [runningSide] loses time since.
@immutable
class LiveClock {
  const LiveClock({
    required this.initialMs,
    required this.incrementMs,
    required this.whiteRemainingMs,
    required this.blackRemainingMs,
    required this.runningSide,
    required this.firstMoveMsLeft,
    required this.receivedAt,
  });

  final int initialMs;
  final int incrementMs;
  final int whiteRemainingMs;
  final int blackRemainingMs;

  /// Null before Black's first move and after the end.
  final PlayerColor? runningSide;

  /// Before the clocks start: what the side to move has left for its first
  /// move, else the game is aborted.
  final int? firstMoveMsLeft;
  final Duration receivedAt;

  int remainingMsOf(PlayerColor side) =>
      side == PlayerColor.white ? whiteRemainingMs : blackRemainingMs;

  @override
  bool operator ==(Object other) =>
      other is LiveClock &&
      other.initialMs == initialMs &&
      other.incrementMs == incrementMs &&
      other.whiteRemainingMs == whiteRemainingMs &&
      other.blackRemainingMs == blackRemainingMs &&
      other.runningSide == runningSide &&
      other.firstMoveMsLeft == firstMoveMsLeft &&
      other.receivedAt == receivedAt;

  @override
  int get hashCode => Object.hash(
    initialMs,
    incrementMs,
    whiteRemainingMs,
    blackRemainingMs,
    runningSide,
    firstMoveMsLeft,
    receivedAt,
  );
}

/// What happened to one of the user's challenges.
enum ContactGameEventKind {
  received,
  accepted,
  declined,
  cancelled,
  expired,

  /// A kind of a newer server.
  unknown,
}

/// A challenge event, with the game as it is now (null when it is gone).
@immutable
class ContactGameEvent {
  const ContactGameEvent(this.kind, this.game);

  final ContactGameEventKind kind;
  final ContactGame? game;

  @override
  String toString() => 'ContactGameEvent(${kind.name})';
}

/// A daily or live game or challenge between the user and a contact, seen
/// from the user. The server referees; the app only shows it and sends moves.
@immutable
class ContactGame {
  const ContactGame({
    required this.id,
    required this.status,
    required this.challengedByMe,
    required this.opponent,
    required this.colorChoice,
    required this.myColor,
    required this.daysPerMove,
    this.isLive = false,
    this.timeControl,
    this.liveClock,
    required this.ply,
    required this.movesUci,
    required this.movesSan,
    required this.fen,
    required this.whiteToMove,
    required this.isMyTurn,
    required this.deadlineAt,
    required this.drawOffer,
    required this.canOfferDraw,
    required this.canAbort,
    required this.result,
    required this.myOutcome,
    required this.endReason,
    required this.endedByMe,
    required this.myChessGameId,
    required this.challengedAt,
    required this.challengeExpiresAt,
    required this.startedAt,
    required this.lastMoveAt,
    required this.endedAt,
  });

  final String id;
  final ContactGameStatus status;

  /// The user sent the challenge.
  final bool challengedByMe;

  /// The other player; null only when their profile is gone.
  final Player? opponent;
  final ContactGameColor colorChoice;

  /// The user's colour; null only on a challenge with a random colour.
  final PlayerColor? myColor;

  /// 1, 3 or 7 on a daily game; null on a live game.
  final int? daysPerMove;

  /// A live game with a server clock.
  final bool isLive;

  /// The preset of a live game; null on a daily game or for a preset this
  /// version does not know.
  final ContactTimeControl? timeControl;

  /// The clock of a live game; null on a daily game.
  final LiveClock? liveClock;

  /// Half-moves made so far; the next move is made on this ply.
  final int ply;
  final List<String> movesUci;
  final List<String> movesSan;

  /// The position after the moves.
  final String fen;
  final bool whiteToMove;

  /// An active game where the user is to move.
  final bool isMyTurn;

  /// When the side to move loses on time (active games only).
  final DateTime? deadlineAt;
  final DrawOfferState drawOffer;
  final bool canOfferDraw;
  final bool canAbort;

  /// Set on a finished game only.
  final GameResult? result;
  final ContactGameOutcome? myOutcome;
  final ContactGameEndReason? endReason;

  /// True when the user resigned, aborted, declined or cancelled; false when
  /// the other player did; null when nobody did.
  final bool? endedByMe;

  /// The user's copy of a finished game in their library.
  final String? myChessGameId;
  final DateTime challengedAt;
  final DateTime? challengeExpiresAt;
  final DateTime? startedAt;
  final DateTime? lastMoveAt;
  final DateTime? endedAt;

  bool get isChallenge => status == ContactGameStatus.challenged;
  bool get isActive => status == ContactGameStatus.active;

  /// Neither an open challenge nor a running game.
  bool get isEnded => !isChallenge && !isActive;

  /// The user's colour, white until a random colour is drawn.
  PlayerColor get orientation => myColor ?? PlayerColor.white;

  @override
  bool operator ==(Object other) =>
      other is ContactGame &&
      other.id == id &&
      other.status == status &&
      other.ply == ply &&
      other.fen == fen &&
      other.isMyTurn == isMyTurn &&
      other.drawOffer == drawOffer &&
      other.canOfferDraw == canOfferDraw &&
      other.canAbort == canAbort &&
      other.deadlineAt == deadlineAt &&
      other.myColor == myColor &&
      other.result == result &&
      other.endReason == endReason &&
      other.myChessGameId == myChessGameId &&
      other.opponent == opponent &&
      other.isLive == isLive &&
      other.liveClock == liveClock &&
      listEquals(other.movesUci, movesUci);

  @override
  int get hashCode => Object.hash(
    id,
    status,
    ply,
    fen,
    isMyTurn,
    drawOffer,
    deadlineAt,
    myColor,
    result,
    myChessGameId,
  );

  // Ids and moves stay out of logs.
  @override
  String toString() => 'ContactGame(${status.name}, ply $ply)';
}

/// The numbers of the Play badge.
@immutable
class ContactGameBadge {
  const ContactGameBadge({
    required this.myTurn,
    required this.incomingChallenges,
    required this.total,
  });

  static const ContactGameBadge zero = ContactGameBadge(
    myTurn: 0,
    incomingChallenges: 0,
    total: 0,
  );

  /// Active games where the user is to move.
  final int myTurn;

  /// Open challenges to the user.
  final int incomingChallenges;

  /// [myTurn] + [incomingChallenges].
  final int total;

  @override
  bool operator ==(Object other) =>
      other is ContactGameBadge &&
      other.myTurn == myTurn &&
      other.incomingChallenges == incomingChallenges &&
      other.total == total;

  @override
  int get hashCode => Object.hash(myTurn, incomingChallenges, total);
}

/// The server refused a move as illegal in the game's position.
final class IllegalContactMove implements Exception {
  const IllegalContactMove(this.uci);

  final String uci;

  @override
  String toString() => 'IllegalContactMove';
}

/// The game had moved on: the other side moved, or the user moved on another
/// device. Reload the game.
final class StaleContactMove implements Exception {
  const StaleContactMove(this.currentPly);

  final int currentPly;

  @override
  String toString() => 'StaleContactMove($currentPly)';
}
