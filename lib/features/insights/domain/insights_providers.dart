// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/mistakes_api.dart';
import 'package:bogner_chess/core/api/progress_api.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/features/library/domain/owner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/mistakes_api.dart'
    show
        MistakeCircumstance,
        MistakeExample,
        MistakeGame,
        MistakePattern,
        MistakePatternSummary,
        MistakeSource,
        MistakeSummary,
        ResultPage,
        TimeControlKind;
export 'package:bogner_chess/core/api/progress_api.dart'
    show GameWindow, PatternProgress, PatternProgressDashboard, PatternStatus;

/// A scope of the mistakes dashboard: the games the app is scoped to, all
/// paces or one.
typedef MistakeScopeKey = ({GameScope scope, TimeControlKind? pace});

/// The server's summary of a scope's mistakes: counts, streak, trend, kinds
/// and the latest games, a few KB whatever the number of games. Loaded when
/// first watched and again whenever the app comes back to the foreground,
/// since a finished analysis adds to it.
final mistakeSummaryProvider = FutureProvider.autoDispose
    .family<MistakeSummary, MistakeScopeKey>((ref, key) {
      ref.watch(currentOwnerProvider);
      final lifecycle = AppForeground(onResume: ref.invalidateSelf);
      ref.onDispose(lifecycle.dispose);
      return ref.watch(mistakesApiProvider).summary(key.scope, pace: key.pace);
    }, retry: (_, _) => null);

/// Each mistake pattern's status in a scope: now against before, and before
/// against since training. Null when the scope has no analysed games.
final patternProgressProvider = FutureProvider.autoDispose
    .family<PatternProgressDashboard?, GameScope>(
      (ref, scope) => ref.watch(progressApiProvider).patternProgress(scope),
      retry: (_, _) => null,
    );

/// Whether a dashboard section of [source] and [account] is the one of
/// [scope]. Account names compare without case, as the sites treat them.
bool isScope(MistakeSource source, String? account, GameScope scope) {
  final wanted = switch (scope.site) {
    null => MistakeSource.own,
    OnlineSite.chessCom => MistakeSource.chessCom,
    OnlineSite.lichess => MistakeSource.lichess,
  };
  return source == wanted &&
      account?.toLowerCase() == scope.account?.toLowerCase();
}
