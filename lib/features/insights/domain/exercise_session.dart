// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// A round of exercises from the student's own mistakes: the position before
/// each mistake, the student finds the engine's better move.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/exercises_api.dart';
import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart' show PuzzleTally;
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/exercises_api.dart' show MistakeExercise;

/// One exercise ready to solve.
@immutable
class ExercisePuzzle {
  const ExercisePuzzle({
    required this.exercise,
    required this.position,
    required this.solution,
  });

  final MistakeExercise exercise;

  /// The position before the mistake, the student to move.
  final Position position;

  /// The engine's better move in [position].
  final NormalMove solution;
}

/// The position before [exercise]'s mistake with its solution; null when the
/// moves do not replay to a position where the solution is legal and the
/// student is to move.
ExercisePuzzle? puzzleOf(MistakeExercise exercise) {
  try {
    Position position = exercise.startingFen == null
        ? Chess.initial
        : Chess.fromSetup(Setup.parseFen(exercise.startingFen!));
    var played = 0;
    for (final node in PgnGame.parsePgn(exercise.movesPgn).moves.mainline()) {
      if (played == exercise.ply - 1) break;
      final move = position.parseSan(node.san);
      if (move == null) return null;
      position = position.play(move);
      played++;
    }
    if (played != exercise.ply - 1) return null;
    if ((position.turn == Side.white) != exercise.white) return null;
    final solution = position.parseSan(exercise.bestSan);
    if (solution is! NormalMove) return null;
    return ExercisePuzzle(
      exercise: exercise,
      position: position,
      solution: solution,
    );
  } on Object {
    return null;
  }
}

/// Where the student is with the current puzzle.
enum ExerciseStatus {
  /// Waiting for a move.
  solving,

  /// A move other than the stored solution is being checked by the engine.
  checking,

  /// The last move was not the solution; try again.
  wrong,

  /// Found.
  solved,

  /// Found, and the engine's line goes on: the opponent's reply, then the
  /// student's next move. The result is recorded already.
  following,

  /// Given up: the solution is shown.
  revealed,
}

@immutable
class ExerciseState {
  const ExerciseState({
    this.puzzles = const [],
    this.index = 0,
    this.status = ExerciseStatus.solving,
    this.position,
    this.lastMove,
    this.attempts = 0,
    this.solved = 0,
    this.loading = true,
    this.error,
    this.acceptedSan,
    this.weaker = false,
    this.checkFailed = false,
    this.comesBackAt,
    this.line = const [],
    this.lineMissed = false,
    this.lineDone = false,
    this.tally = const PuzzleTally(),
    this.rewardLane,
    this.rewardPoints,
  });

  final List<ExercisePuzzle> puzzles;
  final int index;
  final ExerciseStatus status;

  /// The board now: the puzzle's position, or after the solution once
  /// solved.
  final Position? position;
  final NormalMove? lastMove;

  /// Wrong moves on the current puzzle.
  final int attempts;

  /// Puzzles solved in this session.
  final int solved;
  final bool loading;
  final ApiError? error;

  /// Solved with a move other than the stored solution, that the engine
  /// found as good; its SAN.
  final String? acceptedSan;

  /// The accepted move is a little weaker than the solution.
  final bool weaker;

  /// The last move could not be checked.
  final bool checkFailed;

  /// When the current position is due again, once the server has the result.
  final DateTime? comesBackAt;

  /// The moves of the engine's line still to play after the solve, the next
  /// first; empty when there is none or it is played out.
  final List<NormalMove> line;

  /// The student's last move in the line was not the engine's.
  final bool lineMissed;

  /// The line was played to its end.
  final bool lineDone;

  /// The session: first tries right and wrong, in a row, and the points.
  final PuzzleTally tally;

  /// What the current position's result gave, once saved; null when it gave
  /// nothing.
  final RewardLane? rewardLane;
  final double? rewardPoints;

  ExercisePuzzle? get puzzle => index < puzzles.length ? puzzles[index] : null;

  /// Nothing left that is due or new.
  bool get finished => !loading && error == null && index >= puzzles.length;

