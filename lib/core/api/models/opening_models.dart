// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/game/game_date.dart';

/// How a game ended for the player.
enum OpeningResult { win, draw, loss, unfinished }

/// One analysed game of an opening.
class OpeningGame {
  const OpeningGame({
    required this.gameId,
    required this.openingName,
    required this.result,
    required this.theoryPlies,
    required this.mistakes,
    this.eco,
    this.playedDate,
    this.opponentName,
    this.leftTheoryWhite,
    this.accuracy,
  });

  final String gameId;

  /// The deepest named position, e.g. "Ruy Lopez: Morphy Defense".
  final String openingName;

  /// The ECO code of that position, e.g. "C55"; null when unknown.
  final String? eco;
  final GameDate? playedDate;
  final String? opponentName;
  final OpeningResult result;

  /// Plies from the start that followed the opening book.
  final int theoryPlies;

  /// Whether White played the first move out of theory; null when the game
  /// never left it.
  final bool? leftTheoryWhite;

  /// The player's accuracy up to move 12, 0 to 100.
  final double? accuracy;

  /// The player's mistakes and blunders up to move 12.
  final int mistakes;
}

/// The games of one opening family the player played with one colour.
class OpeningSummary {
  const OpeningSummary({
    required this.name,
    required this.white,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.recentGames,
    required this.theoryPlies,
    required this.mistakes,
    required this.games,
    required this.leftTheoryFirst,
    this.accuracy,
    this.ecoRange,
  });

  /// The family, e.g. "Ruy Lopez".
  final String name;

  /// The player had White in these games.
  final bool white;

  /// The latest games the numbers count (at most 50): a sliding window, so
  /// old results drop out.
  final int recentGames;
  final int wins;
  final int draws;
  final int losses;

  /// Mean plies the games followed the book.
  final double theoryPlies;
  final int mistakes;
  final double? accuracy;

  /// All games of the opening; the games themselves come a page at a time.
  final int games;

  /// "C50" for one ECO code of its games, "C50–C55" for several.
  final String? ecoRange;

  /// Of the recent games, how many the player left theory in first.
  final int leftTheoryFirst;
}

/// The openings of the games of one source (or one account of it).
class OpeningSourceSummary {
  const OpeningSourceSummary({
    required this.source,
    required this.games,
    required this.openings,
    this.account,
  });

  final MistakeSource source;
  final String? account;

  /// Analysed games with a known opening.
  final int games;

  /// The most played first.
  final List<OpeningSummary> openings;
}
