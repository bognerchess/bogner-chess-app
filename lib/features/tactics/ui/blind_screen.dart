// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:math' as math;

import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session_view.dart';
import 'package:bogner_chess/core/puzzles/puzzle_tally_row.dart';
import 'package:bogner_chess/core/puzzles/streak_rules.dart';
import 'package:bogner_chess/core/rewards/lane_point_note.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/confetti.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/entry/domain/voice_entry.dart'
    show VoiceProblem;
import 'package:bogner_chess/features/tactics/domain/blind_voice.dart';
import 'package:bogner_chess/features/tactics/domain/tactics_providers.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Identifiers for UI tests and the simulator tool.
abstract final class BlindIds {
  static String duration(int seconds) => 'blind-duration-$seconds';
  static String mode(BlindMode mode) => 'blind-mode-${mode.name}';
  static const String start = 'blind-start';
  static const String countdown = 'blind-countdown';
  static const String ready = 'blind-ready';
  static const String hidden = 'blind-hidden';
  static const String mic = 'blind-mic';
  static const String typed = 'blind-typed';
  static const String play = 'blind-play';
  static const String next = 'blind-next';
  static const String result = 'blind-result';
  static const String again = 'blind-again';
  static const String newBest = 'blind-new-best';
}

/// Blind puzzles: pick how long the position is shown, then solve it from
/// memory, move by move: said without the board, the opponent's answers as
/// text ([BlindMode.speak]), or made on the board without its pieces
/// ([BlindMode.pieces]). The streak's rules: harder after each solve, three
/// misses end the run. The best run per mode and time is kept on the phone.
class BlindScreen extends ConsumerStatefulWidget {
  const BlindScreen({super.key});

  @override
  ConsumerState<BlindScreen> createState() => _BlindScreenState();
}

class _BlindScreenState extends ConsumerState<BlindScreen> {
  Duration _shown = BlindRules.standard;
  BlindMode _mode = BlindMode.speak;

  /// The running run; null on the choice of time.
  BlindPuzzleSource? _source;
  bool _newBest = false;
  ProviderSubscription<PuzzleState>? _listening;

  /// Runs started: each gets a fresh view, even at the same time.
  int _runs = 0;

  Future<void> _start() async {
    if (_mode == BlindMode.speak) {
      // The microphone is asked for before the first position, so that the
      // question never covers the board while it is shown. Typing works
      // without it.
      await ref
          .read(blindVoiceProvider.notifier)
          .enable(Localizations.localeOf(context).languageCode);
      if (!mounted) return;
    }
    final source = BlindPuzzleSource(_shown);
    ref.invalidate(puzzleSessionProvider(source));
    _listening?.close();
    _listening = ref.listenManual(puzzleSessionProvider(source), (
      previous,
      next,
    ) {
      if (next.ended && !(previous?.ended ?? false)) unawaited(_ended(next));
    });
    setState(() {
      _source = source;
      _newBest = false;
      _runs++;
    });
  }

  Future<void> _ended(PuzzleState state) async {
    final best = await ref
        .read(blindBestProvider(_mode).notifier)
        .record(_shown.inSeconds, state.score);
    if (!mounted) return;
    setState(() => _newBest = best);
    if (best) showConfetti(context);
    ref
      ..invalidate(tacticsStandingProvider)
      ..invalidate(dailyQuestsProvider);
  }

  void _choose() {
    _listening?.close();
    _listening = null;
    setState(() => _source = null);
  }

  @override
  void dispose() {
    _listening?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Kept for the whole screen: the microphone permission is asked once.
    ref.watch(blindVoiceProvider);
    final source = _source;
    return AppScaffold(
      title: l10n.blindTitle,
      body: source == null
          ? _Choice(
              mode: _mode,
              shown: _shown,
              best: ref.watch(blindBestProvider(_mode)),
              onMode: (m) => setState(() => _mode = m),
              onShown: (d) => setState(() => _shown = d),
              onStart: () => unawaited(_start()),
            )
          : _Run(
              key: ValueKey(_runs),
              source: source,
              mode: _mode,
              ended: (state) => _Result(
                state: state,
                seconds: _shown.inSeconds,
                best:
                    ref.watch(blindBestProvider(_mode))[_shown.inSeconds] ?? 0,
                newBest: _newBest,
                onAgain: () => unawaited(_start()),
                onChoose: _choose,
              ),
            ),
    );
  }
}