  ExerciseState copyWith({
    int? index,
    ExerciseStatus? status,
    Position? position,
    NormalMove? lastMove,
    bool clearLastMove = false,
    int? attempts,
    int? solved,
    String? acceptedSan,
    bool weaker = false,
    bool checkFailed = false,
    DateTime? comesBackAt,
    List<NormalMove>? line,
    bool lineMissed = false,
    bool? lineDone,
    PuzzleTally? tally,
    RewardLane? rewardLane,
    double? rewardPoints,
  }) => ExerciseState(
    puzzles: puzzles,
    index: index ?? this.index,
    status: status ?? this.status,
    position: position ?? this.position,
    lastMove: clearLastMove ? null : (lastMove ?? this.lastMove),
    attempts: attempts ?? this.attempts,
    solved: solved ?? this.solved,
    loading: false,
    acceptedSan: acceptedSan,
    weaker: weaker,
    checkFailed: checkFailed,
    comesBackAt: comesBackAt ?? this.comesBackAt,
    line: line ?? this.line,
    lineMissed: lineMissed,
    lineDone: lineDone ?? this.lineDone,
    tally: tally ?? this.tally,
    rewardLane: rewardLane ?? this.rewardLane,
    rewardPoints: rewardPoints ?? this.rewardPoints,
  );
}

/// Which round: the scope's games, and one kind of mistake or all.
typedef ExerciseKey = ({GameScope scope, MistakePattern? pattern});

/// How far the student is with the exercises of a scope: practised, due,
/// mastered, and how many today.
final exerciseProgressProvider = FutureProvider.autoDispose
    .family<ExerciseProgressSummary, GameScope>((ref, scope) {
      final now = DateTime.now();
      return ref
          .watch(exercisesApiProvider)
          .progress(scope, today: DateTime(now.year, now.month, now.day));
    }, retry: (_, _) => null);

final exerciseSessionProvider = NotifierProvider.autoDispose
    .family<ExerciseSession, ExerciseState, ExerciseKey>(ExerciseSession.new);

class ExerciseSession extends Notifier<ExerciseState> {
  ExerciseSession(this.key);

  final ExerciseKey key;

  static const _log = Log('exercises');

  /// Exercises fetched at a time.
  static const int batch = 20;

  @override
  ExerciseState build() {
    unawaited(_load());
    return const ExerciseState();
  }

  /// One queue: due positions first, then new ones, fetched [batch] at a
  /// time. A position tried and not due yet ends it: it is not practised
  /// before its time.
  Future<void> _load() async {
    try {
      final exercises = await ref
          .read(exercisesApiProvider)
          .exercises(key.scope, pattern: key.pattern, first: batch);
      if (!ref.mounted) return;
      final seen = {
        for (final p in state.puzzles) (p.exercise.gameId, p.exercise.ply),
      };
      final more = [
        for (final exercise in exercises)
          if ((exercise.due || exercise.box == null) &&
              !seen.contains((exercise.gameId, exercise.ply)))
            ?puzzleOf(exercise),
      ];
      final puzzles = [...state.puzzles, ...more];
      final index = state.index;
      state = ExerciseState(
        puzzles: puzzles,
        index: index,
        position: index < puzzles.length ? puzzles[index].position : null,
        solved: state.solved,
        loading: false,
        tally: state.tally,
      );
    } on ApiError catch (error) {
      _log.warning('exercises failed', error: error);
      if (!ref.mounted) return;
      state = ExerciseState(loading: false, error: error);
    }
  }

  /// The student's [move] on the current puzzle. The stored solution is
  /// solved at once and the game's own move is wrong at once; any other move
  /// goes to the engine, which accepts it when it is as good.
  void play(NormalMove move) {
    final puzzle = state.puzzle;
    if (puzzle == null) return;
    if (state.status == ExerciseStatus.following) {
      _playOnWith(puzzle, move);
      return;
    }
    if (state.status
        case ExerciseStatus.solved ||
            ExerciseStatus.revealed ||
            ExerciseStatus.checking) {
      return;
    }
    final position = puzzle.position;
    final normal = position.normalizeMove(move) as NormalMove;
    if (normal == position.normalizeMove(puzzle.solution)) {
      state = state.copyWith(
        status: ExerciseStatus.solved,
        position: position.play(normal),
        lastMove: normal,
        solved: state.solved + 1,
        tally: state.attempts == 0 ? state.tally.withResult(right: true) : null,
      );
      _record(puzzle, _solvedResult());
      unawaited(_fetchLine(puzzle, normal));
      return;
    }
    final san = position.makeSan(normal).$2;
    if (_sameSan(san, puzzle.exercise.playedSan)) {
      _wrong();
      return;
    }
    state = state.copyWith(
      status: ExerciseStatus.checking,
      position: position.play(normal),
      lastMove: normal,
    );
    unawaited(_check(puzzle, normal, san));
  }

