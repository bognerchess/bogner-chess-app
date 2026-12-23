// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/game/game_date.dart';
import 'package:bogner_chess/core/game/time_control.dart';

export 'package:bogner_chess/core/game/time_control.dart'
    show TimeControl, TimeControlKind;

/// Where the games of a dashboard section come from.
enum MistakeSource { all, own, chessCom, lichess, unknown }

/// What kind of mistake a move was, as the server's chess analysis names it.
/// A value this build does not know reads as [other].
enum MistakePattern {
  ignoredThreat,
  hungPiece,
  allowedTactic,
  badTrade,
  missedPunishment,
  missedTactic,
  kingSafety,
  deeperTactic,
  opening,
  positional,
  endgame,
  other;

  static MistakePattern of(String value) => switch (value) {
    'ignored_threat' => ignoredThreat,
    'hung_piece' => hungPiece,
    'allowed_tactic' => allowedTactic,
    'bad_trade' => badTrade,
    'missed_punishment' => missedPunishment,
    'missed_tactic' => missedTactic,
    'king_safety' => kingSafety,
    'deeper_tactic' => deeperTactic,
    'opening' => opening,
    'positional' => positional,
    'endgame' => endgame,
    _ => other,
  };

  /// The server's name of the pattern, the inverse of [of]; null for [other].
  String? get key => switch (this) {
    ignoredThreat => 'ignored_threat',
    hungPiece => 'hung_piece',
    allowedTactic => 'allowed_tactic',
    badTrade => 'bad_trade',
    missedPunishment => 'missed_punishment',
    missedTactic => 'missed_tactic',
    kingSafety => 'king_safety',
    deeperTactic => 'deeper_tactic',
    opening => 'opening',
    positional => 'positional',
    endgame => 'endgame',
    other => null,
  };
}

/// When a mistake happened. A value this build does not know reads as null
/// and is left out.
enum MistakeCircumstance {
  threwWin,
  tilt,
  timeTrouble,
  rushed;

  static MistakeCircumstance? of(String value) => switch (value) {
    'threw_win' => threwWin,
    'tilt' => tilt,
    'time_trouble' => timeTrouble,
    'rushed' => rushed,
    _ => null,
  };
}

/// One costly move: where it is and what it cost.
class MistakeExample {
  const MistakeExample({
    required this.gameId,
    required this.ply,
    required this.moveNumber,
    required this.white,
    required this.san,
    required this.bestSan,
    required this.blunder,
    required this.winPctLoss,
    required this.circumstances,
    required this.peersFound,
    required this.opponentName,
    required this.playedDate,
    this.playedAt,
    this.timeControl,
  });

  final String gameId;

  /// The position after this move is the one to open the review at.
  final int ply;
  final int moveNumber;
  final bool white;
  final String san;
  final String? bestSan;
  final bool blunder;
  final double winPctLoss;
  final List<MistakeCircumstance> circumstances;
  final bool? peersFound;
  final String? opponentName;
  final GameDate? playedDate;

  /// When the game ended; known for games from Chess.com and Lichess.
  final DateTime? playedAt;
  final TimeControl? timeControl;

  /// The game's pace; [TimeControlKind.other] when unknown.
  TimeControlKind get pace => timeControl?.kind ?? TimeControlKind.other;

  /// When the game was played, as precisely as known; null when unknown.
  DateTime? get when => playedAt ?? playedDate?.toLocalDateTime();
}

/// One kind of mistake in a scope, counted by the server; its moves come a
/// page at a time.
class MistakePatternSummary {
  const MistakePatternSummary({
    required this.key,
    required this.pattern,
    required this.count,
    required this.blunders,
    required this.winPctLost,
    required this.peersFound,
    required this.games,
  });

  /// The server's name of the kind, as it pages its moves.
  final String key;
  final MistakePattern pattern;
  final int count;
  final int blunders;
  final double winPctLost;
  final int peersFound;
  final int games;
}

/// What the overview and the mistakes page show about a scope, all of it
/// worked out by the server: a few KB for any number of games.
class MistakeSummary {
  const MistakeSummary({
    required this.gamesAnalysed,
    required this.mistakes,
    required this.cleanGames,
    required this.oneMistakeGames,
    required this.fewMistakesGames,
    required this.manyMistakesGames,
    required this.streak,
    required this.bestStreak,
    required this.paces,
    required this.patterns,
    required this.circumstances,
    required this.recentGames,
    this.recentAverage,
    this.earlierAverage,
  });

  /// A game with at most this many mistakes keeps a streak going.
  static const int streakLimit = 1;

  /// The trend compares the last this many games with the ones before.
  static const int trendWindow = 10;
  static const int minTrendGames = 5;

  /// Clean-game counts worth a milestone.
  static const List<int> milestones = [1, 3, 5, 10, 25, 50, 100, 250, 500];

  final int gamesAnalysed;
  final int mistakes;

  /// Games without a mistake; with one; with two or three; with four or more.
  final int cleanGames;
  final int oneMistakeGames;
  final int fewMistakesGames;
  final int manyMistakesGames;

  /// Games in a row, the latest first, with at most [streakLimit] mistakes;
  /// and the longest such run.
  final int streak;
  final int bestStreak;

  /// Mistakes per game over the last [trendWindow] games and the
  /// [trendWindow] before; null with fewer than [minTrendGames].
  final double? recentAverage;
  final double? earlierAverage;

  /// The paces the scope has games of, fastest first.
  final List<TimeControlKind> paces;

  /// The costliest first.
  final List<MistakePatternSummary> patterns;
  final Map<MistakeCircumstance, int> circumstances;

  /// The latest games, at most ten.
  final List<MistakeGame> recentGames;

  /// The next clean-game count to reach; null past the last milestone.
  int? get nextMilestone => milestones.where((m) => m > cleanGames).firstOrNull;
}

/// One analysed game and how many mistakes the player made in it.
class MistakeGame {
  const MistakeGame({
    required this.gameId,
    required this.playedDate,
    required this.opponentName,
    required this.mistakes,
    required this.blunders,
    this.playedAt,
    this.timeControl,
  });

  final String gameId;
  final GameDate? playedDate;
  final DateTime? playedAt;
  final TimeControl? timeControl;
  final String? opponentName;

  /// The game's pace; [TimeControlKind.other] when unknown.
  TimeControlKind get pace => timeControl?.kind ?? TimeControlKind.other;

  /// Mistakes and blunders together; 0 is a clean game.
  final int mistakes;
  final int blunders;
}
