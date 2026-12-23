// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// A free board from one position: the student plays moves for both sides,
/// steps back and forth, and the device's engine says what each position is
/// worth.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:bogner_chess/core/engine/local_engine.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/engine/local_engine.dart'
    show EngineAnalysis, EngineLine;

/// Where the board starts: a FEN, the side at the bottom, and a game's moves
/// from there (UCI, space-separated; empty for a free board).
typedef AnalysisStart = ({String fen, Side orientation, String moves});

@immutable
class AnalysisBoardState {
  const AnalysisBoardState({
    required this.positions,
    required this.moves,
    required this.index,
    this.gamePositions = const [],
    this.gameMoves = const [],
    this.analysis,
    this.engineFailed = false,
  });

  /// The game the board was opened with, when it was: its positions and
  /// moves, to come back to after trying other moves.
  final List<Position> gamePositions;
  final List<NormalMove> gameMoves;

  /// The start position and the one after each move.
  final List<Position> positions;

  /// The moves played from the start; `moves[i]` leads to `positions[i + 1]`.
  final List<NormalMove> moves;

  /// Which of [positions] is on the board.
  final int index;

  /// The engine's view of the shown position, once it has one.
  final EngineAnalysis? analysis;
  final bool engineFailed;

  Position get position => positions[index];
  NormalMove? get lastMove => index == 0 ? null : moves[index - 1];
  bool get canBack => index > 0;
  bool get canForward => index < moves.length;

  /// The moves on the board are no longer the game's.
  bool get offGame =>
      gameMoves.isNotEmpty &&
      (moves.length != gameMoves.length ||
          !Iterable<int>.generate(moves.length)
              .every((i) => moves[i] == gameMoves[i]));

  /// "12. Nf3" for the move that led to the shown position; null at the start.
  String? get lastMoveSan {
    if (index == 0) return null;
    final before = positions[index - 1];
    final (_, san) = before.makeSan(moves[index - 1]);
    final number = before.fullmoves;
    return before.turn == Side.white ? '$number. $san' : '$number… $san';
  }

  AnalysisBoardState copyWith({
    List<Position>? positions,
    List<NormalMove>? moves,
    int? index,
    EngineAnalysis? analysis,
    bool clearAnalysis = false,
    bool? engineFailed,
  }) => AnalysisBoardState(
    positions: positions ?? this.positions,
    moves: moves ?? this.moves,
    index: index ?? this.index,
    gamePositions: gamePositions,
    gameMoves: gameMoves,
    analysis: clearAnalysis ? null : (analysis ?? this.analysis),
    engineFailed: engineFailed ?? this.engineFailed,
  );
}

final analysisBoardProvider = NotifierProvider.autoDispose
    .family<AnalysisBoardController, AnalysisBoardState, AnalysisStart>(
      AnalysisBoardController.new,
    );

class AnalysisBoardController extends Notifier<AnalysisBoardState> {
  AnalysisBoardController(this.start);

  final AnalysisStart start;

  static const _log = Log('analysis-board');

  StreamSubscription<EngineAnalysis>? _search;

  @override
  AnalysisBoardState build() {
    // The engine lives as long as the board does.
    final engine = ref.watch(localEngineProvider);
    ref.onDispose(() {
      unawaited(_search?.cancel());
      engine.stop();
    });
    final position = Chess.fromSetup(Setup.parseFen(start.fen));
    // The game's moves, as far as they are legal.
    final positions = <Position>[position];
    final moves = <NormalMove>[];
    for (final uci in start.moves.split(' ').where((m) => m.isNotEmpty)) {
      final move = uci.length >= 4 ? Move.parse(uci) : null;
      if (move is! NormalMove || !positions.last.isLegal(move)) break;
      positions.add(positions.last.play(move));
      moves.add(move);
    }
    scheduleMicrotask(() => _analyse(position));
    return AnalysisBoardState(
      positions: List.unmodifiable(positions),
      moves: List.unmodifiable(moves),
      index: 0,
      gamePositions: List.unmodifiable(positions),
      gameMoves: List.unmodifiable(moves),
    );
  }

  /// Back to the game's moves, at the last position the board shared with
  /// the game.
  void backToGame() {
    if (!state.offGame) return;
    var shared = 0;
    while (shared < state.moves.length &&
        shared < state.gameMoves.length &&
        state.moves[shared] == state.gameMoves[shared]) {
      shared++;
    }
    state = state.copyWith(
      positions: state.gamePositions,
      moves: state.gameMoves,
      index: math.min(shared, state.index),
      clearAnalysis: true,
    );
    _analyse(state.position);
  }

  /// Plays [move] in the shown position. The next move of the line on the
  /// board, or of the game, only steps forward and keeps the moves after it;
  /// any other move drops them.
  void play(NormalMove move) {
    final position = state.position;
    if (!position.isLegal(move)) return;
    // Castling as king to rook, the way the game's moves are stored.
    final played = position.normalizeMove(move) as NormalMove;
    final index = state.index;
    if (index < state.moves.length && state.moves[index] == played) {
      forward();
      return;
    }
    final line = [...state.moves.take(index), played];
    final inGame =
        line.length <= state.gameMoves.length &&
        Iterable<int>.generate(line.length)
            .every((i) => line[i] == state.gameMoves[i]);
    if (inGame) {
      state = state.copyWith(
        positions: state.gamePositions,
        moves: state.gameMoves,
        index: index + 1,
        clearAnalysis: true,
      );
      _analyse(state.position);
      return;
    }
    final next = position.play(played);
    state = state.copyWith(
      positions: [...state.positions.take(index + 1), next],
      moves: line,
      index: index + 1,
      clearAnalysis: true,
    );
    _analyse(next);
  }

  /// Plays the first move of the engine's line [line].
  void playLine(EngineLine line) {
    final move = Move.parse(line.movesUci.first);
    if (move is NormalMove) play(move);
  }

  void back() => _goTo(state.index - 1);
  void forward() => _goTo(state.index + 1);
  void toStart() => _goTo(0);

  void _goTo(int index) {
    if (index < 0 || index >= state.positions.length || index == state.index) {
      return;
    }
    state = state.copyWith(index: index, clearAnalysis: true);
    _analyse(state.position);
  }

  void _analyse(Position position) {
    unawaited(_search?.cancel());
    _search = null;
    if (!ref.mounted) return;
    if (position.isGameOver) return;
    final fen = position.fen;
    _search = ref
        .read(localEngineProvider)
        .analyse(fen)
        .listen(
          (analysis) {
            if (!ref.mounted || state.position.fen != fen) return;
            state = state.copyWith(analysis: analysis, engineFailed: false);
          },
          onError: (Object error, StackTrace stack) {
            _log.warning('analysis failed', error: error, stackTrace: stack);
            if (ref.mounted) state = state.copyWith(engineFailed: true);
          },
        );
  }
}
