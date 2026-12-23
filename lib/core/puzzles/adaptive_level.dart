// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:bogner_chess/core/api/tactics_api.dart';

/// Adaptive tactics: puzzles come from a level that rises with each solve
/// and falls with each miss. It starts at the student's tactics rating and
/// moves faster than the rating does, so the puzzles follow the student
/// within a few results. With these steps it settles where about 60 % of
/// the puzzles are solved: 60 / (40 + 60).
///
/// The level only picks puzzles; the rating and the points stay the
/// server's.
abstract final class AdaptiveLevel {
  /// Up after a solve, down after a miss.
  static const int up = 40;
  static const int down = 60;

  /// The level stays this close to the rating.
  static const int cap = 400;

  /// The puzzles the server has.
  static const int min = 400;
  static const int max = 3000;

  /// Before the rating is known.
  static const int fallback = 1500;

  /// How far from the level puzzles are drawn, widened step by step when
  /// there are none (near the ends, or with narrow themes).
  static const List<int> spreads = [75, 200, 400];

  /// Where a session starts.
  static int start(int? rating) => (rating ?? fallback).clamp(min, max);

  /// The level after a result: [score] is the share found, 1 for a solve
  /// and 0 for a miss, between for a line read in part. Kept within [cap]
  /// of [rating] when it is known.
  static int after(int level, double score, {int? rating}) {
    final s = score.clamp(0.0, 1.0);
    var next = level + (up * s - down * (1 - s)).round();
    if (rating != null) next = next.clamp(rating - cap, rating + cap);
    return next.clamp(min, max);
  }

  /// Up to [first] puzzles around [level], of any of [themes]. Throws an
  /// `ApiError`.
  static Future<List<OpeningPuzzle>> puzzles(
    TacticsApi api, {
    required int level,
    required int first,
    List<String> themes = const [],
  }) async {
    var puzzles = const <OpeningPuzzle>[];
    for (final spread in spreads) {
      puzzles = await api.puzzles(
        themes: themes,
        minRating: math.max(min, level - spread),
        maxRating: math.min(max, level + spread),
        first: first,
      );
      if (puzzles.isNotEmpty) break;
    }
    return puzzles;
  }
}
