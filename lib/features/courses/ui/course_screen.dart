// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/courses/domain/courses_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the course screens.
abstract final class CourseIds {
  static const String resume = 'course-resume';
  static const String next = 'lesson-next';
  static String lesson(String key) => 'course-lesson-$key';
}

/// One course: where to go on, then every chapter with its lessons.
class CourseScreen extends ConsumerWidget {
  const CourseScreen({required this.slug, super.key});

  final String slug;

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
    return AppScaffold(
      title: course?.title ?? l10n.coursesTitle,
      body: switch (load) {
        AsyncValue(value: CourseReady(:final course)) => _CourseBody(
          course: course,
        ),
        AsyncValue(value: CourseLocked()) => EmptyState(
          icon: CupertinoIcons.lock,
          title: l10n.coursesLockedTitle,
          message: l10n.coursesLockedMessage,
        ),
        AsyncValue(value: CourseMissing()) => EmptyState(
          icon: CupertinoIcons.question_circle,
          title: l10n.coursesMissingTitle,
          message: l10n.coursesMissingMessage,
        ),
        AsyncValue(hasError: true) => ErrorRetry(
          onRetry: () => ref.invalidate(provider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _CourseBody extends StatelessWidget {
  const _CourseBody({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final next = course.nextLesson;
    final total = course.lessons.length;
    final done = course.lessons
        .where((l) => course.completed.contains(l.key))
        .length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      children: [
        Text(
          course.summary,
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.coursesLessonsDone(done, total),
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 6,
            color: AppColors.of(context).eyebrow,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          identifier: CourseIds.resume,
          child: FilledButton(
            onPressed: () => context.push(
              AppRoutes.learnLessonOf(
                course.slug,
                (next ?? course.lessons.first).key,
              ),
            ),
            child: Text(
              next == null
                  ? l10n.coursesStartAgain
                  : done == 0
                  ? l10n.coursesStart
                  : l10n.coursesContinue(next.title),
            ),
          ),
        ),
        for (final chapter in course.chapters) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(chapter.title.toUpperCase(), style: AppText.eyebrow(context)),
          const SizedBox(height: AppSpacing.xs),
          for (final lesson in chapter.lessons)
            _LessonRow(
              slug: course.slug,
              lesson: lesson,
              done: course.completed.contains(lesson.key),
              next: lesson.key == next?.key,
            ),
        ],
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.slug,
    required this.lesson,
    required this.done,
    required this.next,
  });

  final String slug;
  final CourseLesson lesson;
  final bool done;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Semantics(
      identifier: CourseIds.lesson(lesson.key),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          done
              ? CupertinoIcons.checkmark_circle_fill
              : next
              ? CupertinoIcons.play_circle_fill
              : CupertinoIcons.circle,
          color: done
              ? colors.success
              : next
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
        title: Text(lesson.title),
        subtitle: lesson.summary.isEmpty ? null : Text(lesson.summary),
        trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
        onTap: () => context.push(AppRoutes.learnLessonOf(slug, lesson.key)),
      ),
    );
  }
}
