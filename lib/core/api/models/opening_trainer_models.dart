// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

/// One move of a line. [card] is set for the student's own moves: the key
/// of the position they learn it in. [note] is the coach's sentence on an
/// opponent's move: why it is played and what else is played there.
@immutable
class OpeningLineMove {
  const OpeningLineMove({
    required this.uci,
    required this.san,
    this.card,
    this.note,
  });

  final String uci;
  final String san;
  final String? card;
  final String? note;
}

/// A line of the repertoire from the start position, ending with a move of
/// the student's.
@immutable
class OpeningLine {
  const OpeningLine({
    required this.name,
    required this.eco,
    required this.share,
    required this.moves,
  });

  /// The deepest named opening along it, in English; null when unnamed.
  final String? name;
  final String? eco;

  /// How often the student meets its end, 0 to 1.
  final double share;
  final List<OpeningLineMove> moves;
}

/// A position where the student moves, and the move to learn there.
@immutable
class OpeningCard {
  const OpeningCard({
    required this.key,
    required this.fen,
    required this.moveUci,
    required this.moveSan,
    required this.own,
    required this.box,
    required this.dueAt,
    this.note,
    this.opening,
  });

  final String key;
  final String fen;
  final String moveUci;
  final String moveSan;

  /// The student's own choice from their games.
  final bool own;

  /// Repetition box 0 to 4; null while new.
  final int? box;
  final DateTime? dueAt;

  /// The coach's sentence on why the move is played; null until written.
  final String? note;

  /// The opening family of the first line reaching it, in English.
  final String? opening;

  bool get isNew => box == null;

  bool isDue(DateTime now) => dueAt != null && !dueAt!.isAfter(now);
}

/// Who played the first move off a line.
enum LineLeaver { student, opponent }

enum GameOutcome { win, loss, draw, ongoing }

/// One of the student's games along a line.
@immutable
class OpeningLineGame {
  const OpeningLineGame({
    required this.gameId,
    required this.playedAt,
    required this.outcome,
    required this.reached,
    required this.kept,
    this.opponentName,
    this.leftBy,
    this.playedSan,
  });

  final String gameId;
  final DateTime playedAt;
  final String? opponentName;
  final GameOutcome outcome;

  /// Half-moves of the line the game kept to.
  final int reached;

  /// The student's moves of the line the game kept to.
  final int kept;

  /// Who left the line; null when the line or the game ended.
  final LineLeaver? leftBy;

  /// The student's move off the line (English SAN), when it was theirs.
  final String? playedSan;
}

/// Games along some lines and the student's mistakes among them: games
/// where they played a move off the line.
@immutable
class MistakeRate {
  const MistakeRate({required this.games, required this.mistakes});

  final int games;
  final int mistakes;

  /// Mistakes per game in whole percent; null without games.
  int? get percent => games == 0 ? null : (mistakes * 100 / games).round();
}

/// What training changed, as the server counted it: the mistake rate in the
/// games before [start] and in the games since, and the student's moves
/// learned of all.
@immutable
class TrainingEffect {
  const TrainingEffect({
    required this.start,
    required this.before,
    required this.since,
    required this.learned,
    required this.moves,
  });

  final DateTime? start;
  final MistakeRate before;
  final MistakeRate since;
  final int learned;
  final int moves;

  /// Fewer mistakes per game since training than before.
  bool get improved {
    final b = before.percent;
    final s = since.percent;
    return b != null && s != null && s < b;
  }
}

/// How far the student is with one line.
enum LineState { fresh, partly, learned }

/// A line as the trainer's list shows it: counts, no positions or notes.
@immutable
class TrainerLine {
  const TrainerLine({
    required this.index,
    required this.share,
    required this.sans,
    required this.cards,
    required this.learned,
    required this.due,
    required this.games,
    this.name,
    this.eco,
    this.family,
    this.lastKept,
  });

  final int index;

  /// The deepest named opening along it, in English; null when unnamed.
  final String? name;
  final String? eco;
  final double share;

  /// The opening family; null for an unnamed line.
  final String? family;

  /// Its moves in English SAN.
  final List<String> sans;

  /// The student's moves of the line, those no longer new, those due now.
  final int cards;
  final int learned;
  final int due;

  /// Games that went along it, and the student's moves the latest kept to.
  final int games;
  final int? lastKept;

