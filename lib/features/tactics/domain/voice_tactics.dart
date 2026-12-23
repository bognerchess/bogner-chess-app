// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/opening_puzzle_models.dart';
import 'package:bogner_chess/core/engine/local_engine.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/puzzles/adaptive_level.dart';
import 'package:bogner_chess/core/speech/speech_engine.dart';
import 'package:bogner_chess/core/speech/speech_providers.dart';
import 'package:bogner_chess/core/speech/spoken_moves.dart';
import 'package:bogner_chess/features/entry/domain/voice_entry.dart'
    show VoiceProblem;
import 'package:bogner_chess/features/tactics/domain/voice_line.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum VoiceTacticsPhase { loading, empty, failed, reading, judging, result }

/// A move of the line as it was read.
@immutable
class SpokenPly {
  const SpokenPly(this.move, this.san);

  final NormalMove move;
  final String san;
}

/// Which puzzles: as the tactics trainer's start chose them.
@immutable
class VoiceTacticsQuery {
  const VoiceTacticsQuery({
    this.themes = const [],
    this.minRating,
    this.maxRating,
    this.adaptive = false,
  });

  final List<String> themes;
  final int? minRating;
  final int? maxRating;

  /// Puzzles follow the results ([AdaptiveLevel]) instead of a range.
  final bool adaptive;

  @override
  bool operator ==(Object other) =>
      other is VoiceTacticsQuery &&
      listEquals(other.themes, themes) &&
      other.minRating == minRating &&
      other.maxRating == maxRating &&
      other.adaptive == adaptive;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(themes), minRating, maxRating, adaptive);
}

@immutable
class VoiceTacticsState {
  const VoiceTacticsState({
    this.phase = VoiceTacticsPhase.loading,
    this.puzzles = const [],
    this.index = 0,
    this.start,
    this.opponentMove,
    this.line = const [],
    this.micOn = false,
    this.listening = false,
    this.heard = '',
    this.problem,
    this.choices = const [],
    this.verdict,
    this.points,
    this.solutionStep,
    this.level,
    this.levelStep,
    this.rating,
  });

  final VoiceTacticsPhase phase;
  final List<OpeningPuzzle> puzzles;
  final int index;

  /// The puzzle's position after the opponent's first move: what is shown
  /// while the line is read, the board does not move.
  final Position? start;
  final NormalMove? opponentMove;

  /// The line read so far.
  final List<SpokenPly> line;

  /// The user wants to speak: every new puzzle listens at once.
  final bool micOn;
  final bool listening;
  final String heard;
  final VoiceProblem? problem;

  /// Moves that fit what was heard equally well; a tap appends one.
  final List<SpokenCandidate> choices;
  final VoiceLineVerdict? verdict;

  /// Strength points the result gave; null until the server answered.
  final double? points;

  /// While the solution is played on the board: how many of its moves.
  final int? solutionStep;

  /// Adaptive: the level puzzles are drawn at; null otherwise.
  final int? level;

  /// Adaptive: how the line moved the level; null until it was checked.
  final int? levelStep;

  /// The tactics rating, once known: the level stays near it.
  final int? rating;

  OpeningPuzzle? get puzzle => index < puzzles.length ? puzzles[index] : null;

  /// The solution's moves after the opponent's first one.
  List<NormalMove> get solution => [
    for (final uci in puzzle?.moves.skip(1) ?? const <String>[])
      NormalMove.fromUci(uci),
  ];

  /// Where the line read so far leads (not shown).
  Position? get linePosition {
    var position = start;
    if (position == null) return null;
    for (final ply in line) {
      position = position!.play(ply.move);
    }
    return position;
  }

  VoiceTacticsState copyWith({
    VoiceTacticsPhase? phase,
    List<OpeningPuzzle>? puzzles,
    int? index,
    Position? Function()? start,
    NormalMove? Function()? opponentMove,
    List<SpokenPly>? line,
    bool? micOn,
    bool? listening,
    String? heard,
    VoiceProblem? Function()? problem,
    List<SpokenCandidate>? choices,
    VoiceLineVerdict? Function()? verdict,
    double? Function()? points,
    int? Function()? solutionStep,
    int? level,
    int? Function()? levelStep,
    int? rating,
  }) => VoiceTacticsState(
    phase: phase ?? this.phase,
    puzzles: puzzles ?? this.puzzles,
    index: index ?? this.index,
    start: start == null ? this.start : start(),
    opponentMove: opponentMove == null ? this.opponentMove : opponentMove(),
    line: line ?? this.line,
    micOn: micOn ?? this.micOn,
    listening: listening ?? this.listening,
    heard: heard ?? this.heard,
    problem: problem == null ? this.problem : problem(),
    choices: choices ?? this.choices,
    verdict: verdict == null ? this.verdict : verdict(),
    points: points == null ? this.points : points(),
    solutionStep: solutionStep == null ? this.solutionStep : solutionStep(),
    level: level ?? this.level,
    levelStep: levelStep == null ? this.levelStep : levelStep(),
    rating: rating ?? this.rating,
  );
}

