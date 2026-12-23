// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_tally_row.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/entry/domain/voice_entry.dart'
    show VoiceProblem;
import 'package:bogner_chess/features/tactics/domain/voice_line.dart';
import 'package:bogner_chess/features/tactics/domain/voice_tactics.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Keys for tests and the simulator tool.
abstract final class VoiceTacticsIds {
  static const String mic = 'voice-tactics-mic';
  static const String undo = 'voice-tactics-undo';
  static const String submit = 'voice-tactics-submit';
  static const String next = 'voice-tactics-next';
  static const String showSolution = 'voice-tactics-solution';
}

/// Tactics by voice: the puzzle stands still on the board, the solver reads
/// the whole line out loud, and it is compared with the solution.
class VoiceTacticsScreen extends ConsumerWidget {
  const VoiceTacticsScreen({required this.query, super.key});

  final VoiceTacticsQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(voiceTacticsProvider(query));
    final controller = ref.read(voiceTacticsProvider(query).notifier);
    final title = switch (state.puzzle?.rating) {
      final rating? => '${l10n.voiceTacticsTitle} · $rating',
      null => l10n.voiceTacticsTitle,
    };
    return AppScaffold(
      title: title,
      body: switch (state.phase) {
        VoiceTacticsPhase.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        VoiceTacticsPhase.empty => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: Text(l10n.voiceTacticsEmpty, textAlign: TextAlign.center),
          ),
        ),
        VoiceTacticsPhase.failed => ErrorRetry(
          message: l10n.voiceTacticsFailed,
          onRetry: () => unawaited(controller.retry()),
        ),
        _ => _Puzzle(state: state, controller: controller),
      },
    );
  }
}

class _Puzzle extends ConsumerWidget {
  const _Puzzle({required this.state, required this.controller});

  final VoiceTacticsState state;
  final VoiceTacticsController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final start = state.start!;
    final solver = start.turn;
    final result = state.phase == VoiceTacticsPhase.result;

    // While reading the board does not move; afterwards it may play the
    // solution.
    var shown = start;
    NormalMove? lastMove = state.opponentMove;
    final step = state.solutionStep;
    if (step != null) {
      for (final move in state.solution.take(step)) {
        shown = shown.play(move);
        lastMove = move;
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Text(
            solver == Side.white
                ? l10n.voiceTacticsWhiteToMove
                : l10n.voiceTacticsBlackToMove,
            style: theme.textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
        ),
        Flexible(
          child: Center(
            heightFactor: 1,
            child: AspectRatio(
              aspectRatio: 1,
              child: BoardView(
                position: shown,
                orientation: solver,
                lastMove: lastMove,
                theme: ref.watch(boardThemeProvider),
                semanticsLabels: boardLabelsOf(l10n),
              ),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: result
                ? _Result(state: state, controller: controller)
                : _Reading(state: state, controller: controller),
          ),
        ),
        if (!result) _Controls(state: state, controller: controller),
      ],
    );
  }
}

/// The line read so far, what is being heard, choices and problems.
class _Reading extends StatelessWidget {
  const _Reading({required this.state, required this.controller});

