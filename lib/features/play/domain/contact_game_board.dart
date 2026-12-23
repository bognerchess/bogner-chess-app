// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';

/// A game's moves replayed on the device, to show the board after any ply.
/// The server's FEN decides the live position; the replay only serves the
/// earlier ones and the highlight of the last move.
@immutable
class ContactGameBoard {
  const ContactGameBoard._(this.positions, this.moves);

  factory ContactGameBoard.of(ContactGame game) {
    final positions = <Position>[Chess.initial];
    final moves = <Move>[];
    for (final uci in game.movesUci) {
      final move = Move.parse(uci);
      if (move == null || !positions.last.isLegal(move)) break;
      moves.add(move);
      positions.add(positions.last.play(move));
    }
    // The live position is the server's.
    final live = _parse(game.fen);
    if (live != null) {
      if (moves.length == game.movesUci.length) {
        positions[positions.length - 1] = live;
      } else {
        // A replay that broke off: only the live position is known.
        return ContactGameBoard._([live], const []);
      }
    }
    return ContactGameBoard._(positions, moves);
  }

  /// After 0, 1, … plies; the last one is the live position.
  final List<Position> positions;

  /// The moves that lead from one position to the next.
  final List<Move> moves;

  int get plies => positions.length - 1;

  Position get live => positions.last;

  /// The board after [ply] plies; out of range is clamped.
  Position at(int ply) => positions[ply.clamp(0, plies)];

  /// The move that led to the board after [ply], for the highlight.
  Move? moveBefore(int ply) =>
      ply <= 0 || ply > moves.length ? null : moves[ply - 1];

  static Position? _parse(String fen) {
    try {
      return Chess.fromSetup(Setup.parseFen(fen));
    } on Object {
      return null;
    }
  }
}

/// [move] as the server wants it: from and to square, plus the promotion
/// piece; castling as the king's two-square move (e1g1, e8c8), whichever way
/// the board reported it.
String contactMoveUci(Position position, NormalMove move) {
  final piece = position.board.pieceAt(move.from);
  final target = position.board.pieceAt(move.to);
  if (piece?.role == Role.king &&
      target != null &&
      target.role == Role.rook &&
      target.color == piece!.color) {
    // King onto its own rook: castling towards that rook.
    final kingSide = move.to.file > move.from.file;
    final to = Square.fromCoords(kingSide ? File.g : File.c, move.from.rank);
    return NormalMove(from: move.from, to: to).uci;
  }
  return move.uci;
}