/// The alternative check the judge uses; the device's Stockfish, swapped in
/// tests.
final voiceTacticsAlternativeCheckProvider =
    Provider.autoDispose<AlternativeCheck>(
      (ref) => engineAlternativeCheck(ref.watch(localEngineProvider)),
    );

/// The voice tactics trainer: a puzzle, its line read out loud move by move
/// (the board does not move), "zurück" takes the last move back, and the
/// line is checked against the solution when the user says so ("fertig",
/// the button) or when it mates.
final voiceTacticsProvider = NotifierProvider.autoDispose
    .family<VoiceTacticsController, VoiceTacticsState, VoiceTacticsQuery>(
      VoiceTacticsController.new,
    );

const _log = Log('voice-tactics');

/// Spoken words that end the line, per language.
const _doneWords = {
  SpokenLanguage.de: ['fertig', 'prüfen'],
  SpokenLanguage.en: ['done', 'check it'],
};

class VoiceTacticsController extends Notifier<VoiceTacticsState> {
  VoiceTacticsController(this.query);

  final VoiceTacticsQuery query;

  static const solutionStepDelay = Duration(milliseconds: 900);

  late SpeechEngine _engine;
  StreamSubscription<SpeechHypothesis>? _subscription;
  SpokenLanguage _language = SpokenLanguage.en;
  int _silent = 0;
  final Stopwatch _clock = Stopwatch();
  Timer? _solutionTimer;

  late AlternativeCheck _isAsGood;

  @override
  VoiceTacticsState build() {
    final engine = _engine = ref.watch(speechEngineProvider);
    // Held for the whole session: the check and the engine behind it are
    // auto-dispose, and a plain read at judging time would get an engine
    // that is disposed before its first answer.
    _isAsGood = ref.watch(voiceTacticsAlternativeCheckProvider);
    ref.onDispose(() {
      _solutionTimer?.cancel();
      unawaited(_subscription?.cancel());
      unawaited(engine.cancel().catchError((Object _) {}));
    });
    unawaited(Future.microtask(_load));
    return const VoiceTacticsState();
  }

  /// Adaptive: the level to draw at; at the start the student's rating.
  Future<int> _level() async {
    if (state.level case final level?) return level;
    int? rating;
    try {
      rating = (await ref.read(tacticsApiProvider).standing()).rating;
    } on ApiError catch (error) {
      _log.warning('standing not loaded', error: error);
    }
    if (!ref.mounted) return AdaptiveLevel.start(rating);
    final level = state.level ?? AdaptiveLevel.start(rating);
    state = state.copyWith(level: level, rating: rating);
    return level;
  }

  Future<void> _load() async {
    try {
      final api = ref.read(tacticsApiProvider);
      final level = query.adaptive ? await _level() : null;
      if (!ref.mounted) return;
      final more = level == null
          ? await api.puzzles(
              themes: query.themes,
              minRating: query.minRating,
              maxRating: query.maxRating,
              first: 20,
            )
          : await AdaptiveLevel.puzzles(
              api,
              level: level,
              first: 3,
              themes: query.themes,
            );
      if (!ref.mounted) return;
      // The level moved meanwhile: the load it started has the right ones.
      if (level != null && state.level != level) return;
      final known = {for (final p in state.puzzles) p.id};
      final puzzles = [
        ...state.puzzles,
        ...more.where((p) => !known.contains(p.id)),
      ];
      if (state.phase == VoiceTacticsPhase.loading) {
        // Waiting for the puzzle at the index: the first, or the next one.
        if (state.index >= puzzles.length) {
          state = state.copyWith(
            puzzles: puzzles,
            phase: VoiceTacticsPhase.empty,
          );
          return;
        }
        state = state.copyWith(puzzles: puzzles);
        _present(state.index);
      } else {
        state = state.copyWith(puzzles: puzzles);
      }
    } on ApiError catch (error) {
      _log.warning('puzzles not loaded', error: error);
      if (ref.mounted && state.phase == VoiceTacticsPhase.loading) {
        state = state.copyWith(phase: VoiceTacticsPhase.failed);
      }
    }
  }

