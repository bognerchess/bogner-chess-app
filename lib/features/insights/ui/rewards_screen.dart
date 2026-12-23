// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_emblem.dart';
import 'package:bogner_chess/core/rewards/lane_names.dart';
import 'package:bogner_chess/core/rewards/lane_sheet.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/insights/ui/achievements_screen.dart';
import 'package:bogner_chess/features/insights/ui/lane_radar.dart';
import 'package:bogner_chess/features/insights/ui/rewards_share.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String _language(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// The student's seven lanes and milestones: a radar over the levels (the
/// dent shows which lane is behind), a card per lane with its emblem and the
/// level towards the next one, then the milestones, earned ones dated and
/// newest first, open ones with progress. All words except the frame come
/// from the server, so a new milestone needs no app release.
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = rewardsProvider(_language(context));
    final Widget body = switch (ref.watch(provider)) {
      // Value first: a reload keeps the page instead of a spinner.
      AsyncValue(:final value?) => _Rewards(overview: value),
      AsyncError() => ErrorRetry(onRetry: () => ref.invalidate(provider)),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(
      title: l10n.rewardsTitle,
      actions: [
        IconButton(
          tooltip: l10n.rewardsInfoButton,
          icon: const Icon(CupertinoIcons.info_circle),
          onPressed: () => showInfoDialog(
            context,
            title: l10n.rewardsInfoTitle,
            message: l10n.rewardsInfoMessage,
            close: l10n.rewardsInfoClose,
          ),
        ),
      ],
      body: body,
    );
  }
}

/// The badges the new-badges sheet has shown since the app started.
final shownAchievementsProvider = Provider<Set<String>>((_) => <String>{});

/// New badges waiting for the Overview to be in front again.
final pendingAchievementsProvider =
    NotifierProvider<PendingAchievements, List<Achievement>>(
      PendingAchievements.new,
    );

class PendingAchievements extends Notifier<List<Achievement>> {
  @override
  List<Achievement> build() => const [];

  void add(List<Achievement> fresh) => state = [...state, ...fresh];

  /// The waiting badges, and none left.
  List<Achievement> take() {
    final all = state;
    state = const [];
    return all;
  }
}

/// The streak and the earned badges in the Overview's top bar; opens the
/// rewards page. Just the medal while they load or fail. Badges earned since
/// the last look show in one sheet, once the Overview is in front: not on top
/// of a puzzle being solved.
class RewardsButton extends ConsumerWidget {
  const RewardsButton({super.key});

  static const _flame = Color(0xFFE5732C);
  static const _gold = Color(0xFFD4A84F);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final provider = rewardsProvider(_language(context));
    ref.listen(provider, (_, next) {
      // The server marks a badge new once, in the response that first
      // shows it. Only that response counts: while the rewards reload, the
      // state still carries the previous one, new flags and all. And a badge
      // already shown in this run is not shown again.
      if (next is! AsyncData<RewardsOverview> || next.isLoading) return;
      final shown = ref.read(shownAchievementsProvider);
      final fresh = [
        for (final a in next.value.achievements)
          if (a.isNew && a.earned && shown.add(a.id)) a,
      ];
      if (fresh.isNotEmpty) {
        ref.read(pendingAchievementsProvider.notifier).add(fresh);
      }
    });
    // Rebuilt when a screen on top closes: ModalRoute.of depends on it.
    final inFront = ModalRoute.of(context)?.isCurrent ?? true;
    if (inFront && ref.watch(pendingAchievementsProvider).isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final fresh = ref.read(pendingAchievementsProvider.notifier).take();
        if (fresh.isNotEmpty) {
          unawaited(showNewAchievementsSheet(context, fresh));
        }
      });
    }
    final overview = ref.watch(provider).value;
    void open() => context.push(AppRoutes.rewards);
    if (overview == null) {
      return IconButton(
        tooltip: l10n.rewardsTitle,
        icon: const Icon(CupertinoIcons.rosette),
        onPressed: open,
      );
    }
    final earned = overview.achievements.where((a) => a.earned).length;
    final active = overview.streakDays > 0;
    final text = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Semantics(
        button: true,
        label: l10n.rewardsButton(overview.streakDays, earned),
        excludeSemantics: true,
        child: Material(
          color: theme.colorScheme.surfaceContainerHighest,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 4,
                vertical: AppSpacing.xs + 2,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    CupertinoIcons.flame_fill,
                    size: 18,
                    color: active ? _flame : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 3),
                  Text('${overview.streakDays}', style: text),
                  const SizedBox(width: AppSpacing.sm + 2),
                  const Icon(CupertinoIcons.rosette, size: 18, color: _gold),
                  const SizedBox(width: 3),
                  Text('$earned', style: text),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Rewards extends StatelessWidget {
  const _Rewards({required this.overview});

  final RewardsOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final earned = [
      for (final b in overview.badges)
        if (b.earned) b,
    ]..sort((a, b) => b.earnedAt!.compareTo(a.earnedAt!));
    final open = [
      for (final b in overview.badges)
        if (!b.earned) b,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xl,
      ),
      children: [
        if (overview.levels.isNotEmpty) ...[
          _Section(l10n.rewardsBalanceTitle),
          _RadarCard(levels: overview.levels),
          const SizedBox(height: AppSpacing.lg),
          _Section(l10n.rewardsLanesTitle),
          for (final lane in overview.levels) ...[
            _LaneCard(lane: lane),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
        if (overview.achievements.isNotEmpty) ...[
          _Section(l10n.achievementsTitle),
          AchievementsCard(achievements: overview.achievements),
          const SizedBox(height: AppSpacing.lg),
        ],
        _Section(l10n.rewardsEarnedTitle),
        if (earned.isEmpty)
          _Card(
            child: Text(
              l10n.rewardsNoneEarned,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          _Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, badge) in earned.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  _MilestoneRow(badge: badge),
                ],
              ],
            ),
          ),
        if (open.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          _Section(l10n.rewardsOpenTitle),
          _Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, badge) in open.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  _MilestoneRow(badge: badge),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The radar in its card, with a button that opens the share card.
class _RadarCard extends StatelessWidget {
  const _RadarCard({required this.levels});

  final List<LaneLevel> levels;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      _Card(child: LaneRadar(levels: levels)),
      Positioned(
        top: 0,
        right: 0,
        child: IconButton(
          tooltip: context.l10n.rewardsShareButton,
          icon: const Icon(CupertinoIcons.share),
          onPressed: () => showRewardsShareSheet(context, levels),
        ),
      ),
    ],
  );
}