  Future<void> _check(
    ExercisePuzzle puzzle,
    NormalMove move,
    String san,
  ) async {
    final index = state.index;
    bool stillHere() =>
        ref.mounted &&
        state.index == index &&
        state.status == ExerciseStatus.checking;
    try {
      final check = await ref
          .read(exercisesApiProvider)
          .checkMove(puzzle.exercise.gameId, puzzle.exercise.ply, move.uci);
      if (!stillHere()) return;
      if (check == null) {
        _wrong(failed: true);
      } else if (check.accepted) {
        state = state.copyWith(
          status: ExerciseStatus.solved,
          solved: state.solved + 1,
          acceptedSan: san,
          weaker: !check.asGood,
          tally: state.attempts == 0
              ? state.tally.withResult(right: true)
              : null,
        );
        _record(puzzle, _solvedResult());
        _startLine(check.lineUci);
      } else {
        _wrong();
      }
    } on ApiError catch (error) {
      _log.warning('move check failed', error: error);
      if (!stillHere()) return;
      _wrong(failed: true);
    }
  }

  /// How long the opponent's reply in the line waits, so it reads as a move.
  static const Duration replyDelay = Duration(milliseconds: 600);

  /// The stored solution is solved without asking the engine; it is asked
  /// afterwards, only for the line that follows. Without one the exercise
  /// just ends there.
  Future<void> _fetchLine(ExercisePuzzle puzzle, NormalMove move) async {
    final index = state.index;
    try {
      final check = await ref
          .read(exercisesApiProvider)
          .checkMove(puzzle.exercise.gameId, puzzle.exercise.ply, move.uci);
      if (!ref.mounted ||
          state.index != index ||
          state.status != ExerciseStatus.solved ||
          check == null ||
          !check.accepted) {
        return;
      }
      _startLine(check.lineUci);
    } on ApiError catch (error) {
      _log.warning('line after the solution failed', error: error);
    }
  }

  /// Plays the engine's [lineUci] on from the solved position: the
  /// opponent's moves by themselves, the student's to find. A line that does
  /// not replay legally is left out.
  void _startLine(List<String> lineUci) {
    var position = state.position;
    if (position == null || lineUci.isEmpty) return;
    final moves = <NormalMove>[];
    for (final uci in lineUci) {
      final move = Move.parse(uci);
      if (move is! NormalMove || !position!.isLegal(move)) return;
      moves.add(move);
      position = position.play(move);
    }
    state = _inLine(moves, status: ExerciseStatus.following);
    _replyLater();
  }

  /// The student's [move] in the line: the engine's move goes on, another
  /// one is not played and the engine's is pointed out.
  void _playOnWith(ExercisePuzzle puzzle, NormalMove move) {
    final position = state.position;
    final line = state.line;
    if (position == null || line.isEmpty || !_studentToMove(puzzle)) return;
    if (position.normalizeMove(move) != position.normalizeMove(line.first)) {
      state = _inLine(line, status: ExerciseStatus.following, missed: true);
      return;
    }
    _advance(line);
    if (state.status == ExerciseStatus.following) _replyLater();
  }

  /// Plays the next move of [line] and ends the line after its last.
  void _advance(List<NormalMove> line) {
    final move = line.first;
    final rest = line.sublist(1);
    state = _inLine(
      rest,
      status: rest.isEmpty ? ExerciseStatus.solved : ExerciseStatus.following,
      position: state.position!.play(move),
      lastMove: move,
      done: rest.isEmpty,
    );
  }

  /// The opponent's next move of the line, after [replyDelay].
  void _replyLater() {
    final index = state.index;
    unawaited(
      Future<void>.delayed(replyDelay, () {
        if (!ref.mounted) return;
        final puzzle = state.puzzle;
        if (puzzle == null ||
            state.index != index ||
            state.status != ExerciseStatus.following ||
            state.line.isEmpty ||
            _studentToMove(puzzle)) {
          return;
        }
        _advance(state.line);
      }),
    );
  }

