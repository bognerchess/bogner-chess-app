// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/exercise_models.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:flutter/foundation.dart';

/// Where "Start training" leads: the exercises, or one colour's openings.
sealed class TrainingTarget {
  const TrainingTarget();
}

class ExercisesTarget extends TrainingTarget {
  const ExercisesTarget();
}

class OpeningsTarget extends TrainingTarget {
  const OpeningsTarget({required this.white});

  final bool white;
}

/// The openings of both colours: how many are learned, and the moves due.
@immutable
class OpeningsStatus {
  const OpeningsStatus({
    required this.learned,
    required this.total,
    required this.due,
  });

  /// Both colours as the server counted them.
  factory OpeningsStatus.of(Iterable<OpeningTrainingStatus> colours) =>
      OpeningsStatus(
        learned: colours.fold(0, (sum, c) => sum + c.learnedFamilies),
        total: colours.fold(0, (sum, c) => sum + c.families),
        due: colours.fold(0, (sum, c) => sum + c.due),
      );

  final int learned;
  final int total;
  final int due;
}

/// What to train next: repetitions that are due first (exercises before
/// openings), then something new. Null when there is nothing to do.
TrainingTarget? nextTraining({
  required ExerciseProgressSummary? exercises,
  required Map<bool, OpeningTrainingStatus> openings,
}) {
  if ((exercises?.due ?? 0) > 0) return const ExercisesTarget();
  for (final white in [true, false]) {
    if ((openings[white]?.due ?? 0) > 0) return OpeningsTarget(white: white);
  }
  if ((exercises?.fresh ?? 0) > 0) return const ExercisesTarget();
  for (final white in [true, false]) {
    if ((openings[white]?.newCards ?? 0) > 0) {
      return OpeningsTarget(white: white);
    }
  }
  return null;
}