/// One lane: its emblem with the level coin, the name, and how far to the
/// next level.
class _LaneCard extends StatelessWidget {
  const _LaneCard({required this.lane});

  final LaneLevel lane;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final detail = switch (lane) {
      LaneLevel(lane: RewardLane.discipline) => l10n.rewardsDisciplineDays(
        lane.level,
      ),
      LaneLevel(level: >= 99) => l10n.rewardsTopLevel(lane.points),
      _ => l10n.rewardsLevelPoints(lane.points, lane.nextLevelAt),
    };
    return Semantics(
      button: true,
      label: '${l10n.rewardsLaneA11y(lane.nameIn(l10n), lane.level)}, $detail',
      excludeSemantics: true,
      child: _Card(
        onTap: () => showLaneSheet(context, lane),
        child: Row(
          children: [
            LaneEmblem(lane: lane, size: 84),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lane.nameIn(l10n), style: AppText.serif(context, 20)),
                  const SizedBox(height: 2),
                  Text(
                    l10n.rewardsLevel(lane.level),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: lane.progress,
                      minHeight: 6,
                      color: AppColors.of(context).eyebrow,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A milestone as a line: what it is, and the date it was earned or how far
/// along it is. An open one tells what it takes on a tap.
class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({required this.badge});

  final BadgeProgress badge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final trailing = switch (badge.earnedAt) {
      final at? => DateFormat.yMMMd(l10n.localeName).format(at.toLocal()),
      null => l10n.rewardsProgress(badge.progress, badge.target),
    };
    final hint = badge.hint;
    return InkWell(
      onTap: badge.earned || hint == null
          ? null
          : () => showInfoDialog(
              context,
              title: badge.label,
              message: hint,
              close: l10n.rewardsInfoClose,
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        child: Row(
          children: [
            Icon(
              badge.earned
                  ? CupertinoIcons.checkmark_seal_fill
                  : CupertinoIcons.circle,
              size: 20,
              color: badge.earned ? AppColors.of(context).eyebrow : muted,
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Text(
                badge.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: badge.isNew ? FontWeight.w700 : null,
                ),
              ),
            ),
            if (badge.isNew) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.of(context).eyebrow,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                ),
                child: Text(
                  l10n.rewardsNew,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.surface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Text(
              trailing,
              style: theme.textTheme.bodySmall?.copyWith(
                color: muted,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
    child: Text(title.toUpperCase(), style: AppText.eyebrow(context)),
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.of(context).groupCard,
    borderRadius: BorderRadius.circular(AppRadii.md),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}
