// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Tactics: the opponent makes a move, the student finds the winning line,
/// the opponent's replies played for them. From games of the student's
/// openings, of one endgame topic, or by theme and rating.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/opening_puzzles_api.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/puzzles/adaptive_level.dart';
import 'package:bogner_chess/core/puzzles/streak_rules.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart'
    show AppLifecycleListener, AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/opening_puzzles_api.dart'
    show OpeningPuzzle, PuzzleTrainer;

/// One puzzle ready to solve.
@immutable
class PuzzleRun {
  const PuzzleRun({
    required this.puzzle,
    required this.before,
    required this.lead,
    required this.solution,
  });

  final OpeningPuzzle puzzle;

  /// The position before the opponent's move.
  final Position before;

  /// The opponent's move that sets the puzzle.
  final NormalMove lead;

  /// The student's moves and the opponent's replies in turn.
  final List<NormalMove> solution;

  /// The position to solve, the student to move.
  Position get start => before.play(lead);

  Side get side => start.turn;
}

/// [puzzle] replayed; null when its position or moves are not legal or
/// there is nothing to solve.
PuzzleRun? runOf(OpeningPuzzle puzzle) {
  try {
    Position position = Chess.fromSetup(Setup.parseFen(puzzle.fen));
    final moves = <NormalMove>[];
    for (final uci in puzzle.moves) {
      final move = Move.parse(uci);
      if (move is! NormalMove || !position.isLegal(move)) return null;
      moves.add(move);
      position = position.play(move);
    }
    if (moves.length < 2) return null;
    return PuzzleRun(
      puzzle: puzzle,
      before: Chess.fromSetup(Setup.parseFen(puzzle.fen)),
      lead: moves.first,
      solution: moves.sublist(1),
    );
  } on Object {
    return null;
  }
}

/// How the session went: first attempts right and wrong, the right ones in
/// a row, and the Strength they gave (tactics only).
@immutable
class PuzzleTally {
  const PuzzleTally({
    this.right = 0,
    this.wrong = 0,
    this.streak = 0,
    this.points = 0,
    this.rating,
    this.bestStreak,
    this.level,
  });

  final int right;
  final int wrong;

  /// Right in a row; in the tactics trainer over all sessions, as the server
  /// counts it.
  final int streak;

  /// The longest row ever, the record; null outside the tactics trainer.
  final int? bestStreak;

  /// Strength points of the session, as the server scored them.
  final double points;

  /// The tactics rating now; null outside the tactics trainer, or before it
  /// loaded.
  final int? rating;

  /// The level puzzles are drawn at in adaptive tactics ([AdaptiveLevel]);
  /// null otherwise, or before it is known.
  final int? level;

  bool get isEmpty => right == 0 && wrong == 0;

  PuzzleTally withResult({required bool right}) {
    final next = right ? streak + 1 : 0;
    return PuzzleTally(
      right: this.right + (right ? 1 : 0),
      wrong: wrong + (right ? 0 : 1),
      streak: next,
      points: points,
      rating: rating,
      bestStreak: switch (bestStreak) {
        final best? => next > best ? next : best,
        null => null,
      },
      level: level,
    );
  }

  /// [points] more, without the server's streak (the exercises).
  PuzzleTally withPoints(double points) => PuzzleTally(
    right: right,
    wrong: wrong,
    streak: streak,
    points: this.points + points,
    rating: rating,
    bestStreak: bestStreak,
    level: level,
  );

  PuzzleTally withScore(PuzzleScore score) => PuzzleTally(
    right: right,
    wrong: wrong,
    streak: score.streak,
    points: points + score.strengthPoints,
    rating: score.tacticsRating,
    bestStreak: score.bestStreak,
    level: level,
  );

  /// The tactics standing at the start of a session; results already in
  /// the tally keep theirs.
  PuzzleTally withStanding(TacticsStanding standing) => PuzzleTally(
    right: right,
    wrong: wrong,
    streak: isEmpty ? standing.streak : streak,
    points: points,
    rating: rating ?? standing.rating,
    bestStreak: bestStreak ?? standing.bestStreak,
    level: level,
  );

  PuzzleTally withLevel(int level) => PuzzleTally(
    right: right,
    wrong: wrong,
    streak: streak,
    points: points,
    rating: rating,
    bestStreak: bestStreak,
    level: level,
  );
}

