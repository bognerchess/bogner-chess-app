// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/chess/board_page.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/eval_bar.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/features/analysis_board/domain/analysis_board_controller.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the screen.
abstract final class AnalysisBoardIds {
  static const String back = 'analysis-back';
  static const String forward = 'analysis-forward';
  static const String start = 'analysis-start';
  static String line(int rank) => 'analysis-line-$rank';
  static const String backToGame = 'analysis-back-to-game';
  static const String move = 'analysis-move';
}

/// The free analysis board from [start]: the student moves for both sides
/// and Stockfish on the device shows the eval and its best lines. Opened
/// with a game, its moves are stepped through, and other moves tried in it
/// can be dropped again for the game's.
class AnalysisBoardScreen extends ConsumerWidget {
  const AnalysisBoardScreen({required this.start, super.key});

  final AnalysisStart start;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final state = ref.watch(analysisBoardProvider(start));
    final controller = ref.read(analysisBoardProvider(start).notifier);
    final analysis = state.analysis;
    final eval = analysis?.eval;
    final best = analysis?.lines.firstOrNull;
    final bestMove = best == null ? null : Move.parse(best.movesUci.first);

    final String status;
    if (state.position.isGameOver) {
      status = l10n.analysisBoardGameOver;
    } else if (state.engineFailed) {
      status = l10n.analysisBoardFailed;
    } else if (analysis == null || analysis.lines.isEmpty) {
      status = l10n.analysisBoardThinking;
    } else {
      status = l10n.analysisBoardDepth(analysis.depth);
    }

    return AppScaffold(
      title: l10n.analysisBoardTitle,
      body: BoardPage(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        // The board square holds the eval bar and the board side by side.
        board: LayoutBuilder(
          builder: (context, constraints) {
            const barGap = 6.0;
            final boardSize =
                constraints.biggest.shortestSide - EvalBar.width - barGap;
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eval == null)
                  const SizedBox(width: EvalBar.width)
                else
                  EvalBar(
                    eval: eval,
                    height: boardSize,
                    orientation: start.orientation,
                    semanticLabel: eval.displayText,
                  ),
                const SizedBox(width: barGap),
                BoardView(
                  size: boardSize,
                  position: state.position,
                  orientation: start.orientation,
                  interaction: BoardInteraction.entry,
                  lastMove: state.lastMove,
                  arrows: [if (bestMove != null) ?BoardArrow.ofMove(bestMove)],
                  theme: ref.watch(boardThemeProvider),
                  semanticsLabels: boardLabelsOf(l10n),
                  onMove: controller.play,
                ),
              ],
            );
          },
        ),
        below: [
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.gameMoves.isNotEmpty)
                      Semantics(
                        identifier: AnalysisBoardIds.move,
                        child: Text(
                          [
                            if (state.lastMoveSan case final san?)
                              context.displaySan(san)
                            else
                              l10n.analysisBoardGameStart,
                            if (!state.offGame)
                              l10n.analysisBoardGameMove(
                                state.index,
                                state.gameMoves.length,
                              ),
                          ].join(' · '),
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    Text(
                      status,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              _Step(
                id: AnalysisBoardIds.start,
                icon: CupertinoIcons.backward_end,
                tooltip: l10n.analysisBoardStart,
                onPressed: state.canBack ? controller.toStart : null,
              ),
              _Step(
                id: AnalysisBoardIds.back,
                icon: CupertinoIcons.chevron_back,
                tooltip: l10n.analysisBoardBack,
                onPressed: state.canBack ? controller.back : null,
              ),
              _Step(
                id: AnalysisBoardIds.forward,
                icon: CupertinoIcons.chevron_forward,
                tooltip: l10n.analysisBoardForward,
                onPressed: state.canForward ? controller.forward : null,
              ),
            ],
          ),
          if (state.offGame)
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                identifier: AnalysisBoardIds.backToGame,
                child: TextButton.icon(
                  onPressed: controller.backToGame,
                  icon: const Icon(CupertinoIcons.arrow_uturn_left, size: 18),
                  label: Text(l10n.analysisBoardBackToGame),
                ),
              ),
            ),
          if (analysis != null)
            for (final line in analysis.lines)
              _LineRow(
                line: line,
                position: state.position,
                onTap: () => controller.playLine(line),
              ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.analysisBoardHint,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.id,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final String id;
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: id,
    child: IconButton(icon: Icon(icon), tooltip: tooltip, onPressed: onPressed),
  );
}

/// "+0.4  18… Qa6 a3 Qb5 Bc1": the eval and the first moves of a line.
class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.position,
    required this.onTap,
  });

  final EngineLine line;
  final Position position;
  final VoidCallback onTap;

  static const int _shownMoves = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sans = <String>[];
    var board = position;
    for (final uci in line.movesUci.take(_shownMoves)) {
      final move = Move.parse(uci);
      if (move == null || !board.isLegal(move)) break;
      final (next, san) = board.makeSan(move);
      sans.add(context.displaySan(san));
      board = next;
    }
    final number = position.fullmoves;
    final moves = position.turn == Side.white
        ? '$number. ${sans.join(' ')}'
        : '$number… ${sans.join(' ')}';
    return Semantics(
      identifier: AnalysisBoardIds.line(line.rank),
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 56,
                child: Text(
                  line.eval.displayText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  moves,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
