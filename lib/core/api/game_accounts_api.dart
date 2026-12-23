// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/game_accounts.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/game_account_models.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/game_account_models.dart';

/// The user's Chess.com and Lichess accounts on the server.
class GameAccountsApi {
  GameAccountsApi(this._executor);

  final ApiExecutor _executor;

  /// Every account, by site. Throws an `ApiError`.
  Future<List<RemoteGameAccount>> list() async {
    final data = await _executor.query(
      document: documentNodeQueryMyGameAccounts,
      operationName: 'MyGameAccounts',
      parse: Query$MyGameAccounts.fromJson,
    );
    return [for (final account in data.myGameAccounts) ?_accountOf(account)];
  }

  /// Adds [username] on [site]; adding one the server has returns it.
  /// Throws an `ApiError`.
  /// The server asks the site whether the player exists: a `not found` and
  /// an `unavailable` site come back as `ApiRejected` with
  /// [notFoundKey] and [siteUnavailableKey].
  Future<RemoteGameAccount> add(OnlineSite site, String username) async {
    final data = await _executor.mutate(
      document: documentNodeMutationAddGameAccount,
      operationName: 'AddGameAccount',
      variables: Variables$Mutation$AddGameAccount(
        input: Input$AddGameAccountInput(
          site: switch (site) {
            OnlineSite.chessCom => Enum$GameAccountSite.CHESS_COM,
            OnlineSite.lichess => Enum$GameAccountSite.LICHESS,
          },
          username: username,
        ),
      ).toJson(),
      parse: Mutation$AddGameAccount.fromJson,
    );
    final payload = data.addGameAccount;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      throw error.toRejected();
    }
    final account = payload.gameAccount;
    final added = account == null ? null : _accountOf(account);
    if (added == null) {
      throw emptyPayload('AddGameAccount');
    }
    return added;
  }

  /// Adds the Lichess account of a "Continue with Lichess" sign-in; the
  /// server knows which one. Null for a user who did not sign in with
  /// Lichess. Adding it again returns it. Throws an `ApiError`.
  Future<RemoteGameAccount?> addFromSignIn() async {
    final data = await _executor.mutate(
      document: documentNodeMutationAddGameAccountFromSignIn,
      operationName: 'AddGameAccountFromSignIn',
      parse: Mutation$AddGameAccountFromSignIn.fromJson,
    );
    final payload = data.addGameAccountFromSignIn;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      throw error.toRejected();
    }
    final account = payload.gameAccount;
    return account == null ? null : _accountOf(account);
  }

  /// Asks the server to fetch the account's new games now; it does so in the
  /// background. The account as it stands, or null when the server does not
  /// know it. Throws an `ApiError`.
  Future<RemoteGameAccount?> requestSync(String id) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRequestGameAccountSync,
      operationName: 'RequestGameAccountSync',
      variables: Variables$Mutation$RequestGameAccountSync(
        input: Input$RequestGameAccountSyncInput(gameAccountId: id),
      ).toJson(),
      parse: Mutation$RequestGameAccountSync.fromJson,
    );
    final payload = data.requestGameAccountSync;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      throw error.toRejected();
    }
    final account = payload.gameAccount;
    return account == null ? null : _accountOf(account);
  }

  /// Sets which games of the account with [id] the server analyses: the
  /// newest [count] ([GameAccountAnalysisMode.recent]), every game [since]
  /// then, or all. Throws an `ApiError`.
  Future<RemoteGameAccount?> setAnalysis(
    String id,
    GameAccountAnalysisMode mode, {
    int? count,
    DateTime? since,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSetGameAccountAnalysis,
      operationName: 'SetGameAccountAnalysis',
      variables: Variables$Mutation$SetGameAccountAnalysis(
        input: Input$SetGameAccountAnalysisInput(
          gameAccountId: id,
          mode: switch (mode) {
            GameAccountAnalysisMode.recent =>
              Enum$GameAccountAnalysisMode.RECENT,
            GameAccountAnalysisMode.since => Enum$GameAccountAnalysisMode.SINCE,
            GameAccountAnalysisMode.all => Enum$GameAccountAnalysisMode.ALL,
          },
          count: count,
          since: since?.toUtc(),
        ),
      ).toJson(),
      parse: Mutation$SetGameAccountAnalysis.fromJson,
    );
    final payload = data.setGameAccountAnalysis;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      throw error.toRejected();
    }
    final account = payload.gameAccount;
    return account == null ? null : _accountOf(account);
  }

  /// Removes the account with [id]; idempotent. Throws an `ApiError`.
  Future<void> remove(String id) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRemoveGameAccount,
      operationName: 'RemoveGameAccount',
      variables: Variables$Mutation$RemoveGameAccount(
        input: Input$RemoveGameAccountInput(gameAccountId: id),
      ).toJson(),
      parse: Mutation$RemoveGameAccount.fromJson,
    );
    final error = MutationError.firstOf(
      data.removeGameAccount.errors?.map((e) => e.toJson()),
    );
    if (error != null) {
      throw error.toRejected();
    }
  }

  /// The server's message keys of a refused [add].
  static const String notFoundKey = 'web_api_errors.game_account_not_found';
  static const String siteUnavailableKey =
      'web_api_errors.online_site_unavailable';
  static const String limitReachedKey =
      'web_api_errors.game_account_limit_reached';

  /// Null for a site this build does not know.
  static RemoteGameAccount? _accountOf(Fragment$GameAccountFields account) {
    final site = switch (account.site) {
      Enum$GameAccountSite.CHESS_COM => OnlineSite.chessCom,
      Enum$GameAccountSite.LICHESS => OnlineSite.lichess,
      Enum$GameAccountSite.$unknown => null,
    };
    if (site == null) return null;
    return RemoteGameAccount(
      id: account.id,
      site: site,
      username: account.username.toLowerCase(),
      lastSyncedAt: account.lastSyncedAt,
      historyBefore: account.historyBefore,
      analysisMode: switch (account.analysisMode) {
        Enum$GameAccountAnalysisMode.SINCE => GameAccountAnalysisMode.since,
        Enum$GameAccountAnalysisMode.ALL => GameAccountAnalysisMode.all,
        _ => GameAccountAnalysisMode.recent,
      },
      analysisCount: account.analysisCount,
      analysisSince: account.analysisSince,
      analysisProgress: GameAccountAnalysisProgress(
        availableGames: account.analysisProgress.availableGames,
        wantedGames: account.analysisProgress.wantedGames,
        targetGames: account.analysisProgress.targetGames,
        analysedGames: account.analysisProgress.analysedGames,
        runningGames: account.analysisProgress.runningGames,
        failedGames: account.analysisProgress.failedGames,
        freeGamesLimit: account.analysisProgress.freeGamesLimit,
      ),
    );
  }
}
