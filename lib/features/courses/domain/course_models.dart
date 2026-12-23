// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// A course: chapters of lessons, each a row of steps to read, watch, answer
/// or play. The server serves the document unchanged; this file reads it in
/// one language and drops what it cannot use (a step type of a newer app, a
/// position that is not legal), so a newer course never breaks this build.
library;

import 'package:bogner_chess/core/chess/chess_models.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';

/// A course in the list, with the student's progress.
@immutable
class CourseSummary {
  const CourseSummary({
    required this.slug,
    required this.title,
    required this.summary,
    required this.free,
    required this.level,
    required this.lessonCount,
    required this.completedLessons,
  });

  final String slug;
  final String title;
  final String summary;

  /// False: listed, but locked.
  final bool free;

  /// beginner, intermediate or advanced; other values as sent.
  final String level;
  final int lessonCount;
  final int completedLessons;
}

@immutable
class Course {
  const Course({
    required this.slug,
    required this.title,
    required this.summary,
    required this.chapters,
    required this.completed,
  });

  final String slug;
  final String title;
  final String summary;
  final List<CourseChapter> chapters;

  /// Keys of the lessons the student has finished.
  final Set<String> completed;

  List<CourseLesson> get lessons => [for (final c in chapters) ...c.lessons];

  /// The first lesson not finished yet; null when all are.
  CourseLesson? get nextLesson =>
      lessons.where((l) => !completed.contains(l.key)).firstOrNull;

  CourseLesson? lessonOf(String key) =>
      lessons.where((l) => l.key == key).firstOrNull;

  /// The lesson after [key] in the course order, finished or not.
  CourseLesson? lessonAfter(String key) {
    final all = lessons;
    final i = all.indexWhere((l) => l.key == key);
    return i >= 0 && i + 1 < all.length ? all[i + 1] : null;
  }

  Course withCompleted(String key) => Course(
    slug: slug,
    title: title,
    summary: summary,
    chapters: chapters,
    completed: {...completed, key},
  );

  /// The course of [document] in [language] (`de`, `en`; English when a
  /// text lacks it). Throws a [FormatException] when the document has no
  /// usable lesson.
  static Course parse(
    Map<String, Object?> document, {
    required String language,
    Set<String> completed = const {},
  }) {
    final read = _Reader(language);
    final chapters = [
      for (final c in read.list(document['chapters'])) ?read.chapter(c),
    ];
    if (chapters.isEmpty) {
      throw const FormatException('a course without lessons');
    }
    return Course(
      slug: read.string(document['slug']) ?? '',
      title: read.text(document['title']) ?? '',
      summary: read.text(document['summary']) ?? '',
      chapters: chapters,
      completed: completed,
    );
  }
}

@immutable
class CourseChapter {
  const CourseChapter({
    required this.key,
    required this.title,
    required this.lessons,
  });

  final String key;
  final String title;
  final List<CourseLesson> lessons;
}

@immutable
class CourseLesson {
  const CourseLesson({
    required this.key,
    required this.title,
    required this.summary,
    required this.steps,
  });

  final String key;
  final String title;
  final String summary;
  final List<LessonStep> steps;
}

/// A board to look at: a position with arrows and marked squares.
@immutable
class BoardPicture {
  const BoardPicture({
    required this.position,
    required this.orientation,
    this.arrows = const [],
    this.squares = const {},
  });

  final Position position;
  final Side orientation;
  final List<NormalMove> arrows;
  final Set<Square> squares;
}

sealed class LessonStep {
  const LessonStep();
}

/// Read, then Continue.
final class TextStep extends LessonStep {
  const TextStep({required this.text, this.board});

  final String text;
  final BoardPicture? board;
}

/// Watch, then Continue.
final class VideoStep extends LessonStep {
  const VideoStep({
    required this.url,
    required this.caption,
    this.poster,
    this.duration,
  });

  final Uri url;
  final String caption;
  final Uri? poster;
  final Duration? duration;
}

@immutable
class QuizOption {
  const QuizOption({
    required this.text,
    required this.correct,
    this.explanation,
  });

  final String text;
  final bool correct;
  final String? explanation;
}

/// A question; done once a right answer is chosen.
final class QuizStep extends LessonStep {
  const QuizStep({required this.question, required this.options, this.board});

  final String question;
  final List<QuizOption> options;
  final BoardPicture? board;
}

/// The side to move keeps moving until it has been on every target square.
final class TargetsStep extends LessonStep {
  const TargetsStep({
    required this.text,
    required this.start,
    required this.targets,
    required this.orientation,
    this.maxMoves,
  });

  final String text;
  final Position start;
  final Set<Square> targets;
  final Side orientation;

  /// More moves than this and the step starts again.
  final int? maxMoves;
}

/// A line to find: the student's moves with the opponent's replies played
/// for them. A checkmate always counts.
final class MovesStep extends LessonStep {
  const MovesStep({
    required this.text,
    required this.start,
    required this.solution,
    required this.orientation,
    this.success,
    this.hint,
  });

  final String text;
  final Position start;
  final List<NormalMove> solution;
  final Side orientation;
  final String? success;
  final String? hint;
}

