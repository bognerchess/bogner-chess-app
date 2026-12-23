// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/insights/domain/exercise_session.dart';
import 'package:bogner_chess/features/insights/domain/training_status.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:bogner_chess/features/tactics/domain/tactics_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Identifiers for UI tests.
abstract final class TrainingCardIds {
  static const String start = 'overview-training-start';
  static const String exercises = 'overview-training-exercises';
  static const String openings = 'overview-training-openings';
  static const String tactics = 'overview-training-tactics';
  static const String tacticsStart = 'overview-training-tactics-start';
  static const String openingsStart = 'overview-training-openings-start';
  static const String botStart = 'overview-training-bot-start';
}

/// The top of the Overview: the training streak, what is due in the
/// exercises and the openings, the tactics standing, and
/// thing due and one button per kind of training: the student's mistakes,
/// tactics at their level, the openings, a bot game.
class TrainingCard extends ConsumerWidget {
  const TrainingCard({required this.scope, super.key});

  final GameScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final language = Localizations.localeOf(context).languageCode;
    final streak = ref.watch(rewardsProvider(language)).value?.streakDays;
    final exercisesState = ref.watch(exerciseProgressProvider(scope));
    final exercises = exercisesState.value;
    final openingsState = ref.watch(openingTrainingStatusProvider);
    final openings = openingsState.value ?? const {};
    // Which training is due is known only once all of it has answered: until
    // then no tile is filled, so the filled one does not jump.
    // A reload keeps the last answer, and with it the filled tile.
    bool answered(AsyncValue<Object?> state) =>
        state.hasValue || state.hasError;
    final settled = answered(exercisesState) && answered(openingsState);
    final openingsStatus = OpeningsStatus.of(openings.values);
    final tactics = ref.watch(tacticsStandingProvider).value;
    final next = nextTraining(exercises: exercises, openings: openings);

    String exercisesText() {
      if (exercises == null) return '…';
      if (exercises.due > 0) return l10n.overviewTrainingDue(exercises.due);
      if (exercises.fresh > 0) return l10n.overviewTrainingNew(exercises.fresh);
      return l10n.overviewTrainingNothingDue;
    }

    String openingsText() {
      if (openings.isEmpty) return '…';
      return openingsStatus.due > 0
          ? l10n.overviewTrainingMovesDue(openingsStatus.due)
          : l10n.overviewTrainingLearned(
              openingsStatus.learned,
              openingsStatus.total,
            );
    }

    void start(TrainingTarget target) => unawaited(
      context.push(switch (target) {
        ExercisesTarget() => AppRoutes.learnExercises,
        OpeningsTarget(:final white) => AppRoutes.learnOpeningTrainerOf(
          white: white,
        ),
      }),
    );

    String tacticsText() => tactics == null
        ? '…'
        : l10n.overviewTrainingTactics(tactics.rating, tactics.bestStreak);

    // Adaptive puzzles: they start at the student's rating.
    Future<void> startTactics() async {
      await context.push(AppRoutes.learnTacticsPlayOf(adaptive: true));
      if (context.mounted) {
        ref
          ..invalidate(tacticsStandingProvider)
          ..invalidate(dailyQuestsProvider);
      }
    }

    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  l10n.overviewTrainingTitle,
                  style: AppText.serif(context, 22),
                ),
                if (streak != null)
                  Text.rich(
                    TextSpan(
                      children: [
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            CupertinoIcons.flame_fill,
                            size: 18,
                            color: streak > 0
                                ? AppColors.of(context).warning
                                : muted,
                          ),
                        ),
                        TextSpan(
                          text: ' ${l10n.overviewTrainingStreak(streak)}',
                        ),
                      ],
                    ),
                    style: theme.textTheme.labelLarge,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const SizedBox(height: AppSpacing.sm),
            if (next == null && exercises != null && openings.isNotEmpty) ...[
              Text(
                l10n.overviewTrainingAllDone,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            // One button per kind of training; the one due now is filled.
            _ActionGrid(
              actions: [
                _Action(
                  identifier: TrainingCardIds.start,
                  icon: CupertinoIcons.scope,
                  label: l10n.overviewTrainingStartExercises,
                  status: exercisesText(),
                  primary: settled && next is ExercisesTarget,
                  onPressed: () => start(const ExercisesTarget()),
                ),
                _Action(
                  identifier: TrainingCardIds.tacticsStart,
                  icon: CupertinoIcons.bolt_fill,
                  label: l10n.overviewTrainingStartTactics,
                  status: tacticsText(),
                  primary: settled && next == null,
                  onPressed: () => unawaited(startTactics()),
                ),
                _Action(
                  identifier: TrainingCardIds.openingsStart,
                  icon: CupertinoIcons.book_fill,
                  label: l10n.overviewTrainingStartOpenings,
                  status: openingsText(),
                  primary: settled && next is OpeningsTarget,
                  onPressed: () => next is OpeningsTarget
                      ? start(next)
                      : unawaited(context.push(AppRoutes.learnOpenings)),
                ),
                _Action(
                  identifier: TrainingCardIds.botStart,
                  icon: CupertinoIcons.person_crop_square_fill,
                  label: l10n.overviewTrainingStartBot,
                  status: l10n.overviewTrainingBotStatus,
                  primary: false,
                  onPressed: () => context.go(AppRoutes.newBots),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Action {
  const _Action({
    required this.identifier,
    required this.icon,
    required this.label,
    required this.status,
    required this.primary,
    required this.onPressed,
  });

  final String identifier;
  final IconData icon;
  final String label;

  /// Where the student is with it, under the label.
  final String status;

  /// The one due now: filled, the others outlined.
  final bool primary;
  final VoidCallback onPressed;
}

/// The actions two a row, of equal width and height.
class _ActionGrid extends StatelessWidget {
  const _ActionGrid({required this.actions});

  final List<_Action> actions;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < actions.length; i += 2) ...[
        if (i > 0) const SizedBox(height: AppSpacing.xs),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _ActionTile(actions[i])),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: i + 1 < actions.length
                    ? _ActionTile(actions[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    ],
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(this.action);

  final _Action action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final primary = action.primary;
    final fg = primary ? scheme.onPrimary : scheme.onSurface;
    final accent = primary ? scheme.onPrimary : scheme.primary;
    return Semantics(
      identifier: action.identifier,
      button: true,
      selected: primary,
      child: Material(
        color: primary ? scheme.primary : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          side: primary
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: action.onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs + 2,
            ),
            child: Row(
              children: [
                Icon(action.icon, size: 18, color: accent),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        action.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(color: fg),
                      ),
                      Text(
                        action.status,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: primary
                              ? scheme.onPrimary.withValues(alpha: 0.85)
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
