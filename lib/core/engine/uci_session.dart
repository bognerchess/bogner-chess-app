// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The UCI conversation with a local engine: one search at a time, its best
/// lines as they deepen. Pure Dart, so the protocol is tested without the
/// native engine.
library;

import 'dart:async';

import 'package:bogner_chess/core/analysis/eval_score.dart';
import 'package:flutter/foundation.dart';

/// One of the engine's best lines in a position.
@immutable
class EngineLine {
  const EngineLine({
    required this.rank,
    required this.depth,
    required this.eval,
    required this.movesUci,
  });

  /// 1 for the best line.
  final int rank;
  final int depth;

  /// From White's point of view.
  final EvalScore eval;

  /// The line, starting with the move to play now. Never empty.
  final List<String> movesUci;
}

/// What the engine says about one position so far.
@immutable
class EngineAnalysis {
  const EngineAnalysis({required this.fen, required this.lines});

  final String fen;

  /// The best lines, best first.
  final List<EngineLine> lines;

  int get depth => lines.isEmpty ? 0 : lines.first.depth;

  EvalScore? get eval => lines.isEmpty ? null : lines.first.eval;
}

/// Reads an `info ... multipv N score ... pv ...` line. Null for any other
/// line, and for bounds (`lowerbound`/`upperbound`), which are not final.
/// [whiteToMove] turns the engine's side-to-move score into White's view.
EngineLine? parseInfoLine(String line, {required bool whiteToMove}) {
  if (!line.startsWith('info ')) return null;
  final words = line.split(' ');
  int? depth;
  var rank = 1;
  EvalScore? eval;
  List<String>? pv;
  for (var i = 1; i < words.length; i++) {
    switch (words[i]) {
      case 'depth' when i + 1 < words.length:
        depth = int.tryParse(words[++i]);
      case 'multipv' when i + 1 < words.length:
        rank = int.tryParse(words[++i]) ?? 1;
      case 'score' when i + 2 < words.length:
        final kind = words[++i];
        final value = int.tryParse(words[++i]);
        if (value == null) return null;
        final sign = whiteToMove ? 1 : -1;
        if (kind == 'cp') eval = EvalScore.cp(value * sign);
        if (kind == 'mate') {
          if (value == 0) return null; // checkmate on the board: no line
          eval = EvalScore.mate(value * sign);
        }
      case 'lowerbound' || 'upperbound':
        return null;
      case 'pv':
        pv = words.sublist(i + 1).where((w) => w.isNotEmpty).toList();
        i = words.length;
    }
  }
  if (depth == null || eval == null || pv == null || pv.isEmpty) return null;
  return EngineLine(rank: rank, depth: depth, eval: eval, movesUci: pv);
}

/// Sends commands through [send] and is fed every engine output line with
/// [onLine]. A new [analyse] stops the search before it; whatever that
/// search still prints, up to its `bestmove`, is dropped.
class UciSession {
  UciSession(this.send);

  final void Function(String command) send;

  bool _searching = false;

  /// Searches stopped whose `bestmove` has not come yet.
  int _stale = 0;
  _Search? _current;

  /// The best [lines] lines in [fen], deepening until [depth] or [time].
  /// The stream ends when the search does or a newer one starts.
  Stream<EngineAnalysis> analyse(
    String fen, {
    int lines = 3,
    int depth = 22,
    Duration time = const Duration(seconds: 8),
  }) {
    stop();
    final search = _Search(fen, whiteToMove: fen.split(' ')[1] == 'w');
    _current = search;
    send('setoption name MultiPV value $lines');
    send('position fen $fen');
    send('go depth $depth movetime ${time.inMilliseconds}');
    _searching = true;
    return search.controller.stream;
  }

  /// Ends the current search, if any.
  void stop() {
    final current = _current;
    _current = null;
    unawaited(current?.controller.close());
    if (_searching) {
      send('stop');
      _stale++;
      _searching = false;
    }
  }

  void onLine(String line) {
    if (line.startsWith('bestmove')) {
      if (_stale > 0) {
        _stale--;
      } else {
        _searching = false;
        final current = _current;
        _current = null;
        unawaited(current?.controller.close());
      }
      return;
    }
    if (_stale > 0) return;
    final current = _current;
    if (current == null) return;
    final parsed = parseInfoLine(line, whiteToMove: current.whiteToMove);
    if (parsed == null) return;
    // A deeper best line starts a new set: the others follow at that depth.
    if (parsed.rank == 1) {
      current.lines.removeWhere((_, l) => l.depth < parsed.depth);
    }
    current.lines[parsed.rank] = parsed;
    current.controller.add(
      EngineAnalysis(
        fen: current.fen,
        lines: [
          for (final rank in current.lines.keys.toList()..sort())
            current.lines[rank]!,
        ],
      ),
    );
  }
}

class _Search {
  _Search(this.fen, {required this.whiteToMove});

  final String fen;
  final bool whiteToMove;
  final Map<int, EngineLine> lines = {};
  // Closed by UciSession when the search ends or a newer one starts.
  // ignore: close_sinks
  final StreamController<EngineAnalysis> controller =
      StreamController<EngineAnalysis>();
}
