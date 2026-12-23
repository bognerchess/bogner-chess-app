// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/l10n/time_control_text.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/paged_sliver.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:bogner_chess/features/insights/ui/mistake_texts.dart';
import 'package:bogner_chess/features/insights/ui/mistake_tile.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Below this many analysed games the dashboard says that its patterns are
/// still a first impression.
const int _reliableGames = 20;

/// The mistake analysis: what the player keeps getting wrong, across their
/// analysed games, with a tip per kind of mistake and the moves behind it.
/// With a [pattern], only that kind, opened to its moves.
class MistakesScreen extends ConsumerStatefulWidget {
  const MistakesScreen({super.key, this.pattern, this.pace});

  final MistakePattern? pattern;

  /// The time control picked when opened; null for all games.
  final TimeControlKind? pace;

  @override
  ConsumerState<MistakesScreen> createState() => _MistakesScreenState();
}

class _MistakesScreenState extends ConsumerState<MistakesScreen> {
  /// The time control picked; null for all games.
  late TimeControlKind? _pace = widget.pace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scope = ref.watch(gameAccountsProvider).scope;
    final key = (scope: scope, pace: _pace);
    final Widget body = switch (ref.watch(mistakeSummaryProvider(key))) {
      AsyncValue(:final value?) => _Dashboard(
        summary: value,
        scopeKey: key,
        pattern: widget.pattern,
        onPace: (pace) => setState(() => _pace = pace),
      ),
      AsyncError() => ErrorRetry(
        onRetry: () => ref.invalidate(mistakeSummaryProvider(key)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(
      largeTitle: true,
      title: switch (widget.pattern) {
        final pattern? => patternName(l10n, pattern),
        null => l10n.learnMistakesTitle,
      },
      body: body,
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({
    required this.summary,
    required this.scopeKey,
    required this.pattern,
    required this.onPace,
  });

  /// The server's summary of the scope and pace picked.
  final MistakeSummary summary;
  final MistakeScopeKey scopeKey;
  final MistakePattern? pattern;
  final ValueChanged<TimeControlKind?> onPace;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pattern = this.pattern;
    final scope = scopeKey.scope;
    final pace = scopeKey.pace;

    Future<void> refresh() {
      ref.invalidate(patternProgressProvider(scope));
      return ref.refresh(mistakeSummaryProvider(scopeKey).future);
    }

    if (summary.mistakes == 0 && pace == null) {
      return Column(
        children: [
          const GameScopeButton(),
          Expanded(
            child: EmptyState(
              icon: CupertinoIcons.chart_bar,
              title: l10n.insightsEmptyTitle,
              message: l10n.insightsEmptyMessage,
              actionLabel: l10n.insightsEmptyAction,
              onAction: () => context.go(AppRoutes.games),
            ),
          ),
        ],
      );
    }

    final paces = summary.paces;
    // The status of each pattern counts all time controls, so it shows with
    // all games only.
    final progress = pace == null
        ? ref.watch(patternProgressProvider(scope)).value
        : null;
    bool isFixed(MistakePatternSummary p) =>
        progress?.of(p.pattern)?.status == PatternStatus.fixed;
    final shown = [
      for (final p in summary.patterns)
        if (pattern == null ? !isFixed(p) : p.pattern == pattern) p,
    ];
    final fixedOnes = [
      if (pattern == null)
        for (final p in summary.patterns)
          if (isFixed(p)) p,
    ];
    final totalLost = summary.patterns.fold<double>(
      0,
      (sum, p) => sum + p.winPctLost,
    );
    // A tile opens its kind's moves; the opened kind's own tile does not.
    Widget tile(MistakePatternSummary p) => MistakeTile(
      pattern: p,
      share: totalLost == 0 || isFixed(p) ? 0 : p.winPctLost / totalLost,
      progress: progress?.of(p.pattern),
      recentGames: progress?.recent.games ?? 0,
      onTap: pattern == null
          ? () => context.push(AppRoutes.learnMistakesOf(p.pattern, pace: pace))
          : null,
    );
    const padding = EdgeInsets.fromLTRB(
      AppSpacing.page,
      AppSpacing.sm,
      AppSpacing.page,
      0,
    );
    return Column(
      children: [
        const GameScopeButton(),
        if (paces.length > 1)
          _PaceTabs(paces: paces, selected: pace, onSelected: onPace),
        Expanded(
          child: RefreshIndicator(
            onRefresh: refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: padding,
                  sliver: SliverList.list(
                    children: [
                      if (pattern == null) ...[
                        _Header(summary: summary, progress: progress),
                        const SizedBox(height: AppSpacing.md),
                        MistakeGrid(tiles: [for (final p in shown) tile(p)]),
                        if (fixedOnes.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.insightsFixedSection,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          MistakeGrid(
                            tiles: [for (final p in fixedOnes) tile(p)],
                          ),
                        ],
                      ] else if (shown.isEmpty)
                        Text(
                          l10n.insightsNoneOfKind,
                          style: Theme.of(context).textTheme.bodyLarge,
                        )
                      else ...[
                        IntrinsicHeight(child: tile(shown.single)),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),
                // The kind's moves, the latest first, a page at a time.
                if (pattern != null && shown.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page,
                    ),
                    sliver: PagedSliver<MistakeExample>(
                      key: ValueKey((scopeKey, shown.single.key)),
                      load: (after) => ref
                          .read(mistakesApiProvider)
                          .examples(
                            scope,
                            shown.single.key,
                            pace: pace,
                            after: after,
                          ),
                      itemBuilder: (context, example, _) => Material(
                        color: AppColors.of(context).groupCard,
                        child: _ExampleRow(example),
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppSpacing.xl),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// All games, or one time control: bullet, blitz, rapid, ...
class _PaceTabs extends StatelessWidget {
  const _PaceTabs({
    required this.paces,
    required this.selected,
    required this.onSelected,
  });

  final List<TimeControlKind> paces;
  final TimeControlKind? selected;
  final ValueChanged<TimeControlKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget chip(TimeControlKind? pace, String label) => Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected == pace,
        showCheckmark: false,
        onSelected: (_) => onSelected(pace),
      ),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.page,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          chip(null, l10n.insightsPaceAll),
          for (final pace in paces) chip(pace, paceName(l10n, pace)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.summary, required this.progress});

  final MistakeSummary summary;

  /// Now against the games before; null while loading or with one time
  /// control picked.
  final PatternProgressDashboard? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final circumstances = summary.circumstances.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (progress case final progress? when progress.recent.games > 0) ...[
          _Now(progress: progress),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          l10n.insightsSummary(summary.gamesAnalysed, summary.mistakes),
          style: progress == null
              ? theme.textTheme.bodyLarge
              : theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
        if (summary.gamesAnalysed < _reliableGames) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.insightsFewGames(_reliableGames),
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
        if (circumstances.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final MapEntry(:key, :value) in circumstances)
                Tooltip(
                  message: circumstanceHint(l10n, key),
                  triggerMode: TooltipTriggerMode.tap,
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('${circumstanceName(l10n, key)} · $value'),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ExampleRow extends StatelessWidget {
  const _ExampleRow(this.example);

  final MistakeExample example;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final move = example.white
        ? '${example.moveNumber}. ${example.san}'
        : '${example.moveNumber}… ${example.san}';
    final details = [
      if (example.bestSan case final best?) l10n.insightsBetter(best),
      if (example.opponentName case final name? when name.isNotEmpty)
        l10n.insightsVersus(name),
    ].join(' · ');
    final when = [
      if (example.playedAt case final at?)
        DateFormat.yMMMd(l10n.localeName).add_Hm().format(at.toLocal())
      else if (example.playedDate case final date?)
        DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime()),
      if (example.timeControl case final control?)
        timeControlText(l10n, control),
    ].join(' · ');
    final subtitle = [details, when].where((t) => t.isNotEmpty).join('\n');
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      leading: Icon(
        example.blunder
            ? CupertinoIcons.exclamationmark_circle_fill
            : CupertinoIcons.exclamationmark_circle,
        color: example.blunder
            ? theme.colorScheme.error
            : AppColors.of(context).warning,
        size: 20,
      ),
      title: Text(move, style: theme.textTheme.bodyLarge),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      isThreeLine: details.isNotEmpty && when.isNotEmpty,
      trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
      // The game's page goes under the review, so back from the move shows
      // the whole game (and its coach button) before the list.
      onTap: () {
        unawaited(context.push(AppRoutes.game(example.gameId)));
        unawaited(
          context.push(AppRoutes.gameReviewAt(example.gameId, example.ply)),
        );
      },
    );
  }
}

/// "Now: 1.4 mistakes per game", the games it covers, and the change
/// against the games before.
class _Now extends StatelessWidget {
  const _Now({required this.progress});

  final PatternProgressDashboard progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final now = progress.recent.perGame;
    final previous = progress.previous;
    final (String? change, Color? color) = switch (previous) {
      null => (null, null),
      final previous => () {
        final delta = now - previous.perGame;
        final shown = perGameText(l10n, delta.abs());
        if (shown == perGameText(l10n, 0)) {
          return (l10n.insightsNowSame(previous.games), null);
        }
        return delta < 0
            ? (l10n.insightsNowBetter(shown, previous.games), colors.success)
            : (
                l10n.insightsNowWorse(shown, previous.games),
                theme.colorScheme.error,
              );
      }(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.insightsNow(perGameText(l10n, now)),
          style: theme.textTheme.titleMedium,
        ),
        Text(
          l10n.insightsNowWindow(progress.recent.games),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (change != null)
          Text(
            change,
            style: theme.textTheme.bodyMedium?.copyWith(color: color),
          ),
      ],
    );
  }
}
