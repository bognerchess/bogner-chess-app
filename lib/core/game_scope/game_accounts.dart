// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The game accounts of the user (their own games, and Chess.com and Lichess
/// usernames) and the one the app shows: every games list, the overview and
/// the mistake analysis are scoped to it. The server keeps the accounts and
/// fetches their games.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/game_accounts_api.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/storage/storage_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/game/game_scope.dart';

const _log = Log('game-accounts');

enum GameAccountConnectOutcome {
  connected,

  /// The site has no player of that name.
  notFound,

  /// The site did not answer the server.
  unavailable,
  limitReached,

  /// This device has no connection: the request never left.
  offline,

  /// The server refused or failed for a reason this build does not know.
  failed,
}

@immutable
class GameAccountsState {
  const GameAccountsState({
    this.ready = false,
    this.accounts = const {},
    this.scope = const GameScope.own(),
    this.remote = const {},
    this.syncing,
  });

  /// False until the stored accounts have been read.
  final bool ready;

  /// The usernames per site, lower case, in the order they were added.
  final Map<OnlineSite, List<String>> accounts;

  /// What the app shows.
  final GameScope scope;

  /// The server's view of each account (its id, how far its games are
  /// fetched); empty until the server answered.
  final Map<GameScope, RemoteGameAccount> remote;

  /// The account whose new games the app asked for and is waiting on.
  final GameScope? syncing;

  /// The server is still fetching games of [scope]'s account.
  bool fetching(GameScope scope) => remote[scope]?.fetching ?? false;

  /// The app is waiting for the server to fetch [scope]'s new games.
  bool isSyncing(GameScope scope) => syncing == scope;

  List<String> of(OnlineSite site) => accounts[site] ?? const [];

  /// Every scope the user can pick: their own games first, then each site's
  /// accounts.
  List<GameScope> get scopes => [
    const GameScope.own(),
    for (final site in OnlineSite.values)
      for (final account in of(site)) GameScope.online(site, account),
  ];

  GameAccountsState copyWith({
    bool? ready,
    Map<OnlineSite, List<String>>? accounts,
    GameScope? scope,
    Map<GameScope, RemoteGameAccount>? remote,
    GameScope? Function()? syncing,
  }) => GameAccountsState(
    ready: ready ?? this.ready,
    accounts: accounts ?? this.accounts,
    scope: scope ?? this.scope,
    remote: remote ?? this.remote,
    syncing: syncing == null ? this.syncing : syncing(),
  );
}

final gameAccountsProvider =
    NotifierProvider<GameAccountsController, GameAccountsState>(
      GameAccountsController.new,
    );

/// The server keeps the accounts; the phone keeps a copy of the usernames in
/// the key-value store, per signed-in user, so the list shows offline and at
/// once. The scope is the phone's own, under [scopeKey].
class GameAccountsController extends Notifier<GameAccountsState> {
  static const String scopeKey = 'scope.selected';

  /// Set once the accounts this phone had before the server kept them were
  /// sent to it.
  static const String uploadedKey = 'game_accounts.uploaded';

  /// Set once the games this phone fetched from the sites itself (before the
  /// server did) were deleted.
  static const String phoneGamesClearedKey = 'online.phone_games_cleared';

  String? _sub;

  /// Done once the stored accounts are read, and once the server's list
  /// replaced them (or could not be fetched). Changes wait for both, so that
  /// neither can overwrite a change.
  late Future<void> _restored;
  late Future<void> _synced;

  /// Counts [syncShown] runs: a newer one ends the wait of an older one.
  int _syncRun = 0;

  /// The pause of [syncShown] between two looks; cancelled with the
  /// controller.
  Timer? _syncPause;

  /// How often [syncShown] asks whether the server's sync is done, and for
  /// how long at most.
  static const Duration syncPoll = Duration(seconds: 4);
  static const Duration syncTimeout = Duration(seconds: 60);

  /// The server ignores a sync request this soon after the last sync.
  static const Duration syncGuard = Duration(seconds: 60);

