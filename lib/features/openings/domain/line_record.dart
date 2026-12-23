// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The record of one line in the student's games: how far each game kept to
/// it, and who left it.
library;

import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:flutter/foundation.dart';

/// One game along a line, with the line's length.
@immutable
class LineGame {
  const LineGame({required this.game, required this.total});

  final OpeningLineGame game;

  /// The student's moves in the whole line.
  final int total;

  /// The student's moves of the line the game kept to.
  int get kept => game.kept;

  /// The student played a move off the line.
  bool get mistake => game.leftBy == LineLeaver.student;

  /// The game went through the whole line.
  bool get whole => kept == total && !mistake;
}
