// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:convert';

import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/game/library_refresh.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/storage/app_database.dart' show DraftState;
import 'package:bogner_chess/core/storage/storage_providers.dart';
import 'package:bogner_chess/features/analysis_status/domain/workflow_tracker_providers.dart';
import 'package:bogner_chess/features/submit_queue/domain/draft_meta.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'games_repository.dart';
import 'library_models.dart';
import 'owner.dart';

/// Filter and synchronisation state of the library. The rows themselves come
/// from the cache ([libraryRowsProvider]); this says what the server was
/// last asked and how that went.
@immutable
class LibrarySyncState {
  const LibrarySyncState({
    this.scope = const GameScope.own(),
    this.filter = const LibraryFilter(),
    this.refreshing = false,
    this.loadingMore = false,
    this.hasNextPage = false,
    this.loadedOnce = false,
    this.error,
  });

  /// Whose games: the user's own, or one Chess.com or Lichess account's.
  final GameScope scope;

  final LibraryFilter filter;

  /// The first page is being fetched.
  final bool refreshing;
  final bool loadingMore;

  /// The server has more games for [filter] than were fetched so far.
  final bool hasNextPage;

  /// At least one refresh ended, well or badly: an empty list means "no
  /// games", not "not asked yet".
  final bool loadedOnce;

  /// Why the last refresh failed; null after a good one.
  final ApiError? error;

  bool get offline => error is ApiNetworkError;

  LibrarySyncState copyWith({
    GameScope? scope,
    LibraryFilter? filter,
    bool? refreshing,
    bool? loadingMore,
    bool? hasNextPage,
    bool? loadedOnce,
    ApiError? Function()? error,
  }) {
    return LibrarySyncState(
      scope: scope ?? this.scope,
      filter: filter ?? this.filter,
      refreshing: refreshing ?? this.refreshing,
      loadingMore: loadingMore ?? this.loadingMore,
      hasNextPage: hasNextPage ?? this.hasNextPage,
      loadedOnce: loadedOnce ?? this.loadedOnce,
      error: error == null ? this.error : error(),
    );
  }
}

final libraryControllerProvider =
    NotifierProvider.autoDispose<LibraryController, LibrarySyncState>(
      LibraryController.new,
    );

class LibraryController extends Notifier<LibrarySyncState> {
  /// How long the search field has to be quiet before the server is asked.
  static const Duration searchDebounce = Duration(milliseconds: 400);

  /// While the server is still fetching the scope's games: asks again now and
  /// then, so they appear without a pull.
  static const Duration fetchingPoll = Duration(seconds: 10);

  Timer? _debounce;
  Timer? _poll;
  int _generation = 0;
  DateTime? _refreshStartedAt;
  String? _endCursor;

  @override
  LibrarySyncState build() {
    ref.watch(currentOwnerProvider);
    final lifecycle = AppForeground(onResume: refresh);
    ref
      ..onDispose(lifecycle.dispose)
      ..onDispose(() => _debounce?.cancel())
      ..onDispose(() => _poll?.cancel())
      // The account the app shows changed: its games.
      ..listen(gameAccountsProvider.select((s) => s.scope), (_, scope) {
        state = state.copyWith(scope: scope, hasNextPage: false);
        unawaited(refresh());
      })
      // The server is (still, or no longer) fetching the account's games,
      // the old ones or the new ones the app asked for. When it is done, the
      // last of them.
      ..listen(
        gameAccountsProvider.select(
          (s) => s.fetching(s.scope) || s.isSyncing(s.scope),
        ),
        (previous, fetching) {
          _pollWhile(fetching);
          if (previous == true && !fetching) unawaited(refresh());
        },
      )
      // Somebody changed the games on the server: the submit queue after an
      // upload (WP-27), or a screen that deleted one.
      ..listen(libraryRefreshProvider, (_, _) => refresh());
    unawaited(Future.microtask(refresh));
    final accounts = ref.read(gameAccountsProvider);
    unawaited(
      Future.microtask(
        () => _pollWhile(
          accounts.fetching(accounts.scope) ||
              accounts.isSyncing(accounts.scope),
        ),
      ),
    );
    return LibrarySyncState(scope: accounts.scope);
  }

