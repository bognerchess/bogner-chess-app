// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The short lesson of each endgame topic: the method in steps, the typical
/// mistake and an example position. Every claim of an example ("only Kd5
/// wins") was checked with the Syzygy tablebase, or with Stockfish for the
/// pawn breakthrough, which has too many pieces for it.
library;

import 'package:bogner_chess/core/l10n/l10n.dart';

class EndgameLesson {
  const EndgameLesson({
    required this.steps,
    required this.mistake,
    this.exampleFen,
    this.exampleCaption,
  });

  final List<String> steps;
  final String mistake;

  /// The example position; the side to move is the reader's.
  final String? exampleFen;
  final String? exampleCaption;
}

EndgameLesson _lesson(
  String steps,
  String mistake, [
  String? fen,
  String? caption,
]) => EndgameLesson(
  steps: steps.split('\n'),
  mistake: mistake,
  exampleFen: fen,
  exampleCaption: caption,
);

/// The lesson of [topic]; null for one without.
EndgameLesson? endgameLesson(AppLocalizations l10n, String topic) =>
    switch (topic) {
      'queen_mate' => _lesson(
        l10n.endgameLessonQueenMateSteps,
        l10n.endgameLessonQueenMateMistake,
        'k7/8/1K6/8/8/8/8/2Q5 w - - 0 1',
        l10n.endgameLessonQueenMateExample,
      ),
      'rook_mate' => _lesson(
        l10n.endgameLessonRookMateSteps,
        l10n.endgameLessonRookMateMistake,
        '4k3/8/4K3/8/8/8/8/R7 w - - 0 1',
        l10n.endgameLessonRookMateExample,
      ),
      'square_rule' => _lesson(
        l10n.endgameLessonSquareRuleSteps,
        l10n.endgameLessonSquareRuleMistake,
        '8/8/8/1P6/5k2/8/8/6K1 b - - 0 1',
        l10n.endgameLessonSquareRuleExample,
      ),
      'king_pawn' => _lesson(
        l10n.endgameLessonKingPawnSteps,
        l10n.endgameLessonKingPawnMistake,
        '8/2k5/8/4K3/8/2P5/8/8 w - - 0 1',
        l10n.endgameLessonKingPawnExample,
      ),
      'queen_vs_pawn' => _lesson(
        l10n.endgameLessonQueenVsPawnSteps,
        l10n.endgameLessonQueenVsPawnMistake,
        '8/8/1K6/8/8/8/3pk3/6Q1 w - - 0 1',
        l10n.endgameLessonQueenVsPawnExample,
      ),
      'pawn_endgame' => _lesson(
        l10n.endgameLessonPawnEndgameSteps,
        l10n.endgameLessonPawnEndgameMistake,
        '8/ppp5/8/PPP5/8/8/8/k6K w - - 0 1',
        l10n.endgameLessonPawnEndgameExample,
      ),
      'knight_vs_pawn' => _lesson(
        l10n.endgameLessonKnightVsPawnSteps,
        l10n.endgameLessonKnightVsPawnMistake,
        '4N1K1/8/8/k7/8/1p6/8/8 w - - 0 1',
        l10n.endgameLessonKnightVsPawnExample,
      ),
      'rook_vs_pawn' => _lesson(
        l10n.endgameLessonRookVsPawnSteps,
        l10n.endgameLessonRookVsPawnMistake,
        '8/R7/6K1/8/5p2/8/8/7k w - - 0 1',
        l10n.endgameLessonRookVsPawnExample,
      ),
      'wrong_rook_pawn' => _lesson(
        l10n.endgameLessonWrongRookPawnSteps,
        l10n.endgameLessonWrongRookPawnMistake,
        '8/4k3/7P/8/3K4/3B4/8/8 b - - 0 1',
        l10n.endgameLessonWrongRookPawnExample,
      ),
      'lucena' => _lesson(
        l10n.endgameLessonLucenaSteps,
        l10n.endgameLessonLucenaMistake,
        '1K6/1P2k3/8/8/8/8/r7/3R4 w - - 0 1',
        l10n.endgameLessonLucenaExample,
      ),
      'philidor' => _lesson(
        l10n.endgameLessonPhilidorSteps,
        l10n.endgameLessonPhilidorMistake,
        '4k3/8/r7/4PK2/8/8/8/7R b - - 0 1',
        l10n.endgameLessonPhilidorExample,
      ),
      'rook_endgame' => _lesson(
        l10n.endgameLessonRookEndgameSteps,
        l10n.endgameLessonRookEndgameMistake,
        '3K4/8/7P/4k3/1R6/2r5/8/8 w - - 0 1',
        l10n.endgameLessonRookEndgameExample,
      ),
      'opposite_bishops' => _lesson(
        l10n.endgameLessonOppositeBishopsSteps,
        l10n.endgameLessonOppositeBishopsMistake,
        '5k2/8/3P4/2B2K2/8/8/8/7b b - - 0 1',
        l10n.endgameLessonOppositeBishopsExample,
      ),
      'queen_endgame' => _lesson(
        l10n.endgameLessonQueenEndgameSteps,
        l10n.endgameLessonQueenEndgameMistake,
        '6K1/P2Q4/8/2k5/7q/8/8/8 b - - 0 1',
        l10n.endgameLessonQueenEndgameExample,
      ),
      'endgame' => _lesson(
        l10n.endgameLessonEndgameSteps,
        l10n.endgameLessonEndgameMistake,
      ),
      _ => null,
    };