  Future<void> retry() async {
    state = state.copyWith(phase: VoiceTacticsPhase.loading);
    await _load();
  }

  void _present(int index) {
    _solutionTimer?.cancel();
    final puzzle = state.puzzles[index];
    final before = Chess.fromSetup(Setup.parseFen(puzzle.fen));
    final opponent = NormalMove.fromUci(puzzle.moves.first);
    state = state.copyWith(
      phase: VoiceTacticsPhase.reading,
      index: index,
      start: () => before.play(opponent),
      opponentMove: () => opponent,
      line: const [],
      heard: '',
      problem: () => null,
      choices: const [],
      verdict: () => null,
      points: () => null,
      solutionStep: () => null,
      levelStep: () => null,
    );
    _clock
      ..reset()
      ..start();
    if (state.micOn) _listen();
  }

  /// Turns the microphone on or off. [languageCode] is the app's language.
  Future<void> toggleMic(String languageCode) async {
    if (state.micOn) {
      await _stopListening();
      state = state.copyWith(micOn: false, listening: false);
      return;
    }
    _language = SpokenLanguage.of(languageCode);
    try {
      final support = await _engine.support(_language.localeId);
      if (!ref.mounted) return;
      if (support != SpeechSupport.available) {
        state = state.copyWith(problem: () => VoiceProblem.unavailable);
        return;
      }
      final permission = await _engine.requestPermission();
      if (!ref.mounted) return;
      if (permission != SpeechPermission.granted) {
        state = state.copyWith(problem: () => VoiceProblem.permission);
        return;
      }
    } on Object catch (error, stack) {
      _log.warning('speech not ready', error: error, stackTrace: stack);
      if (ref.mounted) {
        state = state.copyWith(problem: () => VoiceProblem.failed);
      }
      return;
    }
    _silent = 0;
    state = state.copyWith(micOn: true, problem: () => null);
    if (state.phase == VoiceTacticsPhase.reading) _listen();
  }

  Future<void> _stopListening() async {
    final subscription = _subscription;
    _subscription = null;
    await Future.wait([
      _engine.cancel().catchError((Object _) {}),
      if (subscription != null) subscription.cancel(),
    ]);
  }

  void _listen() {
    final position = state.linePosition;
    if (position == null || !state.micOn) return;
    final spoken = SpokenMoves(position, _language);
    final done = _doneWords[_language]!;
    state = state.copyWith(listening: true);
    unawaited(_subscription?.cancel());
    _subscription = _engine
        .listen(
          SpeechRequest(
            localeId: _language.localeId,
            phrases: [...spoken.phrases, ...done],
          ),
        )
        .listen(
          (hypothesis) {
            if (!ref.mounted) return;
            final text = hypothesis.best;
            if (!hypothesis.isFinal) {
              state = state.copyWith(heard: text);
              if (spoken.complete(text) != null) _onFinal(spoken, hypothesis);
              return;
            }
            _onFinal(spoken, hypothesis);
          },
          onError: (Object error) {
            if (!ref.mounted) return;
            final kind = error is SpeechFailure
                ? error.kind
                : SpeechFailureKind.failed;
            if (kind == SpeechFailureKind.noSpeech && ++_silent < 3) {
              _listen();
              return;
            }
            state = state.copyWith(
              listening: false,
              micOn: false,
              problem: () => switch (kind) {
                SpeechFailureKind.noSpeech => VoiceProblem.noSpeech,
                SpeechFailureKind.permission => VoiceProblem.permission,
                SpeechFailureKind.unavailable => VoiceProblem.unavailable,
                SpeechFailureKind.audio => VoiceProblem.audio,
                SpeechFailureKind.failed => VoiceProblem.failed,
              },
            );
          },
          cancelOnError: true,
        );
  }

  void _onFinal(SpokenMoves spoken, SpeechHypothesis hypothesis) {
    final heard = hypothesis.best;
    _silent = 0;
    if (_doneWords[_language]!.contains(heard.toLowerCase().trim())) {
      unawaited(submit());
      return;
    }
    switch (spoken.match(hypothesis.alternatives)) {
      case SpokenUndo():
        undo(keepListening: true);
      case SpokenNothing():
        state = state.copyWith(
          heard: heard,
          problem: () => VoiceProblem.notUnderstood,
        );
        _listen();
      case final SpokenMoveMatch match:
        if (match.certain) {
          state = state.copyWith(heard: heard);
          append(match.best);
        } else {
          state = state.copyWith(
            heard: heard,
            choices: match.candidates,
            problem: () => null,
          );
          _listen();
        }
    }
  }