/// The mode and the times to pick, each time with its best in the mode, and
/// the start.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.mode,
    required this.shown,
    required this.best,
    required this.onMode,
    required this.onShown,
    required this.onStart,
  });

  final BlindMode mode;
  final Duration shown;
  final Map<int, int> best;
  final ValueChanged<BlindMode> onMode;
  final ValueChanged<Duration> onShown;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Icon(
          CupertinoIcons.eye_slash,
          size: 48,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.blindIntroModes,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.lg),
        SegmentedButton<BlindMode>(
          segments: [
            for (final m in BlindMode.values)
              ButtonSegment(
                value: m,
                icon: Icon(switch (m) {
                  BlindMode.speak => Icons.mic_none,
                  BlindMode.pieces => CupertinoIcons.square_grid_2x2,
                }),
                label: Semantics(
                  identifier: BlindIds.mode(m),
                  child: Text(switch (m) {
                    BlindMode.speak => l10n.blindModeSpeak,
                    BlindMode.pieces => l10n.blindModePieces,
                  }),
                ),
              ),
          ],
          selected: {mode},
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: theme.colorScheme.primaryContainer,
            selectedForegroundColor: theme.colorScheme.onPrimaryContainer,
          ),
          onSelectionChanged: (s) => onMode(s.single),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          switch (mode) {
            BlindMode.speak => l10n.blindModeSpeakHint,
            BlindMode.pieces => l10n.blindModePiecesHint,
          },
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final d in BlindRules.durations) ...[
          Semantics(
            identifier: BlindIds.duration(d.inSeconds),
            selected: d == shown,
            child: Material(
              color: d == shown
                  ? theme.colorScheme.primaryContainer
                  : AppColors.of(context).groupCard,
              borderRadius: BorderRadius.circular(AppRadii.md),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                onTap: () => onShown(d),
                leading: Icon(
                  d == shown
                      ? CupertinoIcons.largecircle_fill_circle
                      : CupertinoIcons.circle,
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  l10n.blindSeconds(d.inSeconds),
                  style: theme.textTheme.titleMedium,
                ),
                trailing: Text(switch (best[d.inSeconds]) {
                  final value? when value > 0 => l10n.rushBestShort(value),
                  _ => '',
                }, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.md),
        Semantics(
          identifier: BlindIds.start,
          child: FilledButton.icon(
            onPressed: onStart,
            icon: const Icon(CupertinoIcons.play_fill),
            label: Text(l10n.rushStart),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.blindReadyHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.streakCountsHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}

/// One run: each puzzle shown for the source's time, then hidden until it
/// is solved or missed.
class _Run extends ConsumerStatefulWidget {
  const _Run({
    required this.source,
    required this.mode,
    required this.ended,
    super.key,
  });

  final BlindPuzzleSource source;
  final BlindMode mode;
  final Widget Function(PuzzleState state) ended;

  @override
  ConsumerState<_Run> createState() => _RunState();
}

class _RunState extends ConsumerState<_Run> {
  /// The puzzle on screen: its index and id.
  (int, String)? _puzzle;

  /// How long the puzzle has been shown, counted by [_tick].
  Duration _shownFor = Duration.zero;
  static const _step = Duration(milliseconds: 100);
  Timer? _tick;
  bool _hidden = false;

  /// The move just spoken or typed, as the reader writes it.
  String? _said;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      puzzleSessionProvider(widget.source),
      (_, next) => _onState(next),
    );
    // The first build follows: no rebuild asked for here.
    _onState(ref.read(puzzleSessionProvider(widget.source)), rebuild: false);
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  PuzzleSession get _session =>
      ref.read(puzzleSessionProvider(widget.source).notifier);

  Duration get _left {
    final left = widget.source.shown - _shownFor;
    return left.isNegative ? Duration.zero : left;
  }

  void _onState(PuzzleState state, {bool rebuild = true}) {
    final run = state.run;
    final puzzle = run == null ? null : (state.index, run.puzzle.id);
    if (puzzle != null && puzzle != _puzzle) {
      // A new puzzle: shown from now.
      _puzzle = puzzle;
      _hidden = false;
      _said = null;
      _shownFor = Duration.zero;
      _tick?.cancel();
      _tick = Timer.periodic(_step, (_) {
        if (!mounted) return;
        _shownFor += _step;
        if (_left == Duration.zero) {
          _hide();
        } else {
          setState(() {});
        }
      });
      if (rebuild && mounted) setState(() {});
    }
    _syncVoice(state);
  }

  /// The position goes: its time is up, or the student is ready sooner. The
  /// puzzle's clock runs from the moment it was shown, so hiding it early
  /// leaves more of the server's speed bonus for the solve.
  void _hide() {
    if (_hidden) return;
    _tick?.cancel();
    setState(() => _hidden = true);
    _syncVoice(ref.read(puzzleSessionProvider(widget.source)));
  }

  /// Listens while a move is wanted and the board is hidden, when the
  /// moves are spoken.
  void _syncVoice(PuzzleState state) {
    final voice = ref.read(blindVoiceProvider.notifier);
    final position = state.position;
    if (widget.mode == BlindMode.speak &&
        _hidden &&
        !state.ended &&
        state.status == PuzzleStatus.solving &&
        position != null) {
      voice.listen(position, _play);
    } else {
      voice.pause();
    }
  }

  void _play(NormalMove move) {
    final position = ref.read(puzzleSessionProvider(widget.source)).position;
    if (position == null || !position.isLegal(move)) return;
    setState(() => _said = context.displaySan(position.makeSan(move).$2));
    _session.play(move);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(puzzleSessionProvider(widget.source));
    final run = state.run;
    if (state.ended) return widget.ended(state);
    if (state.error != null) {
      return ErrorRetry(
        message: l10n.commonErrorTitle,
        onRetry: _session.retry,
      );
    }
    if (state.loading && run == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (run == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Text(l10n.tacticsEmptyMessage, textAlign: TextAlign.center),
        ),
      );
    }
    final status = state.status;
    final over =
        status == PuzzleStatus.missed ||
        status == PuzzleStatus.revealed ||
        status == PuzzleStatus.solved;
    final pieces = widget.mode == BlindMode.pieces;
    final showBoard = !_hidden || over || pieces;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: StreakRow(state: state),
        ),
        Flexible(
          child: showBoard
              ? Center(
                  heightFactor: 1,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: BoardView(
                      position: state.position ?? run.start,
                      orientation: run.side,
                      lastMove: state.lastMove,
                      theme: ref.watch(boardThemeProvider),
                      semanticsLabels: boardLabelsOf(l10n),
                      hidePieces: _hidden && !over,
                      interaction:
                          pieces && _hidden && status == PuzzleStatus.solving
                          ? BoardInteraction.entry
                          : BoardInteraction.readOnly,
                      onMove: _play,
                    ),
                  ),
                )
              // The board's place, as tall as the board where there is
              // room, the full width always: the text stays readable when
              // the keyboard takes half the screen.
              : LayoutBuilder(
                  builder: (context, box) => SizedBox(
                    width: box.maxWidth,
                    height: math.min(box.maxWidth, box.maxHeight),
                    child: _HiddenBoard(run: run, state: state),
                  ),
                ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: !_hidden
                ? _Countdown(run: run, left: _left, onReady: _hide)
                : state.done || status == PuzzleStatus.missed
                ? _Verdict(
                    run: run,
                    state: state,
                    said: _said,
                    hiddenEarly: _shownFor < widget.source.shown
                        ? _shownFor
                        : null,
                  )
                : pieces
                ? _PiecesPrompt(run: run, state: state)
                : _Answer(said: _said, state: state),
          ),
        ),
        if (_hidden && state.done)
          _NextBar(
            last: state.strikes >= StreakRules.strikes,
            onNext: _session.next,
          )
        else if (pieces)
          // The next button's room, kept free from the start so the board
          // keeps its size all through the puzzle.
          Visibility.maintain(
            visible: false,
            child: _NextBar(last: false, onNext: () {}),
          )
        else if (_hidden)
          _InputBar(enabled: status == PuzzleStatus.solving),
      ],
    );
  }
}

