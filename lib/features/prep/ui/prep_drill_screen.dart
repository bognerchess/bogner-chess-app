// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/exercise_models.dart';
import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/move_tree_editor.dart'
    show arrowsOfComment;
import 'package:bogner_chess/features/prep/domain/prep_drill.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:bogner_chess/features/prep/domain/prep_tree.dart';
import 'package:bogner_chess/features/prep/ui/prep_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The drill of one prep in one [mode].
class PrepDrillScreen extends ConsumerWidget {
  const PrepDrillScreen({required this.prepId, required this.mode, super.key});

  final String prepId;
  final DrillMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final title = switch (mode) {
      DrillMode.learn => l10n.prepDrillLearn,
      DrillMode.recall => l10n.prepDrillRecall,
      DrillMode.check => l10n.prepDrillCheck,
    };
    // Read once: progress changes while drilling must not restart it.
    final prep = ref.watch(
      gamePrepProvider(prepId).select((p) => p.whenData((v) => v?.id)),
    );
    return AppScaffold(
      title: title,
      body: switch (prep) {
        AsyncData(value: _?) => _Drill(
          prep: ref.read(gamePrepProvider(prepId)).requireValue!,
          mode: mode,
        ),
        AsyncData() || AsyncError() => ErrorRetry(
          message: l10n.prepLoadFailed,
          onRetry: () => ref.invalidate(gamePrepProvider(prepId)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Drill extends ConsumerStatefulWidget {
  const _Drill({required this.prep, required this.mode});

  final GamePrep prep;
  final DrillMode mode;

  @override
  ConsumerState<_Drill> createState() => _DrillState();
}

class _DrillState extends ConsumerState<_Drill> {
  static const _log = Log('prep-drill');
  static const _replyDelay = Duration(milliseconds: 450);

  late final Side _student = widget.prep.color == PlayerColor.white
      ? Side.white
      : Side.black;
  late PrepDrill _drill = _newDrill();
  Timer? _reply;
  bool _sent = false;

  PrepDrill _newDrill() => PrepDrill(
    lines: PrepTree.parse(widget.prep.pgn).lines(_student),
    student: _student,
    mode: widget.mode,
    streaks: PrepDrill.streaksOf(widget.prep.progress),
  );

  @override
  void initState() {
    super.initState();
    _scheduleReply();
  }

  @override
  void dispose() {
    _reply?.cancel();
    if (_sent) ref.invalidate(gamePrepProvider(widget.prep.id));
    super.dispose();
  }

  /// Plays the opponent's moves for the student, one after the other.
  void _scheduleReply() {
    _reply?.cancel();
    if (widget.mode == DrillMode.learn) return;
    if (_drill.finished || _drill.studentToMove || _drill.lineComplete) return;
    _reply = Timer(_replyDelay, () {
      if (!mounted) return;
      setState(_drill.advance);
      _scheduleReply();
    });
  }

  void _record(PrepNode node, ExerciseResult result) {
    _sent = true;
    unawaited(
      ref
          .read(gamePrepApiProvider)
          .recordMove(
            prepId: widget.prep.id,
            fen: node.positionKey,
            moveUci: node.uci,
            result: result,
          )
          .catchError((Object error) {
            _log.warning('drill move not recorded', error: error);
            return PrepMoveProgress(
              fen: node.positionKey,
              moveUci: node.uci,
              attempts: 0,
              misses: 0,
              streak: 0,
              known: false,
              lastResult: result,
              lastAttemptAt: DateTime.now(),
            );
          }),
    );
  }

  void _onMove(NormalMove move) {
    final node = _drill.next;
    if (node == null || !_drill.studentToMove) return;
    final wasWrong = _drill.wrong;
    final outcome = _drill.play(move.uci);
    switch (outcome) {
      case DrillMoveOutcome.correct:
        _record(node, ExerciseResult.solvedFirstTry);
      case DrillMoveOutcome.wrong:
        // Only the first wrong move in a position counts.
        if (!wasWrong) _record(node, ExerciseResult.missed);
      case DrillMoveOutcome.corrected:
        break;
    }
    setState(() {});
    _scheduleReply();
  }

  void _nextLine() {
    setState(_drill.nextLine);
    _scheduleReply();
  }

  void _again() {
    setState(() => _drill = _newDrill());
    _scheduleReply();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final drill = _drill;
    if (drill.lines.isEmpty) {
      return Center(child: Text(l10n.prepLinesEmptyReadOnly));
    }
    if (drill.finished) return _Done(drill: drill, onAgain: _again);

    final learn = widget.mode == DrillMode.learn;
    final next = drill.next;
    final last = drill.lastNode;
    final arrows = <BoardArrow>[
      if (learn) ...arrowsOfComment(last),
      if (drill.wrong && next != null) ?BoardArrow.ofMove(next.move),
    ];
    final played = drill.line!.nodes.take(drill.ply).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.prepDrillLineOf(
                    drill.linesDone + 1,
                    drill.linesDone + 1 + drill.remaining,
                  ),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (!learn)
                PrepTag(
                  l10n.prepDrillKnown(drill.knownLines, drill.lines.length),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            [
              for (final node in played)
                [
                  if (node.mover == Side.white || identical(node, played.first))
                    node.moveNumberLabel,
                  context.displaySan(node.san),
                ].join(' '),
            ].join(' '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: BoardView(
                  position: drill.position,
                  orientation: _student,
                  interaction: !learn && drill.studentToMove
                      ? BoardInteraction.entry
                      : BoardInteraction.readOnly,
                  lastMove: last?.move,
                  arrows: arrows,
                  theme: ref.watch(boardThemeProvider),
                  semanticsLabels: boardLabelsOf(l10n),
                  onMove: _onMove,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 96,
            child: SingleChildScrollView(
              child: _Prompt(drill: drill, learn: learn),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: learn
                ? Row(
                    children: [
                      IconButton.outlined(
                        tooltip: l10n.prepBack,
                        onPressed: drill.ply == 0
                            ? null
                            : () => setState(drill.back),
                        icon: const Icon(CupertinoIcons.chevron_back),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: drill.lineComplete
                            ? FilledButton(
                                onPressed: _nextLine,
                                child: Text(l10n.prepDrillNextLine),
                              )
                            : FilledButton.icon(
                                onPressed: () => setState(drill.advance),
                                icon: const Icon(
                                  CupertinoIcons.chevron_forward,
                                ),
                                label: Text(l10n.prepDrillNextMove),
                              ),
                      ),
                    ],
                  )
                : drill.lineComplete
                ? FilledButton(
                    onPressed: _nextLine,
                    child: Text(l10n.prepDrillNextLine),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _Prompt extends StatelessWidget {
  const _Prompt({required this.drill, required this.learn});

  final PrepDrill drill;
  final bool learn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final next = drill.next;
    final last = drill.lastNode;
    if (learn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (last == null)
            Text(l10n.prepDrillLearnStart, style: theme.textTheme.bodyMedium)
          else ...[
            Text(
              '${last.moveNumberLabel} ${context.displaySan(last.san)}',
              style: theme.textTheme.titleMedium,
            ),
            if (last.note.isNotEmpty)
              Text(
                context.displaySanInText(last.note),
                style: theme.textTheme.bodyMedium,
              ),
          ],
          if (drill.lineComplete)
            Text(l10n.prepDrillLineEnd, style: theme.textTheme.bodySmall),
        ],
      );
    }
    if (drill.lineComplete) {
      return Text(
        l10n.prepDrillLineDone,
        style: theme.textTheme.titleMedium?.copyWith(
          color: AppColors.of(context).success,
        ),
      );
    }
    if (drill.wrong && next != null) {
      return Text(
        l10n.prepDrillWrong(context.displaySan(next.san)),
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      );
    }
    return Text(
      drill.studentToMove ? l10n.prepDrillYourMove : '',
      style: theme.textTheme.titleMedium,
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.drill, required this.onAgain});

  final PrepDrill drill;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            CupertinoIcons.checkmark_seal_fill,
            size: 56,
            color: AppColors.of(context).success,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.prepDrillDoneTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            drill.mode == DrillMode.learn
                ? l10n.prepDrillDoneLearn(drill.linesDone)
                : l10n.prepDrillDoneText(drill.linesDone, drill.mistakes),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton(onPressed: onAgain, child: Text(l10n.prepDrillAgain)),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () => context.pop(),
            child: Text(l10n.prepDrillBack),
          ),
        ],
      ),
    );
  }
}