/// Reads the document's JSON; every method returns null for what it cannot
/// use.
class _Reader {
  _Reader(this.language);

  final String language;

  List<Object?> list(Object? value) => value is List ? value : const [];

  String? string(Object? value) => value is String ? value : null;

  String? text(Object? value) {
    if (value is! Map) return null;
    final text = value[language] ?? value['en'];
    return text is String && text.isNotEmpty ? text : null;
  }

  CourseChapter? chapter(Object? value) {
    if (value is! Map) return null;
    final key = string(value['key']);
    final title = text(value['title']);
    final lessons = [for (final l in list(value['lessons'])) ?lesson(l)];
    if (key == null || title == null || lessons.isEmpty) return null;
    return CourseChapter(key: key, title: title, lessons: lessons);
  }

  CourseLesson? lesson(Object? value) {
    if (value is! Map) return null;
    final key = string(value['key']);
    final title = text(value['title']);
    final steps = [for (final s in list(value['steps'])) ?step(s)];
    if (key == null || title == null || steps.isEmpty) return null;
    return CourseLesson(
      key: key,
      title: title,
      summary: text(value['summary']) ?? '',
      steps: steps,
    );
  }

  LessonStep? step(Object? value) {
    if (value is! Map) return null;
    try {
      return switch (value['type']) {
        'text' => switch (text(value['text'])) {
          final t? => TextStep(text: t, board: picture(value)),
          null => null,
        },
        'video' => video(value),
        'quiz' => quiz(value),
        'targets' => targets(value),
        'moves' => moves(value),
        _ => null,
      };
    } on Object {
      // An illegal position or move: the step is left out.
      return null;
    }
  }

  Position? position(Object? fen) =>
      fen is String ? Chess.fromSetup(Setup.parseFen(fen)) : null;

  Side orientation(Map<Object?, Object?> value, Position position) =>
      switch (value['orientation']) {
        'white' => Side.white,
        'black' => Side.black,
        _ => position.turn,
      };

  Square? square(Object? value) => value is String ? Square.parse(value) : null;

  NormalMove? move(Object? value) {
    if (value is! String) return null;
    final move = Move.parse(value);
    return move is NormalMove ? move : null;
  }

  BoardPicture? picture(Map<Object?, Object?> value) {
    final start = position(value['fen']);
    if (start == null) return null;
    return BoardPicture(
      position: start,
      orientation: orientation(value, start),
      arrows: [for (final a in list(value['arrows'])) ?move(a)],
      squares: {for (final s in list(value['squares'])) ?square(s)},
    );
  }

  VideoStep? video(Map<Object?, Object?> value) {
    final url = Uri.tryParse(string(value['url']) ?? '');
    final caption = text(value['caption']);
    if (url == null || url.scheme != 'https' || caption == null) return null;
    final poster = Uri.tryParse(string(value['poster']) ?? '');
    final seconds = value['durationSeconds'];
    return VideoStep(
      url: url,
      caption: caption,
      poster: poster != null && poster.scheme == 'https' ? poster : null,
      duration: seconds is int ? Duration(seconds: seconds) : null,
    );
  }

  QuizStep? quiz(Map<Object?, Object?> value) {
    final question = text(value['question']);
    final options = [
      for (final o in list(value['options']))
        if (o is Map)
          if (text(o['text']) case final t?)
            QuizOption(
              text: t,
              correct: o['correct'] == true,
              explanation: text(o['explanation']),
            ),
    ];
    if (question == null ||
        options.length < 2 ||
        !options.any((o) => o.correct)) {
      return null;
    }
    return QuizStep(
      question: question,
      options: options,
      board: picture(value),
    );
  }

  TargetsStep? targets(Map<Object?, Object?> value) {
    final instruction = text(value['text']);
    final start = position(value['fen']);
    final targets = {for (final s in list(value['targets'])) ?square(s)};
    if (instruction == null || start == null || targets.isEmpty) return null;
    final maxMoves = value['maxMoves'];
    return TargetsStep(
      text: instruction,
      start: start,
      targets: targets,
      orientation: orientation(value, start),
      maxMoves: maxMoves is int && maxMoves > 0 ? maxMoves : null,
    );
  }

  MovesStep? moves(Map<Object?, Object?> value) {
    final instruction = text(value['text']);
    final start = position(value['fen']);
    if (instruction == null || start == null) return null;
    final solution = <NormalMove>[];
    var board = start;
    for (final uci in list(value['solution'])) {
      final m = move(uci);
      if (m == null || !board.isLegal(m)) return null;
      solution.add(m);
      board = board.play(m);
    }
    if (solution.isEmpty || solution.length.isEven) return null;
    return MovesStep(
      text: instruction,
      start: start,
      solution: solution,
      orientation: orientation(value, start),
      success: text(value['success']),
      hint: text(value['hint']),
    );
  }
}

/// [circles] for the squares of a [BoardPicture].
List<BoardCircle> circlesOf(Iterable<Square> squares) => [
  for (final s in squares) BoardCircle(s),
];