/// While the position is shown: who moves and the seconds left, large.
class _Countdown extends StatelessWidget {
  const _Countdown({
    required this.run,
    required this.left,
    required this.onReady,
  });

  final PuzzleRun run;
  final Duration left;

  /// Hides the position now.
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final seconds = (left.inMilliseconds / 1000).ceil();
    final row = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.blindMemorize, style: theme.textTheme.titleMedium),
              Text(
                run.side == Side.white
                    ? l10n.blindWhiteToMove
                    : l10n.blindBlackToMove,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Semantics(
          identifier: BlindIds.countdown,
          label: l10n.rushTimeLeft('$seconds'),
          child: Text(
            '$seconds',
            style: AppText.serif(context, 40).copyWith(
              color: seconds <= 3 ? theme.colorScheme.error : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        const SizedBox(height: AppSpacing.md),
        Semantics(
          identifier: BlindIds.ready,
          child: FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: onReady,
            icon: const Icon(CupertinoIcons.eye_slash),
            label: Text(l10n.blindReady),
          ),
        ),
      ],
    );
  }
}

/// In place of the board: who moves, the opponent's move that set the
/// puzzle, and the moves since, the last answer large.
class _HiddenBoard extends StatelessWidget {
  const _HiddenBoard({required this.run, required this.state});

