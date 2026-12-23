// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/tactics_api.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/puzzles/streak_rules.dart';
import 'package:bogner_chess/core/storage/preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:bogner_chess/core/api/tactics_api.dart'
    show ApiError, SolvedPuzzle, TacticsStanding;

/// The student's tactics rating, streak, record and time.
final tacticsStandingProvider = FutureProvider.autoDispose<TacticsStanding>(
  (ref) => ref.watch(tacticsApiProvider).standing(),
);

/// Preferences key of [tacticsAdaptiveProvider].
const String kTacticsAdaptiveKey = 'tactics.adaptive';

/// Adaptive puzzles (on by default) or a fixed rating range, kept across
/// launches.
final tacticsAdaptiveProvider = NotifierProvider<TacticsAdaptiveNotifier, bool>(
  TacticsAdaptiveNotifier.new,
);

class TacticsAdaptiveNotifier extends Notifier<bool> {
  static const _log = Log('tactics.settings');

  bool _changedByUser = false;

  @override
  bool build() {
    unawaited(_load());
    return true;
  }

  Future<void> _load() async {
    try {
      final stored = await ref
          .read(preferencesProvider)
          .getBool(kTacticsAdaptiveKey);
      if (stored != null && !_changedByUser && ref.mounted) state = stored;
    } on Object catch (error) {
      _log.warning('could not read $kTacticsAdaptiveKey: $error');
    }
  }

  Future<void> set({required bool adaptive}) async {
    _changedByUser = true;
    state = adaptive;
    try {
      await ref
          .read(preferencesProvider)
          .setBool(kTacticsAdaptiveKey, adaptive);
    } on Object catch (error) {
      _log.warning('could not write $kTacticsAdaptiveKey: $error');
    }
  }
}

/// The solved puzzles loaded so far, and whether more are to come.
@immutable
class SolvedPuzzles {
  const SolvedPuzzles({
    this.items = const [],
    this.next,
    this.loading = true,
    this.error,
  });

  final List<SolvedPuzzle> items;

  /// The cursor of the next page; null after the last.
  final String? next;
  final bool loading;
  final ApiError? error;

  bool get hasMore => next != null;
}

final solvedPuzzlesProvider =
    NotifierProvider.autoDispose<SolvedPuzzlesNotifier, SolvedPuzzles>(
      SolvedPuzzlesNotifier.new,
    );

/// The solved puzzles a page at a time: the first on open, the next when
/// the list comes near its end ([more]).
class SolvedPuzzlesNotifier extends Notifier<SolvedPuzzles> {
  static const int pageSize = 20;
  static const _log = Log('tactics');

  var _first = true;

  @override
  SolvedPuzzles build() {
    unawaited(_page(null));
    return const SolvedPuzzles();
  }

  /// The next page, unless one is loading or there is none.
  void more() {
    if (state.loading || !state.hasMore) return;
    state = SolvedPuzzles(items: state.items, next: state.next);
    unawaited(_page(state.next));
  }

  Future<void> _page(String? after) async {
    final first = _first;
    _first = false;
    try {
      final page = await ref
          .read(tacticsApiProvider)
          .solved(first: pageSize, after: after);
      if (!ref.mounted) return;
      state = SolvedPuzzles(
        items: [...state.items, ...page.items],
        next: page.next,
        loading: false,
      );
    } on ApiError catch (error) {
      _log.warning('solved puzzles failed', error: error);
      if (!ref.mounted) return;
      state = SolvedPuzzles(
        items: state.items,
        // A failed later page can be tried again from where it was.
        next: first ? null : after,
        loading: false,
        error: error,
      );
    }
  }
}

/// Focus mode of the tactics puzzles: only the board. It stays on for the
/// next session until switched off, while the app runs.
final tacticsFocusProvider = NotifierProvider<TacticsFocus, bool>(
  TacticsFocus.new,
);

class TacticsFocus extends Notifier<bool> {
  @override
  bool build() => false;

  // A setter would read as a field; the call is an action.
  // ignore: use_setters_to_change_properties
  void set(bool on) => state = on;
}

/// The keys before the bests were kept per account. A value still under
/// one of them is taken over by the account that reads it first.
const String kLegacyStreakBestScoreKey = 'tactics.streak.best_score';
const String kLegacyStreakBestSeriesKey = 'tactics.streak.best_series';

String streakBestScoreKey(String ownerSub) =>
    ownerPreferenceKey(ownerSub, 'tactics.streak.best_score');
String streakBestSeriesKey(String ownerSub) =>
    ownerPreferenceKey(ownerSub, 'tactics.streak.best_series');

String? _ownerOf(Ref ref) => ref.watch(
  authStateProvider.select(
    (auth) => switch (auth) {
      SignedIn(:final sub) => sub,
      SignedOut() => null,
    },
  ),
);

/// Reads [key]; when it is not there, takes over what [legacyKey] still has.
Future<int?> _readOwned(
  SharedPreferencesAsync prefs,
  String key,
  String legacyKey,
) async {
  if (await prefs.getInt(key) case final value?) return value;
  final legacy = await prefs.getInt(legacyKey);
  if (legacy == null) return null;
  await prefs.setInt(key, legacy);
  await prefs.remove(legacyKey);
  return legacy;
}

/// The signed-in account's best puzzle streak on this phone: its points and
/// its run of solves. Kept per account, so the next person to sign in on
/// the device starts at zero.
typedef StreakBest = ({int score, int series});

