// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/board_page.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/choice_options.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_tally_row.dart';
import 'package:bogner_chess/core/puzzles/streak_rules.dart';
import 'package:bogner_chess/core/rewards/lane_point_note.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/trainer_panel.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the screen.
abstract final class OpeningPuzzleIds {
  static const String showSolution = 'opening-puzzle-show-solution';
  static const String next = 'opening-puzzle-next';
  static const String exitFocus = 'puzzle-exit-focus';
  static const String skip = 'puzzle-skip';
  static const String rushClock = 'puzzle-rush-clock';
  static const String analyse = 'opening-puzzle-analyse';

  /// Multiple choice: the moves to pick, numbered from 0 as shown.
  static String choice(int index) => 'puzzle-choice-$index';
}

/// One puzzle after another from [source], with the line above the board
/// from [header].
class PuzzleSessionView extends ConsumerWidget {
  const PuzzleSessionView({
    required this.source,
    required this.header,
    required this.emptyMessage,
    this.emptyTitle,
    this.doneMessage,
    this.focus = false,
    this.onExitFocus,
    this.ended,
    super.key,
  });

  /// What a puzzle streak shows once the run is over.
  final Widget Function(PuzzleState state)? ended;

  final PuzzleSource source;

  /// Only the board: no header, tallies, clocks or texts; the next button
  /// once a puzzle is done, in space kept free for it. [onExitFocus] is the
  /// small button that leaves it.
  final bool focus;
  final VoidCallback? onExitFocus;
  final String Function(PuzzleRun run) header;

  /// Shown when the source has no puzzles at all.
  final String emptyMessage;

  /// The title above [emptyMessage]; the openings' one when null.
  final String? emptyTitle;

  /// Shown when every puzzle of the source is solved; the openings' one
  /// when null.
  final String? doneMessage;

  /// The confirm button of the dialog before leaving.
  static const Key leaveKey = Key('puzzle-leave');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = puzzleSessionProvider(source);
    final state = ref.watch(provider);
    final session = ref.read(provider.notifier);
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return ErrorRetry(onRetry: session.retry);
    }
    if (state.ended && ended != null) return ended!(state);
    if (state.finished) {
      return state.runs.isEmpty
          ? EmptyState(
              icon: CupertinoIcons.scope,
              title: emptyTitle ?? l10n.openingPuzzlesEmptyTitle,
              message: emptyMessage,
            )
          : EmptyState(
              icon: CupertinoIcons.checkmark_seal,
              title: l10n.openingPuzzlesDoneTitle,
              message: doneMessage ?? l10n.openingPuzzlesDoneMessage,
            );
    }
    // Leaving by accident ends the session: the back button and the swipe
    // ask first.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave(context, session));
      },
      child: _Puzzle(
        header: header(state.run!),
        state: state,
        session: session,
        choice: source.choice,
        streak: source.streak,
        rush: source.rush != null,
        focus: focus,
        onExitFocus: onExitFocus,
        lane: switch (source.trainer) {
          PuzzleTrainer.tactics ||
          PuzzleTrainer.voice ||
          PuzzleTrainer.choice => RewardLane.strength,
          PuzzleTrainer.opening => RewardLane.knowledge,
          PuzzleTrainer.endgame => RewardLane.precision,
        },
      ),
    );
  }

  Future<void> _leave(BuildContext context, PuzzleSession session) async {
    final l10n = context.l10n;
    final leave = await showConfirmDialog(
      context,
      title: l10n.puzzleLeaveTitle,
      message: l10n.puzzleLeaveMessage,
      confirm: l10n.puzzleLeaveConfirm,
      cancel: l10n.puzzleLeaveCancel,
      confirmKey: PuzzleSessionView.leaveKey,
    );
    if ((leave ?? false) && context.mounted) Navigator.of(context).pop();
  }
}

class _Puzzle extends ConsumerStatefulWidget {
  const _Puzzle({
    required this.header,
    required this.state,
    required this.session,
    required this.lane,
    this.choice = false,
    this.streak = false,
    this.rush = false,
    this.focus = false,
    this.onExitFocus,
  });

  final bool streak;
  final bool rush;
  final bool focus;
  final VoidCallback? onExitFocus;

  final String header;
  final PuzzleState state;
  final PuzzleSession session;

  /// The move is picked out of three, the board only shows.
  final bool choice;

  /// The lane a clean solve earns a point in; the server's rule.
  final RewardLane lane;

  @override
  ConsumerState<_Puzzle> createState() => _PuzzleState();
}

/// The colours of the moves to pick, in the order shown: neutral ones, so
/// none of them gives the answer away.
const _choiceStyles = [
  BoardArrowStyle.alternative,
  BoardArrowStyle.hint,
  BoardArrowStyle.choice,
];

