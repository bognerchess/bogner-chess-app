// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// What the openings overview shows beside the numbers: the position an
/// opening is named after and the next number of games to aim for.
library;

import 'package:bogner_chess/features/bots/domain/opening_book.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The position of an opening family after its book moves; null while the
/// book loads, and for a family it does not know.
final openingPositionProvider = Provider.family<Position?, String>((
  ref,
  family,
) {
  final book = ref.watch(openingBookProvider).value;
  if (book == null) return null;
  final moves = book.familyMoves(family);
  if (moves.isEmpty) return null;
  Position position = Chess.initial;
  for (final san in moves) {
    final move = position.parseSan(san);
    if (move == null) return null;
    position = position.play(move);
  }
  return position;
});

/// The milestones of games played with one opening.
const List<int> openingGameGoals = [10, 25, 50, 100, 250, 500, 1000];

/// The next milestone above [games]; past the last, the next 500.
int nextOpeningGameGoal(int games) {
  for (final goal in openingGameGoals) {
    if (goal > games) return goal;
  }
  return (games ~/ 500 + 1) * 500;
}