final streakBestProvider = NotifierProvider<StreakBestNotifier, StreakBest>(
  StreakBestNotifier.new,
);

class StreakBestNotifier extends Notifier<StreakBest> {
  static const _log = Log('tactics.streak');

  String? _owner;

  @override
  StreakBest build() {
    final owner = _owner = _ownerOf(ref);
    if (owner != null) unawaited(_load(owner));
    return (score: 0, series: 0);
  }

  Future<void> _load(String owner) async {
    try {
      final prefs = ref.read(preferencesProvider);
      final score =
          await _readOwned(
            prefs,
            streakBestScoreKey(owner),
            kLegacyStreakBestScoreKey,
          ) ??
          0;
      final series =
          await _readOwned(
            prefs,
            streakBestSeriesKey(owner),
            kLegacyStreakBestSeriesKey,
          ) ??
          0;
      if (ref.mounted && owner == _owner && score > state.score) {
        state = (score: score, series: series);
      }
    } on Object catch (error) {
      _log.warning('could not read the best streak: $error');
    }
  }

  /// A finished run; true when it is the new best.
  Future<bool> record({required int score, required int series}) async {
    if (score <= state.score) return false;
    state = (score: score, series: series);
    final owner = _owner;
    if (owner == null) return true;
    try {
      final prefs = ref.read(preferencesProvider);
      await prefs.setInt(streakBestScoreKey(owner), score);
      await prefs.setInt(streakBestSeriesKey(owner), series);
    } on Object catch (error) {
      _log.warning('could not save the best streak: $error');
    }
    return true;
  }
}

/// The signed-in account's best puzzle rush on this phone per duration in
/// minutes: the puzzles solved.
final rushBestProvider = NotifierProvider<RushBestNotifier, Map<int, int>>(
  RushBestNotifier.new,
);

String legacyRushBestKey(int minutes) => 'tactics.rush.best.$minutes';

String rushBestKey(String ownerSub, int minutes) =>
    ownerPreferenceKey(ownerSub, 'tactics.rush.best.$minutes');

class RushBestNotifier extends Notifier<Map<int, int>> {
  static const _log = Log('tactics.rush');

  String? _owner;

  @override
  Map<int, int> build() {
    final owner = _owner = _ownerOf(ref);
    if (owner != null) unawaited(_load(owner));
    return const {};
  }

  Future<void> _load(String owner) async {
    try {
      final prefs = ref.read(preferencesProvider);
      final best = <int, int>{};
      for (final duration in RushRules.durations) {
        final minutes = duration.inMinutes;
        final value = await _readOwned(
          prefs,
          rushBestKey(owner, minutes),
          legacyRushBestKey(minutes),
        );
        if (value != null) best[minutes] = value;
      }
      if (ref.mounted && owner == _owner) state = {...best, ...state};
    } on Object catch (error) {
      _log.warning('could not read the best rush: $error');
    }
  }

  /// A finished rush of [minutes]; true when it is the new best.
  Future<bool> record(int minutes, int solved) async {
    if (solved <= (state[minutes] ?? 0)) return false;
    state = {...state, minutes: solved};
    final owner = _owner;
    if (owner == null) return true;
    try {
      await ref
          .read(preferencesProvider)
          .setInt(rushBestKey(owner, minutes), solved);
    } on Object catch (error) {
      _log.warning('could not save the best rush: $error');
    }
    return true;
  }
}

/// The signed-in account's best blind-puzzle run on this phone per mode and
/// per time the position is shown, in seconds: the streak points.
final blindBestProvider =
    NotifierProvider.family<BlindBestNotifier, Map<int, int>, BlindMode>(
      BlindBestNotifier.new,
    );

String blindBestKey(
  String ownerSub,
  int seconds, {
  BlindMode mode = BlindMode.speak,
}) => ownerPreferenceKey(ownerSub, switch (mode) {
  BlindMode.speak => 'tactics.blind.best.$seconds',
  BlindMode.pieces => 'tactics.blind.pieces.best.$seconds',
});

class BlindBestNotifier extends Notifier<Map<int, int>> {
  BlindBestNotifier(this.mode);

  final BlindMode mode;

  static const _log = Log('tactics.blind');

  String? _owner;

  @override
  Map<int, int> build() {
    final owner = _owner = _ownerOf(ref);
    if (owner != null) unawaited(_load(owner));
    return const {};
  }

  Future<void> _load(String owner) async {
    try {
      final prefs = ref.read(preferencesProvider);
      final best = <int, int>{};
      for (final duration in BlindRules.durations) {
        final seconds = duration.inSeconds;
        final value = await prefs.getInt(
          blindBestKey(owner, seconds, mode: mode),
        );
        if (value != null) best[seconds] = value;
      }
      if (ref.mounted && owner == _owner) state = {...best, ...state};
    } on Object catch (error) {
      _log.warning('could not read the best blind run: $error');
    }
  }

  /// A finished run with the position shown [seconds]; true when it is the
  /// new best.
  Future<bool> record(int seconds, int score) async {
    if (score <= (state[seconds] ?? 0)) return false;
    state = {...state, seconds: score};
    final owner = _owner;
    if (owner == null) return true;
    try {
      await ref
          .read(preferencesProvider)
          .setInt(blindBestKey(owner, seconds, mode: mode), score);
    } on Object catch (error) {
      _log.warning('could not save the best blind run: $error');
    }
    return true;
  }
}