class _PuzzleState extends ConsumerState<_Puzzle> {
  /// Multiple choice: the moves of the step to find, once worked out.
  ChoiceOptions? _options;
  (String, int)? _optionsFor;

  /// The board the options are for; it moves on before they are replaced.
  Position? _optionsPosition;

  /// The server could not give the options; the row offers to try again.
  bool _optionsFailed = false;

  /// Asks the server for the options of a new step to find, and for the
  /// next puzzle's ahead. While the opponent replies, the step is theirs:
  /// the old options wait.
  void _updateOptions() {
    final state = widget.state;
    final run = state.run;
    if (run == null || state.status != PuzzleStatus.solving) return;
    final key = (run.puzzle.id, state.step);
    if (key == _optionsFor) return;
    _optionsFor = key;
    _optionsPosition = state.position;
    _options = null;
    _optionsFailed = false;
    final picker = ref.read(choiceOptionPickerProvider);
    unawaited(
      picker
          .options(run, state.step)
          .then(
            (options) {
              if (mounted && _optionsFor == key) {
                setState(() => _options = options);
              }
            },
            onError: (Object _) {
              if (mounted && _optionsFor == key) {
                setState(() => _optionsFailed = true);
              }
            },
          ),
    );
    final next = state.index + 1;
    if (next < state.runs.length) picker.prefetch(state.runs[next]);
  }

  void _retryOptions() => setState(() => _optionsFor = null);

