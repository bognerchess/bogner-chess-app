// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/opening_header.dart';
import 'package:bogner_chess/core/ui/widgets/result_bar.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:bogner_chess/features/insights/ui/account_analysis_card.dart';
import 'package:bogner_chess/features/insights/ui/coach_plan_card.dart';
import 'package:bogner_chess/features/insights/ui/lane_strip.dart';
import 'package:bogner_chess/features/insights/ui/mistake_tile.dart';
import 'package:bogner_chess/features/insights/ui/quest_card.dart';
import 'package:bogner_chess/features/insights/ui/rewards_screen.dart';
import 'package:bogner_chess/features/insights/ui/training_card.dart';
import 'package:bogner_chess/features/openings/domain/opening_overview.dart';
import 'package:bogner_chess/features/openings/domain/opening_ranking.dart';
import 'package:bogner_chess/features/openings/domain/openings_providers.dart';
import 'package:bogner_chess/features/play/play.dart';
import 'package:bogner_chess/features/teaching/domain/game_messages.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// How many recent games the strip shows.
const int _recentGames = 10;

/// How many openings the overview lists; the Learn tab has them all.

/// How many kinds of mistake the overview shows, two to a row.
const int _topMistakes = 4;

/// The first tab: how clean the player's games are, and what to play for
/// next. The mistakes themselves, with their moves, live in the Learn tab.
class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scope = ref.watch(gameAccountsProvider).scope;
    final key = (scope: scope, pace: null);
    final mistakes = ref.watch(mistakeSummaryProvider(key));
    final Widget body = switch (mistakes) {
      AsyncValue(:final value?) => _Overview(summary: value),
      AsyncError() => ErrorRetry(
        onRetry: () => ref.invalidate(mistakeSummaryProvider(key)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(
      largeTitle: true,
      title: l10n.tabOverview,
      actions: const [ContactsButton(), RewardsButton(), SettingsButton()],
      body: body,
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview({required this.summary});

  /// The server's summary of the scope the app is set to.
  final MistakeSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final accounts = ref.watch(gameAccountsProvider);
    final scope = accounts.scope;
    // A Chess.com or Lichess account: how far the server's analysis of its
    // games is, and the way to ask for more.
    final account = accounts.remote[scope];
    final progress = account?.analysisProgress;
    // While the games load, the card leads the page; once they are in, a
    // small button at its end says how many and loads more.
    final Widget? analysisCard = progress == null
        ? null
        : AccountAnalysisCard(
            key: ValueKey(scope.key),
            scope: scope,
            account: account!,
          );
    if (summary.gamesAnalysed == 0) {
      final working = account?.analysisProgress?.inProgress ?? false;
      return Column(
        children: [
          const GameScopeButton(),
          // A contact waits for a move or an answer.
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [InvitedByCard(), PlayHintCard(), CoachInboxCard()],
            ),
          ),
          if (analysisCard != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                0,
              ),
              child: analysisCard,
            ),
          Expanded(
            child: working
                ? EmptyState(
                    icon: CupertinoIcons.hourglass,
                    title: l10n.overviewAnalysisEmptyTitle,
                    message: l10n.overviewAnalysisEmptyMessage,
                  )
                : EmptyState(
                    icon: CupertinoIcons.rosette,
                    title: l10n.overviewEmptyTitle,
                    message: l10n.overviewEmptyMessage,
                    actionLabel: l10n.overviewEmptyAction,
                    onAction: () => context.go(AppRoutes.newGame),
                  ),
          ),
        ],
      );
    }
    final stats = summary;
    // Most frequent first; the costlier one breaks a tie.
    final patterns = [...summary.patterns]
      ..sort(
        (a, b) => a.count != b.count
            ? b.count.compareTo(a.count)
            : b.winPctLost.compareTo(a.winPctLost),
      );
    return Column(
      children: [
        const GameScopeButton(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () {
              ref
                ..invalidate(dailyQuestsProvider)
                ..invalidate(rewardsProvider);
              return ref.refresh(
                mistakeSummaryProvider((scope: scope, pace: null)).future,
              );
            },
            // One column, not a lazy list: the cards keep their state and
            // their loaded data while scrolled away, so coming back does not
            // reload them and shift the layout.
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // A contact waits for a move or an answer.
                  const InvitedByCard(),
                  const PlayHintCard(),
                  // What the teacher sent comes first.
                  const CoachInboxCard(),
                  if (kGameMessagesEnabled) const UnreadMessagesCard(),
                  TrainingCard(scope: scope),
                  const SizedBox(height: AppSpacing.sm),
                  const QuestCard(),
                  const LaneStrip(),
                  const SizedBox(height: AppSpacing.sm),
                  if (analysisCard != null && progress!.inProgress) ...[
                    analysisCard,
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  CoachPlanCard(gamesAnalysed: summary.gamesAnalysed),
                  const SizedBox(height: AppSpacing.sm),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _StreakTile(stats: stats)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: _TrendTile(stats: stats)),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _DistributionCard(stats: stats),
                  const SizedBox(height: AppSpacing.sm),
                  _RecentGamesCard(
                    games: summary.recentGames.take(_recentGames).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _PlayPrompt(),
                  // The mistakes: how many games had none, then the commonest.
                  const SizedBox(height: AppSpacing.lg),
                  _SectionTitle(l10n.overviewCommon),
                  _CleanGamesCard(stats: stats),
                  if (patterns.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _TopMistakes(
                      patterns: patterns.take(_topMistakes).toList(),
                    ),
                    _SeeAll(
                      label: l10n.overviewAllMistakes,
                      location: AppRoutes.learnMistakes,
                    ),
                  ],
                  const _TopOpenings(),
                  if (account != null &&
                      progress != null &&
                      !progress.inProgress) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AccountGamesButton(scope: scope, account: account),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.of(context).groupCard,
    borderRadius: BorderRadius.circular(AppRadii.md),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: child),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: AppText.serif(context, 22)),
  );
}

/// The headline number: games without a mistake, and the next milestone.
class _CleanGamesCard extends StatelessWidget {
  const _CleanGamesCard({required this.stats});

  final MistakeSummary stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final goal = stats.nextMilestone;
    final previous = MistakeSummary.milestones.lastWhere(
      (m) => m <= stats.cleanGames,
      orElse: () => 0,
    );
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.overviewCleanEyebrow.toUpperCase(),
            style: AppText.eyebrow(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('${stats.cleanGames}', style: AppText.serif(context, 56)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.overviewCleanOf(stats.gamesAnalysed),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Icon(CupertinoIcons.rosette, size: 40, color: colors.eyebrow),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (goal != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (stats.cleanGames - previous) / (goal - previous),
                minHeight: 6,
                color: colors.success,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.overviewNextMilestone(goal - stats.cleanGames, goal),
              style: theme.textTheme.bodySmall,
            ),
          ] else
            Text(l10n.overviewAllMilestones, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StreakTile extends StatelessWidget {
  const _StreakTile({required this.stats});

  final MistakeSummary stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.flame_fill,
                size: 18,
                color: stats.streak > 0 ? AppColors.of(context).warning : muted,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  l10n.overviewStreak,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('${stats.streak}', style: AppText.serif(context, 34)),
          Text(
            l10n.overviewStreakHint(stats.streak),
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const Spacer(),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.overviewBestStreak(stats.bestStreak),
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

class _TrendTile extends StatelessWidget {
  const _TrendTile({required this.stats});

  final MistakeSummary stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final format = NumberFormat('0.0', l10n.localeName);
    final recent = stats.recentAverage;
    final earlier = stats.earlierAverage;
    final better = recent != null && earlier != null && recent < earlier;
    final worse = recent != null && earlier != null && recent > earlier;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(CupertinoIcons.graph_square, size: 18, color: muted),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.overviewTrend,
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (recent == null)
            Text(
              l10n.overviewTrendFew(MistakeSummary.minTrendGames),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            )
          else ...[
            // At large text the number shrinks to fit rather than overflow.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    format.format(recent),
                    style: AppText.serif(context, 34),
                  ),
                  if (better || worse) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      better
                          ? CupertinoIcons.arrow_down_right
                          : CupertinoIcons.arrow_up_right,
                      size: 20,
                      color: better ? colors.success : theme.colorScheme.error,
                    ),
                  ],
                ],
              ),
            ),
            Text(
              l10n.overviewTrendLast(
                math.min(stats.gamesAnalysed, MistakeSummary.trendWindow),
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            const Spacer(),
            if (earlier != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.overviewTrendEarlier(format.format(earlier)),
                style: theme.textTheme.labelMedium,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Games by how many mistakes they had.
class _DistributionCard extends StatelessWidget {
  const _DistributionCard({required this.stats});

  final MistakeSummary stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final rows = [
      (l10n.overviewBucketClean, stats.cleanGames, _mistakeColor(context, 0)),
      (
        l10n.overviewBucketOne,
        stats.oneMistakeGames,
        _mistakeColor(context, 1),
      ),
      (
        l10n.overviewBucketFew,
        stats.fewMistakesGames,
        _mistakeColor(context, 2),
      ),
      (
        l10n.overviewBucketMany,
        stats.manyMistakesGames,
        _mistakeColor(context, 4),
      ),
    ];
    final most = rows.map((r) => r.$2).reduce(math.max);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.overviewGames, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final (label, count, color) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  SizedBox(
                    width: 104,
                    child: Text(label, style: theme.textTheme.bodyMedium),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: most == 0 ? 0 : count / most,
                        minHeight: 10,
                        color: color,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '$count',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The last games as badges: a tick for a clean one, else its mistake count.
class _RecentGamesCard extends StatelessWidget {
  const _RecentGamesCard({required this.games});

  final List<MistakeGame> games;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.overviewRecent, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          // One row of equal slots, so the badges never wrap.
          Row(
            children: [
              for (final game in games) Expanded(child: _GameBadge(game: game)),
              for (var i = games.length; i < _recentGames; i++)
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ],
      ),
    );
  }
}

class _GameBadge extends StatelessWidget {
  const _GameBadge({required this.game});

  final MistakeGame game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = _mistakeColor(context, game.mistakes);
    return Semantics(
      button: true,
      label: [
        l10n.overviewRecentLabel(game.mistakes),
        if (game.opponentName case final name? when name.isNotEmpty)
          l10n.insightsVersus(name),
      ].join(', '),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: AspectRatio(
              aspectRatio: 1,
              child: Material(
                color: color.withValues(alpha: 0.16),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push(AppRoutes.game(game.gameId)),
                  child: ExcludeSemantics(
                    child: Center(
                      child: game.mistakes == 0
                          ? Icon(
                              CupertinoIcons.checkmark_alt,
                              size: 18,
                              color: color,
                            )
                          : Text(
                              '${game.mistakes}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: color,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Green for a clean game, through amber to red for four or more mistakes.
Color _mistakeColor(BuildContext context, int mistakes) {
  final colors = AppColors.of(context);
  return switch (mistakes) {
    0 => colors.success,
    1 => Color.lerp(colors.success, colors.warning, 0.55)!,
    2 || 3 => colors.warning,
    _ => Theme.of(context).colorScheme.error,
  };
}

class _PlayPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.overviewPlayHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.icon(
          onPressed: () => context.go(AppRoutes.newGame),
          icon: const Icon(CupertinoIcons.plus),
          label: Text(l10n.overviewPlayAction),
        ),
      ],
    );
  }
}

/// One kind of mistake, by rank; opens to say what it is and how to avoid it.
/// The most common kinds of mistake as tiles; a tile opens its moves.
class _TopMistakes extends ConsumerWidget {
  const _TopMistakes({required this.patterns});

  final List<MistakePatternSummary> patterns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref
        .watch(patternProgressProvider(ref.watch(gameAccountsProvider).scope))
        .value;
    final totalLost = patterns.fold<double>(0, (sum, p) => sum + p.winPctLost);
    return MistakeGrid(
      tiles: [
        for (final pattern in patterns)
          MistakeTile(
            pattern: pattern,
            share: totalLost == 0 ? 0 : pattern.winPctLost / totalLost,
            progress: progress?.of(pattern.pattern),
            recentGames: progress?.recent.games ?? 0,
            onTap: () =>
                context.push(AppRoutes.insightsMistakes(pattern.pattern)),
          ),
      ],
    );
  }
}

/// A link to the whole list in the Learn tab.
class _SeeAll extends StatelessWidget {
  const _SeeAll({required this.label, required this.location});

  final String label;
  final String location;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: TextButton.icon(
      onPressed: () => context.go(location),
      iconAlignment: IconAlignment.end,
      icon: const Icon(CupertinoIcons.chevron_forward, size: 16),
      label: Text(label),
    ),
  );
}

/// The most played openings of the scoped games, with a link to all of them.
/// Shows nothing while they load, fail or are empty: the rest of the
/// overview stands without it.
class _TopOpenings extends ConsumerWidget {
  const _TopOpenings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final summary = ref
        .watch(openingsProvider(ref.watch(gameAccountsProvider).scope))
        .value;
    if (summary == null || summary.openings.isEmpty) {
      return const SizedBox.shrink();
    }
    final top = openingHighlights(summary.openings);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        _SectionTitle(l10n.overviewTopOpenings),
        // Each as on the openings page: a card with its board.
        for (final (index, (opening, labels)) in top.indexed) ...[
          if (index > 0) const SizedBox(height: AppSpacing.sm),
          _OpeningCard(opening: opening, labels: labels),
        ],
        _SeeAll(
          label: l10n.overviewAllOpenings,
          location: AppRoutes.learnOpenings,
        ),
      ],
    );
  }
}

class _OpeningCard extends ConsumerWidget {
  const _OpeningCard({required this.opening, required this.labels});

  final OpeningSummary opening;

  /// Why it is on the overview: most played, best, worst.
  final Set<OpeningHighlight> labels;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final games = opening.games;
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // That opening on the openings page, open, with its training.
        onTap: () => context.go(
          AppRoutes.learnOpeningOf(white: opening.white, name: opening.name),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final label in OpeningHighlight.values)
                    if (labels.contains(label)) _HighlightTag(label),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              OpeningHeader(
                name: opening.name,
                white: opening.white,
                fen: ref.watch(openingPositionProvider(opening.name))?.fen,
                eco: opening.ecoRange,
                // No colour sections here, unlike the openings page.
                gamesText: l10n.overviewOpeningGames(
                  games,
                  opening.white ? 'white' : 'black',
                ),
                accuracy: opening.accuracy,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.openingsRecord(
                  opening.wins,
                  opening.draws,
                  opening.losses,
                ),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.xs),
              ResultBar(
                wins: opening.wins,
                draws: opening.draws,
                losses: opening.losses,
                showRates: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightTag extends StatelessWidget {
  const _HighlightTag(this.highlight);

  final OpeningHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final (text, color, icon) = switch (highlight) {
      OpeningHighlight.mostPlayed => (
        l10n.overviewOpeningMostPlayed,
        theme.colorScheme.primary,
        CupertinoIcons.chart_bar_fill,
      ),
      OpeningHighlight.best => (
        l10n.overviewOpeningBest,
        colors.success,
        CupertinoIcons.arrow_up_circle_fill,
      ),
      OpeningHighlight.worst => (
        l10n.overviewOpeningWorst,
        theme.colorScheme.error,
        CupertinoIcons.arrow_down_circle_fill,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs + 2,
          vertical: 3,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
