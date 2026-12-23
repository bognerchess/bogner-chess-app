// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/features/courses/domain/course_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/courses_api.dart' show ApiError;
export 'package:bogner_chess/features/courses/domain/course_models.dart';

/// Every course, worded in [language] (the app's language code).
final coursesProvider = FutureProvider.autoDispose
    .family<List<CourseSummary>, String>((ref, language) async {
      final listings = await ref
          .watch(coursesApiProvider)
          .courses(language: language);
      return [
        for (final c in listings)
          CourseSummary(
            slug: c.slug,
            title: c.title,
            summary: c.summary,
            free: c.free,
            level: c.level,
            lessonCount: c.lessonCount,
            completedLessons: c.completedLessons,
          ),
      ];
    });

/// A course as the app can show it.
sealed class CourseLoad {
  const CourseLoad();
}

final class CourseReady extends CourseLoad {
  const CourseReady(this.course);

  final Course course;
}

/// Listed, but not open to the student.
final class CourseLocked extends CourseLoad {
  const CourseLocked();
}

/// Unknown, or its document has nothing this build can show.
final class CourseMissing extends CourseLoad {
  const CourseMissing();
}

/// Course `slug` in `language`.
final courseProvider = FutureProvider.autoDispose
    .family<CourseLoad, ({String slug, String language})>((ref, key) async {
      final content = await ref.watch(coursesApiProvider).course(key.slug);
      if (content == null) return const CourseMissing();
      final document = content.document;
      if (!content.free || document == null) return const CourseLocked();
      try {
        return CourseReady(
          Course.parse(
            document,
            language: key.language,
            completed: content.completedLessons,
          ),
        );
      } on FormatException catch (error) {
        const Log('courses').warning('course unreadable', error: error);
        return const CourseMissing();
      }
    });

/// Saves lesson [lessonKey] of course [slug] as finished, then reloads the
/// courses and the levels. Throws an `ApiError`.
Future<void> completeLesson(
  WidgetRef ref, {
  required String slug,
  required String lessonKey,
  required String language,
}) async {
  // The container: "Next lesson" replaces the screen, and its ref may be
  // gone when the server has answered.
  final container = ref.container;
  await container.read(coursesApiProvider).completeLesson(slug, lessonKey);
  container
    ..invalidate(courseProvider((slug: slug, language: language)))
    ..invalidate(coursesProvider(language))
    ..invalidate(rewardsProvider(language))
    ..invalidate(dailyQuestsProvider(language));
}
