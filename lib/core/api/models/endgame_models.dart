// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/opening_models.dart';
import 'package:bogner_chess/core/game/game_date.dart';

/// A position's value for the player.
enum EndgameValue { win, draw, loss }

/// One time a game reached an endgame topic.
class EndgameGame {
  const EndgameGame({
    required this.gameId,
    required this.result,
    required this.white,
    required this.entryPly,
    required this.exitPly,
    required this.entryFen,
    required this.entryValue,
    required this.exitValue,
    required this.exact,
    required this.errorPlies,
    this.playedDate,
    this.opponentName,
  });

  final String gameId;
  final GameDate? playedDate;
  final String? opponentName;
  final OpeningResult result;

  /// The player had White.
  final bool white;

  /// The ply whose move reached the topic (0: the game started in it).
  final int entryPly;

  /// The ply whose move left the topic, or the game's last.
  final int exitPly;
  final String entryFen;
  final EndgameValue entryValue;
  final EndgameValue exitValue;

  /// Graded exactly by a tablebase, not by the game's analysis.
  final bool exact;

  /// The player's moves inside the topic that made it worse.
  final List<int> errorPlies;

  /// The value at the end is at least the value at the start.
  bool get kept => exitValue.index <= entryValue.index;
}

/// How the player does in one endgame topic, counted on the server; its
/// games come a page at a time.
class EndgameTopic {
  const EndgameTopic({
    required this.topic,
    required this.games,
    required this.kept,
    required this.winning,
    required this.converted,
    required this.level,
    required this.held,
    required this.losing,
    required this.saved,
    required this.gamesWithErrors,
    this.latestFen,
    this.latestWhite,
  });

  /// The topic key, e.g. `rook_endgame`; `endgame` is all endgames together.
  final String topic;

  /// The times a game reached it.
  final int games;
  final int kept;
  final int winning;
  final int converted;
  final int level;
  final int held;
  final int losing;
  final int saved;
  final int gamesWithErrors;

  /// Where it started in the latest game, and whether the player had White.
  final String? latestFen;
  final bool? latestWhite;

  /// The share of its games where the player kept the position's value, 0
  /// to 100.
  double get keptPercent => games == 0 ? 0 : 100 * kept / games;
}

/// The endgames of one scope.
class EndgameSourceSummary {
  const EndgameSourceSummary({
    required this.games,
    required this.topics,
    required this.pending,
  });

  /// Analysed games in this scope, with or without an endgame.
  final int games;

  /// In teaching order; only topics that came up.
  final List<EndgameTopic> topics;

  /// Analysed games whose endgames are not computed yet.
  final int pending;
}

/// What an endgame drill asks for.
enum EndgameGoal {
  /// Play to checkmate.
  mate,

  /// Promote, or reach a bare king against a queen or rook, still winning.
  win,

  /// Hold the draw for the trainer's hold moves, or until the attacker has
  /// no pawns.
  draw,
}

/// How a play-out ended.
enum EndgameOutcome { checkmate, converted, held, draw, mated, lost }

/// A textbook position to play out against the tablebase; the student is
/// the side to move.
class EndgameDrill {
  const EndgameDrill({
    required this.key,
    required this.fen,
    required this.goal,
    required this.attempts,
    required this.solved,
    required this.isDue,
    this.box,
    this.dueAt,
  });

  final String key;
  final String fen;
  final EndgameGoal goal;

  /// The repetition box; null while never tried.
  final int? box;
  final int attempts;
  final int solved;
  final DateTime? dueAt;
  final bool isDue;
}

class EndgameDrillTopic {
  const EndgameDrillTopic({
    required this.topic,
    required this.drills,
    required this.due,
    this.puzzleTheme,
  });

  final String topic;

  /// Null when the topic has no puzzles.
  final String? puzzleTheme;
  final List<EndgameDrill> drills;

  /// Drills due now, new ones included.
  final int due;
}

class EndgameTrainer {
  const EndgameTrainer({required this.holdMoves, required this.topics});

  /// Student moves that hold a draw drill.
  final int holdMoves;

  /// In teaching order.
  final List<EndgameDrillTopic> topics;
}

/// The tablebase's answer to one move of a play-out.
class EndgameMoveResult {
  const EndgameMoveResult({
    required this.kept,
    required this.bestMoves,
    required this.fen,
    this.replyUci,
    this.outcome,
    this.success,
  });

  /// False: the move threw the win or the draw.
  final bool kept;

  /// When not kept: the moves that kept it (UCI).
  final List<String> bestMoves;

  /// The opponent's reply; null when the play-out is over.
  final String? replyUci;

  /// The position now: after the reply, else after the move.
  final String fen;
  final EndgameOutcome? outcome;

  /// Whether the outcome completes the goal; null while it goes on.
  final bool? success;
}