  final VoiceTacticsState state;
  final VoiceTacticsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (state.phase == VoiceTacticsPhase.judging) {
      return Row(
        children: [
          const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(l10n.voiceTacticsJudging),
        ],
      );
    }
    final start = state.start!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Room for three rows of the line from the start, so nothing below
        // jumps when it wraps; a longer line still grows.
        Stack(
          children: [
            Visibility.maintain(
              visible: false,
              child: Text('\n\n', style: theme.textTheme.titleLarge),
            ),
            if (state.line.isEmpty)
              Text(
                l10n.voiceTacticsLineEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              Text(
                numberedLine(start, [for (final p in state.line) p.san]),
                style: theme.textTheme.titleLarge,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // What was heard keeps its row while it is empty, for the same reason.
        Text(
          state.listening && state.heard.isNotEmpty
              ? l10n.voiceHeard(state.heard)
              : '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (state.choices.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.voiceWhich, style: theme.textTheme.bodySmall),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final choice in state.choices)
                ActionChip(
                  label: Text(choice.san),
                  onPressed: () => controller.append(choice),
                ),
            ],
          ),
        ],
        if (state.problem case final problem?) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _problemText(l10n, problem),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        if (state.micOn) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.voiceTacticsDoneHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  static String _problemText(AppLocalizations l10n, VoiceProblem problem) =>
      switch (problem) {
        VoiceProblem.notUnderstood => l10n.voiceNotUnderstood,
        VoiceProblem.noSpeech => l10n.voiceNoSpeech,
        VoiceProblem.permission => l10n.voicePermission,
        VoiceProblem.unavailable => l10n.voiceUnavailable,
        VoiceProblem.audio => l10n.voiceAudio,
        VoiceProblem.failed => l10n.voiceFailed,
      };
}

/// Microphone, back, check: within reach of the thumb.
class _Controls extends StatelessWidget {
  const _Controls({required this.state, required this.controller});

  final VoiceTacticsState state;
  final VoiceTacticsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reading = state.phase == VoiceTacticsPhase.reading;
    const height = 64.0;
    final square = IconButton.styleFrom(
      fixedSize: const Size(height, height),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
    );
    void toggle() => unawaited(
      controller.toggleMic(Localizations.localeOf(context).languageCode),
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Semantics(
              identifier: VoiceTacticsIds.mic,
              child: state.micOn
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
            Semantics(
              identifier: VoiceTacticsIds.undo,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, height),
                ),
                onPressed: reading && state.line.isNotEmpty
                    ? controller.undo
                    : null,
                icon: const Icon(Icons.undo),
                label: Text(l10n.voiceTacticsUndo),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                identifier: VoiceTacticsIds.submit,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(height),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                  onPressed: reading && state.line.isNotEmpty
                      ? () => unawaited(controller.submit())
                      : null,
                  child: Text(l10n.voiceTacticsSubmit),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How the line went: every move marked, the share and the points, the
/// solution, and the way on.
class _Result extends StatelessWidget {
  const _Result({required this.state, required this.controller});

  final VoiceTacticsState state;
  final VoiceTacticsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final verdict = state.verdict!;
    final start = state.start!;
    final colors = theme.colorScheme;
    final percent = (verdict.score * 100).round();
    final points = state.points;

    var position = start;
    final solutionSans = <String>[];
    for (final move in state.solution) {
      final (after, san) = position.makeSan(move);
      solutionSans.add(san);
      position = after;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              verdict.solved ? Icons.check_circle : Icons.timelapse,
              color: verdict.solved ? colors.primary : colors.tertiary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                verdict.solved
                    ? l10n.voiceTacticsSolved
                    : l10n.voiceTacticsResult(
                        verdict.correct,
                        verdict.total,
                        percent,
                      ),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (points != null)
              Text(
                l10n.voiceTacticsPoints(
                  NumberFormat('+0.00;-0.00', l10n.localeName).format(points),
                ),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: points >= 0 ? colors.primary : colors.error,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (i, ply) in verdict.plies.indexed)
              Chip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(switch (ply.mark) {
                  PlyMark.right => Icons.check,
                  PlyMark.alternative => Icons.check_circle_outline,
                  PlyMark.wrong => Icons.close,
                  PlyMark.unjudged => Icons.more_horiz,
                }, size: 16),
                label: Text(_numbered(start, i, ply.san)),
                backgroundColor: switch (ply.mark) {
                  PlyMark.right ||
                  PlyMark.alternative => colors.primaryContainer,
                  PlyMark.wrong => colors.errorContainer,
                  PlyMark.unjudged => null,
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.voiceTacticsSolution(numberedLine(start, solutionSans)),
          style: theme.textTheme.bodyMedium,
        ),
        if ((state.levelStep, state.level) case (final step?, final level?))
          AdaptiveLevelNote(step: step, level: level),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: Semantics(
                identifier: VoiceTacticsIds.showSolution,
                child: OutlinedButton(
                  onPressed: controller.showSolution,
                  child: Text(l10n.voiceTacticsShowSolution),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                identifier: VoiceTacticsIds.next,
                child: FilledButton(
                  onPressed: controller.next,
                  child: Text(l10n.voiceTacticsNext),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// One move with its number where a number belongs.
  static String _numbered(Position start, int index, String san) {
    final ply = index + (start.turn == Side.white ? 0 : 1);
    final number = start.fullmoves + ply ~/ 2;
    if (ply.isEven) return '$number. $san';
    return index == 0 ? '$number… $san' : san;
  }
}

/// "17. Qxf7+ Kd8 18. Qf8#", or "17… Kd8 18. Qf8#" when Black starts.
String numberedLine(Position start, List<String> sans) {
  final buffer = StringBuffer();
  for (final (i, san) in sans.indexed) {
    if (i > 0) buffer.write(' ');
    final ply = i + (start.turn == Side.white ? 0 : 1);
    final number = start.fullmoves + ply ~/ 2;
    if (ply.isEven) {
      buffer.write('$number. ');
    } else if (i == 0) {
      buffer.write('$number… ');
    }
    buffer.write(san);
  }
  return buffer.toString();
}
