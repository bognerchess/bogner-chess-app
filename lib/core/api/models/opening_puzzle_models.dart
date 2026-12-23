// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

/// Which trainer a puzzle is solved in; it decides the reward lane.
enum PuzzleTrainer {
  tactics,
  opening,
  endgame,

  /// Tactics puzzles solved by reading the line out loud.
  voice,

  /// Tactics puzzles solved by picking the move out of three.
  choice,
}

/// What a tactics trainer result gave: the Strength points of the first
/// attempt at the puzzle (negative for a miss), the rating after it, the
/// streak multiplier the points got, and the clean solves in a row now and
/// at best (over all sessions).
@immutable
class PuzzleScore {
  const PuzzleScore({
    required this.strengthPoints,
    required this.tacticsRating,
    this.streakFactor = 1,
    this.streak = 0,
    this.bestStreak = 0,
  });

  final double strengthPoints;
  final int tacticsRating;
  final double streakFactor;
  final int streak;
  final int bestStreak;
}

/// Multiple choice: one move to pick at a step of a tactics puzzle, as the
/// server stores it.
@immutable
class TacticsChoice {
  const TacticsChoice({
    required this.moveUci,
    required this.right,
    this.replyUci,
  });

  final String moveUci;

  /// The solution's move.
  final bool right;

  /// The opponent's answer to a wrong move; null for the right one.
  final String? replyUci;
}

/// Where the student stands in the tactics trainer.
@immutable
class TacticsStanding {
  const TacticsStanding({
    required this.rating,
    required this.streak,
    required this.bestStreak,
    this.timeSpent = Duration.zero,
  });

  final int rating;

  /// Time on tactics puzzles over all sessions, screen on.
  final Duration timeSpent;

  /// Clean solves in a row now, over all sessions.
  final int streak;

  /// The longest row ever: the record.
  final int bestStreak;
}

/// A Lichess puzzle: a tactic from a game of the student's openings, of an
/// endgame topic, or of the tactics trainer.
@immutable
class OpeningPuzzle {
  const OpeningPuzzle({
    required this.id,
    required this.fen,
    required this.moves,
    this.opening,
    this.tried = false,
    this.rating,
    this.themes = const [],
  });

  final String id;

  /// The position before the opponent's move, the first of [moves].
  final String fen;

  /// UCI: the opponent's move, then the solver's moves and the opponent's
  /// replies in turn.
  final List<String> moves;

  /// The requested opening the puzzle belongs to; null for one from the
  /// wider family.
  final String? opening;

  /// Tried before and not solved yet.
  final bool tried;

  /// Its Lichess rating; only the tactics trainer sends it.
  final int? rating;

  /// Its Lichess themes (`fork`, `mateIn2`); only the tactics trainer sends
  /// them.
  final List<String> themes;
}

/// A tactics puzzle the student solved, to look at again.
@immutable
class SolvedPuzzle {
  const SolvedPuzzle({
    required this.puzzle,
    required this.clean,
    required this.solvedAt,
    this.timeSpent,
  });

  /// The puzzle as the trainer plays it.
  final OpeningPuzzle puzzle;

  /// Without a wrong move.
  final bool clean;
  final DateTime solvedAt;
  final Duration? timeSpent;
}

/// One page of [SolvedPuzzle]s; [next] continues it, null after the last.
@immutable
class SolvedPuzzlePage {
  const SolvedPuzzlePage({required this.items, this.next});

  final List<SolvedPuzzle> items;
  final String? next;
}