  GameAccountsApi get _api => ref.read(gameAccountsApiProvider);

  @override
  GameAccountsState build() {
    final auth = ref.watch(authStateProvider);
    _sub = auth is SignedIn ? auth.sub : null;
    _restored = Future.microtask(_restore);
    _synced = _restored.then((_) => _sync());
    // A game just played elsewhere should be here when the app opens.
    final lifecycle = AppForeground(onResume: () => unawaited(syncShown()));
    ref
      ..onDispose(lifecycle.dispose)
      ..onDispose(() => _syncPause?.cancel());
    unawaited(_synced.then((_) => syncShown()));
    return const GameAccountsState();
  }

  static String _accountsKey(OnlineSite site) => '${site.key}.accounts';

  Future<String?> _get(String key) async {
    final sub = _sub;
    if (sub == null) return null;
    return ref.read(appDatabaseProvider).kvDao.get(key, ownerSub: sub);
  }

  Future<void> _set(String key, String value) async {
    final sub = _sub;
    if (sub == null) return;
    await ref.read(appDatabaseProvider).kvDao.set(key, value, ownerSub: sub);
  }

  Future<void> _remove(String key) async {
    final sub = _sub;
    if (sub == null) return;
    await ref.read(appDatabaseProvider).kvDao.remove(key, ownerSub: sub);
  }

  Future<void> _restore() async {
    if (_sub == null) {
      state = state.copyWith(ready: true);
      return;
    }
    final accounts = <OnlineSite, List<String>>{};
    for (final site in OnlineSite.values) {
      var list = _lines(await _get(_accountsKey(site)));
      if (list.isEmpty) {
        // The first version kept one account under another key.
        final legacy = await _get('${site.key}.username');
        if (legacy != null && legacy.isNotEmpty) {
          list = [legacy.toLowerCase()];
          await _set(_accountsKey(site), list.single);
          await _remove('${site.key}.username');
        }
      }
      accounts[site] = list;
    }
    await _clearPhoneGames(accounts);
    final stored = GameScope.parse(await _get(scopeKey));
    final restored = GameAccountsState(ready: true, accounts: accounts);
    if (!ref.mounted) return;
    state = restored.copyWith(
      scope: restored.scopes.contains(stored) ? stored : null,
    );
  }

  /// Earlier versions fetched the sites' games on the phone and kept them by
  /// month; the server has them now.
  Future<void> _clearPhoneGames(Map<OnlineSite, List<String>> accounts) async {
    if (await _get(phoneGamesClearedKey) == '1') return;
    for (final site in OnlineSite.values) {
      for (final account in accounts[site]!) {
        final archives = '${site.key}.archives.$account';
        for (final month in _lines(await _get(archives))) {
          final key = RegExp(r'(\d{4})[-/](\d{1,2})$').firstMatch(month);
          if (key == null) continue;
          final mm = key[2]!.padLeft(2, '0');
          await _remove('${site.key}.month.$account.${key[1]}-$mm');
        }
        await _remove(archives);
      }
      await _remove('${site.key}.imported');
    }
    await _set(phoneGamesClearedKey, '1');
  }

  /// Sends the accounts this phone had before the server kept them, once,
  /// then takes the server's list. Offline, the phone's copy stays.
  Future<void> _sync() async {
    if (_sub == null || !ref.mounted) return;
    try {
      if (await _get(uploadedKey) != '1') {
        for (final site in OnlineSite.values) {
          for (final account in state.of(site)) {
            try {
              await _api.add(site, account);
            } on ApiRejected catch (error) {
              // The server will not keep this one (no such player any more,
              // the limit); it is dropped with the server's list below.
              _log.warning('account $account not uploaded: $error');
            }
          }
        }
        await _set(uploadedKey, '1');
      }
      await refresh();
    } on ApiError catch (error) {
      _log.warning('accounts sync failed: $error');
    }
  }

