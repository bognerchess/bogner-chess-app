// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// A tree of moves with comments and NAGs, read from and written to one PGN
/// with variations: a game prep's lines, a teacher's comments on a game.
/// Edited on the board by the move tree editor.
library;

import 'package:dartchess/dartchess.dart';

/// One move of the tree. [children] are the replies; the first one is the
/// main line.
class MoveNode {
  MoveNode._({
    required this.parent,
    required this.move,
    required this.san,
    required this.before,
    required this.after,
    this.comment = '',
    this.nags = const [],
  });

  /// Null for a move from the start position.
  final MoveNode? parent;
  final NormalMove move;
  final String san;

  /// The position before and after the move.
  final Position before;
  final Position after;

  /// The comment after the move as written in the PGN, including arrow
  /// commands such as `[%cal Ge2e4]`. [note] is its text without them.
  String comment;
  List<int> nags;

  final List<MoveNode> children = [];

  String get uci => move.uci;

  /// The comment's text without arrow, clock and eval commands.
  String get note => PgnComment.fromPgn(comment).text?.trim() ?? '';

  /// The arrows and circles of the comment.
  List<PgnCommentShape> get shapes => PgnComment.fromPgn(comment).shapes;

  /// The side that played this move.
  Side get mover => before.turn;

  /// Moves from the start up to and including this one.
  List<MoveNode> get path {
    final nodes = <MoveNode>[];
    for (MoveNode? node = this; node != null; node = node.parent) {
      nodes.add(node);
    }
    return nodes.reversed.toList();
  }

  /// The position before the move as the server keys drill progress: the
  /// first four FEN fields.
  String get positionKey => fenKey(before.fen);

  /// Half-moves from the start, 1 for the first move.
  int get ply => before.ply + 1;

  /// "1.", "1…" style number for this move.
  String get moveNumberLabel {
    final number = before.fullmoves;
    return mover == Side.white ? '$number.' : '$number…';
  }
}

/// The first four FEN fields (board, side, castling, en passant).
String fenKey(String fen) => fen.split(' ').take(4).join(' ');

/// The whole tree. [roots] are the first moves; the first is the main line.
class MoveTree {
  MoveTree._(this.roots, this.comment, this.start, this.startFen);

  /// No moves, from [startFen] (the standard position when null).
  MoveTree.empty({this.startFen})
    : roots = [],
      comment = '',
      start = _positionOf(startFen);

  /// Reads [pgn]: one game from [startFen] (the standard position when null),
  /// with variations, comments and NAGs; headers are ignored. A move that does
  /// not replay ends its branch there, as the server only stores files that
  /// replay.
  factory MoveTree.parse(String pgn, {String? startFen}) {
    final start = _positionOf(startFen);
    if (pgn.trim().isEmpty) return MoveTree.empty(startFen: startFen);
    final game = PgnGame.parsePgn(pgn, initHeaders: () => <String, String>{});
    final roots = <MoveNode>[];
    void read(
      PgnNode<PgnNodeData> from,
      MoveNode? parent,
      Position position,
      List<MoveNode> into,
    ) {
      for (final child in from.children) {
        final move = position.parseSan(child.data.san);
        if (move is! NormalMove) continue;
        final (after, san) = position.makeSan(move);
        final starting = child.data.startingComments ?? const <String>[];
        final comments = child.data.comments ?? const <String>[];
        final node = MoveNode._(
          parent: parent,
          move: move,
          san: san,
          before: position,
          after: after,
          comment: [...starting, ...comments].join(' ').trim(),
          nags: [...?child.data.nags],
        );
        into.add(node);
        read(child, node, after, node.children);
      }
    }

    read(game.moves, null, start, roots);
    return MoveTree._(roots, game.comments.join(' ').trim(), start, startFen);
  }

  /// A FEN that does not read falls back to the standard position: the server
  /// validated it, so this only guards against a broken cache.
  static Position _positionOf(String? fen) {
    if (fen == null || fen.trim().isEmpty) return Chess.initial;
    try {
      return Chess.fromSetup(Setup.parseFen(fen));
    } on Object {
      return Chess.initial;
    }
  }

  final List<MoveNode> roots;

  /// The position before the first move, and its FEN (null: the standard
  /// position).
  final Position start;
  final String? startFen;

  /// When set, the main line is a game's moves and stays as it is: its moves
  /// cannot be deleted or pushed down, and it cannot be made longer. Comments
  /// on it and variations off it can still be written.
  bool lockMainLine = false;

  /// The comment before the first move.
  String comment;