enum PuzzleStatus {
  /// Waiting for the student's move.
  solving,

  /// The opponent's reply is coming.
  replying,

  /// A move that is not the solution is on the board, about to be taken
  /// back.
  missed,

  /// The last move was not the solution and is taken back; try again.
  wrong,

  /// The whole line found.
  solved,

  /// Given up: the solution is on the board.
  revealed,
}

@immutable
class PuzzleState {
  const PuzzleState({
    this.runs = const [],
    this.index = 0,
    this.status = PuzzleStatus.solving,
    this.position,
    this.lastMove,
    this.step = 0,
    this.wrongMoves = 0,
    this.wrongMove,
    this.reported = false,
    this.points,
    this.streakFactor,
    this.levelStep,
    this.solved = 0,
    this.tally = const PuzzleTally(),
    this.loading = true,
    this.error,
    this.strikes = 0,
    this.score = 0,
    this.ended = false,
  });

  /// The puzzle streak: misses so far, the points of the solves, and whether
  /// the run is over (after the last strike, once the student moves on).
  final int strikes;
  final int score;
  final bool ended;

  final List<PuzzleRun> runs;
  final int index;
  final PuzzleStatus status;

  /// The board now.
  final Position? position;
  final NormalMove? lastMove;

  /// The next move of the solution.
  final int step;

  /// Wrong moves on the current puzzle.
  final int wrongMoves;

  /// The last wrong move, shown on the board until the next move.
  final NormalMove? wrongMove;

  /// The first result of the puzzle is sent: only that one counts.
  final bool reported;

  /// What the puzzle gave in its lane once saved: the server's score in the
  /// tactics trainer, otherwise 1 for a clean solve. Null until then, and
  /// for a miss outside the tactics trainer.
  final double? points;

  /// The streak multiplier the solve's points got, when there was one.
  final double? streakFactor;

  /// How the puzzle's result moved the adaptive level; null until then, and
  /// outside adaptive tactics.
  final int? levelStep;

  final PuzzleTally tally;

  /// Puzzles solved in this session.
  final int solved;
  final bool loading;
  final ApiError? error;

  PuzzleRun? get run => index < runs.length ? runs[index] : null;

  /// No puzzle left.
  bool get finished => !loading && error == null && index >= runs.length;

  bool get done =>
      status == PuzzleStatus.solved || status == PuzzleStatus.revealed;

  PuzzleState copyWith({
    PuzzleStatus? status,
    Position? position,
    NormalMove? lastMove,
    int? step,
    int? wrongMoves,
    NormalMove? wrongMove,
    bool clearWrongMove = false,
    bool? reported,
    double? points,
    double? streakFactor,
    int? levelStep,
    int? solved,
    PuzzleTally? tally,
    int? strikes,
    int? score,
  }) => PuzzleState(
    runs: runs,
    index: index,
    status: status ?? this.status,
    position: position ?? this.position,
    lastMove: lastMove ?? this.lastMove,
    step: step ?? this.step,
    wrongMoves: wrongMoves ?? this.wrongMoves,
    wrongMove: clearWrongMove ? null : wrongMove ?? this.wrongMove,
    reported: reported ?? this.reported,
    points: points ?? this.points,
    streakFactor: streakFactor ?? this.streakFactor,
    levelStep: levelStep ?? this.levelStep,
    solved: solved ?? this.solved,
    tally: tally ?? this.tally,
    loading: false,
    strikes: strikes ?? this.strikes,
    score: score ?? this.score,
    // A late answer after the run ended must not open it again.
    ended: ended,
  );

  PuzzleState withRuns(List<PuzzleRun> runs) => PuzzleState(
    runs: runs,
    index: index,
    status: status,
    position: position,
    lastMove: lastMove,
    step: step,
    wrongMoves: wrongMoves,
    wrongMove: wrongMove,
    reported: reported,
    points: points,
    streakFactor: streakFactor,
    levelStep: levelStep,
    solved: solved,
    tally: tally,
    loading: false,
    strikes: strikes,
    score: score,
    ended: ended,
  );

