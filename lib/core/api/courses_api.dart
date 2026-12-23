// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:convert';

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/courses.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';

export 'package:bogner_chess/core/api/api_error.dart';

/// A course in the list, as the server sends it.
typedef CourseListing = ({
  String slug,
  String title,
  String summary,
  bool free,
  String level,
  int lessonCount,
  int completedLessons,
});

/// One course: its document (null while locked) and the finished lessons.
typedef CourseContent = ({
  String slug,
  bool free,
  Map<String, Object?>? document,
  Set<String> completedLessons,
});

/// Courses: lessons with videos, questions and moves to play.
class CoursesApi {
  CoursesApi(this._executor);

  final ApiExecutor _executor;

  /// Every course with the student's progress, worded in [language].
  /// Throws an `ApiError`.
  Future<List<CourseListing>> courses({required String language}) async {
    final data = await _executor.query(
      document: documentNodeQueryMyCourses,
      operationName: 'MyCourses',
      variables: Variables$Query$MyCourses(language: language).toJson(),
      parse: Query$MyCourses.fromJson,
    );
    return [
      for (final c in data.myCourses)
        (
          slug: c.slug,
          title: c.title,
          summary: c.summary,
          free: c.free,
          level: c.level,
          lessonCount: c.lessonCount,
          completedLessons: c.completedLessons,
        ),
    ];
  }

  /// Course [slug]; null when there is none. Throws an `ApiError`.
  Future<CourseContent?> course(String slug) async {
    final data = await _executor.query(
      document: documentNodeQueryMyCourse,
      operationName: 'MyCourse',
      variables: Variables$Query$MyCourse(slug: slug).toJson(),
      parse: Query$MyCourse.fromJson,
    );
    final course = data.myCourse;
    if (course == null) return null;
    // A JSON value; should it ever arrive as a string, that is the JSON.
    final raw = course.document;
    final decoded = raw is String ? jsonDecode(raw) : raw;
    return (
      slug: course.slug,
      free: course.free,
      document: decoded is Map<String, Object?> ? decoded : null,
      completedLessons: course.completedLessons.toSet(),
    );
  }

  /// Lesson [lessonKey] of course [slug] finished; saving it twice is fine.
  /// Throws an `ApiError`.
  Future<void> completeLesson(String slug, String lessonKey) async {
    final data = await _executor.mutate(
      document: documentNodeMutationCompleteCourseLesson,
      operationName: 'CompleteCourseLesson',
      variables: Variables$Mutation$CompleteCourseLesson(
        input: Input$CompleteCourseLessonInput(
          courseSlug: slug,
          lessonKey: lessonKey,
          utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
        ),
      ).toJson(),
      parse: Mutation$CompleteCourseLesson.fromJson,
    );
    final payload = data.completeCourseLesson;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
  }
}
