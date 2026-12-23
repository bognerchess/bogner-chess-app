// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

/// The puzzle streak: easy puzzles first, each solve makes the next harder,
/// three misses end the run. A solve is worth its puzzle's rating in
/// hundreds, so a run that climbs higher scores more.
abstract final class StreakRules {
  /// Misses that end a run.
  static const int strikes = 3;

  /// What each solve adds to the level the next puzzle is drawn at.
  static const int step = 40;

  /// The first level: well below the student's rating, never below 600.
  static int start(int? rating) {
    final below = (rating ?? 1200) - 400;
    return (below.clamp(600, 2000) / 50).round() * 50;
  }

  /// The level after [solved] clean solves from [start].
  static int levelAfter(int start, int solved) => start + step * solved;

  /// Points for a solved puzzle of [rating]; at least 1.
  static int points(int rating) => math.max(1, (rating / 100).round());
}

/// Puzzle rush: as many puzzles as possible in a few minutes. The level
/// climbs with every puzzle, solved or not, so a long run shows how far the
/// student gets; the score is the number solved.
abstract final class RushRules {
  /// The durations to pick from. The minute is short enough for a reel.
  static const List<Duration> durations = [
    Duration(minutes: 1),
    Duration(minutes: 3),
    Duration(minutes: 5),
    Duration(minutes: 10),
  ];

  /// The duration picked when the rush opens.
  static const Duration standard = Duration(minutes: 3);

  /// What each puzzle, solved or not, adds to the level of the next.
  static const int step = 30;

  /// The first level: as in the streak.
  static int start(int? rating) => StreakRules.start(rating);

  /// The level after [puzzles] puzzles from [start].
  static int levelAfter(int start, int puzzles) => start + step * puzzles;

  /// How long a solved puzzle stays before the next one comes.
  static const Duration solvedPause = Duration(milliseconds: 500);
}

/// Blind puzzles: the position is shown for a few seconds, then hidden, and
/// the solution is spoken move by move. Otherwise the streak's rules.
abstract final class BlindRules {
  /// How long the position can be shown.
  static const List<Duration> durations = [
    Duration(seconds: 3),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];

  /// The duration picked when the screen opens.
  static const Duration standard = Duration(seconds: 10);
}

/// How a blind puzzle is solved once the position is hidden.
enum BlindMode {
  /// The board disappears; each move is spoken (or typed), the answers come
  /// as text.
  speak,

  /// The board stays without its pieces; the moves are made on it.
  pieces,
}
