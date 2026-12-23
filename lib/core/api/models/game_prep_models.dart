// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/exercise_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:flutter/foundation.dart';

/// Who made a prep. The user changes their own and, once it is ready, the AI
/// coach's; a coach's or a teacher's is read-only (the user can copy it).
enum PrepSource { student, ai, coach, teacher }

/// Where the AI coach's work on a prep stands.
enum PrepAiStatus {
  /// The coach works on it; it cannot be changed meanwhile. A new prep has no
  /// lines yet, one the coach adds to keeps its lines.
  preparing,
  ready,

  /// The coach could not make it (no lines) or could not add to it (the
  /// lines are unchanged).
  failed,
}

/// Opening lines the user learns before one game against one opponent. The
/// lines are one PGN with variations and comments.
@immutable
class GamePrep {
  const GamePrep({
    required this.id,
    required this.title,
    required this.color,
    required this.source,
    required this.notes,
    required this.pgn,
    required this.nodes,
    required this.version,
    required this.createdAt,
    required this.updatedAt,
    this.gameDate,
    this.opponentId,
    this.opponentName,
    this.opponentRating,
    this.archivedAt,
    this.progress,
    this.aiStatus,
    this.author,
    this.sharedAt,
    this.seenAt,
  });

  final String id;
  final String title;

  /// The user's side in the game.
  final PlayerColor color;
  final GameDate? gameDate;
  final String? opponentId;
  final String? opponentName;
  final int? opponentRating;
  final PrepSource source;
  final String notes;

  /// Movetext with variations, comments and NAGs; empty for a new prep.
  final String pgn;

  /// Moves in [pgn], every variation counted.
  final int nodes;
  final int version;
  final DateTime? archivedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The drill per move of the user; only on a single prep, null in lists.
  final List<PrepMoveProgress>? progress;

  /// Set once the AI coach made or added to the prep; null otherwise.
  final PrepAiStatus? aiStatus;

  /// The teacher who made it ([PrepSource.teacher]); null otherwise or when
  /// their profile is gone.
  final Player? author;

  /// When the teacher gave it to the student; null while it is the teacher's
  /// draft, and for every other source.
  final DateTime? sharedAt;

  /// When the student opened this version of a shared teacher prep; null
  /// while it is new to them, and for every other source.
  final DateTime? seenAt;

  bool get preparing => aiStatus == PrepAiStatus.preparing;
  bool get aiFailed => aiStatus == PrepAiStatus.failed;

  /// The user's own and the AI coach's, except while the coach works on it.
  bool get editable =>
      (source == PrepSource.student || source == PrepSource.ai) && !preparing;

  /// Made by the user's teacher (Unterricht).
  bool get byTeacher => source == PrepSource.teacher;
  bool get shared => sharedAt != null;

  /// A shared teacher prep the student has not opened since it last changed.
  bool get newFromTeacher => byTeacher && shared && seenAt == null;

  /// The AI coach may add to it: the user's own or the AI coach's, not while
  /// it works on it already.
  bool get coachCanAdd => editable && !archived;
  bool get archived => archivedAt != null;
}

/// How one move of the user stands in a prep's drill.
@immutable
class PrepMoveProgress {
  const PrepMoveProgress({
    required this.fen,
    required this.moveUci,
    required this.attempts,
    required this.misses,
    required this.streak,
    required this.known,
    required this.lastResult,
    required this.lastAttemptAt,
  });

  /// The position before the move: the first four FEN fields.
  final String fen;
  final String moveUci;
  final int attempts;
  final int misses;

  /// Moves from memory in a row up to now.
  final int streak;

  /// Played from memory twice in a row.
  final bool known;
  final ExerciseResult lastResult;
  final DateTime lastAttemptAt;
}

/// What the user sends to create or change a prep.
@immutable
class GamePrepDraft {
  const GamePrepDraft({
    required this.title,
    required this.color,
    this.id,
    this.gameDate,
    this.opponentId,
    this.opponentName,
    this.opponentRating,
    this.notes = '',
    this.pgn = '',
  });

  factory GamePrepDraft.of(GamePrep prep) => GamePrepDraft(
    id: prep.id,
    title: prep.title,
    color: prep.color,
    gameDate: prep.gameDate,
    opponentId: prep.opponentId,
    opponentName: prep.opponentName,
    opponentRating: prep.opponentRating,
    notes: prep.notes,
    pgn: prep.pgn,
  );