  LineState get state => learned == cards
      ? LineState.learned
      : learned == 0
      ? LineState.fresh
      : LineState.partly;
}

/// One opening family of the trainer: its lines and what training changed.
@immutable
class TrainerFamily {
  const TrainerFamily({
    required this.lines,
    required this.learnedLines,
    required this.due,
    required this.puzzleOpenings,
    this.opening,
    this.effect,
    this.progress,
  });

  /// In English; null for the unnamed lines.
  final String? opening;

  /// The indexes of its lines.
  final List<int> lines;
  final int learnedLines;
  final int due;

  /// Null while no game went along its lines.
  final TrainingEffect? effect;

  /// The opening names for its puzzles.
  final List<String> puzzleOpenings;

  /// Learned and mastered; null for the unnamed lines.
  final OpeningFamily? progress;
}

/// The trainer of one colour as its first page shows it, counted on the
/// server.
@immutable
class OpeningTrainerData {
  const OpeningTrainerData({
    required this.white,
    required this.gamesCount,
    required this.cards,
    required this.newCards,
    required this.due,
    required this.families,
    required this.lines,
    this.nextDueAt,
  });

  final bool white;
  final int gamesCount;

  /// The student's moves, those never learned, those due now.
  final int cards;
  final int newCards;
  final int due;

  /// When the next move is due, when none is due now.
  final DateTime? nextDueAt;
  final List<TrainerFamily> families;

  /// Tree order; a line's [TrainerLine.index] is its place here.
  final List<TrainerLine> lines;
}

/// One line to learn: its moves with the coach's notes, the student's cards
/// of it and its record in their games.
@immutable
class OpeningLineDetail {
  const OpeningLineDetail({
    required this.index,
    required this.line,
    required this.cards,
    required this.games,
    required this.chart,
    this.current,
    this.best,
    this.worst,
    this.effect,
    this.nextLine,
  });

  final int index;
  final OpeningLine line;

  /// The student's moves of the line, in line order.
  final List<OpeningCard> cards;

  /// Games along it, the latest, the one that kept to it longest, and the
  /// student's earliest move off it.
  final int games;
  final OpeningLineGame? current;
  final OpeningLineGame? best;
  final OpeningLineGame? worst;
  final TrainingEffect? effect;

  /// The latest games, oldest first.
  final List<OpeningLineGame> chart;

  /// The next line that still has new moves.
  final int? nextLine;
}

/// A due move with the line through it.
@immutable
class ReviewItem {
  const ReviewItem({
    required this.card,
    required this.movesBefore,
    required this.otherMoves,
    this.lineName,
  });

  final OpeningCard card;
  final String? lineName;

  /// The line's moves before the card's position.
  final List<OpeningLineMove> movesBefore;

  /// The student's moves of other cards in the same position (UCI).
  final List<String> otherMoves;
}

/// The due moves of one colour, the longest overdue first.
@immutable
class OpeningReview {
  const OpeningReview({required this.due, required this.items, this.nextDueAt});

  /// Due now in all; [items] holds the first of them.
  final int due;
  final DateTime? nextDueAt;
  final List<ReviewItem> items;
}

/// One colour's opening training for the overview.
@immutable
class OpeningTrainingStatus {
  const OpeningTrainingStatus({
    required this.white,
    required this.families,
    required this.learnedFamilies,
    required this.due,
    required this.newCards,
  });

  final bool white;
  final int families;
  final int learnedFamilies;
  final int due;
  final int newCards;
}

/// One opening family of the repertoire: learned positions, and how the
/// games since training kept to it.
@immutable
class OpeningFamily {
  const OpeningFamily({
    required this.opening,
    required this.cards,
    required this.learned,
    required this.trainingStartedAt,
    required this.gamesSince,
    required this.followedInRow,
  });

  final String opening;
  final int cards;

  /// Positions in repetition box 2 or higher.
  final int learned;
  final DateTime? trainingStartedAt;

  /// Games since training that reached one of its positions.
  final int gamesSince;

  /// Of the most recent of those, how many in a row kept to the repertoire.
  final int followedInRow;

  bool get isLearned => cards > 0 && learned == cards;
}

/// How a position went. [learned]: shown, then played back; [shown]: the
/// move was shown after a wrong one; [recalled]: played from memory;
/// [missed]: a wrong move.
enum OpeningCardResult { learned, shown, recalled, missed }