  void _pollWhile(bool fetching) {
    _poll?.cancel();
    _poll = !fetching
        ? null
        : Timer.periodic(fetchingPoll, (_) async {
            try {
              await ref.read(gameAccountsProvider.notifier).refresh();
            } on ApiError {
              return;
            }
            if (ref.mounted) await refresh();
          });
  }

  /// Pull to refresh: for a Chess.com or Lichess account, the server is
  /// asked to fetch its new games first; they arrive with the polls that
  /// follow.
  Future<void> pullToRefresh() async {
    final scope = state.scope;
    if (!scope.isOwn) {
      final accounts = ref.read(gameAccountsProvider.notifier);
      if (await accounts.requestSync(scope)) {
        _pollWhile(true);
      }
    }
    await refresh();
  }

  String? get _owner => ref.read(currentOwnerProvider);

  /// The cache answers every keystroke at once; the server is asked when
  /// typing pauses.
  void setSearchText(String text) {
    if (text == state.filter.text) {
      return;
    }
    state = state.copyWith(filter: state.filter.withText(text));
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, refresh);
  }

  void setDateRange(GameDate? from, GameDate? to) {
    state = state.copyWith(filter: state.filter.withDates(from, to));
    unawaited(refresh());
  }

  void setBotsOnly(bool value) {
    state = state.copyWith(filter: state.filter.withBotsOnly(value));
    unawaited(refresh());
  }

  void clearFilters() {
    state = state.copyWith(filter: const LibraryFilter());
    unawaited(refresh());
  }

  /// Fetches the first page for the current filter. An unfiltered refresh
  /// that reaches the last page also drops cached games the server no longer
  /// has. Never throws; see [LibrarySyncState.error].
  Future<void> refresh() async {
    final owner = _owner;
    if (owner == null || !ref.mounted) {
      return;
    }
    _debounce?.cancel();
    final generation = ++_generation;
    final games = ref.read(gamesRepositoryProvider);
    final filter = state.filter;
    final scope = state.scope;
    final startedAt = games.now();
    // A page still loading belongs to the old generation and will be
    // dropped; its flag must not block the next one.
    state = state.copyWith(refreshing: true, loadingMore: false);
    // Pipelines first seen elsewhere (the submit queue, another device, an
    // earlier session).
    unawaited(ref.read(workflowTrackerProvider).adoptRunning());
    try {
      final page = await games.fetchPage(
        owner,
        filter: filter,
        scope: scope,
        fetchedAt: startedAt,
      );
      if (!ref.mounted || generation != _generation) {
        return;
      }
      _refreshStartedAt = startedAt;
      _endCursor = page.endCursor;
      await _dropStaleIfComplete(owner, filter, scope, page);
      if (!ref.mounted || generation != _generation) {
        return;
      }
      state = state.copyWith(
        refreshing: false,
        loadedOnce: true,
        hasNextPage: page.hasNextPage && page.endCursor != null,
        error: () => null,
      );
    } on ApiError catch (e) {
      if (ref.mounted && generation == _generation) {
        state = state.copyWith(
          refreshing: false,
          loadedOnce: true,
          hasNextPage: false,
          error: () => e,
        );
      }
    }
  }

  /// The next page, when the list was scrolled near its end.
  Future<void> loadMore() async {
    final owner = _owner;
    final startedAt = _refreshStartedAt;
    final cursor = _endCursor;
    if (owner == null ||
        startedAt == null ||
        cursor == null ||
        !state.hasNextPage ||
        state.loadingMore ||
        state.refreshing) {
      return;
    }
    final generation = _generation;
    final filter = state.filter;
    final scope = state.scope;
    state = state.copyWith(loadingMore: true);
    try {
      final games = ref.read(gamesRepositoryProvider);
      final page = await games.fetchPage(
        owner,
        filter: filter,
        scope: scope,
        fetchedAt: startedAt,
        after: cursor,
      );
      if (!ref.mounted || generation != _generation) {
        return;
      }
      _endCursor = page.endCursor;
      await _dropStaleIfComplete(owner, filter, scope, page);
      if (!ref.mounted || generation != _generation) {
        return;
      }
      state = state.copyWith(
        loadingMore: false,
        hasNextPage: page.hasNextPage && page.endCursor != null,
      );
    } on ApiError catch (e) {
      if (ref.mounted && generation == _generation) {
        // Stop asking: the banner offers the retry.
        state = state.copyWith(
          loadingMore: false,
          hasNextPage: false,
          error: () => e,
        );
      }
    }
  }

  Future<void> _dropStaleIfComplete(
    String owner,
    LibraryFilter filter,
    GameScope scope,
    GamesPage page,
  ) async {
    final startedAt = _refreshStartedAt;
    if (!filter.isActive && !page.hasNextPage && startedAt != null) {
      await ref
          .read(gamesRepositoryProvider)
          .removeStale(owner, startedAt, scope: scope);
    }
  }

  /// Deletes a game on the server and in the cache.
  Future<DeleteGameOutcome> deleteGame(String gameId) async {
    final owner = _owner;
    if (owner == null) {
      return const DeleteGameFailed(ApiUnauthenticated());
    }
    return ref.read(gamesRepositoryProvider).delete(owner, gameId);
  }

  /// Deletes a draft that only exists on this device.
  Future<bool> deleteDraft(String draftId) async {
    final owner = _owner;
    if (owner == null) {
      return false;
    }
    return ref.read(appDatabaseProvider).draftsDao.remove(owner, draftId);
  }
}