  /// A new prep with [prep]'s lines and notes: a teacher's prep the student
  /// keeps as their own, or one of the teacher's own preps for a student. Not
  /// tied to an opponent record, which belongs to one person.
  factory GamePrepDraft.copyOf(GamePrep prep) => GamePrepDraft(
    title: prep.title,
    color: prep.color,
    gameDate: prep.gameDate,
    opponentName: prep.opponentName,
    opponentRating: prep.opponentRating,
    notes: prep.notes,
    pgn: prep.pgn,
  );

  final String? id;
  final String title;
  final PlayerColor color;
  final GameDate? gameDate;
  final String? opponentId;
  final String? opponentName;
  final int? opponentRating;
  final String notes;
  final String pgn;

  GamePrepDraft withPgn(String value) => GamePrepDraft(
    id: id,
    title: title,
    color: color,
    gameDate: gameDate,
    opponentId: opponentId,
    opponentName: opponentName,
    opponentRating: opponentRating,
    notes: notes,
    pgn: value,
  );

  GamePrepDraft withNotes(String value) => GamePrepDraft(
    id: id,
    title: title,
    color: color,
    gameDate: gameDate,
    opponentId: opponentId,
    opponentName: opponentName,
    opponentRating: opponentRating,
    notes: value,
    pgn: pgn,
  );
}

/// A teacher tried to share a prep without lines.
class PrepEmpty implements Exception {
  const PrepEmpty();

  @override
  String toString() => 'PrepEmpty';
}

/// The server could not replay a move of the prep's lines.
class PrepPgnInvalid implements Exception {
  const PrepPgnInvalid({this.moveNumber, this.san});

  final int? moveNumber;
  final String? san;

  @override
  String toString() => 'PrepPgnInvalid(move $moveNumber, $san)';
}

/// One of the user's opponent records.
@immutable
class Opponent {
  const Opponent({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.fideId,
    this.title,
    this.federation,
    this.standardRating,
    this.rapidRating,
    this.blitzRating,
  });

  final String id;
  final int? fideId;
  final String firstName;
  final String lastName;
  final String? title;
  final String? federation;
  final int? standardRating;
  final int? rapidRating;
  final int? blitzRating;

  String get name => firstName.isEmpty ? lastName : '$firstName $lastName';
}

/// A player as FIDE lists them, to fill in a new opponent.
@immutable
class FidePlayer {
  const FidePlayer({
    required this.fideId,
    required this.firstName,
    required this.lastName,
    this.title,
    this.federation,
    this.standardRating,
    this.rapidRating,
    this.blitzRating,
    this.birthYear,
  });

  final int fideId;
  final String firstName;
  final String lastName;
  final String? title;
  final String? federation;
  final int? standardRating;
  final int? rapidRating;
  final int? blitzRating;
  final int? birthYear;
}

/// How many games of one opponent are imported, by the opponent's side.
@immutable
class OpponentGameCounts {
  const OpponentGameCounts({
    required this.opponentId,
    required this.white,
    required this.black,
    this.lastPlayedOn,
    this.added = 0,
  });

  final String opponentId;
  final int white;
  final int black;
  final GameDate? lastPlayedOn;

  /// Games the last import added.
  final int added;

  int get total => white + black;

  int ofColor(PlayerColor color) => color == PlayerColor.white ? white : black;
}

/// One game of an opponent to import.
@immutable
class OpponentGameDraft {
  const OpponentGameDraft({
    required this.color,
    required this.moves,
    this.result,
    this.playedOn,
    this.event,
  });

  /// The opponent's side in the game.
  final PlayerColor color;

  /// Movetext without headers.
  final String moves;

  /// 1-0, 0-1, 1/2-1/2 or null.
  final String? result;
  final GameDate? playedOn;
  final String? event;
}

/// What an opponent chose in each position of their games with one colour.
@immutable
class OpponentTree {
  const OpponentTree({
    required this.color,
    required this.games,
    required this.skipped,
    required this.positions,
  });

  /// The opponent's side.
  final PlayerColor color;
  final int games;
  final int skipped;

  /// Keyed by the first four FEN fields.
  final Map<String, List<OpponentTreeMove>> positions;

  List<OpponentTreeMove> movesAt(String fen) =>
      positions[fenKey(fen)] ?? const [];

  /// The first four fields of [fen]: board, side, castling, en passant.
  static String fenKey(String fen) => fen.split(' ').take(4).join(' ');
}

/// A move played in one position of the opponent's games.
@immutable
class OpponentTreeMove {
  const OpponentTreeMove({
    required this.uci,
    required this.san,
    required this.games,
    required this.score,
    required this.scored,
  });

  final String uci;
  final String san;
  final int games;

  /// The opponent's points in [scored] games.
  final double score;
  final int scored;
}