  final PuzzleRun run;
  final PuzzleState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      identifier: BlindIds.hidden,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.of(context).groupCard,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        // Scrolls when the keyboard leaves little room.
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(CupertinoIcons.eye_slash, size: 40, color: muted),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.blindHidden,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  run.side == Side.white
                      ? l10n.blindWhiteToMove
                      : l10n.blindBlackToMove,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: AppSpacing.md),
                _Moves(run: run, state: state),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The opponent's move that set the puzzle and the moves since, the last
/// answer large.
class _Moves extends StatelessWidget {
  const _Moves({required this.run, required this.state});

  final PuzzleRun run;
  final PuzzleState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lead = context.displaySan(run.before.makeSan(run.lead).$2);
    final leadNumbered = run.before.turn == Side.white
        ? '${run.before.fullmoves}. $lead'
        : '${run.before.fullmoves}… $lead';
    final step = state.step;
    // The opponent answered when the last of the moves played is theirs.
    String? reply;
    if (step > 0 && step.isEven) {
      var position = run.start;
      for (final move in run.solution.take(step - 1)) {
        position = position.play(move);
      }
      reply = context.displaySan(position.makeSan(run.solution[step - 1]).$2);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.blindLastMove(leadNumbered),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        if (step > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.blindLine(puzzleSolutionText(context, run, moves: step)),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ],
        if (reply != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.blindReply(reply),
            textAlign: TextAlign.center,
            style: AppText.serif(context, 30),
          ),
        ],
      ],
    );
  }
}

/// Under the board without its pieces: who moves and the moves so far.
class _PiecesPrompt extends StatelessWidget {
  const _PiecesPrompt({required this.run, required this.state});

  final PuzzleRun run;
  final PuzzleState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.blindPiecesHidden,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        Text(
          run.side == Side.white
              ? l10n.blindWhiteToMove
              : l10n.blindBlackToMove,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _Moves(run: run, state: state),
      ],
    );
  }
}

/// While the board is hidden: what was said and heard, unclear words to
/// pick from, and problems with the microphone.
class _Answer extends ConsumerWidget {
  const _Answer({required this.said, required this.state});

  final String? said;
  final PuzzleState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final voice = ref.watch(blindVoiceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          voice.listening && voice.heard.isNotEmpty
              ? l10n.voiceHeard(voice.heard)
              : '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        if (voice.choices.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.voiceWhich, style: theme.textTheme.bodySmall),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final choice in voice.choices)
                ActionChip(
                  label: Text(context.displaySan(choice.san)),
                  onPressed: () =>
                      ref.read(blindVoiceProvider.notifier).choose(choice),
                ),
            ],
          ),
        ],
        if (voice.problem case final problem?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _problemText(l10n, problem),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

String _problemText(AppLocalizations l10n, VoiceProblem problem) =>
    switch (problem) {
      VoiceProblem.notUnderstood => l10n.voiceNotUnderstood,
      VoiceProblem.noSpeech => l10n.voiceNoSpeech,
      VoiceProblem.permission => l10n.voicePermission,
      VoiceProblem.unavailable => l10n.voiceUnavailable,
      VoiceProblem.audio => l10n.voiceAudio,
      VoiceProblem.failed => l10n.voiceFailed,
    };

/// After the puzzle: solved, or the wrong move and the solution.
class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.run,
    required this.state,
    required this.said,
    required this.hiddenEarly,
  });

  final PuzzleRun run;
  final PuzzleState state;
  final String? said;

  /// How long the position was shown when the student hid it before its
  /// time was up; null when the time ran out.
  final Duration? hiddenEarly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final solved = state.status == PuzzleStatus.solved;
    final colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              solved
                  ? CupertinoIcons.checkmark_circle_fill
                  : CupertinoIcons.xmark_circle_fill,
              color: solved ? AppColors.of(context).success : colors.error,
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                solved ? l10n.blindSolved : l10n.blindWrong(said ?? ''),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.openingPuzzlesSolution(puzzleSolutionText(context, run)),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        // The rewards of the result, as the server scored it.
        if (state.done) ...[
          if (solved && hiddenEarly != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.blindHiddenEarly(
                math.max(1, (hiddenEarly!.inMilliseconds / 1000).round()),
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.of(context).success,
              ),
            ),
          ],
          if (state.points case final points?)
            LanePointNote(RewardLane.strength, points: points),
          if (state.streakFactor case final factor?)
            StreakBonusNote(factor: factor, streak: state.tally.streak),
        ],
      ],
    );
  }
}

