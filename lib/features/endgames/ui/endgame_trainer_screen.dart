// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/endgame_drills_api.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_thumbnail.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session_view.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/trainer_panel.dart';
import 'package:bogner_chess/features/endgames/domain/endgame_drill_session.dart';
import 'package:bogner_chess/features/endgames/ui/endgame_lessons.dart';
import 'package:bogner_chess/features/endgames/ui/endgames_screen.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the trainer screens.
abstract final class EndgameTrainerIds {
  static const String entry = 'endgame-trainer-entry';
  static String topic(String topic) => 'endgame-trainer-topic-$topic';
  static String drill(String key) => 'endgame-trainer-drill-$key';
  static const String puzzles = 'endgame-trainer-puzzles';
}

/// The side to move in [fen]: the student in a drill.
Side sideOf(String fen) => fen.split(' ')[1] == 'b' ? Side.black : Side.white;

String goalText(AppLocalizations l10n, EndgameGoal goal, int holdMoves) =>
    switch (goal) {
      EndgameGoal.mate => l10n.endgameGoalMate,
      EndgameGoal.win => l10n.endgameGoalWin,
      EndgameGoal.draw => l10n.endgameGoalDraw(holdMoves),
    };

/// Waits for the trainer and builds [builder] with it.
class _TrainerData extends ConsumerWidget {
  const _TrainerData({required this.builder});

  final Widget Function(BuildContext context, EndgameTrainer trainer) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(endgameTrainerProvider)) {
        // Value first: a reload (after every drill) keeps the page instead
        // of a spinner.
        AsyncValue(:final value?) => builder(context, value),
        AsyncError() => ErrorRetry(
          onRetry: () => ref.invalidate(endgameTrainerProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
}

/// Every topic of the trainer in teaching order: drills due and tactics.
class EndgameTrainerScreen extends StatelessWidget {
  const EndgameTrainerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      title: l10n.endgameTrainerTitle,
      body: _TrainerData(
        builder: (context, trainer) => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          children: [
            for (final topic in trainer.topics) ...[
              _TopicTile(topic: topic),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class _TopicTile extends ConsumerWidget {
  const _TopicTile({required this.topic});

  final EndgameDrillTopic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final first = topic.drills.firstOrNull;
    final details = [
      if (topic.drills.isNotEmpty)
        l10n.endgameTrainerPositions(topic.drills.length),
      if (topic.puzzleTheme != null) l10n.endgameTrainerTactics,
    ].join(' · ');
    return Semantics(
      identifier: EndgameTrainerIds.topic(topic.topic),
      child: Material(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            await context.push(AppRoutes.learnEndgameTopicOf(topic.topic));
            ref.invalidate(endgameTrainerProvider);
          },
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                if (first != null) ...[
                  BoardThumbnail(
                    fen: first.fen,
                    size: 56,
                    orientation: sideOf(first.fen),
                    theme: ref.watch(boardThemeProvider),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ] else ...[
                  Icon(CupertinoIcons.scope, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        endgameTopicName(l10n, topic.topic),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (topic.due > 0)
                  TrainerTag(l10n.endgameTrainerDue(topic.due)),
                const SizedBox(width: AppSpacing.xs),
                const Icon(CupertinoIcons.chevron_forward, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One topic: the idea in a sentence, its drill positions and its tactics.
class EndgameTopicScreen extends StatelessWidget {
  const EndgameTopicScreen({required this.topic, super.key});

  final String topic;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      title: endgameTopicName(l10n, topic),
      body: _TrainerData(
        builder: (context, trainer) {
          final found = trainer.topics
              .where((t) => t.topic == topic)
              .firstOrNull;
          return _Topic(
            topic: topic,
            drills: found?.drills ?? const [],
            puzzles: found?.puzzleTheme != null,
            holdMoves: trainer.holdMoves,
          );
        },
      ),
    );
  }
}

class _Topic extends ConsumerWidget {
  const _Topic({
    required this.topic,
    required this.drills,
    required this.puzzles,
    required this.holdMoves,
  });

  final String topic;
  final List<EndgameDrill> drills;
  final bool puzzles;
  final int holdMoves;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final tip = endgameTopicTip(l10n, topic);
    final lesson = endgameLesson(l10n, topic);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      children: [
        if (tip != null) ...[
          Text(l10n.endgameTrainerIdea, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(tip, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (lesson != null) ...[
          _Lesson(lesson: lesson),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (drills.isNotEmpty) ...[
          Text(l10n.endgameTrainerPlayOut, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final drill in drills) ...[
            Semantics(
              identifier: EndgameTrainerIds.drill(drill.key),
              child: Material(
                color: AppColors.of(context).groupCard,
                borderRadius: BorderRadius.circular(AppRadii.md),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () async {
                    await context.push(
                      AppRoutes.learnEndgameDrillOf(
                        topic: topic,
                        drill: drill.key,
                      ),
                    );
                    ref.invalidate(endgameTrainerProvider);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        BoardThumbnail(
                          fen: drill.fen,
                          size: 72,
                          orientation: sideOf(drill.fen),
                          theme: ref.watch(boardThemeProvider),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                goalText(l10n, drill.goal, holdMoves),
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                drill.box == null
                                    ? l10n.endgameDrillNew
                                    : drill.isDue || drill.dueAt == null
                                    ? l10n.endgameDrillDueNow
                                    : l10n.endgameDrillAgain(
                                        whenText(l10n, drill.dueAt!),
                                      ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(CupertinoIcons.chevron_forward, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
        ],
        if (puzzles)
          TrainerPanel(
            identifier: EndgameTrainerIds.puzzles,
            icon: CupertinoIcons.scope,
            title: l10n.endgameTrainerPuzzles,
            subtitle: endgameTopicName(l10n, topic),
            onTap: () => context.push(AppRoutes.learnEndgamePuzzlesOf(topic)),
          ),
      ],
    );
  }
}

/// The method in numbered steps, the typical mistake, and the example.
class _Lesson extends ConsumerWidget {
  const _Lesson({required this.lesson});

  final EndgameLesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fen = lesson.exampleFen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.endgameLessonStepsTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        for (final (i, step) in lesson.steps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Text(
                    '${i + 1}.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                Expanded(child: Text(step, style: theme.textTheme.bodyLarge)),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.endgameLessonMistakeTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(lesson.mistake, style: theme.textTheme.bodyLarge),
        if (fen != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.endgameLessonExampleTitle,
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: BoardThumbnail(
              fen: fen,
              size: 240,
              orientation: sideOf(fen),
              theme: ref.watch(boardThemeProvider),
            ),
          ),
          if (lesson.exampleCaption case final caption?) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(caption, style: theme.textTheme.bodyLarge),
          ],
        ],
      ],
    );
  }
}

/// The tactics puzzles of one endgame [topic].
class EndgamePuzzlesScreen extends StatelessWidget {
  const EndgamePuzzlesScreen({required this.topic, super.key});

  final String topic;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = endgameTopicName(l10n, topic);
    return AppScaffold(
      title: l10n.endgameTrainerPuzzles,
      body: PuzzleSessionView(
        source: EndgamePuzzleSource(topic),
        header: (_) => name,
        emptyMessage: l10n.endgamePuzzlesEmpty,
      ),
    );
  }
}