  bool _studentToMove(ExercisePuzzle puzzle) =>
      (state.position?.turn == Side.white) == puzzle.exercise.white;

  /// The state in the line, keeping the verdict on the solving move.
  ExerciseState _inLine(
    List<NormalMove> line, {
    required ExerciseStatus status,
    Position? position,
    NormalMove? lastMove,
    bool missed = false,
    bool done = false,
  }) => state.copyWith(
    status: status,
    position: position,
    lastMove: lastMove,
    acceptedSan: state.acceptedSan,
    weaker: state.weaker,
    line: line,
    lineMissed: missed,
    lineDone: done,
  );

  void _wrong({bool failed = false}) {
    final puzzle = state.puzzle!;
    // The first wrong move of a try is saved at once, so leaving counts.
    final firstMiss = !failed && state.attempts == 0;
    if (firstMiss) _record(puzzle, ExerciseResult.missed);
    state = state.copyWith(
      tally: firstMiss ? state.tally.withResult(right: false) : null,
      status: ExerciseStatus.wrong,
      position: puzzle.position,
      clearLastMove: true,
      attempts: failed ? state.attempts : state.attempts + 1,
      checkFailed: failed,
    );
  }

  static bool _sameSan(String a, String b) =>
      a.replaceAll(RegExp('[+#!?]'), '') == b.replaceAll(RegExp('[+#!?]'), '');

  /// Shows the solution on the board.
  void reveal() {
    final puzzle = state.puzzle;
    if (puzzle == null) return;
    if (state.status
        case ExerciseStatus.solved ||
            ExerciseStatus.following ||
            ExerciseStatus.checking) {
      return;
    }
    state = state.copyWith(
      status: ExerciseStatus.revealed,
      position: puzzle.position,
      clearLastMove: true,
      // A wrong move before counted the try already.
      tally: state.attempts == 0 ? state.tally.withResult(right: false) : null,
    );
    _record(puzzle, ExerciseResult.revealed);
  }

  /// After a wrong move the try was saved as missed already.
  ExerciseResult? _solvedResult() =>
      state.attempts == 0 ? ExerciseResult.solvedFirstTry : null;

  /// Tells the server how the position went, for the repetition, and shows
  /// when it comes back. A failure only means the position comes back as it
  /// was; it never stops the session.
  void _record(ExercisePuzzle puzzle, ExerciseResult? result) {
    if (result == null) return;
    final index = state.index;
    unawaited(() async {
      try {
        final recorded = await ref
            .read(exercisesApiProvider)
            .record(puzzle.exercise.gameId, puzzle.exercise.ply, result);
        if (!ref.mounted) return;
        ref
          ..invalidate(exerciseProgressProvider(key.scope))
          ..invalidate(patternProgressProvider(key.scope))
          ..invalidate(rewardsProvider)
          ..invalidate(dailyQuestsProvider);
        final gave = recorded.lane != null && recorded.points != 0;
        final here = state.index == index;
        state = state.copyWith(
          status: state.status,
          comesBackAt: here ? recorded.dueAt : null,
          acceptedSan: state.acceptedSan,
          weaker: state.weaker,
          checkFailed: state.checkFailed,
          line: state.line,
          lineMissed: state.lineMissed,
          tally: gave ? state.tally.withPoints(recorded.points) : null,
          rewardLane: gave && here ? recorded.lane : null,
          rewardPoints: gave && here ? recorded.points : null,
        );
      } on ApiError catch (error) {
        _log.warning('recording a result failed', error: error);
      }
    }());
  }

  /// The next puzzle; near the end of those loaded, more are fetched.
  void next() {
    final index = state.index + 1;
    state = ExerciseState(
      puzzles: state.puzzles,
      index: index,
      position: index < state.puzzles.length
          ? state.puzzles[index].position
          : null,
      solved: state.solved,
      loading: index >= state.puzzles.length,
      tally: state.tally,
    );
    if (index >= state.puzzles.length) unawaited(_load());
  }

  /// Starts over from the server's order.
  void restart() {
    ref.invalidateSelf();
  }
}
