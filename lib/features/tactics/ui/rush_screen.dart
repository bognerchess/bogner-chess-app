// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session_view.dart';
import 'package:bogner_chess/core/puzzles/streak_rules.dart';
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
abstract final class RushIds {
  static String duration(int minutes) => 'rush-duration-$minutes';
  static const String start = 'rush-start';
  static const String result = 'rush-result';
  static const String again = 'rush-again';
  static const String newBest = 'rush-new-best';
}

/// Puzzle rush: pick one, three, five or ten minutes, then solve as many puzzles
/// as possible. They get harder with every puzzle; a miss costs no time
/// beyond the move, only the usual tactics points. The best run per
/// duration is kept on the phone.
class RushScreen extends ConsumerStatefulWidget {
  const RushScreen({super.key});

  @override
  ConsumerState<RushScreen> createState() => _RushScreenState();
}

class _RushScreenState extends ConsumerState<RushScreen> {
  Duration _duration = RushRules.standard;

  /// The running rush; null on the choice of duration.
  RushPuzzleSource? _source;
  bool _newBest = false;
  ProviderSubscription<PuzzleState>? _listening;

  void _start() {
    final source = RushPuzzleSource(_duration);
    ref.invalidate(puzzleSessionProvider(source));
    _listening?.close();
    _listening = ref.listenManual(puzzleSessionProvider(source), (
      previous,
      next,
    ) {
      if (next.ended && !(previous?.ended ?? false)) unawaited(_ended(next));
    });
    setState(() {
      _source = source;
      _newBest = false;
    });
  }

  Future<void> _ended(PuzzleState state) async {
    final best = await ref
        .read(rushBestProvider.notifier)
        .record(_duration.inMinutes, state.tally.right);
    if (!mounted) return;
    setState(() => _newBest = best);
    if (best) showConfetti(context);
    // The puzzles went to the tactics rating and Strength.
    ref
      ..invalidate(tacticsStandingProvider)
      ..invalidate(dailyQuestsProvider);
  }

  void _choose() {
    _listening?.close();
    _listening = null;
    setState(() => _source = null);
  }

  @override
  void dispose() {
    _listening?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final source = _source;
    return AppScaffold(
      title: l10n.rushTitle,
      body: source == null
          ? _Choice(
              duration: _duration,
              best: ref.watch(rushBestProvider),
              onDuration: (d) => setState(() => _duration = d),
              onStart: _start,
            )
          : PuzzleSessionView(
              source: source,
              header: (run) => switch (run.puzzle.rating) {
                final rating? => l10n.tacticsPuzzleRating(rating),
                null => l10n.rushTitle,
              },
              emptyTitle: l10n.tacticsEmptyTitle,
              emptyMessage: l10n.tacticsEmptyMessage,
              doneMessage: l10n.tacticsDoneMessage,
              ended: (state) => _Result(
                state: state,
                minutes: _duration.inMinutes,
                best: ref.watch(rushBestProvider)[_duration.inMinutes] ?? 0,
                newBest: _newBest,
                onAgain: _start,
                onChoose: _choose,
              ),
            ),
    );
  }
}

/// One, three, five or ten minutes, each with its best, and the start.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.duration,
    required this.best,
    required this.onDuration,
    required this.onStart,
  });

  final Duration duration;
  final Map<int, int> best;
  final ValueChanged<Duration> onDuration;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Icon(CupertinoIcons.timer, size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.rushIntro,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final d in RushRules.durations) ...[
          Semantics(
            identifier: RushIds.duration(d.inMinutes),
            selected: d == duration,
            child: Material(
              color: d == duration
                  ? theme.colorScheme.primaryContainer
                  : AppColors.of(context).groupCard,
              borderRadius: BorderRadius.circular(AppRadii.md),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                onTap: () => onDuration(d),
                leading: Icon(
                  d == duration
                      ? CupertinoIcons.largecircle_fill_circle
                      : CupertinoIcons.circle,
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  l10n.rushDuration(d.inMinutes),
                  style: theme.textTheme.titleMedium,
                ),
                trailing: Text(switch (best[d.inMinutes]) {
                  final value? when value > 0 => l10n.rushBestShort(value),
                  _ => '',
                }, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.md),
        Semantics(
          identifier: RushIds.start,
          child: FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(CupertinoIcons.play_fill),
            label: Text(l10n.rushStart),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.streakCountsHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}

/// The puzzles solved, the best for the duration, and the way on.
class _Result extends StatelessWidget {
  const _Result({
    required this.state,
    required this.minutes,
    required this.best,
    required this.newBest,
    required this.onAgain,
    required this.onChoose,
  });

  final PuzzleState state;
  final int minutes;
  final int best;
  final bool newBest;
  final VoidCallback onAgain;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      identifier: RushIds.result,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          const SizedBox(height: AppSpacing.lg),
          Icon(
            newBest ? CupertinoIcons.rosette : CupertinoIcons.timer,
            size: 56,
            color: newBest
                ? AppColors.of(context).eyebrow
                : theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.rushTimeIsUpDuration(minutes),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(color: muted),
          ),
          if (newBest)
            Semantics(
              identifier: RushIds.newBest,
              child: Text(
                l10n.streakNewBest.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.eyebrow(context),
              ),
            ),
          Text(
            l10n.streakSolved(state.tally.right),
            textAlign: TextAlign.center,
            style: AppText.serif(context, 36),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.rushMissed(state.tally.wrong),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.rushBestDuration(minutes, best),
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
            identifier: RushIds.again,
            child: FilledButton.icon(
              onPressed: onAgain,
              icon: const Icon(CupertinoIcons.arrow_clockwise),
              label: Text(l10n.streakAgain),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(onPressed: onChoose, child: Text(l10n.rushOtherTime)),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l10n.streakDone),
          ),
        ],
      ),
    );
  }
}