  /// Puzzle [index] of [runs] at its start: the opponent's move played.
  static PuzzleState at(
    List<PuzzleRun> runs,
    int index, {
    required int solved,
    required PuzzleTally tally,
    int strikes = 0,
    int score = 0,
  }) {
    final run = index < runs.length ? runs[index] : null;
    return PuzzleState(
      runs: runs,
      index: index,
      position: run?.start,
      lastMove: run?.lead,
      solved: solved,
      tally: tally,
      loading: false,
      strikes: strikes,
      score: score,
    );
  }
}

/// Where a session's puzzles come from; the provider's key, so it compares
/// by value.
@immutable
sealed class PuzzleSource {
  const PuzzleSource();

  /// Up to [first] puzzles not solved yet; around [level] when [adaptive].
  /// Throws an `ApiError`.
  Future<List<OpeningPuzzle>> load(Ref ref, {required int first, int? level});

  /// Puzzles follow the student's results ([AdaptiveLevel]).
  bool get adaptive => false;

  /// The move is picked out of three ([ChoiceOption]), not played on the
  /// board.
  bool get choice => false;

  /// The puzzle streak ([StreakRules]): harder after each solve, a miss is a
  /// strike and shows the solution, three end the run.
  bool get streak => false;

  /// Puzzle rush ([RushRules]): this long to solve as many as possible; null
  /// outside a rush.
  Duration? get rush => null;

  /// Blind puzzles ([BlindRules]): the position is shown this long, then
  /// the moves are spoken without the board; null otherwise.
  Duration? get blind => null;

  /// The trainer the results are reported for; it decides the reward lane.
  PuzzleTrainer get trainer;

  /// The student's tactics standing; null outside the tactics trainer.
  /// Throws an `ApiError`.
  Future<TacticsStanding?> standing(Ref ref) async => null;
}

/// The puzzles of [openings] (one name per line: the student's lines of one
/// family) that [white]'s side solves.
final class OpeningPuzzleSource extends PuzzleSource {
  const OpeningPuzzleSource({required this.white, required this.openings});

  final bool white;
  final String openings;

  @override
  PuzzleTrainer get trainer => PuzzleTrainer.opening;

  @override
  Future<List<OpeningPuzzle>> load(Ref ref, {required int first, int? level}) =>
      ref
          .read(openingPuzzlesApiProvider)
          .puzzles(openings.split('\n'), white: white, first: first);

  @override
  bool operator ==(Object other) =>
      other is OpeningPuzzleSource &&
      other.white == white &&
      other.openings == openings;

  @override
  int get hashCode => Object.hash(white, openings);
}

/// The puzzles of one endgame [topic].
final class EndgamePuzzleSource extends PuzzleSource {
  const EndgamePuzzleSource(this.topic);

  final String topic;

  @override
  PuzzleTrainer get trainer => PuzzleTrainer.endgame;

  @override
  Future<List<OpeningPuzzle>> load(Ref ref, {required int first, int? level}) =>
      ref.read(endgameDrillsApiProvider).puzzles(topic, first: first);

  @override
  bool operator ==(Object other) =>
      other is EndgamePuzzleSource && other.topic == topic;

  @override
  int get hashCode => topic.hashCode;
}

/// General tactics: puzzles of any of [themes] (all when empty), rated
/// between [minRating] and [maxRating], or around the adaptive level when
/// [adaptive], in random order; the move picked out of three when [choice].
final class TacticsPuzzleSource extends PuzzleSource {
  const TacticsPuzzleSource({
    this.themes = const [],
    this.minRating,
    this.maxRating,
    this.adaptive = false,
    this.choice = false,
  });

  final List<String> themes;
  final int? minRating;
  final int? maxRating;

  @override
  final bool adaptive;

  @override
  final bool choice;

  @override
  PuzzleTrainer get trainer =>
      choice ? PuzzleTrainer.choice : PuzzleTrainer.tactics;

  @override
  Future<TacticsStanding?> standing(Ref ref) =>
      ref.read(tacticsApiProvider).standing();

