// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:bogner_chess/features/insights/ui/mistake_texts.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Tiles two to a row, each row as tall as its tallest tile.
class MistakeGrid extends StatelessWidget {
  const MistakeGrid({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < tiles.length; i += 2) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: i + 1 < tiles.length
                    ? tiles[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

/// One kind of mistake: how often, its name and status, and its part of
/// the win chance given away. The tip and the details are behind the (i).
class MistakeTile extends StatelessWidget {
  const MistakeTile({
    super.key,
    required this.pattern,
    required this.share,
    this.progress,
    this.recentGames = 0,
    this.onTap,
  });

  final MistakePatternSummary pattern;

  /// Its part of the win chance the shown mistakes gave away, 0 to 1.
  final double share;

  /// Its status, when known.
  final PatternProgress? progress;

  /// How many games "now" covers.
  final int recentGames;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final status = progress?.status;
    final name = patternName(l10n, pattern.pattern);
    return Material(
      color: colors.groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${pattern.count}',
                      style: AppText.serif(context, 34).copyWith(
                        color: status == PatternStatus.fixed
                            ? colors.success
                            : null,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.insightsInfoButton(name),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      CupertinoIcons.info_circle,
                      size: 20,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () => showMistakeInfo(
                      context,
                      pattern: pattern,
                      progress: progress,
                      recentGames: recentGames,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: Text(name, style: theme.textTheme.titleSmall),
              ),
              if (statusLabel(l10n, status) case final label?) ...[
                const SizedBox(height: AppSpacing.xs),
                StatusChip(label: label, status: status!),
              ],
              const Spacer(),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: share.clamp(0, 1),
                    minHeight: 4,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The tip of a kind of mistake and its numbers, in a dialog.
Future<void> showMistakeInfo(
  BuildContext context, {
  required MistakePatternSummary pattern,
  PatternProgress? progress,
  int recentGames = 0,
}) {
  final l10n = context.l10n;
  final facts = [
    l10n.insightsPatternCount(pattern.count, pattern.games),
    if (progress != null)
      progress.status == PatternStatus.fixed
          ? l10n.insightsFixedBeforeAfter(
              perGameText(l10n, progress.before.perGame),
              perGameText(l10n, progress.after.perGame),
              progress.after.games,
            )
          : l10n.insightsPatternRecent(progress.recentMistakes, recentGames),
    if (progress != null &&
        progress.exercises > 0 &&
        progress.status != PatternStatus.fixed)
      l10n.insightsPatternExercises(progress.practised, progress.exercises),
    if (pattern.peersFound > 0) l10n.insightsPeersFound(pattern.peersFound),
  ];
  return showInfoDialog(
    context,
    title: patternName(l10n, pattern.pattern),
    message: '${patternTip(l10n, pattern.pattern)}\n\n${facts.join('\n')}',
    close: l10n.insightsInfoClose,
  );
}

/// The chip under a pattern's name; null for a pattern only detected.
String? statusLabel(AppLocalizations l10n, PatternStatus? status) =>
    switch (status) {
      PatternStatus.inTraining => l10n.insightsStatusInTraining,
      PatternStatus.trained => l10n.insightsStatusTrained,
      PatternStatus.fixed => l10n.insightsFixedSection,
      PatternStatus.relapse => l10n.insightsStatusRelapse,
      _ => null,
    };

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.status});

  final String label;
  final PatternStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final color = switch (status) {
      PatternStatus.fixed || PatternStatus.trained => colors.success,
      PatternStatus.relapse => colors.warning,
      _ => theme.colorScheme.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}
