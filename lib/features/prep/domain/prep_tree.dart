// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The lines of a game prep: a move tree (`core/chess/move_tree.dart`) cut
/// into the lines the drill goes through.
library;

import 'package:bogner_chess/core/chess/move_tree.dart';
import 'package:dartchess/dartchess.dart';

export 'package:bogner_chess/core/chess/move_tree.dart';

typedef PrepTree = MoveTree;
typedef PrepNode = MoveNode;

/// One line of the drill: the moves from the start to the end of a branch.
class PrepLine {
  const PrepLine(this.nodes);

  final List<PrepNode> nodes;

  PrepNode get last => nodes.last;

  /// The moves the student plays from memory in this line.
  Iterable<PrepNode> studentMoves(Side student) =>
      nodes.where((n) => n.mover == student);
}

extension PrepLines on MoveTree {
  /// The lines the student learns with [student]: on the student's turn only
  /// the first move is followed (the others are alternatives, not drilled),
  /// on the opponent's turn every reply is a line of its own.
  List<PrepLine> lines(Side student) {
    final lines = <PrepLine>[];
    void walk(List<PrepNode> children, List<PrepNode> path) {
      if (children.isEmpty) {
        if (path.isNotEmpty) lines.add(PrepLine(List.unmodifiable(path)));
        return;
      }
      final followed = children.first.mover == student
          ? [children.first]
          : children;
      for (final node in followed) {
        walk(node.children, [...path, node]);
      }
    }

    walk(roots, const []);
    return lines;
  }
}
