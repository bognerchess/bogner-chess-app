// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/openings/domain/line_study.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:bogner_chess/features/openings/ui/opening_coach_sheet.dart';
import 'package:bogner_chess/features/openings/ui/opening_trainer_screen.dart';
import 'package:bogner_chess/features/openings/ui/trainer_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One line with the coach: gone through move by move with the notes, then
/// played once from memory. Then its new moves are in the repetition.
class LineStudyScreen extends ConsumerStatefulWidget {
  const LineStudyScreen({required this.white, required this.line, super.key});

  final bool white;

  /// The line's index in the repertoire.
  final int line;

  @override
  ConsumerState<LineStudyScreen> createState() => _LineStudyScreenState();
}

class _LineStudyScreenState extends ConsumerState<LineStudyScreen> {
  // "Next line" stays on this screen.
  late int _line = widget.line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final key = trainerKeyOf(context, white: widget.white);
    return AppScaffold(
      title: l10n.openingTrainerLearnTitle,
      actions: [
        Semantics(
          identifier: OpeningTrainerIds.games,
          child: IconButton(
            tooltip: l10n.openingTrainerLineGames,
            icon: const Icon(CupertinoIcons.clock),
            onPressed: () => context.push(
              AppRoutes.learnOpeningLineGamesOf(
                white: widget.white,
                line: _line,
              ),
            ),
          ),
        ),
      ],
      body: Builder(
        builder: (context) {
          final lineKey = (trainer: key, line: _line);
          final detail = ref.watch(openingLineProvider(lineKey));
          final positions = switch (detail.value) {
            final value? => positionsOf(value.line),
            null => null,
          };
          if (detail.value case final value? when positions != null) {
            return _Study(
              lineKey: lineKey,
              detail: value,
              positions: positions,
              onNext: (index) => setState(() => _line = index),
            );
          }
          if (detail.hasError || detail.hasValue) {
            return ErrorRetry(
              onRetry: () => ref.invalidate(openingLineProvider(lineKey)),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}

/// Room for a note of the coach's (at most about 160 characters) and its
/// heading.
const double _textHeight = 116;

class _Study extends ConsumerWidget {
  const _Study({
    required this.lineKey,
    required this.detail,
    required this.positions,
    required this.onNext,
  });

  final LineKey lineKey;
  final OpeningLineDetail detail;
  OpeningLine get line => detail.line;
  final List<Position> positions;
  final ValueChanged<int> onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(lineStudyProvider(lineKey));
    final study = ref.read(lineStudyProvider(lineKey).notifier);
    final moves = line.moves;
    final ply = state.ply.clamp(0, moves.length);
    final cards = {for (final c in detail.cards) c.key: c};
    final white = lineKey.trainer.white;
    final ownPending =
        state.phase == LinePhase.check &&
        ply < moves.length &&
        moves[ply].card != null;
    final arrows = <BoardArrow>[
      if (ownPending && state.wrong)
        if (Move.parse(moves[ply].uci) case final NormalMove move)
          ?BoardArrow.ofMove(move),
    ];
    final lastMove = ply == 0 ? null : Move.parse(moves[ply - 1].uci);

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
          LineTitle(line.name ?? l10n.openingTrainerUnnamed),
          const SizedBox(height: AppSpacing.xs),
          MovesStrip(
            movesText(context, [
              for (final m in moves.take(ply)) m.san,
            ], tail: ownPending ? '?' : null),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: BoardView(
                  position: positions[ply],
                  orientation: white ? Side.white : Side.black,
                  interaction: ownPending
                      ? BoardInteraction.entry
                      : BoardInteraction.readOnly,
                  lastMove: lastMove,
                  arrows: arrows,
                  theme: ref.watch(boardThemeProvider),
                  semanticsLabels: boardLabelsOf(l10n),
                  onMove: study.play,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // A fixed height, so the board does not jump between moves.
          SizedBox(
            height: _textHeight,
            child: SingleChildScrollView(
              child: switch (state.phase) {
                LinePhase.study => _StudyText(
                  white: white,
                  moves: moves,
                  ply: ply,
                  cards: cards,
                ),
                LinePhase.check => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrainerTag(l10n.openingTrainerCheckTag),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      state.wrong
                          ? l10n.openingTrainerWrong(
                              context.displaySan(moves[ply].san),
                            )
                          : ownPending
                          ? l10n.openingTrainerRepeatPrompt
                          : '',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: state.wrong ? theme.colorScheme.error : null,
                      ),
                    ),
                  ],
                ),
                LinePhase.done => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.openingTrainerLineDoneTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.of(context).success,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.openingTrainerLineDoneText(state.mistakes),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // A height that stays the same too, as the buttons change with the
          // phase; large text may make it taller.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: switch (state.phase) {
              LinePhase.study => Row(
                children: [
                  Semantics(
                    identifier: OpeningTrainerIds.back,
                    child: IconButton.outlined(
                      tooltip: l10n.openingTrainerPrevious,
                      onPressed: ply == 0 ? null : study.back,
                      icon: const Icon(CupertinoIcons.chevron_back),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Questions to the coach about the move on the board.
                  Semantics(
                    identifier: OpeningTrainerIds.ask,
                    child: IconButton.outlined(
                      tooltip: l10n.coachChatAsk,
                      onPressed: ply == 0
                          ? null
                          : () => showOpeningCoach(
                              context,
                              white: white,
                              moves: [for (final m in moves.take(ply)) m.san],
                              moveLabel: numberedMove(
                                context,
                                ply - 1,
                                moves[ply - 1].san,
                              ),
                            ),
                      icon: const Icon(CupertinoIcons.chat_bubble_2),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // The position on the free board, with the engine.
                  Semantics(
                    identifier: OpeningTrainerIds.analyse,
                    child: IconButton.outlined(
                      tooltip: l10n.exercisesAnalyse,
                      onPressed: () => unawaited(
                        context.push(
                          AppRoutes.analysisOf(
                            positions[ply].fen,
                            white ? Side.white : Side.black,
                          ),
                        ),
                      ),
                      icon: const Icon(CupertinoIcons.scope),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ply < moves.length
                        ? Semantics(
                            identifier: OpeningTrainerIds.forward,
                            child: FilledButton.icon(
                              onPressed: study.forward,
                              icon: const Icon(CupertinoIcons.chevron_forward),
                              label: Text(l10n.openingTrainerNextMove),
                            ),
                          )
                        : Semantics(
                            identifier: OpeningTrainerIds.check,
                            child: FilledButton(
                              onPressed: study.startCheck,
                              child: Text(l10n.openingTrainerStartCheck),
                            ),
                          ),
                  ),
                ],
              ),
              LinePhase.check => const SizedBox.shrink(),
              LinePhase.done => Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: study.startCheck,
                      child: Text(l10n.openingTrainerLineAgain),
                    ),
                  ),
                  if (detail.nextLine case final next?) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => onNext(next),
                        child: Text(l10n.openingTrainerLineNext),
                      ),
                    ),
                  ],
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// While going through: what the last move was, with the coach's note on
/// the student's own moves.
class _StudyText extends StatelessWidget {
  const _StudyText({
    required this.white,
    required this.moves,
    required this.ply,
    required this.cards,
  });

  final bool white;
  final List<OpeningLineMove> moves;
  final int ply;
  final Map<String, OpeningCard> cards;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (ply == 0) {
      return Text(
        l10n.openingTrainerStudyStart,
        style: theme.textTheme.bodyMedium,
      );
    }
    final move = moves[ply - 1];
    final numbered = numberedMove(context, ply - 1, move.san);
    final card = move.card == null ? null : cards[move.card];
    if (card == null) {
      // The opponent's move: the side that is not the student's.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            white
                ? l10n.openingTrainerStudyReplyBlack(numbered)
                : l10n.openingTrainerStudyReplyWhite(numbered),
            style: theme.textTheme.titleMedium,
          ),
          if (move.note case final note?) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.displaySanInText(note),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                l10n.openingTrainerStudyYours(numbered),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (card.own) ...[
              const SizedBox(width: AppSpacing.sm),
              TrainerTag(l10n.openingTrainerTagOwn),
            ],
          ],
        ),
        if (card.note case final note?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.displaySanInText(note),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}