  @override
  Future<List<OpeningPuzzle>> load(Ref ref, {required int first, int? level}) {
    final api = ref.read(tacticsApiProvider);
    if (adaptive && level != null) {
      return AdaptiveLevel.puzzles(
        api,
        level: level,
        first: first,
        themes: themes,
      );
    }
    return api.puzzles(
      themes: themes,
      minRating: minRating,
      maxRating: maxRating,
      first: first,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TacticsPuzzleSource &&
      listEquals(other.themes, themes) &&
      other.minRating == minRating &&
      other.maxRating == maxRating &&
      other.adaptive == adaptive &&
      other.choice == choice;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(themes),
    minRating,
    maxRating,
    adaptive,
    choice,
  );
}

/// The puzzle streak: tactics puzzles around the level, recorded like any
/// tactics puzzle, so they count for the rating and Strength.
final class StreakPuzzleSource extends PuzzleSource {
  const StreakPuzzleSource();

  @override
  bool get streak => true;

  @override
  PuzzleTrainer get trainer => PuzzleTrainer.tactics;

  @override
  Future<TacticsStanding?> standing(Ref ref) =>
      ref.read(tacticsApiProvider).standing();

  @override
  Future<List<OpeningPuzzle>> load(
    Ref ref, {
    required int first,
    int? level,
  }) async {
    final api = ref.read(tacticsApiProvider);
    final at = level ?? StreakRules.start(null);
    // Close to the level; wider when nothing is left that close.
    for (final spread in const [50, 200]) {
      final puzzles = await api.puzzles(
        minRating: at - spread,
        maxRating: at + spread,
        first: first,
      );
      if (puzzles.isNotEmpty) return puzzles;
    }
    return const [];
  }

  @override
  bool operator ==(Object other) => other is StreakPuzzleSource;

  @override
  int get hashCode => (StreakPuzzleSource).hashCode;
}

/// Puzzle rush of [duration]: tactics puzzles around a level that climbs
/// with every puzzle, recorded like any tactics puzzle.
final class RushPuzzleSource extends PuzzleSource {
  const RushPuzzleSource(this.duration);

  final Duration duration;

  @override
  Duration get rush => duration;

  @override
  PuzzleTrainer get trainer => PuzzleTrainer.tactics;

  @override
  Future<TacticsStanding?> standing(Ref ref) =>
      ref.read(tacticsApiProvider).standing();

  @override
  Future<List<OpeningPuzzle>> load(Ref ref, {required int first, int? level}) =>
      const StreakPuzzleSource().load(ref, first: first, level: level);

  @override
  bool operator ==(Object other) =>
      other is RushPuzzleSource && other.duration == duration;

  @override
  int get hashCode => duration.hashCode;
}

/// Blind puzzles: the streak's puzzles and rules, the position shown for
/// [shown] only.
final class BlindPuzzleSource extends PuzzleSource {
  const BlindPuzzleSource(this.shown);

  final Duration shown;

  @override
  Duration get blind => shown;

  @override
  bool get streak => true;

  @override
  PuzzleTrainer get trainer => PuzzleTrainer.tactics;

  @override
  Future<TacticsStanding?> standing(Ref ref) =>
      ref.read(tacticsApiProvider).standing();

  @override
  Future<List<OpeningPuzzle>> load(Ref ref, {required int first, int? level}) =>
      const StreakPuzzleSource().load(ref, first: first, level: level);

  @override
  bool operator ==(Object other) =>
      other is BlindPuzzleSource && other.shown == shown;

  @override
  int get hashCode => Object.hash(BlindPuzzleSource, shown);
}

final puzzleSessionProvider = NotifierProvider.autoDispose
    .family<PuzzleSession, PuzzleState, PuzzleSource>(PuzzleSession.new);

class PuzzleSession extends Notifier<PuzzleState> {
  PuzzleSession(this.source);

  final PuzzleSource source;

  static const _log = Log('puzzles');

  /// Puzzles fetched at a time.
  static const int batch = 20;

  /// In adaptive tactics: few, since the level moves after each result.
  static const int adaptiveBatch = 3;

  /// How long the opponent's reply waits, for the student to see it.
  static const Duration replyDelay = Duration(milliseconds: 450);

  /// How long a wrong move stays on the board before it is taken back.
  static const Duration takeBackDelay = Duration(milliseconds: 900);

  /// Multiple choice: how long the answer to a wrong pick stays before the
  /// solution is shown.
  static const Duration refuteDelay = Duration(milliseconds: 1600);

