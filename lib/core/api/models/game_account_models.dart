// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:flutter/foundation.dart';

export 'package:bogner_chess/core/game/game_scope.dart' show OnlineSite;

/// Which of an account's games the server analyses in the background.
enum GameAccountAnalysisMode { recent, since, all }

/// How far the server's background engine analysis of an account is.
@immutable
class GameAccountAnalysisProgress {
  const GameAccountAnalysisProgress({
    required this.availableGames,
    required this.wantedGames,
    required this.targetGames,
    required this.analysedGames,
    required this.runningGames,
    required this.failedGames,
    required this.freeGamesLimit,
  });

  /// The account's games the analysis can cover (bullet left out).
  final int availableGames;

  /// The games the user asked for, before the free limit.
  final int wantedGames;

  /// The games the server analyses: the wanted ones within the free limit.
  final int targetGames;
  final int analysedGames;
  final int runningGames;
  final int failedGames;
  final int freeGamesLimit;

  /// Analysed or given up on: what the progress bar counts.
  int get settledGames => analysedGames + failedGames;

  /// Still working towards [targetGames].
  bool get inProgress => settledGames < targetGames;

  /// The free limit cuts the user's wish short.
  bool get limited => wantedGames > targetGames;
}

/// A Chess.com or Lichess account of the user, as the server stores it. The
/// server fetches its games: the newest first, then further back.
@immutable
class RemoteGameAccount {
  const RemoteGameAccount({
    required this.id,
    required this.site,
    required this.username,
    this.lastSyncedAt,
    this.historyBefore,
    this.analysisMode = GameAccountAnalysisMode.recent,
    this.analysisCount,
    this.analysisSince,
    this.analysisProgress,
  });

  final String id;
  final OnlineSite site;

  /// Lower case.
  final String username;

  /// When the server last fetched the account's new games; null before the
  /// first time.
  final DateTime? lastSyncedAt;

  /// Games before this moment are still to come; null once the whole history
  /// is on the server.
  final DateTime? historyBefore;

  final GameAccountAnalysisMode analysisMode;

  /// For [GameAccountAnalysisMode.recent]: how many of the newest games.
  final int? analysisCount;

  /// For [GameAccountAnalysisMode.since]: games from then on.
  final DateTime? analysisSince;

  /// Null when the server did not say.
  final GameAccountAnalysisProgress? analysisProgress;

  /// The server is still fetching games of this account.
  bool get fetching => lastSyncedAt == null || historyBefore != null;
}