  /// Appends [candidate] to the line; a mating move ends it.
  void append(SpokenCandidate candidate) {
    if (state.phase != VoiceTacticsPhase.reading) return;
    final position = state.linePosition!;
    state = state.copyWith(
      line: [...state.line, SpokenPly(candidate.move, candidate.san)],
      choices: const [],
      problem: () => null,
    );
    if (position.play(candidate.move).isCheckmate) {
      unawaited(submit());
      return;
    }
    if (state.micOn) _listen();
  }

  /// Takes the last move of the line back.
  void undo({bool keepListening = false}) {
    if (state.phase != VoiceTacticsPhase.reading || state.line.isEmpty) {
      if (keepListening) _listen();
      return;
    }
    state = state.copyWith(
      line: state.line.sublist(0, state.line.length - 1),
      choices: const [],
      problem: () => null,
    );
    if (state.micOn) _listen();
  }

  /// Checks the line read so far against the solution and records it.
  Future<void> submit() async {
    final start = state.start;
    final puzzle = state.puzzle;
    if (state.phase != VoiceTacticsPhase.reading ||
        start == null ||
        puzzle == null) {
      return;
    }
    final time = _clock.elapsed;
    _clock.stop();
    state = state.copyWith(
      phase: VoiceTacticsPhase.judging,
      listening: false,
      choices: const [],
    );
    // The microphone closes on the side; judging does not wait for it.
    unawaited(_stopListening());
    VoiceLineVerdict verdict;
    try {
      verdict = await judgeVoiceLine(
        start: start,
        solution: state.solution,
        spoken: [for (final ply in state.line) ply.move],
        isAsGood: _isAsGood,
      );
    } on Object catch (error, stack) {
      // Without the engine: the solution's own moves and mates still count.
      _log.warning(
        'judging with the engine failed',
        error: error,
        stackTrace: stack,
      );
      verdict = await judgeVoiceLine(
        start: start,
        solution: state.solution,
        spoken: [for (final ply in state.line) ply.move],
      );
    }
    if (!ref.mounted) return;
    state = state.copyWith(
      phase: VoiceTacticsPhase.result,
      verdict: () => verdict,
    );
    if (query.adaptive) _moveLevel(verdict.score);
    try {
      final score = await ref
          .read(openingPuzzlesApiProvider)
          .record(
            puzzle.id,
            solved: verdict.solved,
            wrongMoves: 0,
            solutionShown: false,
            trainer: PuzzleTrainer.voice,
            time: time,
            score: verdict.score,
          );
      if (!ref.mounted) return;
      state = state.copyWith(rating: score?.tacticsRating);
      if (state.puzzle?.id == puzzle.id) {
        state = state.copyWith(points: () => score?.strengthPoints);
      }
    } on ApiError catch (error) {
      _log.warning('recording the line failed', error: error);
    }
  }

  /// Plays the solution on the board, one move at a time.
  void showSolution() {
    if (state.phase != VoiceTacticsPhase.result) return;
    _solutionTimer?.cancel();
    state = state.copyWith(solutionStep: () => 0);
    _solutionTimer = Timer.periodic(solutionStepDelay, (timer) {
      if (!ref.mounted) return timer.cancel();
      final step = (state.solutionStep ?? 0) + 1;
      if (step > state.solution.length) return timer.cancel();
      state = state.copyWith(solutionStep: () => step);
    });
  }

  /// Adaptive: the level after the line's [score]. The puzzles queued at
  /// the old level go, and the next are fetched at once.
  void _moveLevel(double score) {
    final level = state.level;
    if (level == null) return;
    final next = AdaptiveLevel.after(level, score, rating: state.rating);
    state = state.copyWith(
      puzzles: state.puzzles.take(state.index + 1).toList(),
      level: next,
      levelStep: () => next - level,
    );
    unawaited(_load());
  }

  void next() {
    final index = state.index + 1;
    // Adaptive keeps few in the queue: fetch only when it is empty.
    final ahead = query.adaptive ? 0 : 3;
    if (index >= state.puzzles.length - ahead) unawaited(_load());
    if (index >= state.puzzles.length) {
      state = state.copyWith(phase: VoiceTacticsPhase.loading, index: index);
      return;
    }
    _present(index);
  }
}
