// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/board_page.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_tally_row.dart';
import 'package:bogner_chess/core/rewards/lane_point_note.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/insights/domain/exercise_session.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:bogner_chess/features/insights/ui/mistake_texts.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the screen.
abstract final class ExerciseIds {
  static const String showSolution = 'exercise-show-solution';
  static const String next = 'exercise-next';
  static const String info = 'exercise-info';
  static const String analyse = 'exercise-analyse';
}

/// A round of positions from the student's own mistakes: find the better
/// move. [pattern] limits it to one kind of mistake.
class ExerciseScreen extends ConsumerWidget {
  const ExerciseScreen({this.pattern, super.key});

  final MistakePattern? pattern;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (
      scope: ref.watch(gameAccountsProvider).scope,
      pattern: pattern,
    );
    final state = ref.watch(exerciseSessionProvider(key));
    final session = ref.read(exerciseSessionProvider(key).notifier);
    final progress = ref.watch(exerciseProgressProvider(key.scope));
    final summary = progress.value;

    final Widget content;
    if (state.loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (state.error != null ||
        (state.puzzles.isEmpty && summary == null && progress.hasError)) {
      // The error before the "still loading" case below: offline, neither
      // the exercises nor the progress ever arrive.
      content = ErrorRetry(
        onRetry: () => ref
          ..invalidate(exerciseSessionProvider(key))
          ..invalidate(exerciseProgressProvider(key.scope)),
      );
    } else if (state.puzzles.isEmpty && summary == null) {
      content = const Center(child: CircularProgressIndicator());
    } else if (state.puzzles.isEmpty && (summary?.total ?? 0) == 0) {
      content = EmptyState(
        icon: CupertinoIcons.scope,
        title: l10n.exercisesEmptyTitle,
        message: l10n.exercisesEmptyMessage,
      );
    } else if (state.finished) {
      // Nothing due or new: the next ones come back later.
      final next = summary?.nextDueAt;
      content = EmptyState(
        icon: CupertinoIcons.checkmark_seal,
        title: l10n.exercisesDoneTitle,
        message: next == null
            ? l10n.exercisesDoneLater
            : l10n.exercisesDoneNext(whenText(l10n, next)),
      );
    } else {
      content = _Puzzle(state: state, session: session);
    }
    return AppScaffold(
      title: switch (pattern) {
        null => l10n.learnExercisesTitle,
        final pattern => patternName(l10n, pattern),
      },
      body: Column(
        children: [
          const GameScopeButton(),
          _Summary(scope: key.scope),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _Puzzle extends ConsumerWidget {
  const _Puzzle({required this.state, required this.session});

  final ExerciseState state;
  final ExerciseSession session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final puzzle = state.puzzle!;
    final exercise = puzzle.exercise;
    final status = state.status;
    final done =
        status == ExerciseStatus.solved ||
        status == ExerciseStatus.following ||
        status == ExerciseStatus.revealed;
    final position = state.position ?? puzzle.position;
    // In the engine's line after the solve: the student's move to find.
    final playingOn =
        status == ExerciseStatus.following &&
        (position.turn == Side.white) == exercise.white;
    final played = puzzle.position.parseSan(exercise.playedSan);

    final arrows = <BoardArrow>[
      if (status == ExerciseStatus.revealed) ...[
        ?BoardArrow.ofMove(puzzle.solution),
        if (played != null)
          ?BoardArrow.ofMove(played, style: BoardArrowStyle.danger),
      ],
      if (playingOn && state.lineMissed) ?BoardArrow.ofMove(state.line.first),
    ];
    final context_ = [
      if (exercise.opponentName case final name?) l10n.exercisesVs(name),
      if (exercise.playedDate case final date?)
        DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime()),
    ].join(' · ');
    final best = context.displaySan(exercise.bestSan);
    // The position of the exercise on the free board. Opening it before the
    // solution is found counts as giving up.
    final analyse = Semantics(
      identifier: ExerciseIds.analyse,
      child: TextButton.icon(
        icon: const Icon(CupertinoIcons.scope, size: 18),
        label: Text(l10n.exercisesAnalyse),
        onPressed: () {
          if (!done) session.reveal();
          unawaited(
            context.push(
              AppRoutes.analysisOf(
                puzzle.position.fen,
                exercise.white ? Side.white : Side.black,
              ),
            ),
          );
        },
      ),
    );

    final (String text, Color? color) = switch (status) {
      ExerciseStatus.solving => (
        l10n.exercisesPrompt(exercise.white ? 'white' : 'black'),
        null,
      ),
      ExerciseStatus.checking => (l10n.exercisesChecking, null),
      ExerciseStatus.wrong => (
        state.checkFailed ? l10n.exercisesCheckFailed : l10n.exercisesWrong,
        theme.colorScheme.error,
      ),
      ExerciseStatus.solved || ExerciseStatus.following => (
        switch (state.acceptedSan) {
          null => l10n.exercisesSolved(best),
          final san when state.weaker => l10n.exercisesGoodEnough(
            context.displaySan(san),
            best,
          ),
          final san => l10n.exercisesAlsoGood(context.displaySan(san), best),
        },
        AppColors.of(context).success,
      ),
      ExerciseStatus.revealed => (l10n.exercisesRevealed(best), null),
    };

    return BoardPage(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      above: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: exercise.due
              ? _Tag(l10n.exercisesTagRepeat)
              : _Tag(l10n.exercisesTagNew),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (context_.isNotEmpty)
          Text(
            context_,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        if (!state.tally.isEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          PuzzleTallyRow(
            tally: state.tally,
            showStrength: false,
            showPoints: true,
          ),
        ],
      ],
      board: BoardView(
        position: position,
        orientation: exercise.white ? Side.white : Side.black,
        interaction:
            playingOn ||
                status == ExerciseStatus.solving ||
                status == ExerciseStatus.wrong
            ? BoardInteraction.entry
            : BoardInteraction.readOnly,
        lastMove: state.lastMove,
        arrows: arrows,
        theme: ref.watch(boardThemeProvider),
        semanticsLabels: boardLabelsOf(l10n),
        onMove: session.play,
      ),
      below: [
        const SizedBox(height: AppSpacing.md),
        Text(text, style: theme.textTheme.titleMedium?.copyWith(color: color)),
        if (playingOn || state.lineDone) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            switch (state) {
              ExerciseState(lineDone: true) => l10n.exercisesLineDone,
              ExerciseState(lineMissed: true, :final line) =>
                l10n.exercisesLineMissed(
                  context.displaySan(position.makeSan(line.first).$2),
                ),
              _ => l10n.exercisesLinePrompt,
            },
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (done) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.exercisesPlayed(context.displaySan(exercise.playedSan)),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          if (state.comesBackAt case final at?)
            Text(
              l10n.exercisesComesBack(whenText(l10n, at)),
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          if ((state.rewardLane, state.rewardPoints) case (
            final lane?,
            final points?,
          ))
            LanePointNote(lane, points: points),
        ],
        const SizedBox(height: AppSpacing.md),
        if (done)
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              TextButton(
                onPressed: () => unawaited(
                  context.push(
                    AppRoutes.gameReviewAt(exercise.gameId, exercise.ply),
                  ),
                ),
                child: Text(l10n.exercisesOpenGame),
              ),
              analyse,
              Semantics(
                identifier: ExerciseIds.next,
                child: FilledButton(
                  onPressed: session.next,
                  child: Text(l10n.exercisesNext),
                ),
              ),
            ],
          )
        else if (state.attempts > 0)
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              analyse,
              Semantics(
                identifier: ExerciseIds.showSolution,
                child: OutlinedButton(
                  onPressed: session.reveal,
                  child: Text(l10n.exercisesShowSolution),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// "in an hour", "today at 19:34", "tomorrow at 9:00", "on Oct 30".
String whenText(AppLocalizations l10n, DateTime at, {DateTime? now}) {
  final local = at.toLocal();
  final current = now ?? DateTime.now();
  final until = local.difference(current);
  if (until.inMinutes < 3 * 60) {
    return l10n.exercisesWhenInHours(
      ((until.inMinutes + 59) ~/ 60).clamp(1, 3),
    );
  }
  final time = DateFormat.Hm(l10n.localeName).format(local);
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(local.year, local.month, local.day);
  return switch (day.difference(today).inDays) {
    0 => l10n.exercisesWhenToday(time),
    1 => l10n.exercisesWhenTomorrow(time),
    _ => l10n.exercisesWhenOn(DateFormat.MMMd(l10n.localeName).format(local)),
  };
}

/// "2 of 276 practised · 0 due", then today's count and, when nothing is
/// due, when the next one is; an info button explains the repetition.
class _Summary extends ConsumerWidget {
  const _Summary({required this.scope});

  final GameScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(exerciseProgressProvider(scope)).value;
    if (summary == null || summary.total == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final next = summary.nextDueAt;
    final second = [
      l10n.exercisesToday(summary.practisedToday),
      if (summary.due == 0 && next != null)
        l10n.exercisesNextDue(whenText(l10n, next)),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.page),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${l10n.exercisesSummary(summary.practised, summary.total, summary.due)}\n$second',
              style: style,
            ),
          ),
          Semantics(
            identifier: ExerciseIds.info,
            child: IconButton(
              tooltip: l10n.exercisesInfoLabel,
              icon: Icon(
                CupertinoIcons.info_circle,
                size: 20,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              onPressed: () => unawaited(
                showInfoDialog(
                  context,
                  title: l10n.exercisesInfoTitle,
                  message: l10n.exercisesInfoText,
                  close: l10n.exercisesInfoClose,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
