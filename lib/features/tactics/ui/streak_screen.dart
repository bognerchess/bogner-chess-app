// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session_view.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/confetti.dart';
import 'package:bogner_chess/features/tactics/domain/tactics_providers.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Identifiers for UI tests.
abstract final class StreakIds {
  static const String result = 'streak-result';
  static const String again = 'streak-again';
  static const String newBest = 'streak-new-best';
}

/// The puzzle streak: puzzles from easy to hard, a point value each by its
/// rating, three misses and the run is over. The best run is kept on the
/// phone; the puzzles count for the tactics rating and Strength as usual.
class StreakScreen extends ConsumerStatefulWidget {
  const StreakScreen({super.key});

  @override
  ConsumerState<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends ConsumerState<StreakScreen> {
  static const _source = StreakPuzzleSource();

  /// The run just ended beat the best, for the result page.
  bool _newBest = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(puzzleSessionProvider(_source), (previous, next) {
      if (next.ended && !(previous?.ended ?? false)) unawaited(_ended(next));
    });
  }

  Future<void> _ended(PuzzleState state) async {
    final best = await ref
        .read(streakBestProvider.notifier)
        .record(score: state.score, series: state.tally.right);
    if (!mounted) return;
    setState(() => _newBest = best);
    if (best) showConfetti(context);
    // The points went to the tactics rating and Strength.
    ref
      ..invalidate(tacticsStandingProvider)
      ..invalidate(dailyQuestsProvider);
  }

  void _again() {
    setState(() => _newBest = false);
    ref.invalidate(puzzleSessionProvider(_source));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      title: l10n.streakTitle,
      body: PuzzleSessionView(
        source: _source,
        header: (run) => switch (run.puzzle.rating) {
          final rating? => l10n.tacticsPuzzleRating(rating),
          null => l10n.streakTitle,
        },
        emptyTitle: l10n.tacticsEmptyTitle,
        emptyMessage: l10n.tacticsEmptyMessage,
        doneMessage: l10n.tacticsDoneMessage,
        ended: (state) => _Result(
          state: state,
          best: ref.watch(streakBestProvider),
          newBest: _newBest,
          onAgain: _again,
        ),
      ),
    );
  }
}

/// The run's points and solves, the best on this phone, and a new run.
class _Result extends StatelessWidget {
  const _Result({
    required this.state,
    required this.best,
    required this.newBest,
    required this.onAgain,
  });

  final PuzzleState state;
  final StreakBest best;
  final bool newBest;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      identifier: StreakIds.result,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          const SizedBox(height: AppSpacing.xl),
          Icon(
            newBest ? CupertinoIcons.rosette : CupertinoIcons.flag,
            size: 56,
            color: newBest
                ? AppColors.of(context).eyebrow
                : theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          if (newBest)
            Semantics(
              identifier: StreakIds.newBest,
              child: Text(
                l10n.streakNewBest.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.eyebrow(context),
              ),
            ),
          Text(
            l10n.streakPoints(state.score),
            textAlign: TextAlign.center,
            style: AppText.serif(context, 40),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.streakSolved(state.tally.right),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.streakBest(best.score, best.series),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.streakCountsHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            identifier: StreakIds.again,
            child: FilledButton.icon(
              onPressed: onAgain,
              icon: const Icon(CupertinoIcons.arrow_clockwise),
              label: Text(l10n.streakAgain),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => context.pop(),
            child: Text(l10n.streakDone),
          ),
        ],
      ),
    );
  }
}