  bool get isEmpty => roots.isEmpty;

  /// The moves with a note, in the order a PGN viewer shows them: a move,
  /// then its alternatives with their lines, then the main line goes on.
  List<MoveNode> get commented {
    final found = <MoveNode>[];
    void line(List<MoveNode> siblings) {
      if (siblings.isEmpty) return;
      final main = siblings.first;
      if (main.note.isNotEmpty) found.add(main);
      for (final alternative in siblings.skip(1)) {
        if (alternative.note.isNotEmpty) found.add(alternative);
        line(alternative.children);
      }
      line(main.children);
    }

    line(roots);
    return found;
  }

  /// The replies after [node], or the first moves for null.
  List<MoveNode> childrenOf(MoveNode? node) => node?.children ?? roots;

  /// The position after [node], or the start position for null.
  Position positionAfter(MoveNode? node) => node?.after ?? start;

  /// Whether [node] is on the main line: the first move from the start, and
  /// always the first reply after that.
  bool isMainLine(MoveNode node) {
    for (MoveNode? n = node; n != null; n = n.parent) {
      if (!identical(childrenOf(n.parent).firstOrNull, n)) return false;
    }
    return true;
  }

  /// Whether a move may be played after [parent] (null: from the start). With
  /// [lockMainLine], not after the main line's last move.
  bool canPlayAfter(MoveNode? parent) {
    if (!lockMainLine) return true;
    final children = childrenOf(parent);
    if (children.isNotEmpty) return true;
    return parent != null && !isMainLine(parent);
  }

  /// Whether [node] may be deleted.
  bool canDelete(MoveNode node) => !lockMainLine || !isMainLine(node);

  /// Whether [node] may become the first among its siblings.
  bool canPromote(MoveNode node) {
    final siblings = childrenOf(node.parent);
    if (identical(siblings.firstOrNull, node)) return false;
    return !lockMainLine || !isMainLine(siblings.first);
  }

  /// Plays [move] after [parent] (null: from the start) and returns its node:
  /// the existing one when the move is already there, else a new last
  /// variation. Null when the move is not legal there.
  MoveNode? play(MoveNode? parent, NormalMove move) {
    final position = positionAfter(parent);
    if (!position.isLegal(move)) return null;
    final siblings = childrenOf(parent);
    for (final node in siblings) {
      if (node.move == move) return node;
    }
    if (!canPlayAfter(parent)) return null;
    final (after, san) = position.makeSan(move);
    final node = MoveNode._(
      parent: parent,
      move: move,
      san: san,
      before: position,
      after: after,
    );
    siblings.add(node);
    return node;
  }

  /// Removes [node] with everything after it, unless [canDelete] says no.
  void delete(MoveNode node) {
    if (canDelete(node)) childrenOf(node.parent).remove(node);
  }

  /// Makes [node] the first (main) move among its siblings, unless
  /// [canPromote] says no.
  void promote(MoveNode node) {
    if (!canPromote(node)) return;
    final siblings = childrenOf(node.parent);
    if (siblings.remove(node)) siblings.insert(0, node);
  }

  /// Every node, depth first in tree order.
  Iterable<MoveNode> get nodes sync* {
    final stack = [...roots.reversed];
    while (stack.isNotEmpty) {
      final node = stack.removeLast();
      yield node;
      stack.addAll(node.children.reversed);
    }
  }

  int get length => nodes.length;

  /// The tree as PGN movetext with variations, comments and NAGs.
  String toPgn() {
    if (roots.isEmpty && comment.isEmpty) return '';
    final root = PgnNode<PgnNodeData>();
    void write(List<MoveNode> nodes, PgnNode<PgnNodeData> into) {
      for (final node in nodes) {
        final child = PgnChildNode(
          PgnNodeData(
            san: node.san,
            comments: node.comment.isEmpty ? null : [node.comment],
            nags: node.nags.isEmpty ? null : node.nags,
          ),
        );
        into.children.add(child);
        write(node.children, child);
      }
    }

    write(roots, root);
    final fen = startFen;
    final pgn = PgnGame(
      // The FEN only numbers the moves from the position; the server keeps the
      // position itself and refuses it in the text, so the tags are cut off.
      headers: fen == null
          ? const <String, String>{}
          : {'SetUp': '1', 'FEN': fen},
      moves: root,
      comments: comment.isEmpty ? const [] : [comment],
    ).makePgn();
    return pgn
        .split('\n')
        .where((line) => !line.startsWith('['))
        .join('\n')
        .trim();
  }
}
