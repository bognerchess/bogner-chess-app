// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/endgame_drills_api.dart';
import 'package:bogner_chess/core/chess/board_page.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/endgames/domain/endgame_drill_session.dart';
import 'package:bogner_chess/features/endgames/ui/endgame_trainer_screen.dart';
import 'package:bogner_chess/features/endgames/ui/endgames_screen.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the play-out screen.
abstract final class EndgameDrillIds {
  static const String tryAgain = 'endgame-drill-try-again';
  static const String restart = 'endgame-drill-restart';
  static const String next = 'endgame-drill-next';
}

/// Drill [drill] of [topic], played out against the tablebase.
class EndgameDrillScreen extends ConsumerWidget {
  const EndgameDrillScreen({
    required this.topic,
    required this.drill,
    super.key,
  });

  final String topic;
  final String drill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final Widget body = switch (ref.watch(endgameTrainerProvider)) {
      AsyncData(value: final trainer) => () {
        final drills =
            trainer.topics.where((t) => t.topic == topic).firstOrNull?.drills ??
            const <EndgameDrill>[];
        final index = drills.indexWhere((d) => d.key == drill);
        if (index < 0) {
          return EmptyState(
            icon: CupertinoIcons.scope,
            title: endgameTopicName(l10n, topic),
            message: l10n.endgamePuzzlesEmpty,
          );
        }
        final next = index + 1 < drills.length ? drills[index + 1] : null;
        return _Drill(
          drill: drills[index],
          next: next,
          topic: topic,
          holdMoves: trainer.holdMoves,
        );
      }(),
      AsyncError() => ErrorRetry(
        onRetry: () => ref.invalidate(endgameTrainerProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(title: endgameTopicName(l10n, topic), body: body);
  }
}

class _Drill extends ConsumerWidget {
  const _Drill({
    required this.drill,
    required this.next,
    required this.topic,
    required this.holdMoves,
  });

  final EndgameDrill drill;
  final EndgameDrill? next;
  final String topic;
  final int holdMoves;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final provider = endgameDrillSessionProvider((
      key: drill.key,
      fen: drill.fen,
      goal: drill.goal,
    ));
    final state = ref.watch(provider);
    final session = ref.read(provider.notifier);
    final side = sideOf(drill.fen);

    final (String text, Color? color) = switch (state.status) {
      DrillStatus.thrown => (
        drill.goal == EndgameGoal.draw
            ? l10n.endgameDrillThrownDraw
            : l10n.endgameDrillThrownWin,
        theme.colorScheme.error,
      ),
      DrillStatus.over when state.success ?? false => (
        switch (state.outcome) {
          EndgameOutcome.checkmate => l10n.endgameDrillCheckmate,
          EndgameOutcome.converted => l10n.endgameDrillConverted,
          EndgameOutcome.held => l10n.endgameDrillHeld,
          _ => l10n.endgameDrillDraw,
        },
        colors.success,
      ),
      DrillStatus.over => (
        state.outcome == EndgameOutcome.draw
            ? l10n.endgameDrillDraw
            : l10n.endgameDrillThrownWin,
        theme.colorScheme.error,
      ),
      _ when state.failed => (l10n.endgameDrillError, theme.colorScheme.error),
      _ => (
        l10n.endgameDrillPrompt(side == Side.white ? 'white' : 'black'),
        null,
      ),
    };

    return BoardPage(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      above: [
        Text(
          goalText(l10n, drill.goal, holdMoves),
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
      ],
      board: BoardView(
        position: state.position,
        orientation: side,
        interaction: state.status == DrillStatus.yourMove
            ? BoardInteraction.entry
            : BoardInteraction.readOnly,
        lastMove: state.lastMove,
        theme: ref.watch(boardThemeProvider),
        semanticsLabels: boardLabelsOf(l10n),
        onMove: session.play,
      ),
      below: [
        const SizedBox(height: AppSpacing.md),
        Text(text, style: theme.textTheme.titleMedium?.copyWith(color: color)),
        if (state.status == DrillStatus.thrown &&
            state.bestMoves.isNotEmpty &&
            state.before != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.endgameDrillBetter(
              _sans(context, state.before!, state.bestMoves),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        ],
        if (drill.goal == EndgameGoal.draw &&
            state.status != DrillStatus.over &&
            state.movesPlayed > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.endgameDrillMovesLeft(
              (holdMoves - state.movesPlayed).clamp(1, holdMoves),
            ),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            if (state.status == DrillStatus.thrown)
              Semantics(
                identifier: EndgameDrillIds.tryAgain,
                child: FilledButton(
                  onPressed: session.tryAgain,
                  child: Text(l10n.endgameDrillTryAgain),
                ),
              ),
            if (state.status == DrillStatus.over &&
                (state.success ?? false) &&
                next != null)
              Semantics(
                identifier: EndgameDrillIds.next,
                child: FilledButton(
                  onPressed: () => context.pushReplacement(
                    AppRoutes.learnEndgameDrillOf(
                      topic: topic,
                      drill: next!.key,
                    ),
                  ),
                  child: Text(l10n.endgameDrillNext),
                ),
              ),
            Semantics(
              identifier: EndgameDrillIds.restart,
              child: OutlinedButton(
                onPressed: state.status == DrillStatus.thinking
                    ? null
                    : session.restart,
                child: Text(l10n.endgameDrillRestart),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// [moves] (UCI) in [position] as localised SAN, at most three.
String _sans(BuildContext context, Position position, List<String> moves) {
  final sans = <String>[];
  for (final uci in moves.take(3)) {
    final move = Move.parse(uci);
    if (move == null || !position.isLegal(move)) continue;
    sans.add(context.displaySan(position.makeSan(move).$2));
  }
  return sans.join(', ');
}