  @override
  Widget build(BuildContext context) {
    final _Puzzle(:header, :state, :session, :lane, :choice, :focus) = widget;
    if (choice) {
      // Keeps the engines for the whole session.
      ref.watch(choiceOptionPickerProvider);
      _updateOptions();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final run = state.run!;
    final side = run.side;
    final status = state.status;

    final error = theme.colorScheme.error;
    final success = AppColors.of(context).success;
    final sideName = side == Side.white ? 'white' : 'black';
    final (String text, Color? color, IconData? icon) = switch (status) {
      PuzzleStatus.solving when state.step == 0 => (
        choice
            ? l10n.choicePrompt(sideName)
            : l10n.openingPuzzlesPrompt(sideName),
        null,
        null,
      ),
      PuzzleStatus.missed when choice => (
        l10n.choiceWrong,
        error,
        CupertinoIcons.xmark_circle_fill,
      ),
      PuzzleStatus.solving || PuzzleStatus.replying => (
        l10n.openingPuzzlesKeepGoing,
        success,
        CupertinoIcons.checkmark_circle_fill,
      ),
      PuzzleStatus.missed || PuzzleStatus.wrong => (
        l10n.openingPuzzlesWrong,
        error,
        CupertinoIcons.xmark_circle_fill,
      ),
      PuzzleStatus.solved => (
        l10n.openingPuzzlesSolved,
        success,
        CupertinoIcons.checkmark_seal_fill,
      ),
      PuzzleStatus.revealed => (
        l10n.openingPuzzlesSolution(puzzleSolutionText(context, run)),
        null,
        null,
      ),
    };
    final wrongMove = state.wrongMove;
    // The wrong move: played with a red "?" while it is on the board, then
    // a red arrow until the next move.
    // The moves to pick, numbered like their buttons.
    final options = choice && status == PuzzleStatus.solving ? _options : null;
    final arrows = [
      if (wrongMove != null &&
          (status == PuzzleStatus.missed || status == PuzzleStatus.wrong))
        ?BoardArrow.ofMove(wrongMove, style: BoardArrowStyle.danger),
      if (options != null && _optionsPosition?.fen == state.position?.fen)
        for (final (i, option) in options.indexed)
          ?BoardArrow.ofMove(
            option.move,
            style: _choiceStyles[i % _choiceStyles.length],
            label: '${i + 1}',
          ),
    ];
    final glyphs = {
      if (wrongMove != null && status == PuzzleStatus.missed)
        wrongMove.to: const BoardGlyph('?', BoardGlyphTone.blunder),
    };

    final board = BoardView(
      position: state.position!,
      orientation: side,
      interaction:
          !choice &&
              (status == PuzzleStatus.solving || status == PuzzleStatus.wrong)
          ? BoardInteraction.entry
          : BoardInteraction.readOnly,
      lastMove: state.lastMove,
      arrows: arrows,
      glyphs: glyphs,
      theme: ref.watch(boardThemeProvider),
      semanticsLabels: boardLabelsOf(l10n),
      onMove: session.play,
    );
    if (focus) {
      // The board as large as the screen allows, centred; above it only the
      // way out, below it the room the next button needs, kept free while
      // solving so the board does not move.
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Semantics(
                  identifier: OpeningPuzzleIds.exitFocus,
                  child: IconButton(
                    tooltip: l10n.puzzleFocusExit,
                    visualDensity: VisualDensity.compact,
                    color: muted,
                    onPressed: widget.onExitFocus,
                    icon: const Icon(
                      CupertinoIcons.arrow_down_right_arrow_up_left,
                      size: 20,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(child: AspectRatio(aspectRatio: 1, child: board)),
              ),
              const SizedBox(height: AppSpacing.md),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Center(
                  child: choice && !state.done
                      ? _ChoiceRow(
                          options: _options,
                          position: _optionsPosition ?? state.position!,
                          ready: status == PuzzleStatus.solving,
                          onChoose: (option) =>
                              session.choose(option.move, reply: option.reply),
                        )
                      : state.done
                      ? Semantics(
                          identifier: OpeningPuzzleIds.next,
                          child: SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: session.next,
                              child: Text(l10n.openingPuzzlesNext),
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return BoardPage(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      above: [
        Row(
          children: [
            Expanded(
              child: Text(
                header,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (run.puzzle.tried) TrainerTag(l10n.openingPuzzlesAgain),
          ],
        ),
        if (widget.rush) ...[
          const SizedBox(height: AppSpacing.xs),
          RushRow(state: state, session: session),
        ] else if (widget.streak) ...[
          const SizedBox(height: AppSpacing.xs),
          StreakRow(state: state),
        ] else ...[
          if (!state.tally.isEmpty || state.tally.rating != null) ...[
            const SizedBox(height: AppSpacing.xs),
            PuzzleTallyRow(
              tally: state.tally,
              showStrength: lane == RewardLane.strength,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          PuzzleClockRow(
            puzzleTime: () => session.puzzleTime,
            sessionTime: () => session.sessionTime,
          ),
        ],
      ],
      board: board,
      below: [
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.titleMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
        if (status == PuzzleStatus.solved) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.openingPuzzlesSolution(puzzleSolutionText(context, run)),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        ],
        if (state.done) ...[
          if (state.points case final points?)
            LanePointNote(lane, points: points),
          if (state.streakFactor case final factor?)
            StreakBonusNote(factor: factor, streak: state.tally.streak),
          if ((state.levelStep, state.tally.level) case (
            final step?,
            final level?,
          ))
            AdaptiveLevelNote(step: step, level: level),
        ],
      ],
      // Pinned under the page: the next puzzle is always in the same place,
      // whatever the result above it says.
      footer: widget.rush
          ? Align(
              alignment: Alignment.centerRight,
              child: Semantics(
                identifier: OpeningPuzzleIds.skip,
                child: OutlinedButton.icon(
                  onPressed: state.done || status == PuzzleStatus.replying
                      ? null
                      : session.skip,
                  icon: const Icon(CupertinoIcons.forward, size: 18),
                  label: Text(l10n.rushSkip),
                ),
              ),
            )
          : choice && !state.done && _optionsFailed
          ? Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.commonErrorTitle,
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ),
                OutlinedButton(
                  onPressed: _retryOptions,
                  child: Text(l10n.commonRetry),
                ),
              ],
            )
          : choice && !state.done
          ? _ChoiceRow(
              options: _options,
              position: _optionsPosition ?? state.position!,
              ready: status == PuzzleStatus.solving,
              onChoose: (option) =>
                  session.choose(option.move, reply: option.reply),
            )
          : Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  state.solved > 0
                      ? l10n.openingPuzzlesSolvedCount(state.solved)
                      : '',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                if (state.done)
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      Semantics(
                        identifier: OpeningPuzzleIds.analyse,
                        child: OutlinedButton.icon(
                          onPressed: () => unawaited(_analyse(context, run)),
                          icon: const Icon(CupertinoIcons.search, size: 18),
                          label: Text(l10n.puzzleAnalyse),
                        ),
                      ),
                      Semantics(
                        identifier: OpeningPuzzleIds.next,
                        child: FilledButton(
                          onPressed: session.next,
                          child: Text(
                            widget.streak &&
                                    state.strikes >= StreakRules.strikes
                                ? l10n.streakSeeResult
                                : l10n.openingPuzzlesNext,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  Semantics(
                    identifier: OpeningPuzzleIds.showSolution,
                    child: OutlinedButton(
                      onPressed: status == PuzzleStatus.replying
                          ? null
                          : session.reveal,
                      child: Text(l10n.openingPuzzlesShowSolution),
                    ),
                  ),
              ],
            ),
    );
  }

  /// The puzzle's position on the analysis board; the clocks wait meanwhile.
  Future<void> _analyse(BuildContext context, PuzzleRun run) async {
    widget.session.pause();
    await context.push(AppRoutes.analysisOf(run.start.fen, run.side));
    widget.session.resume();
  }
}

/// Multiple choice: the three moves of the step to find, as buttons in one
/// row, numbered and coloured like their arrows on the board, the same size
/// while they are worked out.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.options,
    required this.position,
    required this.ready,
    required this.onChoose,
  });

  /// Null while they are worked out.
  final ChoiceOptions? options;

  /// The board [options] are for.
  final Position position;

  /// Whether a move can be picked now.
  final bool ready;

  final ValueChanged<ChoiceOption> onChoose;

  @override
  Widget build(BuildContext context) {
    final options = this.options;
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Semantics(
              identifier: OpeningPuzzleIds.choice(i),
              child: switch (options != null && i < options.length
                  ? options[i]
                  : null) {
                final option? => _choiceButton(context, i, option),
                null => const OutlinedButton(onPressed: null, child: Text('…')),
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _choiceButton(BuildContext context, int index, ChoiceOption option) {
    final color = arrowColorOf(_choiceStyles[index % _choiceStyles.length])
        .withAlpha(0xFF);
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      onPressed: ready ? () => onChoose(option) : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              child: Text(
                '${index + 1}',
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              context.displaySan(position.makeSan(option.move).$2),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// The solution of [run] in SAN, the student's moves numbered: "24. Nxe5 Qxe5 25. Bxf7+".
/// Only its first [moves] when given.
String puzzleSolutionText(BuildContext context, PuzzleRun run, {int? moves}) {
  var position = run.start;
  final parts = <String>[];
  for (final (i, move)
      in run.solution.take(moves ?? run.solution.length).indexed) {
    final (next, san) = position.makeSan(move);
    final display = context.displaySan(san);
    if (position.turn == Side.white) {
      parts.add('${position.fullmoves}. $display');
    } else {
      parts.add(i == 0 ? '${position.fullmoves}… $display' : display);
    }
    position = next;
  }
  return parts.join(' ');
}

/// The puzzle streak above the board: the run so far, its points, and the
/// three strikes, the used ones crossed out in red.
class StreakRow extends StatelessWidget {
  const StreakRow({required this.state, super.key});

  final PuzzleState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;
    final rating = state.run?.puzzle.rating;
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: l10n.streakSeries(state.tally.right),
                  style: theme.textTheme.titleMedium,
                ),
                TextSpan(
                  text: '  ·  ${l10n.streakPoints(state.score)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                if (rating != null)
                  TextSpan(
                    text: '\n${l10n.streakWorth(StreakRules.points(rating))}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        Semantics(
          label: l10n.streakStrikesLeft(StreakRules.strikes - state.strikes),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < StreakRules.strikes; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Icon(
                    i < state.strikes
                        ? CupertinoIcons.xmark_circle_fill
                        : CupertinoIcons.circle,
                    size: 22,
                    color: i < state.strikes
                        ? error
                        : theme.colorScheme.outline,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Puzzle rush above the board: the time left, large, and the solved and
/// missed puzzles. It ends the run when the time is up.
class RushRow extends StatefulWidget {
  const RushRow({required this.state, required this.session, super.key});

  final PuzzleState state;
  final PuzzleSession session;

  @override
  State<RushRow> createState() => _RushRowState();
}

class _RushRowState extends State<RushRow> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(milliseconds: 200), (_) => _onTick());
  }

  void _onTick() {
    if (!mounted) return;
    final left = widget.session.rushLeft;
    if (left != null && left == Duration.zero) widget.session.timeUp();
    setState(() {});
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final left = widget.session.rushLeft ?? Duration.zero;
    final seconds = (left.inMilliseconds / 1000).ceil();
    final clock =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    final tally = widget.state.tally;
    final hurry = seconds <= 10;
    return Row(
      children: [
        Semantics(
          identifier: OpeningPuzzleIds.rushClock,
          label: l10n.rushTimeLeft(clock),
          child: Text(
            clock,
            style: AppText.serif(context, 34).copyWith(
              color: hurry ? theme.colorScheme.error : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const Spacer(),
        Icon(
          CupertinoIcons.checkmark_circle_fill,
          size: 20,
          color: AppColors.of(context).success,
        ),
        const SizedBox(width: 4),
        Text('${tally.right}', style: theme.textTheme.titleLarge),
        const SizedBox(width: AppSpacing.md),
        Icon(
          CupertinoIcons.xmark_circle_fill,
          size: 20,
          color: theme.colorScheme.error,
        ),
        const SizedBox(width: 4),
        Text('${tally.wrong}', style: theme.textTheme.titleLarge),
      ],
    );
  }
}
