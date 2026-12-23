// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/rewards/lane_point_note.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/courses/domain/courses_providers.dart';
import 'package:bogner_chess/features/courses/ui/course_screen.dart';
import 'package:bogner_chess/features/courses/ui/lesson_steps.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Knowledge points a finished lesson gives the first time; the server's
/// rule, shown before the levels are reloaded.
const double lessonPoints = 2;

/// A lesson, one step at a time; at the end it is saved as finished.
class LessonScreen extends ConsumerWidget {
  const LessonScreen({required this.slug, required this.lessonKey, super.key});

  final String slug;
  final String lessonKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final provider = courseProvider((slug: slug, language: language));
    final load = ref.watch(provider);
    final course = switch (load.value) {
      CourseReady(:final course) => course,
      _ => null,
    };
    final lesson = course?.lessonOf(lessonKey);
    return AppScaffold(
      title: lesson?.title ?? l10n.coursesTitle,
      body: switch (load) {
        _ when course != null && lesson != null => _LessonPlayer(
          // A new lesson starts at its first step.
          key: ValueKey(lessonKey),
          course: course,
          lesson: lesson,
        ),
        AsyncValue(hasError: true) => ErrorRetry(
          onRetry: () => ref.invalidate(provider),
        ),
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        _ => EmptyState(
          icon: CupertinoIcons.question_circle,
          title: l10n.coursesMissingTitle,
          message: l10n.coursesMissingMessage,
        ),
      },
    );
  }
}

class _LessonPlayer extends ConsumerStatefulWidget {
  const _LessonPlayer({required this.course, required this.lesson, super.key});

  final Course course;
  final CourseLesson lesson;

  @override
  ConsumerState<_LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends ConsumerState<_LessonPlayer> {
  static const _log = Log('courses');

  int _index = 0;
  late bool _open = LessonStepView.openFromStart(widget.lesson.steps.first);

  /// Past the last step.
  bool _finished = false;

  /// Finished for the first time: the points are new.
  bool _firstTime = false;
  bool _saved = false;
  bool _saveFailed = false;

  List<LessonStep> get _steps => widget.lesson.steps;

  void _continue() {
    if (_index + 1 < _steps.length) {
      setState(() {
        _index++;
        _open = LessonStepView.openFromStart(_steps[_index]);
      });
      return;
    }
    setState(() {
      _finished = true;
      _firstTime = !widget.course.completed.contains(widget.lesson.key);
    });
    unawaited(_save());
  }

  Future<void> _save() async {
    try {
      await completeLesson(
        ref,
        slug: widget.course.slug,
        lessonKey: widget.lesson.key,
        language: Localizations.localeOf(context).languageCode,
      );
      if (mounted) setState(() => _saved = true);
    } on ApiError catch (error) {
      _log.warning('saving a lesson failed', error: error);
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (_finished) return _done(context);
    final step = _steps[_index];
    return Column(
      children: [
        LinearProgressIndicator(
          value: (_index + 1) / _steps.length,
          minHeight: 4,
          color: AppColors.of(context).eyebrow,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.md,
              AppSpacing.page,
              AppSpacing.lg,
            ),
            children: [
              LessonStepView(
                // Each step starts fresh, even two of the same type in a row.
                key: ValueKey(_index),
                step: step,
                onSolved: () => setState(() => _open = true),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.sm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Semantics(
                identifier: CourseIds.next,
                child: FilledButton(
                  onPressed: _open ? _continue : null,
                  child: Text(
                    _index + 1 < _steps.length
                        ? l10n.coursesNext
                        : l10n.coursesFinishLesson,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _done(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final after = widget.course.lessonAfter(widget.lesson.key);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        const SizedBox(height: AppSpacing.lg),
        Icon(
          CupertinoIcons.checkmark_seal_fill,
          size: 64,
          color: AppColors.of(context).success,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.coursesLessonDone,
          textAlign: TextAlign.center,
          style: AppText.serif(context, 26),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          widget.lesson.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (_saveFailed) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.coursesSaveFailed,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ] else if (_saved && _firstTime) ...[
          const SizedBox(height: AppSpacing.md),
          const LanePointNote(RewardLane.knowledge, points: lessonPoints),
        ],
        const SizedBox(height: AppSpacing.lg),
        if (after != null)
          Semantics(
            identifier: CourseIds.next,
            child: FilledButton(
              onPressed: () => context.pushReplacement(
                AppRoutes.learnLessonOf(widget.course.slug, after.key),
              ),
              child: Text(l10n.coursesNextLesson(after.title)),
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        OutlinedButton(
          onPressed: () => context.pop(),
          child: Text(l10n.coursesBackToCourse),
        ),
      ],
    );
  }
}