  /// Takes the server's list again, e.g. to see how far an account's games
  /// are fetched. Throws an `ApiError`.
  Future<void> refresh() async {
    final remote = await _api.list();
    if (!ref.mounted) return;
    await _apply(remote);
  }

  /// Makes the server's [remote] list the phone's.
  Future<void> _apply(List<RemoteGameAccount> remote) async {
    final accounts = <OnlineSite, List<String>>{
      for (final site in OnlineSite.values)
        site: [
          for (final account in remote)
            if (account.site == site) account.username,
        ],
    };
    for (final site in OnlineSite.values) {
      await _set(_accountsKey(site), accounts[site]!.join('\n'));
    }
    if (!ref.mounted) return;
    final next = state.copyWith(
      accounts: accounts,
      remote: {
        for (final account in remote)
          GameScope.online(account.site, account.username): account,
      },
    );
    state = next.scopes.contains(next.scope)
        ? next
        : next.copyWith(scope: const GameScope.own());
    if (state.scope != next.scope) await _set(scopeKey, state.scope.key);
  }

  /// Shows [scope] everywhere in the app.
  Future<void> select(GameScope scope) async {
    await _restored;
    if (!state.scopes.contains(scope)) return;
    state = state.copyWith(scope: scope);
    await _set(scopeKey, scope.key);
    unawaited(syncShown());
  }

  /// Has the server fetch the new games of the account the app shows, and
  /// waits until it did (at most [syncTimeout]), refreshing the accounts
  /// every [syncPoll]: on start, when the app comes back, and when the user
  /// switches accounts. Meanwhile [GameAccountsState.syncing] is that
  /// account, so the screens that show it ask again. The new games' analysis
  /// then shows in the account's analysis progress.
  Future<void> syncShown() async {
    await _synced;
    if (!ref.mounted) return;
    final scope = state.scope;
    if (scope.isOwn) return;
    final run = ++_syncRun;
    final before = state.remote[scope]?.lastSyncedAt;
    // Synced moments ago: the server would not sync again.
    if (before != null &&
        DateTime.now().difference(before.toLocal()) < syncGuard) {
      return;
    }
    if (!await requestSync(scope) || !ref.mounted || run != _syncRun) return;
    state = state.copyWith(syncing: () => scope);
    final deadline = DateTime.now().add(syncTimeout);
    try {
      while (DateTime.now().isBefore(deadline)) {
        final pause = Completer<void>();
        _syncPause = Timer(syncPoll, pause.complete);
        await pause.future;
        if (!ref.mounted || run != _syncRun) return;
        try {
          await refresh();
        } on ApiError {
          continue;
        }
        final after = state.remote[scope]?.lastSyncedAt;
        if (after != null && (before == null || after.isAfter(before))) break;
      }
    } finally {
      if (ref.mounted && run == _syncRun) {
        state = state.copyWith(syncing: () => null);
      }
    }
  }

