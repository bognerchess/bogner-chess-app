// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_emblem.dart';
import 'package:bogner_chess/core/rewards/lane_names.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// One lane explained: its emblem and level, what it shows, how to earn
/// points, and how far the next level is.
Future<void> showLaneSheet(BuildContext context, LaneLevel lane) =>
    showModalBottomSheet<void>(
      context: context,
      // Above the tab bar, not under it.
      useRootNavigator: true,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => LaneSheet(lane: lane),
    );

class LaneSheet extends StatelessWidget {
  const LaneSheet({required this.lane, super.key});

  final LaneLevel lane;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final (meaning, how) = switch (lane.lane) {
      RewardLane.strength => (
        l10n.rewardsLaneStrengthMeaning,
        l10n.rewardsLaneStrengthHow,
      ),
      RewardLane.vision => (
        l10n.rewardsLaneVisionMeaning,
        l10n.rewardsLaneVisionHow,
      ),
      RewardLane.knowledge => (
        l10n.rewardsLaneKnowledgeMeaning,
        l10n.rewardsLaneKnowledgeHow,
      ),
      RewardLane.precision => (
        l10n.rewardsLanePrecisionMeaning,
        l10n.rewardsLanePrecisionHow,
      ),
      RewardLane.wisdom => (
        l10n.rewardsLaneWisdomMeaning,
        l10n.rewardsLaneWisdomHow,
      ),
      RewardLane.battle => (
        l10n.rewardsLaneBattleMeaning,
        l10n.rewardsLaneBattleHow,
      ),
      RewardLane.discipline => (
        l10n.rewardsLaneDisciplineMeaning,
        l10n.rewardsLaneDisciplineHow,
      ),
      // A lane of a newer server: only what it sent.
      RewardLane.unknown => (null, null),
    };
    final status = switch (lane) {
      LaneLevel(lane: RewardLane.discipline) => l10n.rewardsDisciplineDays(
        lane.level,
      ),
      LaneLevel(level: >= 99) => l10n.rewardsTopLevel(lane.points),
      _ => l10n.rewardsToNext(lane.nextLevelAt - lane.points, lane.level + 1),
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Column(
          children: [
            LaneEmblem(lane: lane, size: 120),
            const SizedBox(height: AppSpacing.sm),
            Text(lane.nameIn(context.l10n), style: AppText.serif(context, 26)),
            Text(
              l10n.rewardsLevel(lane.level),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: lane.progress,
                minHeight: 6,
                color: AppColors.of(context).eyebrow,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              status,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
            if (meaning != null && how != null) ...[
              const SizedBox(height: AppSpacing.lg),
              _Paragraph(title: l10n.rewardsMeasuresTitle, text: meaning),
              const SizedBox(height: AppSpacing.md),
              _Paragraph(title: l10n.rewardsHowTitle, text: how),
            ],
          ],
        ),
      ),
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: AppText.eyebrow(context)),
        const SizedBox(height: AppSpacing.xs),
        Text(text, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}
