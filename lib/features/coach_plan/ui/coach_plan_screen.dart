// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/coach_plan/domain/coach_plan_controller.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the screen.
abstract final class CoachPlanIds {
  static const String write = 'coach-plan-write';
}

/// The coach's training plan for the games the app is scoped to: what the
/// games show, two or three things to work on with the practice that fits,
/// and one step for this week.
class CoachPlanScreen extends ConsumerWidget {
  const CoachPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scope = ref.watch(gameAccountsProvider).scope;
    final state = ref.watch(coachPlanProvider(scope));
    final games = ref
        .watch(mistakeSummaryProvider((scope: scope, pace: null)))
        .value
        ?.gamesAnalysed;
    void write() => unawaited(
      ref
          .read(coachPlanProvider(scope).notifier)
          .write(languageCode: Localizations.localeOf(context).languageCode),
    );

    final plan = state.plan;
    final Widget content;
    if (state.loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (plan == null && state.error != null && !state.writing) {
      content = state.error is ApiRejected
          ? _Empty(games: games, error: state.error, onWrite: write)
          : ErrorRetry(onRetry: () => ref.invalidate(coachPlanProvider(scope)));
    } else if (plan == null) {
      content = _Empty(
        games: games,
        writing: state.writing,
        error: state.error,
        onWrite: write,
      );
    } else {
      content = _Plan(
        plan: plan,
        newGames: gamesSincePlan(plan, games),
        writing: state.writing,
        error: state.error,
        onWrite: write,
      );
    }
    return AppScaffold(
      largeTitle: true,
      title: l10n.learnCoachTitle,
      body: Column(
        children: [
          const GameScopeButton(),
          Expanded(child: content),
        ],
      ),
    );
  }
}

String _errorText(AppLocalizations l10n, ApiError error) => switch (error) {
  ApiRejected(typename: 'RateLimitedError') => l10n.coachPlanRateLimited,
  ApiRejected(typename: 'AiConsentRequiredError') => l10n.coachChatNeedsConsent,
  ApiRejected(typename: 'EmailNotVerifiedError') => l10n.coachChatNeedsEmail,
  _ => l10n.coachPlanFailed,
};

class _Empty extends StatelessWidget {
  const _Empty({
    required this.games,
    required this.onWrite,
    this.writing = false,
    this.error,
  });

  final int? games;
  final bool writing;
  final ApiError? error;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (games == 0) {
      return EmptyState(
        icon: CupertinoIcons.sparkles,
        title: l10n.coachPlanEmptyTitle,
        message: l10n.coachPlanNoGames,
        actionLabel: l10n.insightsEmptyAction,
        onAction: () => context.go(AppRoutes.games),
      );
    }
    return Column(
      children: [
        Expanded(
          child: EmptyState(
            icon: CupertinoIcons.sparkles,
            title: l10n.coachPlanEmptyTitle,
            message: l10n.coachPlanEmptyMessage,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          child: _WriteButton(
            label: l10n.coachPlanWrite,
            writing: writing,
            error: error,
            primary: true,
            onWrite: onWrite,
          ),
        ),
      ],
    );
  }
}

class _WriteButton extends StatelessWidget {
  const _WriteButton({
    required this.label,
    required this.writing,
    required this.error,
    required this.primary,
    required this.onWrite,
  });

  final String label;
  final bool writing;
  final ApiError? error;
  final bool primary;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final error = this.error;
    if (writing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(minHeight: 2),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.coachPlanWriting,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }
    final button = Semantics(
      identifier: CoachPlanIds.write,
      child: primary
          ? FilledButton(onPressed: onWrite, child: Text(label))
          : OutlinedButton(onPressed: onWrite, child: Text(label)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          Text(
            _errorText(l10n, error),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        button,
      ],
    );
  }
}

class _Plan extends StatelessWidget {
  const _Plan({
    required this.plan,
    required this.newGames,
    required this.writing,
    required this.error,
    required this.onWrite,
  });

  final TrainingPlan plan;
  final int newGames;
  final bool writing;
  final ApiError? error;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final written = DateFormat.yMMMd(l10n.localeName)
        .format(plan.created.toLocal());
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      children: [
        Text(plan.headline, style: AppText.serif(context, 26)),
        const SizedBox(height: AppSpacing.sm),
        Text(plan.summary, style: theme.textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.coachPlanFocus, style: AppText.serif(context, 22)),
        const SizedBox(height: AppSpacing.sm),
        for (final focus in plan.focus) ...[
          _FocusCard(focus: focus),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.sm),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    CupertinoIcons.calendar,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.coachPlanNextStep,
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(plan.nextStep, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.coachPlanWritten(written, plan.gamesAnalysed),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        if (newGames > 0)
          Text(
            l10n.coachPlanNewGames(newGames),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        const SizedBox(height: AppSpacing.sm),
        _WriteButton(
          label: l10n.coachPlanRewrite,
          writing: writing,
          error: error,
          primary: newGames >= coachPlanStaleAfter,
          onWrite: onWrite,
        ),
      ],
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({required this.focus});

  final TrainingFocus focus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (icon, training) = _training(l10n, focus.training);
    final pattern = focus.kind == TrainingFocusKind.pattern
        ? MistakePattern.of(focus.ref)
        : null;
    final (String, String)? link = switch (focus.kind) {
      TrainingFocusKind.pattern when pattern != MistakePattern.other => (
        l10n.coachPlanOpenMistakes,
        AppRoutes.learnMistakesOf(pattern!),
      ),
      TrainingFocusKind.opening => (
        l10n.coachPlanOpenOpenings,
        AppRoutes.learnOpenings,
      ),
      _ when focus.training == TrainingKind.endgamePractice => (
        l10n.coachPlanOpenEndgames,
        AppRoutes.learnEndgames,
      ),
      _ => null,
    };
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(focus.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(focus.text, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              if (training != null)
                Chip(
                  avatar: Icon(icon, size: 16),
                  label: Text(training),
                  visualDensity: VisualDensity.compact,
                ),
              if (link case (final label, final location))
                TextButton(
                  onPressed: () => unawaited(context.push(location)),
                  child: Text(label),
                ),
              if (focus.kind == TrainingFocusKind.pattern &&
                  pattern != MistakePattern.other)
                FilledButton.tonal(
                  onPressed: () => unawaited(
                    context.push(AppRoutes.learnExercisesOf(pattern!)),
                  ),
                  child: Text(l10n.coachPlanPractise),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static (IconData, String?) _training(
    AppLocalizations l10n,
    TrainingKind kind,
  ) => switch (kind) {
    TrainingKind.tactics => (CupertinoIcons.bolt, l10n.trainingTactics),
    TrainingKind.calculation => (
      CupertinoIcons.arrow_branch,
      l10n.trainingCalculation,
    ),
    TrainingKind.blunderCheck => (
      CupertinoIcons.eye,
      l10n.trainingBlunderCheck,
    ),
    TrainingKind.openingStudy => (
      CupertinoIcons.book,
      l10n.trainingOpeningStudy,
    ),
    TrainingKind.endgamePractice => (
      CupertinoIcons.flag,
      l10n.trainingEndgamePractice,
    ),
    TrainingKind.slowGames => (CupertinoIcons.clock, l10n.trainingSlowGames),
    TrainingKind.gameReview => (
      CupertinoIcons.doc_text_search,
      l10n.trainingGameReview,
    ),
    TrainingKind.timeManagement => (
      CupertinoIcons.timer,
      l10n.trainingTimeManagement,
    ),
    TrainingKind.unknown => (CupertinoIcons.star, null),
  };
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