  /// Adds [input] on [site] as an account on the server (which checks with
  /// the site that the player exists and then fetches the games) and selects
  /// it.
  Future<GameAccountConnectOutcome> connect(
    OnlineSite site,
    String input,
  ) async {
    await _synced;
    final username = input.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9_-]{2,30}$').hasMatch(username)) {
      return GameAccountConnectOutcome.notFound;
    }
    final RemoteGameAccount added;
    try {
      added = await _api.add(site, username);
    } on ApiRejected catch (error) {
      _log.warning('account not added: $error');
      return switch (error.messageKey) {
        GameAccountsApi.limitReachedKey =>
          GameAccountConnectOutcome.limitReached,
        GameAccountsApi.siteUnavailableKey =>
          GameAccountConnectOutcome.unavailable,
        GameAccountsApi.notFoundKey => GameAccountConnectOutcome.notFound,
        // Not "no such player": the name may well exist.
        _ => GameAccountConnectOutcome.failed,
      };
    } on ApiNetworkError catch (error) {
      // The device is offline, not the site.
      _log.warning('account not added: $error');
      return GameAccountConnectOutcome.offline;
    } on ApiError catch (error) {
      _log.warning('account not added: $error');
      return GameAccountConnectOutcome.failed;
    }
    await _added(added);
    return GameAccountConnectOutcome.connected;
  }

  /// After a "Continue with Lichess" sign-in: has the server add that Lichess
  /// account, so its games load without typing the name. A new account is
  /// selected like a typed one; one the user already has changes nothing.
  /// Silent when it fails: the account can still be added by hand, and the
  /// next such sign-in asks again.
  Future<void> connectFromSignIn() async {
    await _synced;
    if (_sub == null || !ref.mounted) return;
    final RemoteGameAccount? added;
    try {
      added = await _api.addFromSignIn();
    } on ApiError catch (error) {
      _log.warning('sign-in account not added: $error');
      return;
    }
    if (added == null || !ref.mounted) return;
    if (state.of(added.site).contains(added.username)) return;
    await _added(added);
  }

  /// Puts an account the server just added into the list and selects it.
  Future<void> _added(RemoteGameAccount added) async {
    final site = added.site;
    final name = added.username;
    final list = [...state.of(site).where((a) => a != name), name];
    await _set(_accountsKey(site), list.join('\n'));
    if (!ref.mounted) return;
    final scope = GameScope.online(site, name);
    state = state.copyWith(
      accounts: {...state.accounts, site: list},
      remote: {...state.remote, scope: added},
    );
    await select(scope);
  }

  /// Asks the server to fetch [scope]'s new games now (pull to refresh). The
  /// server does so in the background; false when it could not be asked.
  Future<bool> requestSync(GameScope scope) async {
    if (scope.isOwn) return true;
    await _synced;
    try {
      var id = state.remote[scope]?.id;
      if (id == null) {
        await refresh();
        id = state.remote[scope]?.id;
      }
      if (id == null) return false;
      final account = await _api.requestSync(id);
      if (account != null && ref.mounted) {
        state = state.copyWith(remote: {...state.remote, scope: account});
      }
      return true;
    } on ApiError catch (error) {
      _log.warning('sync not requested: $error');
      return false;
    }
  }

  /// Sets which games of [scope]'s account the server analyses in the
  /// background. False when the server could not be asked.
  Future<bool> setAnalysis(
    GameScope scope,
    GameAccountAnalysisMode mode, {
    int? count,
    DateTime? since,
  }) async {
    final id = state.remote[scope]?.id;
    if (id == null) return false;
    try {
      final account = await _api.setAnalysis(
        id,
        mode,
        count: count,
        since: since,
      );
      if (account != null && ref.mounted) {
        state = state.copyWith(remote: {...state.remote, scope: account});
      }
      return account != null;
    } on ApiError catch (error) {
      _log.warning('analysis not set: $error');
      return false;
    }
  }

  /// Removes [account] of [site] on the server. When it was on screen, the
  /// app shows the user's own games. False when the server could not be
  /// reached; nothing changed then.
  Future<bool> remove(OnlineSite site, String account) async {
    await _synced;
    final removed = GameScope.online(site, account);
    try {
      var id = state.remote[removed]?.id;
      if (id == null) {
        // Not in the last list fetched (the sync failed): ask again.
        final remote = await _api.list();
        id = remote
            .where((a) => a.site == site && a.username == account)
            .firstOrNull
            ?.id;
      }
      if (id != null) await _api.remove(id);
    } on ApiError catch (error) {
      _log.warning('account not removed: $error');
      return false;
    }
    final list = state.of(site).where((a) => a != account).toList();
    await _set(_accountsKey(site), list.join('\n'));
    if (!ref.mounted) return true;
    state = state.copyWith(
      accounts: {...state.accounts, site: list},
      remote: {...state.remote}..remove(removed),
    );
    if (state.scope == removed) await select(const GameScope.own());
    return true;
  }

  static List<String> _lines(String? value) => [
    ...?value?.split('\n').where((line) => line.isNotEmpty),
  ];
}
