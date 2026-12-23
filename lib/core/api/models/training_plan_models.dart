// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

/// What a focus point of the plan rests on.
enum TrainingFocusKind { pattern, circumstance, opening, unknown }

/// The kind of practice the coach suggests for a focus point.
enum TrainingKind {
  tactics,
  calculation,
  blunderCheck,
  openingStudy,
  endgamePractice,
  slowGames,
  gameReview,
  timeManagement,
  unknown,
}

/// One of the two or three things the coach suggests working on.
@immutable
class TrainingFocus {
  const TrainingFocus({
    required this.title,
    required this.text,
    required this.kind,
    required this.ref,
    required this.training,
  });

  final String title;
  final String text;
  final TrainingFocusKind kind;

  /// The mistake kind (`hung_piece`), circumstance (`tilt`) or opening
  /// (`white:Italian Game`) the point rests on.
  final String ref;
  final TrainingKind training;
}

/// The coach's training plan for the games of one scope.
@immutable
class TrainingPlan {
  const TrainingPlan({
    required this.id,
    required this.gamesAnalysed,
    required this.headline,
    required this.summary,
    required this.focus,
    required this.nextStep,
    required this.created,
  });

  final String id;

  /// Analysed games of the scope when the plan was written.
  final int gamesAnalysed;
  final String headline;
  final String summary;
  final List<TrainingFocus> focus;
  final String nextStep;
  final DateTime created;
}
