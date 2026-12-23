// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/analysis/eval_score.dart';
import 'package:bogner_chess/core/engine/local_engine.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';

/// How one move of a read line was judged.
enum PlyMark {
  /// The solution's move.
  right,

  /// Not the solution's move, but as good: it mates, or the engine rates it
  /// as the best move.
  alternative,

  /// Where the line went wrong; nothing after it counts.
  wrong,

  /// After a wrong move: not judged.
  unjudged,
}

@immutable
class JudgedPly {
  const JudgedPly({required this.move, required this.san, required this.mark});

  final NormalMove move;
  final String san;
  final PlyMark mark;
}

/// A read line against the puzzle's solution.
@immutable
class VoiceLineVerdict {
  const VoiceLineVerdict({
    required this.plies,
    required this.correct,
    required this.total,
    required this.mated,
  });

  final List<JudgedPly> plies;

  /// Moves read correctly, to the first wrong one, at most [total].
  final int correct;

  /// The solution's moves after the opponent's first one.
  final int total;

  /// The read line mated before or at the solution's end.
  final bool mated;

  /// The share of the solution found, 0 to 1: what the server scores.
  double get score => mated ? 1 : (total == 0 ? 0 : correct / total);

  bool get solved => score >= 1;
}

/// Whether [move] in [before] is as good as the best move there.
typedef AlternativeCheck = Future<bool> Function(
  Position before,
  NormalMove move,
);

/// Judges [spoken] against [solution], both from [start] (the position after
/// the opponent's first move).
///
/// A move counts when it is the solution's move. A move of the solver that
/// mates counts and ends the puzzle as solved. Any other different move asks
/// [isAsGood]; when it says yes, the line has left the solution, and every
/// following move is judged by [isAsGood] alone. The first move that fails
/// ends the counting. More moves than the solution has give nothing extra.
Future<VoiceLineVerdict> judgeVoiceLine({
  required Position start,
  required List<NormalMove> solution,
  required List<NormalMove> spoken,
  AlternativeCheck? isAsGood,
}) async {
  var position = start;
  final solver = start.turn;
  final plies = <JudgedPly>[];
  var correct = 0;
  var onSolution = true;
  var failed = false;
  var mated = false;
  for (final (index, move) in spoken.indexed) {
    final san = position.makeSan(move).$2;
    final after = position.play(move);
    PlyMark mark;
    if (failed || mated) {
      mark = PlyMark.unjudged;
    } else if (onSolution &&
        index < solution.length &&
        _same(position, move, solution[index])) {
      mark = PlyMark.right;
    } else if (position.turn == solver && after.isCheckmate) {
      mark = PlyMark.alternative;
      onSolution = false;
    } else if (isAsGood != null && await isAsGood(position, move)) {
      mark = PlyMark.alternative;
      onSolution = false;
    } else {
      mark = PlyMark.wrong;
    }
    if (mark == PlyMark.right || mark == PlyMark.alternative) {
      correct++;
      if (position.turn == solver && after.isCheckmate) mated = true;
    }
    if (mark == PlyMark.wrong) failed = true;
    plies.add(JudgedPly(move: move, san: san, mark: mark));
    position = after;
  }
  return VoiceLineVerdict(
    plies: plies,
    correct: correct.clamp(0, solution.length),
    total: solution.length,
    mated: mated,
  );
}

/// Castling as king onto rook or as the king's two-square step: the same move.
bool _same(Position position, NormalMove a, NormalMove b) =>
    position.normalizeMove(a) == position.normalizeMove(b);

/// The device's Stockfish as [AlternativeCheck]: [move] is as good as the
/// best move when the position after it is worth, for the side that moved,
/// at most [tolerance] pawns less than the best line, or still a forced mate
/// for it. Short searches: a puzzle has one clear idea, a deep look is not
/// needed to see that another move keeps it.
AlternativeCheck engineAlternativeCheck(
  LocalEngine engine, {
  double tolerance = 0.5,
  int depth = 14,
  Duration time = const Duration(milliseconds: 1500),
}) {
  Future<EvalScore?> evaluate(String fen) async {
    EvalScore? best;
    try {
      await for (final analysis
          in engine
              .analyse(fen)
              .timeout(time * 2, onTimeout: (sink) => sink.close())) {
        best = analysis.eval ?? best;
        if (analysis.depth >= depth) break;
      }
    } on Object {
      return best;
    } finally {
      engine.stop();
    }
    return best;
  }

  return (before, move) async {
    final mover = before.turn;
    final bestNow = await evaluate(before.fen);
    final afterMove = await evaluate(before.play(move).fen);
    if (bestNow == null || afterMove == null) return false;
    if (bestNow.isMate) {
      // A forced mate for the mover: only a move that keeps one is as good.
      // Mated by force anyway: no defence is worse than another.
      return bestNow.mateWinner != mover ||
          (afterMove.isMate && afterMove.mateWinner == mover);
    }
    if (afterMove.isMate) return afterMove.mateWinner == mover;
    final sign = mover == Side.white ? 1 : -1;
    final now = bestNow.pawns! * sign;
    final then = afterMove.pawns! * sign;
    return then >= now - tolerance;
  };
}