/// Microphone and the typed move: within reach of the thumb.
class _InputBar extends ConsumerStatefulWidget {
  const _InputBar({required this.enabled});

  final bool enabled;

  @override
  ConsumerState<_InputBar> createState() => _InputBarState();
}

class _InputBarState extends ConsumerState<_InputBar> {
  final _text = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final ok = ref
        .read(blindVoiceProvider.notifier)
        .typed(_text.text, Localizations.localeOf(context));
    setState(() => _invalid = !ok);
    if (ok) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final voice = ref.watch(blindVoiceProvider);
    final controller = ref.read(blindVoiceProvider.notifier);
    const height = 56.0;
    final square = IconButton.styleFrom(
      fixedSize: const Size(height, height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
    );
    void toggle() => unawaited(
      voice.micOn
          ? controller.disable()
          : controller.enable(Localizations.localeOf(context).languageCode),
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              identifier: BlindIds.mic,
              child: voice.micOn
                  ? IconButton.filled(
                      style: square.merge(
                        IconButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                          foregroundColor: theme.colorScheme.onError,
                        ),
                      ),
                      tooltip: l10n.entryVoiceStop,
                      onPressed: toggle,
                      icon: const Icon(Icons.mic),
                    )
                  : IconButton.outlined(
                      style: square,
                      tooltip: l10n.entryVoice,
                      onPressed: toggle,
                      icon: const Icon(Icons.mic_none),
                    ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                identifier: BlindIds.typed,
                child: TextField(
                  controller: _text,
                  enabled: widget.enabled,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _send(),
                  onChanged: (_) {
                    if (_invalid) setState(() => _invalid = false);
                  },
                  decoration: InputDecoration(
                    hintText: l10n.blindTypeHint,
                    errorText: _invalid ? l10n.blindTypeInvalid : null,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Semantics(
              identifier: BlindIds.play,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, height),
                ),
                onPressed: widget.enabled ? _send : null,
                child: Text(l10n.blindTypeSend),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextBar extends StatelessWidget {
  const _NextBar({required this.last, required this.onNext});

  /// The third strike: the result comes next.
  final bool last;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.xs,
          AppSpacing.page,
          AppSpacing.sm,
        ),
        child: Semantics(
          identifier: BlindIds.next,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: onNext,
            child: Text(last ? l10n.streakSeeResult : l10n.openingPuzzlesNext),
          ),
        ),
      ),
    );
  }
}

/// The run's points and solves, the best for the time, and the way on.
class _Result extends StatelessWidget {
  const _Result({
    required this.state,
    required this.seconds,
    required this.best,
    required this.newBest,
    required this.onAgain,
    required this.onChoose,
  });

  final PuzzleState state;
  final int seconds;
  final int best;
  final bool newBest;
  final VoidCallback onAgain;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      identifier: BlindIds.result,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          const SizedBox(height: AppSpacing.lg),
          Icon(
            newBest ? CupertinoIcons.rosette : CupertinoIcons.eye_slash,
            size: 56,
            color: newBest
                ? AppColors.of(context).eyebrow
                : theme.colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.blindResultHeading(seconds),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(color: muted),
          ),
          if (newBest)
            Semantics(
              identifier: BlindIds.newBest,
              child: Text(
                l10n.streakNewBest.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.eyebrow(context),
              ),
            ),
          Text(
            l10n.streakPoints(state.score),
            textAlign: TextAlign.center,
            style: AppText.serif(context, 36),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.streakSolved(state.tally.right),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.blindBest(seconds, best),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.streakCountsHint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            identifier: BlindIds.again,
            child: FilledButton.icon(
              onPressed: onAgain,
              icon: const Icon(CupertinoIcons.arrow_clockwise),
              label: Text(l10n.streakAgain),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(onPressed: onChoose, child: Text(l10n.rushOtherTime)),
          const SizedBox(height: AppSpacing.xs),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l10n.streakDone),
          ),
        ],
      ),
    );
  }
}
