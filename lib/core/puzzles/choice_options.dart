// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Multiple-choice tactics: the move of the solution and two wrong ones to
/// pick from. The server works them out (the moves a player of the puzzle's
/// rating would most likely try, checked by the engine) and keeps them with
/// the puzzle; the device runs no engine for them.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/tactics_api.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One move to pick.
@immutable
class ChoiceOption {
  const ChoiceOption({required this.move, required this.right, this.reply});

  final NormalMove move;

  /// The solution's move.
  final bool right;

  /// The opponent's best answer to a wrong move, to show why it fails; null
  /// for the right one, or when there is none.
  final NormalMove? reply;
}

/// The three moves offered, in the order shown.
typedef ChoiceOptions = List<ChoiceOption>;

/// Asks the server for a puzzle's choices once and keeps them for the
/// session. A failed request is forgotten, so the next ask tries again.
class ChoiceOptionPicker {
  ChoiceOptionPicker(this._api);

  final TacticsApi _api;
  final Map<String, Future<List<List<TacticsChoice>>>> _cache = {};

  /// The options of the solution's step [step] of [run] (0 = the first move
  /// the solver makes). Moves that are not legal there are left out. Throws
  /// an `ApiError`, or a `StateError` when the server has no such puzzle.
  Future<ChoiceOptions> options(PuzzleRun run, int step) async {
    final steps = await _steps(run);
    var position = run.start;
    for (final move in run.solution.take(step)) {
      position = position.play(move);
    }
    final index = step ~/ 2;
    if (index >= steps.length) return const [];
    NormalMove? legal(String? uci, Position at) {
      final move = uci == null ? null : Move.parse(uci);
      return move is NormalMove && at.isLegal(move) ? move : null;
    }

    return [
      for (final choice in steps[index])
        if (legal(choice.moveUci, position) case final move?)
          ChoiceOption(
            move: move,
            right: choice.right,
            reply: legal(choice.replyUci, position.play(move)),
          ),
    ];
  }

  /// Asks for [run]'s choices ahead, so they are there when it comes up.
  void prefetch(PuzzleRun run) =>
      unawaited(_steps(run).then((_) {}, onError: (Object _) {}));

  Future<List<List<TacticsChoice>>> _steps(PuzzleRun run) {
    final id = run.puzzle.id;
    if (_cache[id] case final cached?) return cached;
    final request = _api
        .choices(id)
        .then((steps) => steps ?? (throw StateError('no puzzle $id')));
    _cache[id] = request;
    unawaited(
      request.then(
        (_) {},
        onError: (Object _) {
          _cache.removeWhere((key, cached) => identical(cached, request));
        },
      ),
    );
    return request;
  }
}

/// The picker of a multiple-choice session.
final choiceOptionPickerProvider = Provider.autoDispose<ChoiceOptionPicker>(
  (ref) => ChoiceOptionPicker(ref.watch(tacticsApiProvider)),
);
