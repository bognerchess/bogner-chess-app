// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/features/tactics/domain/tactics_providers.dart';
import 'package:bogner_chess/features/tactics/domain/tactics_themes.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The tactics trainer's start: adaptive puzzles or a rating range, then
/// random puzzles of every theme, or the themes the student picks.
class TacticsScreen extends ConsumerStatefulWidget {
  const TacticsScreen({super.key});

  /// The multiple-choice card.
  static const String streakId = 'tactics-streak';
  static const String rushId = 'tactics-rush';
  static const String blindId = 'tactics-blind';
  static const Key choiceKey = Key('tactics-choice');

  @override
  ConsumerState<TacticsScreen> createState() => _TacticsScreenState();
}

class _TacticsScreenState extends ConsumerState<TacticsScreen> {
  var _range = RangeValues(
    tacticsDefaultMin.toDouble(),
    tacticsDefaultMax.toDouble(),
  );
  final _themes = <String>{};

  bool get _adaptive => ref.read(tacticsAdaptiveProvider);

  Future<void> _start(List<String> themes) async {
    await context.push(
      AppRoutes.learnTacticsPlayOf(
        themes: themes,
        minRating: _range.start.round(),
        maxRating: _range.end.round(),
        adaptive: _adaptive,
      ),
    );
    // The session changed the rating, the streak and the time.
    if (mounted) {
      ref
        ..invalidate(tacticsStandingProvider)
        ..invalidate(dailyQuestsProvider);
    }
  }

  Future<void> _startChoice() async {
    await context.push(
      AppRoutes.learnTacticsPlayOf(
        minRating: _range.start.round(),
        maxRating: _range.end.round(),
        adaptive: _adaptive,
        choice: true,
      ),
    );
    if (mounted) {
      ref
        ..invalidate(tacticsStandingProvider)
        ..invalidate(dailyQuestsProvider);
    }
  }

  Future<void> _startRush() async {
    await context.push(AppRoutes.learnTacticsRush);
    if (mounted) {
      ref
        ..invalidate(tacticsStandingProvider)
        ..invalidate(dailyQuestsProvider);
    }
  }

  Future<void> _startStreak() async {
    await context.push(AppRoutes.learnTacticsStreak);
    if (mounted) {
      ref
        ..invalidate(tacticsStandingProvider)
        ..invalidate(dailyQuestsProvider);
    }
  }

  Future<void> _startBlind() async {
    await context.push(AppRoutes.learnTacticsBlind);
    if (mounted) {
      ref
        ..invalidate(tacticsStandingProvider)
        ..invalidate(dailyQuestsProvider);
    }
  }