/// The cached games that match the filter.
final libraryGamesProvider = StreamProvider.autoDispose<List<GameSummary>>((
  ref,
) {
  final owner = ref.watch(currentOwnerProvider);
  if (owner == null) {
    return Stream.value(const []);
  }
  final filter = ref.watch(libraryControllerProvider.select((s) => s.filter));
  final scope = ref.watch(libraryControllerProvider.select((s) => s.scope));
  return ref
      .watch(gamesRepositoryProvider)
      .watchGames(owner, filter, scope: scope);
});

/// The drafts of this device that the server does not have yet, newest
/// first. A submitted draft is a game of the list above.
final libraryDraftsProvider = StreamProvider.autoDispose<List<LibraryDraftRow>>(
  (ref) {
    final owner = ref.watch(currentOwnerProvider);
    if (owner == null) {
      return Stream.value(const []);
    }
    return ref
        .watch(appDatabaseProvider)
        .draftsDao
        .watchAll(
          owner,
          states: const {
            DraftState.editing,
            DraftState.ready,
            DraftState.submitting,
            DraftState.failed,
          },
        )
        .map(
          (drafts) => [
            for (final draft in drafts)
              // The server has the game already (only its analysis request
              // is being retried): it is in the games below, not twice.
              if (draft.serverGameId == null)
                LibraryDraftRow(
                  draftId: draft.id,
                  state: draft.state,
                  metadata: GameMetadata.fromJson(_tryDecode(draft.metaJson)),
                  updatedAt: draft.updatedAt,
                  isBot:
                      DraftMeta.decode(draft.metaJson).source ==
                      DraftSource.bot,
                ),
          ],
        );
  },
);

Object? _tryDecode(String json) {
  try {
    return jsonDecode(json);
  } on FormatException {
    return null;
  }
}

/// The rows of the library: drafts on top (they are the user's own games),
/// then the scope's games, both filtered. Null until the cache has answered.
final libraryRowsProvider = Provider.autoDispose<List<LibraryRow>?>((ref) {
  final games = ref.watch(libraryGamesProvider).value;
  final drafts = ref.watch(libraryDraftsProvider).value;
  if (games == null || drafts == null) {
    return null;
  }
  final filter = ref.watch(libraryControllerProvider.select((s) => s.filter));
  final scope = ref.watch(libraryControllerProvider.select((s) => s.scope));
  final workflows = ref.watch(trackedWorkflowsProvider);
  return [
    for (final draft in drafts)
      if (scope.isOwn &&
          filter.matchesBot(isBot: draft.isBot) &&
          filter.matchesDate(draft.playedDate) &&
          filter.matchesText([
            draft.whiteName,
            draft.blackName,
            draft.eventName,
          ]))
        draft,
    for (final game in games)
      LibraryGameRow(
        game,
        // The tracker's live copy while it is watching; the row falls back to
        // what the cache remembers.
        workflow: switch (workflows[game.id]) {
          null => null,
          final workflow => GameWorkflowSummary.of(workflow),
        },
      ),
  ];
});
