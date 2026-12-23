// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The position and moves as the Maia 3 network sees them. Pure Dart, so it
/// is tested against vectors made with the reference implementation.
///
/// The board is seen from the side to move: when Black moves it is mirrored
/// (ranks flipped, colours swapped). Each of the 64 squares (a1 = 0) has 12
/// channels: the mover's pawn, knight, bishop, rook, queen, king, then the
/// opponent's. A move is from * 64 + to in that mirrored view; promotions
/// follow at 4096 as {file}7{file}8{q,r,b,n}.
library;

import 'dart:typed_data';

import 'package:dartchess/dartchess.dart';

const int maiaChannels = 12;
const int maiaMoveCount = 4352;

const _roles = [
  Role.pawn,
  Role.knight,
  Role.bishop,
  Role.rook,
  Role.queen,
  Role.king,
];
const _promotions = [Role.queen, Role.rook, Role.bishop, Role.knight];

int _view(Square square, Side turn) =>
    turn == Side.white ? square.value : square.value ^ 56;

/// The network's input for [position]: 64 x 12, one-hot.
Float32List encodeBoard(Position position) {
  final tokens = Float32List(64 * maiaChannels);
  final turn = position.turn;
  for (final (square, piece) in position.board.pieces) {
    final channel = _roles.indexOf(piece.role) + (piece.color == turn ? 0 : 6);
    tokens[_view(square, turn) * maiaChannels + channel] = 1;
  }
  return tokens;
}

/// Every legal move of [position] in UCI (castling as the king's two-square
/// step, e1g1), with its index in the network's output.
Map<String, int> legalMoveIndices(Position position) {
  final turn = position.turn;
  final indices = <String, int>{};
  for (final MapEntry(key: from, value: targets)
      in position.legalMoves.entries) {
    final piece = position.board.pieceAt(from)!;
    for (var to in targets.squares) {
      final rook = position.board.pieceAt(to);
      if (piece.role == Role.king &&
          rook != null &&
          rook.color == turn &&
          rook.role == Role.rook) {
        // dartchess writes castling king-to-rook; the network knows e1g1.
        final file = to.file.value > from.file.value ? 6 : 2;
        to = Square.fromCoords(File(file), from.rank);
      }
      final f = _view(from, turn);
      final t = _view(to, turn);
      final lastRank = turn == Side.white ? Rank.eighth : Rank.first;
      if (piece.role == Role.pawn && to.rank == lastRank) {
        for (final (i, role) in _promotions.indexed) {
          final uci = '${from.name}${to.name}${role.letter}';
          indices[uci] = 4096 + (f % 8) * 32 + (t % 8) * 4 + i;
        }
      } else {
        indices['${from.name}${to.name}'] = f * 64 + t;
      }
    }
  }
  return indices;
}