  /// Since the current puzzle was on the board: the speed of a solve. Like
  /// [_sessionClock] it runs only while the app is in front and the screen
  /// is not covered ([pause]).
  final Stopwatch _clock = Stopwatch();

  /// Since the session started.
  final Stopwatch _sessionClock = Stopwatch();

  bool _paused = false;

  /// Puzzle rush: since the first puzzle was on the board, paused with the
  /// other clocks.
  final Stopwatch _rushClock = Stopwatch();

  /// Puzzle rush: the time left; null outside a rush.
  Duration? get rushLeft {
    final rush = source.rush;
    if (rush == null) return null;
    final left = rush - _rushClock.elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// Puzzle rush: the time is up, the run is over.
  void timeUp() {
    if (source.rush == null || state.ended) return;
    _rushClock.stop();
    _clock.stop();
    state = PuzzleState(
      runs: state.runs,
      index: state.index,
      solved: state.solved,
      tally: state.tally,
      loading: false,
      strikes: state.strikes,
      score: state.score,
      ended: true,
    );
  }

  /// Puzzle rush: a skip this soon after the last one is the second tap of
  /// a double tap, not a verdict on the puzzle that has just appeared.
  static const Duration skipGuard = Duration(milliseconds: 400);

  Timer? _skipGuard;

  /// Puzzle rush: on to the next puzzle, this one counted as missed.
  void skip() {
    final run = state.run;
    if (source.rush == null || run == null || state.ended) return;
    if (_skipGuard != null) return;
    if (!state.reported) {
      _record(run, solved: false, wrongMoves: state.wrongMoves, shown: true);
    }
    _skipGuard = Timer(skipGuard, () => _skipGuard = null);
    next();
  }

  /// After a failed load: asks again. The run so far (tally, strikes, score,
  /// the puzzles played) stays.
  void retry() {
    if (state.error == null) return;
    state = PuzzleState(
      runs: state.runs,
      index: state.index,
      solved: state.solved,
      tally: state.tally,
      strikes: state.strikes,
      score: state.score,
    );
    unawaited(_load());
  }

  @override
  PuzzleState build() {
    _sessionClock.start();
    final lifecycle = AppLifecycleListener(
      onStateChange: (s) => s == AppLifecycleState.resumed ? resume() : pause(),
    );
    ref.onDispose(lifecycle.dispose);
    ref.onDispose(() => _skipGuard?.cancel());
    // After build: the adaptive level reads the state.
    unawaited(Future.microtask(_load));
    unawaited(_loadRating());
    return const PuzzleState();
  }

  /// Time on the current puzzle; it stops when the puzzle is done.
  Duration get puzzleTime => _clock.elapsed;

  /// Time in this session.
  Duration get sessionTime => _sessionClock.elapsed;

  /// Stops the clocks: the app went to the background, or another screen
  /// covers this one.
  void pause() {
    _paused = true;
    _clock.stop();
    _sessionClock.stop();
    _rushClock.stop();
  }

  void resume() {
    if (!_paused) return;
    _paused = false;
    _sessionClock.start();
    // The rush counts only while a puzzle is on the board.
    if (source.rush != null && !state.ended && state.run != null) {
      _rushClock.start();
    }
    if (state.run != null && !state.done) _clock.start();
  }

  /// The clock of a new puzzle on the board.
  void _restartClock() {
    _clock.reset();
    if (!_paused) _clock.start();
  }

  /// The board of the current puzzle before the step to find.
  Position _atStep(PuzzleRun run) {
    var position = run.start;
    for (final move in run.solution.take(state.step)) {
      position = position.play(move);
    }
    return position;
  }

  /// Asked once: the rating line and the adaptive level's start share it.
  late final Future<TacticsStanding?> _standing = source.standing(ref);

  Future<void> _loadRating() async {
    try {
      final standing = await _standing;
      if (!ref.mounted || standing == null || state.tally.rating != null) {
        return;
      }
      final tally = state.tally.withStanding(standing);
      state = state.loading
          ? PuzzleState(tally: tally)
          : state.copyWith(tally: tally);
    } on ApiError catch (error) {
      // The trainer works without it.
      _log.warning('rating failed', error: error);
    }
  }

  /// The level to draw at: the one in the tally, or at the start the
  /// student's rating (the fallback when that fails).
  Future<int> _level() async {
    if (state.tally.level case final level?) return level;
    TacticsStanding? standing;
    try {
      standing = await _standing;
    } on ApiError {
      // _loadRating logs it.
    }
    // The session may have gone while the standing loaded; the caller
    // checks for that before it uses the level.
    final level = ref.mounted ? state.tally.level : null;
    return level ??
        (source.streak || source.rush != null
            ? StreakRules.start(standing?.rating)
            : AdaptiveLevel.start(standing?.rating));
  }

  /// Where the streak started, for the level after each solve.
  int? _streakStart;

  Future<void> _load() async {
    try {
      final level = source.adaptive || source.streak || source.rush != null
          ? await _level()
          : null;
      if (!ref.mounted) return;
      if (source.streak || source.rush != null) _streakStart ??= level;
      if (level != null && state.tally.level == null) {
        state = state.loading
            ? PuzzleState(tally: state.tally.withLevel(level))
            : state.copyWith(tally: state.tally.withLevel(level));
      }
      final puzzles = await source.load(
        ref,
        first: level == null ? batch : adaptiveBatch,
        level: level,
      );
      if (!ref.mounted) return;
      // The level moved meanwhile: the load it started has the right ones.
      if (level != null && state.tally.level != level) return;
      // Puzzles tried in this session come back from the server; once.
      final seen = {for (final r in state.runs) r.puzzle.id};
      final runs = [
        ...state.runs,
        for (final p in puzzles)
          if (!seen.contains(p.id)) ?runOf(p),
      ];
      // More fetched while a puzzle is on the board leave it as it is.
      if (state.run == null) {
        state = PuzzleState.at(
          runs,
          state.index,
          solved: state.solved,
          tally: state.tally,
          strikes: state.strikes,
          score: state.score,
        );
        _restartClock();
        if (source.rush != null && !_paused) _rushClock.start();
      } else {
        state = state.withRuns(runs);
      }
    } on ApiError catch (error) {
      _log.warning('puzzles failed', error: error);
      if (!ref.mounted) return;
      // Fetching ahead failed while a puzzle is on the board: that puzzle
      // stays, and next() asks again.
      if (state.run != null) return;
      _rushClock.stop();
      state = PuzzleState(
        runs: state.runs,
        index: state.index,
        solved: state.solved,
        loading: false,
        error: error,
        tally: state.tally,
        strikes: state.strikes,
        score: state.score,
      );
    }
  }

  /// The student's [move]: the solution's next move, or any mate, goes on;
  /// anything else is wrong.
  void play(NormalMove move) {
    final run = state.run;
    final position = state.position;
    if (run == null || position == null) return;
    if (state.status != PuzzleStatus.solving &&
        state.status != PuzzleStatus.wrong) {
      return;
    }
    final normal = position.normalizeMove(move) as NormalMove;
    final expected = position.normalizeMove(run.solution[state.step]);
    final after = position.play(normal);
    if (normal != expected && !after.isCheckmate) {
      // The first wrong move is saved at once, so leaving counts as tried.
      unawaited(HapticFeedback.mediumImpact());
      state = state.copyWith(
        status: PuzzleStatus.missed,
        position: after,
        lastMove: normal,
        wrongMove: normal,
        wrongMoves: state.wrongMoves + 1,
      );
      if (state.wrongMoves == 1) _record(run, solved: false, wrongMoves: 1);
      unawaited(_takeBack(state.index, state.wrongMoves));
      return;
    }
    final step = state.step + 1;
    if (step >= run.solution.length || after.isCheckmate) {
      state = state.copyWith(
        status: PuzzleStatus.solved,
        position: after,
        lastMove: normal,
        step: run.solution.length,
        clearWrongMove: true,
        solved: state.solved + 1,
      );
      _record(run, solved: true, wrongMoves: state.wrongMoves);
      _clock.stop();
      if (source.rush != null) unawaited(_nextAfterSolve(state.index));
      return;
    }
    state = state.copyWith(
      status: PuzzleStatus.replying,
      position: after,
      lastMove: normal,
      step: step,
      clearWrongMove: true,
    );
    unawaited(_reply(state.index, step));
  }

  /// Puzzle rush: the next puzzle a moment after a solve.
  Future<void> _nextAfterSolve(int index) async {
    await Future<void>.delayed(RushRules.solvedPause);
    if (ref.mounted && state.index == index && !state.ended) next();
  }

  Future<void> _reply(int index, int step) async {
    await Future<void>.delayed(replyDelay);
    if (!ref.mounted ||
        state.index != index ||
        state.step != step ||
        state.status != PuzzleStatus.replying) {
      return;
    }
    final reply = state.run!.solution[step];
    state = state.copyWith(
      status: PuzzleStatus.solving,
      position: state.position!.play(reply),
      lastMove: reply,
      step: step + 1,
    );
  }

  /// Puts the board back to before wrong move [wrongMoves] of puzzle
  /// [index]; the move stays as an arrow.
  Future<void> _takeBack(int index, int wrongMoves) async {
    await Future<void>.delayed(takeBackDelay);
    if (!ref.mounted) return;
    final run = state.run;
    if (run == null ||
        state.index != index ||
        state.wrongMoves != wrongMoves ||
        state.status != PuzzleStatus.missed) {
      return;
    }
    // In the streak a miss is final: the solution, no second try.
    if (source.streak) {
      _showSolution(record: false);
      return;
    }
    // In the rush the clock runs: straight to the next puzzle.
    if (source.rush != null) {
      next();
      return;
    }
    state = state.copyWith(
      status: PuzzleStatus.wrong,
      position: _atStep(run),
      lastMove: state.step == 0 ? run.lead : run.solution[state.step - 1],
    );
  }

  /// Multiple choice: the picked [move]. The right one goes on like a move
  /// on the board. A wrong one is played, then the opponent's [reply] to it
  /// shows why it fails, then the solution: there is no second try.
  void choose(NormalMove move, {NormalMove? reply}) {
    final run = state.run;
    final position = state.position;
    if (run == null || position == null) return;
    if (state.status != PuzzleStatus.solving) return;
    final expected = position.normalizeMove(run.solution[state.step]);
    if (position.normalizeMove(move) == expected) {
      play(move);
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    final after = position.play(move);
    state = state.copyWith(
      status: PuzzleStatus.missed,
      position: after,
      lastMove: move,
      wrongMove: move,
      wrongMoves: state.wrongMoves + 1,
    );
    _record(run, solved: false, wrongMoves: 1);
    unawaited(_refute(state.index, after, reply));
  }

  Future<void> _refute(int index, Position after, NormalMove? reply) async {
    bool current() =>
        ref.mounted &&
        state.index == index &&
        state.status == PuzzleStatus.missed;
    await Future<void>.delayed(replyDelay);
    if (!current()) return;
    if (reply != null && after.isLegal(reply)) {
      state = state.copyWith(position: after.play(reply), lastMove: reply);
      await Future<void>.delayed(refuteDelay);
      if (!current()) return;
    }
    _showSolution(record: false);
  }

  /// Plays the rest of the solution on the board.
  void reveal() => _showSolution(record: true);

  void _showSolution({required bool record}) {
    final run = state.run;
    if (run == null || state.position == null || state.done) return;
    // A wrong move still on the board is taken back first.
    var position = _atStep(run);
    NormalMove? last;
    for (final move in run.solution.skip(state.step)) {
      position = position.play(move);
      last = move;
    }
    state = state.copyWith(
      status: PuzzleStatus.revealed,
      position: position,
      lastMove: last,
      step: run.solution.length,
      clearWrongMove: true,
    );
    if (record) {
      _record(run, solved: false, wrongMoves: state.wrongMoves, shown: true);
    }
    _clock.stop();
  }

  /// Sends a result. The first of a puzzle is its result in the tally and
  /// the rewards: right only when solved without a mistake or the solution.
  /// A failure only means the puzzle comes back; it never stops the session.
  void _record(
    PuzzleRun run, {
    required bool solved,
    required int wrongMoves,
    bool shown = false,
  }) {
    final index = state.index;
    final first = !state.reported;
    final clean = solved && wrongMoves == 0 && !shown;
    if (first) {
      state = state.copyWith(
        reported: true,
        tally: state.tally.withResult(right: clean),
      );
      if (source.adaptive) _moveLevel(clean: clean);
      if (source.streak) _streakResult(run, clean: clean);
      if (source.rush != null) _rushResult(clean: clean);
    }
    final time = _clock.elapsed;
    unawaited(() async {
      try {
        final score = await ref
            .read(openingPuzzlesApiProvider)
            .record(
              run.puzzle.id,
              solved: solved,
              wrongMoves: wrongMoves,
              solutionShown: shown,
              trainer: source.trainer,
              time: time,
            );
        if (!ref.mounted || !first) return;
        final points = score?.strengthPoints ?? (clean ? 1.0 : null);
        final here = state.index == index;
        state = state.copyWith(
          // Without a score from the server the point the note below the
          // board shows still counts in the header: both say the same.
          tally: switch ((score, points)) {
            (final score?, _) => state.tally.withScore(score),
            (null, final points?) => state.tally.withPoints(points),
            _ => null,
          },
          points: here ? points : null,
          streakFactor: here && (score?.streakFactor ?? 1) > 1
              ? score!.streakFactor
              : null,
        );
      } on ApiError catch (error) {
        _log.warning('recording a puzzle failed', error: error);
      }
    }());
  }

  /// Adaptive tactics: the level after the puzzle's first result. The
  /// puzzles queued at the old level go, and the next are fetched at once,
  /// so they are there when the student moves on.
  void _moveLevel({required bool clean}) {
    final level = state.tally.level;
    if (level == null) return;
    final next = AdaptiveLevel.after(
      level,
      clean ? 1 : 0,
      rating: state.tally.rating,
    );
    state = state
        .withRuns(state.runs.take(state.index + 1).toList())
        .copyWith(tally: state.tally.withLevel(next), levelStep: next - level);
    unawaited(_load());
  }

  /// The streak after a puzzle's first result: a clean solve scores and
  /// raises the level (the queued puzzles go, the next are fetched at it), a
  /// miss is a strike.
  void _streakResult(PuzzleRun run, {required bool clean}) {
    if (!clean) {
      state = state.copyWith(strikes: state.strikes + 1);
      return;
    }
    final start = _streakStart ?? state.tally.level ?? StreakRules.start(null);
    final rating = run.puzzle.rating ?? state.tally.level ?? start;
    final next = StreakRules.levelAfter(start, state.tally.right);
    state = state
        .withRuns(state.runs.take(state.index + 1).toList())
        .copyWith(
          score: state.score + StreakRules.points(rating),
          tally: state.tally.withLevel(next),
        );
    unawaited(_load());
  }

  /// Puzzle rush after a puzzle's first result: the level climbs either
  /// way (the queued puzzles go, the next are fetched at it); a solve scores.
  void _rushResult({required bool clean}) {
    final start = _streakStart ?? state.tally.level ?? RushRules.start(null);
    final puzzles = state.tally.right + state.tally.wrong;
    state = state
        .withRuns(state.runs.take(state.index + 1).toList())
        .copyWith(
          score: state.score + (clean ? 1 : 0),
          tally: state.tally.withLevel(RushRules.levelAfter(start, puzzles)),
        );
    unawaited(_load());
  }

  /// The next puzzle; near the end of those loaded, more are fetched. After
  /// the streak's last strike, the run ends instead.
  void next() {
    if (state.ended) return;
    if (source.streak && state.strikes >= StreakRules.strikes) {
      state = PuzzleState(
        runs: state.runs,
        index: state.index,
        solved: state.solved,
        tally: state.tally,
        loading: false,
        strikes: state.strikes,
        score: state.score,
        ended: true,
      );
      return;
    }
    final index = state.index + 1;
    state = PuzzleState.at(
      state.runs,
      index,
      solved: state.solved,
      tally: state.tally,
      strikes: state.strikes,
      score: state.score,
    );
    _restartClock();
    if (index >= state.runs.length - 2) {
      if (index >= state.runs.length) {
        // Waiting for puzzles is not the student's time.
        _rushClock.stop();
        state = PuzzleState(
          runs: state.runs,
          index: index,
          solved: state.solved,
          tally: state.tally,
          strikes: state.strikes,
          score: state.score,
        );
      }
      unawaited(_load());
    }
  }
}
