// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// From a move the coach mentions in a comment to the position the board can
/// show for it. Pure Dart; the controller turns a [MoveTarget] into state.
library;

import 'package:bogner_chess/core/analysis/analysis_parser.dart';
import 'package:dartchess/dartchess.dart';

import 'mention_resolver.dart';
import 'review_state.dart';

/// Where a tap on a mentioned move takes the board.
sealed class MoveTarget {
  const MoveTarget();
}

/// The main-line position after [ply].
final class MainLineTarget extends MoveTarget {
  const MainLineTarget(this.ply);

  final int ply;

  @override
  bool operator ==(Object other) => other is MainLineTarget && other.ply == ply;

  @override
  int get hashCode => ply.hashCode;

  @override
  String toString() => 'MainLineTarget($ply)';
}

/// A position inside one of the node's engine lines.
final class LineTarget extends MoveTarget {
  const LineTarget(this.cursor);

  final LineCursor cursor;

  @override
  bool operator ==(Object other) =>
      other is LineTarget && other.cursor == cursor;

  @override
  int get hashCode => cursor.hashCode;

  @override
  String toString() => 'LineTarget($cursor)';
}

/// Any position, with the move that led there: a move named in a chat answer,
/// whose line need not be in the analysis document.
final class PositionTarget extends MoveTarget {
  const PositionTarget(this.position, {this.lastMove, this.eval});

  final Position position;
  final Move? lastMove;

  /// The engine's eval there, White's point of view, when the answer sent
  /// one.
  final EvalScore? eval;

  @override
  bool operator ==(Object other) =>
      other is PositionTarget &&
      other.position.fen == position.fen &&
      other.lastMove == lastMove;

  @override
  int get hashCode => Object.hash(position.fen, lastMove);

  @override
  String toString() => 'PositionTarget(${position.fen})';
}

/// The target of every move of [comment]'s `moves_mentioned` that resolves,
/// keyed by the SAN as sent. The parser only keeps a mentioned move that is
/// a move of the comment's node (played, best, or in one of its lines), so
/// what is left out here is a best move that no line starts with: the board
/// has no position for it, and it stays plain text.
///
/// A SAN can occur in more than one place; the first of these wins:
///
/// 1. the move that was played at the comment's ply (the board is already
///    there, so the tap only leaves an open line);
/// 2. a move of a line the comment refers to, in the order of its `lines`;
/// 3. a move of any other line of the node.
///
/// With [preferLine] that line comes first in step 2: the targets for the
/// explanation of one line, whose moves belong to that line.
Map<String, MoveTarget> mentionedMoveTargets(
  AnalysisDocument document,
  CoachComment comment, {
  String? preferLine,
}) {
  final node = document.nodeAt(comment.ply);
  if (node == null) return const {};
  final ids = [
    ?preferLine,
    for (final line in comment.lines)
      if (line.variationId != preferLine) line.variationId,
  ];
  final referenced = [for (final id in ids) ?node.variationById(id)];
  final others = [
    for (final variation in node.variations)
      if (!referenced.contains(variation)) variation,
  ];
  final lines = [...referenced, ...others];
  final text = preferLine == null
      ? comment.text
      : comment.lines
                .where((line) => line.variationId == preferLine)
                .firstOrNull
                ?.text ??
            comment.text;
  final hits = resolveMentions(
    text: text,
    mentioned: [
      for (final san in comment.movesMentioned)
        if (san.isNotEmpty && san != node.san) san,
    ],
    lines: [
      for (final variation in lines)
        [for (final move in variation.moves) move.san],
    ],
    preferLine: preferLine == null
        ? null
        : lines.indexWhere((variation) => variation.id == preferLine),
  );
  final result = <String, MoveTarget>{
    if (comment.movesMentioned.contains(node.san))
      node.san: MainLineTarget(node.ply),
    for (final MapEntry(key: san, value: hit) in hits.entries)
      san: LineTarget(
        LineCursor(
          ply: node.ply,
          variationId: lines[hit.line].id,
          index: hit.index,
        ),
      ),
  };
  return Map.unmodifiable(result);
}