  Future<void> _startVoice() async {
    await context.push(
      AppRoutes.learnTacticsVoiceOf(
        minRating: _range.start.round(),
        maxRating: _range.end.round(),
        adaptive: _adaptive,
      ),
    );
    if (mounted) {
      ref
        ..invalidate(tacticsStandingProvider)
        ..invalidate(dailyQuestsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final adaptive = ref.watch(tacticsAdaptiveProvider);
    return AppScaffold(
      title: l10n.tacticsTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        children: [
          const _Standing(),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            identifier: TacticsScreen.streakId,
            child: Material(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.md),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                leading: Icon(
                  CupertinoIcons.flame,
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  l10n.streakTitle,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(
                  [
                    l10n.streakCardSubtitle,
                    if (ref.watch(streakBestProvider).score case final best
                        when best > 0)
                      l10n.streakCardBest(best),
                  ].join('\n'),
                ),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
                onTap: () => unawaited(_startStreak()),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            identifier: TacticsScreen.rushId,
            child: Material(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.md),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                leading: Icon(
                  CupertinoIcons.timer,
                  color: theme.colorScheme.primary,
                ),
                title: Text(l10n.rushTitle, style: theme.textTheme.titleMedium),
                subtitle: Text(l10n.rushCardSubtitleDurations),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
                onTap: () => unawaited(_startRush()),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            identifier: TacticsScreen.blindId,
            child: Material(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.md),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                leading: Icon(
                  CupertinoIcons.eye_slash,
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  l10n.blindTitle,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(l10n.blindCardSubtitleModes),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
                onTap: () => unawaited(_startBlind()),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _Section(l10n.tacticsRatingTitle),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(l10n.tacticsModeAdaptive),
                ),
                ButtonSegment(value: false, label: Text(l10n.tacticsModeRange)),
              ],
              selected: {adaptive},
              onSelectionChanged: (s) => unawaited(
                ref
                    .read(tacticsAdaptiveProvider.notifier)
                    .set(adaptive: s.single),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (adaptive)
            Text(
              l10n.tacticsAdaptiveHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            Text(
              l10n.tacticsRatingRange(_range.start.round(), _range.end.round()),
              style: theme.textTheme.titleMedium,
            ),
            RangeSlider(
              values: _range,
              min: tacticsMinRating.toDouble(),
              max: tacticsMaxRating.toDouble(),
              divisions:
                  (tacticsMaxRating - tacticsMinRating) ~/ tacticsRatingStep,
              labels: RangeLabels(
                '${_range.start.round()}',
                '${_range.end.round()}',
              ),
              onChanged: (range) => setState(() => _range = range),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Material(
            color: AppColors.of(context).groupCard,
            borderRadius: BorderRadius.circular(AppRadii.md),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              leading: Icon(
                CupertinoIcons.shuffle,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                l10n.tacticsRandomTitle,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                adaptive
                    ? l10n.tacticsRandomSubtitleAdaptive
                    : l10n.tacticsRandomSubtitle,
              ),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
              onTap: () => unawaited(_start(const [])),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Material(
            color: AppColors.of(context).groupCard,
            borderRadius: BorderRadius.circular(AppRadii.md),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              leading: Icon(Icons.mic_none, color: theme.colorScheme.primary),
              title: Text(
                l10n.voiceTacticsTitle,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(l10n.voiceTacticsCardSubtitle),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
              onTap: () => unawaited(_startVoice()),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Material(
            key: TacticsScreen.choiceKey,
            color: AppColors.of(context).groupCard,
            borderRadius: BorderRadius.circular(AppRadii.md),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              leading: Icon(
                CupertinoIcons.list_bullet,
                color: theme.colorScheme.primary,
              ),
              title: Text(
                l10n.choiceTacticsTitle,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(l10n.choiceTacticsCardSubtitle),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
              onTap: () => unawaited(_startChoice()),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _Section(l10n.tacticsThemesTitle),
          for (final MapEntry(key: group, value: keys)
              in tacticsThemes.entries) ...[
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.xs,
              ),
              child: Text(switch (group) {
                TacticsThemeGroup.motifs => l10n.tacticsGroupMotifs,
                TacticsThemeGroup.mates => l10n.tacticsGroupMates,
                TacticsThemeGroup.phases => l10n.tacticsGroupPhases,
              }, style: theme.textTheme.labelLarge),
            ),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final key in keys)
                  FilterChip(
                    label: Text(l10n.tacticsTheme(key)),
                    selected: _themes.contains(key),
                    onSelected: (on) => setState(
                      () => on ? _themes.add(key) : _themes.remove(key),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _themes.isEmpty
                ? null
                : () => unawaited(_start([..._themes])),
            child: Text(l10n.tacticsStart(_themes.length)),
          ),
        ],
      ),
    );
  }
}

/// The rating, streak and record, the time with puzzles, and the way to
/// the solved ones.
class _Standing extends ConsumerWidget {
  const _Standing();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final standing = ref.watch(tacticsStandingProvider).value;
    String time(Duration d) =>
        l10n.tacticsDuration(d.inHours, d.inMinutes.remainder(60));
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tacticsStandingTitle.toUpperCase(),
                  style: AppText.eyebrow(context),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  standing == null
                      ? '…'
                      : l10n.tacticsStandingRating(standing.rating),
                  style: AppText.serif(context, 22),
                ),
                if (standing != null) ...[
                  Text(
                    l10n.tacticsStandingStreak(
                      standing.streak,
                      standing.bestStreak,
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                  Text(
                    l10n.tacticsStandingTime(time(standing.timeSpent)),
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ],
              ],
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
            ),
            leading: Icon(
              CupertinoIcons.checkmark_seal,
              color: theme.colorScheme.primary,
            ),
            title: Text(l10n.tacticsSolvedTitle),
            subtitle: Text(l10n.tacticsSolvedSubtitle),
            trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
            onTap: () => unawaited(context.push(AppRoutes.learnTacticsSolved)),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(title.toUpperCase(), style: AppText.eyebrow(context)),
  );
}
