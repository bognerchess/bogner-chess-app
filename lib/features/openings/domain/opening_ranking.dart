// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Openings ranked: by games, by score (a win 1, a draw ½), by accuracy;
/// and the ones to point out on the overview.
library;

import 'package:bogner_chess/core/api/models/opening_models.dart';

/// Results an opening needs to count as best or worst: one game says little.
const int rankingMinGames = 2;

enum OpeningSort { mostPlayed, bestScore, worstScore, accuracy }

/// The share of points of [opening]'s counted results, 0 to 1; null without
/// any.
double? openingScore(OpeningSummary opening) {
  final played = opening.wins + opening.draws + opening.losses;
  if (played == 0) return null;
  return (opening.wins + opening.draws / 2) / played;
}

int _played(OpeningSummary o) => o.wins + o.draws + o.losses;

/// [openings] in [sort] order. Openings without a score (or accuracy) go
/// last; ties go to the one with more games.
List<OpeningSummary> sortOpenings(
  Iterable<OpeningSummary> openings,
  OpeningSort sort,
) {
  int byGames(OpeningSummary a, OpeningSummary b) => b.games.compareTo(a.games);
  int byValue(double? a, double? b, {required bool high}) {
    if (a == null || b == null) {
      return (a == null ? 1 : 0) - (b == null ? 1 : 0);
    }
    return high ? b.compareTo(a) : a.compareTo(b);
  }

  int compare(OpeningSummary a, OpeningSummary b) {
    final primary = switch (sort) {
      OpeningSort.mostPlayed => 0,
      OpeningSort.bestScore => byValue(
        openingScore(a),
        openingScore(b),
        high: true,
      ),
      OpeningSort.worstScore => byValue(
        openingScore(a),
        openingScore(b),
        high: false,
      ),
      OpeningSort.accuracy => byValue(a.accuracy, b.accuracy, high: true),
    };
    return primary != 0 ? primary : byGames(a, b);
  }

  return [...openings]..sort(compare);
}

enum OpeningHighlight { mostPlayed, best, worst }

/// The overview's openings: the most played, the best and the worst score
/// among those with [rankingMinGames] results, in that order. One opening
/// can be more than one of them; it is listed once, with each label. The
/// worst is left out when it would be the best.
List<(OpeningSummary, Set<OpeningHighlight>)> openingHighlights(
  Iterable<OpeningSummary> openings,
) {
  final all = [...openings];
  if (all.isEmpty) return const [];
  final picks = <OpeningHighlight, OpeningSummary>{
    OpeningHighlight.mostPlayed: sortOpenings(
      all,
      OpeningSort.mostPlayed,
    ).first,
  };
  final scored = all.where((o) => _played(o) >= rankingMinGames).toList();
  if (scored.isNotEmpty) {
    final best = sortOpenings(scored, OpeningSort.bestScore).first;
    picks[OpeningHighlight.best] = best;
    if (scored.length > 1) {
      picks[OpeningHighlight.worst] = sortOpenings(
        scored.where((o) => !identical(o, best)),
        OpeningSort.worstScore,
      ).first;
    }
  }
  final result = <(OpeningSummary, Set<OpeningHighlight>)>[];
  for (final MapEntry(key: label, value: opening) in picks.entries) {
    final i = result.indexWhere((r) => identical(r.$1, opening));
    if (i >= 0) {
      result[i].$2.add(label);
    } else {
      result.add((opening, {label}));
    }
  }
  return result;
}
