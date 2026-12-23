// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/trainer_panel.dart';
import 'package:bogner_chess/features/courses/domain/courses_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every course, with how far the student is in it.
class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final provider = coursesProvider(language);
    return AppScaffold(
      title: l10n.coursesTitle,
      body: switch (ref.watch(provider)) {
        AsyncValue(value: final courses?) when courses.isEmpty => EmptyState(
          icon: CupertinoIcons.play_rectangle,
          title: l10n.coursesEmptyTitle,
          message: l10n.coursesEmptyMessage,
        ),
        AsyncValue(value: final courses?) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.page),
          itemCount: courses.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, i) => _CourseCard(course: courses[i]),
        ),
        AsyncValue(hasError: true) => ErrorRetry(
          onRetry: () => ref.invalidate(provider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course});

  final CourseSummary course;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final progress = course.lessonCount == 0
        ? 0.0
        : course.completedLessons / course.lessonCount;
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: course.free
            ? () => context.push(AppRoutes.learnCourseOf(course.slug))
            : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  TrainerTag(courseLevelLabel(context, course.level)),
                  if (course.free)
                    TrainerTag(
                      l10n.coursesFree,
                      color: AppColors.of(context).success,
                    )
                  else
                    TrainerTag(l10n.coursesLocked, color: muted),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(course.title, style: AppText.serif(context, 22)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                course.summary,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: AppColors.of(context).eyebrow,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.coursesLessonsDone(
                  course.completedLessons,
                  course.lessonCount,
                ),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Beginner", "Fortgeschritten" ...; an unknown level as sent.
String courseLevelLabel(BuildContext context, String level) {
  final l10n = context.l10n;
  return switch (level) {
    'beginner' => l10n.coursesLevelBeginner,
    'intermediate' => l10n.coursesLevelIntermediate,
    'advanced' => l10n.coursesLevelAdvanced,
    _ => level,
  };
}
