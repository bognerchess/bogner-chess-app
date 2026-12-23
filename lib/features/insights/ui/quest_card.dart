// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_names.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/confetti.dart';
import 'package:bogner_chess/features/endgames/domain/endgame_drill_session.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Identifiers for UI tests.
abstract final class QuestCardIds {
  static const String placeholder = 'quest-card-placeholder';
  static const String card = 'overview-quests';
  static String quest(int index) => 'overview-quest-$index';
  static const String bonus = 'overview-quests-bonus';
}

/// The day's three quests from the server, next to the training card. Each
/// row opens the trainer the quest counts; the progress is reloaded when the
/// student comes back to the app or from the trainer.
class QuestCard extends ConsumerStatefulWidget {
  const QuestCard({super.key});

  @override
  ConsumerState<QuestCard> createState() => _QuestCardState();
}

class _QuestCardState extends ConsumerState<QuestCard>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  /// The day the confetti went off for, so a reload does not repeat it.
  String? _celebrated;

  /// Confetti once the last quest of the day is done here: a finished
  /// answer that says all done, after one of the same day that did not.
  void _onQuests(
    AsyncValue<DailyQuests>? previous,
    AsyncValue<DailyQuests> next,
  ) {
    if (next is! AsyncData<DailyQuests> || next.isLoading) return;
    final before = previous?.value;
    final now = next.value;
    if (now.allDone &&
        before != null &&
        !before.allDone &&
        before.date == now.date &&
        _celebrated != now.date) {
      _celebrated = now.date;
      showConfetti(context);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back in the app: the day may have turned, or a game was played elsewhere.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(dailyQuestsProvider);
    }
  }

  String get _language => Localizations.localeOf(context).languageCode;

  Future<void> _open(DailyQuest quest) async {
    final subject = quest.subject;
    switch (quest.kind) {
      case DailyQuestKind.botGame:
        // Another tab: the progress reloads when the app or the tab comes back.
        context.go(AppRoutes.newBots);
        return;
      case DailyQuestKind.unknown:
        return;
      default:
    }
    final route = switch (quest.kind) {
      DailyQuestKind.exercises => AppRoutes.learnExercises,
      DailyQuestKind.patternExercises when subject != null =>
        AppRoutes.learnExercisesOf(MistakePattern.of(subject)),
      DailyQuestKind.patternExercises => AppRoutes.learnExercises,
      DailyQuestKind.openings => _openingRoute(subject),
      DailyQuestKind.endgameDrill => await _drillRoute(subject),
      DailyQuestKind.tactics => AppRoutes.learnTacticsPlayOf(adaptive: true),
      DailyQuestKind.tacticsRated => AppRoutes.learnTacticsPlayOf(
        minRating: int.tryParse(subject ?? ''),
      ),
      DailyQuestKind.gameReview when subject != null => AppRoutes.gameReview(
        subject,
      ),
      DailyQuestKind.gameReview => AppRoutes.games,
      DailyQuestKind.botGame || DailyQuestKind.unknown => null,
    };
    if (route == null || !mounted) return;
    await context.push(route);
    if (mounted) ref.invalidate(dailyQuestsProvider);
  }

  /// "white:Italian Game" opens that family; without one, the colour with
  /// moves due (White when neither is loaded).
  String _openingRoute(String? subject) {
    if (subject != null && subject.contains(':')) {
      final colon = subject.indexOf(':');
      return AppRoutes.learnOpeningTrainerOf(
        white: subject.substring(0, colon) != 'black',
        family: subject.substring(colon + 1),
      );
    }
    final status = ref.read(openingTrainingStatusProvider).value;
    final blackDue = (status?[false]?.due ?? 0) > 0;
    final whiteDue = (status?[true]?.due ?? 0) > 0;
    return AppRoutes.learnOpeningTrainerOf(white: whiteDue || !blackDue);
  }

  /// The drill in its topic; the trainer's overview when it is not found.
  Future<String> _drillRoute(String? drill) async {
    if (drill == null) return AppRoutes.learnEndgameTrainer;
    try {
      final trainer = await ref.read(endgameTrainerProvider.future);
      for (final topic in trainer.topics) {
        if (topic.drills.any((d) => d.key == drill)) {
          return AppRoutes.learnEndgameDrillOf(
            topic: topic.topic,
            drill: drill,
          );
        }
      }
    } on Object {
      // Falls back to the trainer's overview.
    }
    return AppRoutes.learnEndgameTrainer;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(dailyQuestsProvider(_language), _onQuests);
    final state = ref.watch(dailyQuestsProvider(_language));
    final quests = state.value;
    // While the first answer loads, a card of the same shape holds the place,
    // so the cards below do not jump when the quests come in.
    if (quests == null && state.isLoading) return const _QuestCardPlaceholder();
    // Nothing on an error or without quests: the training card above stays
    // the way in, and the quests are a bonus on top.
    if (quests == null || quests.quests.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final done = quests.quests.where((q) => q.done).length;
    // The gap below comes with the card, so a hidden card leaves none.
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        identifier: QuestCardIds.card,
        container: true,
        child: Material(
          color: AppColors.of(context).groupCard,
          borderRadius: BorderRadius.circular(AppRadii.md),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.questsTitle,
                        style: AppText.serif(context, 22),
                      ),
                    ),
                    Text(
                      l10n.questsCount(done, quests.quests.length),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: quests.allDone
                            ? AppColors.of(context).success
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (quests.allDone) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.questsAllDone,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.of(context).success,
                    ),
                  ),
                ],
                if (_bonusText(l10n, quests) case final bonus?) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Semantics(
                    identifier: QuestCardIds.bonus,
                    child: Row(
                      children: [
                        Icon(
                          quests.allDone
                              ? CupertinoIcons.gift_fill
                              : CupertinoIcons.gift,
                          size: 18,
                          color: quests.allDone
                              ? AppColors.of(context).success
                              : AppColors.of(context).eyebrow,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            quests.allDone
                                ? l10n.questsBonusEarned(bonus)
                                : l10n.questsBonus(bonus),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: quests.allDone
                                  ? AppColors.of(context).success
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                for (final (i, quest) in quests.quests.indexed)
                  _QuestRow(
                    identifier: QuestCardIds.quest(i),
                    quest: quest,
                    onTap: () => unawaited(_open(quest)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on _QuestCardState {
  /// "+10 Strength · +5 Battle": the day's bonus by lane, in the app's
  /// language; null without a bonus.
  String? _bonusText(AppLocalizations l10n, DailyQuests quests) {
    if (quests.bonusPoints <= 0 || quests.bonusLanes.isEmpty) return null;
    final points = <RewardLane, int>{};
    for (final lane in quests.bonusLanes) {
      if (lane == RewardLane.unknown) continue;
      points[lane] = (points[lane] ?? 0) + quests.bonusPoints;
    }
    if (points.isEmpty) return null;
    return [
      for (final MapEntry(key: lane, value: value) in points.entries)
        '+$value ${laneNameOf(l10n, lane)}',
    ].join(' · ');
  }
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({
    required this.identifier,
    required this.quest,
    required this.onTap,
  });

  final String identifier;
  final DailyQuest quest;
  final VoidCallback onTap;

  static IconData _icon(DailyQuestKind kind) => switch (kind) {
    DailyQuestKind.exercises ||
    DailyQuestKind.patternExercises => CupertinoIcons.scope,
    DailyQuestKind.openings => CupertinoIcons.book_fill,
    DailyQuestKind.endgameDrill => CupertinoIcons.flag_fill,
    DailyQuestKind.tactics ||
    DailyQuestKind.tacticsRated => CupertinoIcons.bolt_fill,
    DailyQuestKind.gameReview => CupertinoIcons.doc_text_search,
    DailyQuestKind.botGame => CupertinoIcons.person_crop_square_fill,
    DailyQuestKind.unknown => CupertinoIcons.star_fill,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final success = AppColors.of(context).success;
    final ratio = quest.target == 0 ? 0.0 : quest.progress / quest.target;
    return Semantics(
      identifier: identifier,
      button: true,
      child: InkWell(
        onTap: quest.done ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: quest.done
                      ? success
                      : scheme.primary.withValues(alpha: 0.12),
                ),
                child: Icon(
                  quest.done ? CupertinoIcons.checkmark_alt : _icon(quest.kind),
                  size: 18,
                  color: quest.done ? scheme.surface : scheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            quest.goal,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: quest.done
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${quest.progress}/${quest.target}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: quest.done
                                ? success
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (quest.reason.isNotEmpty)
                      Text(
                        quest.reason,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: ratio.clamp(0, 1),
                        minHeight: 4,
                        backgroundColor: scheme.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                        color: quest.done ? success : scheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!quest.done) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  CupertinoIcons.chevron_right,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The quest card's frame while the quests load: the title and three rows of
/// the height a quest row has, without text.
class _QuestCardPlaceholder extends StatelessWidget {
  const _QuestCardPlaceholder();

  /// A quest row: the icon circle, its padding and two lines.
  static const double rowHeight = 64;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shade = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: shade,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        identifier: QuestCardIds.placeholder,
        container: true,
        child: Material(
          color: AppColors.of(context).groupCard,
          borderRadius: BorderRadius.circular(AppRadii.md),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.questsTitle, style: AppText.serif(context, 22)),
                const SizedBox(height: AppSpacing.xs),
                for (var i = 0; i < 3; i++)
                  SizedBox(
                    height: rowHeight,
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: shade,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bar(180, 14),
                              const SizedBox(height: AppSpacing.xs),
                              bar(120, 10),
                            ],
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
