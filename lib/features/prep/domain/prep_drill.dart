// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The drill of a prep, for the same day or the evening before: no spaced
/// repetition, one sitting that repeats lines until they sit.
library;

import 'dart:math';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/features/prep/domain/prep_tree.dart';
import 'package:dartchess/dartchess.dart';

/// How the drill goes through the lines.
enum DrillMode {
  /// Through each line from the start with its notes; the student follows,
  /// nothing is played from memory.
  learn,

  /// The lines in random order without notes, from memory. A missed line
  /// comes back in the same sitting; the sitting ends when every move is
  /// known (played from memory twice in a row).
  recall,

  /// One pass over every line just before the game, then the missed ones
  /// once more.
  check,
}

/// A move of the student is known after this many moves from memory in a row.
const int knownStreak = 2;

/// The key of a student's move for drill progress: position and move.
String moveKey(String positionKey, String uci) => '$positionKey|$uci';

/// What happened to a move the student played.
enum DrillMoveOutcome { correct, wrong, corrected }

/// The drill's state: which line, how far into it, and what is known. Pure;
/// the screen drives it and reports moves to the server.
class PrepDrill {
  PrepDrill({
    required this.lines,
    required this.student,
    required this.mode,
    Map<String, int>? streaks,
    Random? random,
  }) : _streaks = {...?streaks},
       _random = random ?? Random() {
    _queue = switch (mode) {
      DrillMode.learn ||
      DrillMode.check => [for (var i = 0; i < lines.length; i++) i],
      DrillMode.recall => [
        for (var i = 0; i < lines.length; i++)
          if (!lineKnown(i)) i,
      ]..shuffle(_random),
    };
    // Everything known already: recall goes through all lines once more.
    if (_queue.isEmpty && mode == DrillMode.recall) {
      _queue = [for (var i = 0; i < lines.length; i++) i]..shuffle(_random);
      _onePass = true;
    }
    _startLine();
  }

  /// Streaks from the server: the last result per move.
  static Map<String, int> streaksOf(List<PrepMoveProgress>? progress) => {
    for (final p in progress ?? const <PrepMoveProgress>[])
      moveKey(p.fen, p.moveUci): p.streak,
  };

  final List<PrepLine> lines;
  final Side student;
  final DrillMode mode;
  final Map<String, int> _streaks;
  final Random _random;

  late List<int> _queue;
  bool _onePass = false;
  final Set<int> _missedInCheck = {};
  bool _secondCheckRound = false;

  int _line = -1;
  int _ply = 0;
  bool _wrong = false;
  bool _lineMissed = false;

  /// Lines done in this sitting, and moves missed.
  int linesDone = 0;
  int mistakes = 0;

  /// The current line's index in [lines]; -1 when finished.
  int get lineIndex => _line;

  PrepLine? get line => _line < 0 ? null : lines[_line];

  /// Moves of the current line already on the board.
  int get ply => _ply;

  bool get finished => _line < 0;

  /// The student played a wrong move and has to play the right one.
  bool get wrong => _wrong;

  /// Lines still to come after the current one.
  int get remaining => _queue.length;

  /// The position on the board.
  Position get position =>
      _ply == 0 ? Chess.initial : line!.nodes[_ply - 1].after;

  /// The move played last, for highlighting it.
  PrepNode? get lastNode => _ply == 0 ? null : line!.nodes[_ply - 1];

  /// The next move of the line, or null at its end.
  PrepNode? get next =>
      line == null || _ply >= line!.nodes.length ? null : line!.nodes[_ply];

  /// Whether the student is to play the next move.
  bool get studentToMove => next != null && next!.mover == student;

  /// The line is played to its end.
  bool get lineComplete => line != null && next == null;

  int streakOf(PrepNode node) =>
      _streaks[moveKey(node.positionKey, node.uci)] ?? 0;

  bool moveKnown(PrepNode node) => streakOf(node) >= knownStreak;

  bool lineKnown(int index) =>
      lines[index].studentMoves(student).every(moveKnown);

  /// Lines whose moves are all known.
  int get knownLines =>
      [for (var i = 0; i < lines.length; i++) i].where(lineKnown).length;

  /// Plays the opponent's next move, or in [DrillMode.learn] any next move.
  void advance() {
    if (next == null) return;
    if (mode != DrillMode.learn && studentToMove) return;
    _ply++;
  }

  /// One step back while learning.
  void back() {
    if (mode == DrillMode.learn && _ply > 0) _ply--;
  }

  /// The student played [uci] on their turn.
  DrillMoveOutcome play(String uci) {
    final node = next!;
    if (node.uci != uci) {
      if (!_wrong) {
        mistakes++;
        _streaks[moveKey(node.positionKey, node.uci)] = 0;
      }
      _wrong = true;
      _lineMissed = true;
      return DrillMoveOutcome.wrong;
    }
    final corrected = _wrong;
    _wrong = false;
    _ply++;
    if (corrected) return DrillMoveOutcome.corrected;
    final key = moveKey(node.positionKey, node.uci);
    _streaks[key] = (_streaks[key] ?? 0) + 1;
    return DrillMoveOutcome.correct;
  }

  /// Ends the current line and starts the next one.
  void nextLine() {
    if (_line < 0) return;
    linesDone++;
    switch (mode) {
      case DrillMode.learn:
        break;
      case DrillMode.recall:
        // A line comes back until its moves are known, at the end of the
        // queue so other lines come first.
        if (!_onePass && !lineKnown(_line)) _queue.add(_line);
      case DrillMode.check:
        if (_lineMissed && !_secondCheckRound) _missedInCheck.add(_line);
    }
    if (_queue.isEmpty && mode == DrillMode.check && !_secondCheckRound) {
      _secondCheckRound = true;
      _queue = [..._missedInCheck];
    }
    _startLine();
  }

  void _startLine() {
    _ply = 0;
    _wrong = false;
    _lineMissed = false;
    _line = _queue.isEmpty ? -1 : _queue.removeAt(0);
  }
}
