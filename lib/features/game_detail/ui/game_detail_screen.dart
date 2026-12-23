// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:math' as math;

import 'package:bogner_chess/core/analytics/analytics.dart';
import 'package:bogner_chess/core/api/models/game_models.dart'
    show TeacherCommentsState;
import 'package:bogner_chess/core/chess/board_thumbnail.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/push/push_platform.dart';
import 'package:bogner_chess/core/push/push_service.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/analysis_status/domain/workflow_tracker_providers.dart';
import 'package:bogner_chess/features/library/domain/games_repository.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/features/usage/usage.dart';
import 'package:bogner_chess/router.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/final_position.dart';
import '../domain/game_detail_controller.dart';
import 'analysis_request_flow.dart';
import 'game_detail_ids.dart';
import 'game_texts.dart';

/// One game of the library (`/games/:id`): who played, how it ended, the
/// final position, and the way to its analysis (AN-1, LIM-2). The app bar
/// copies the game as PGN and opens the form for its details.
class GameDetailScreen extends ConsumerWidget {
  const GameDetailScreen({required this.gameId, super.key});

  final String gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(gameDetailControllerProvider(gameId));
    final game = state.game;

    final pgn = game is GameDetail ? game.pgn : null;

    return AppScaffold(
      title: l10n.libraryGameTitle,
      actions: [
        if (game != null) ...[
          ShareWithTeacherButton(gameId: gameId),
          Identified(
            GameDetailIds.copyPgn,
            child: IconButton(
              tooltip: l10n.gameDetailCopyPgn,
              onPressed: pgn == null ? null : () => _copyPgn(context, pgn),
              icon: const Icon(Icons.ios_share),
            ),
          ),
          Identified(
            GameDetailIds.edit,
            child: IconButton(
              tooltip: l10n.gameDetailEdit,
              onPressed: state.busy
                  ? null
                  : () => context.push(
                      AppRoutes.gameEdit(gameId),
                      extra: EditGameRequest(
                        initial: game.metadata,
                        colorLocked:
                            (game.workflow?.anyActive ?? false) ||
                            state.requesting,
                        analysed: game.hasAnalysis || game.workflow != null,
                      ),
                    ),
              icon: const Icon(Icons.edit_outlined),
            ),
          ),
          Identified(
            GameDetailIds.delete,
            child: IconButton(
              tooltip: l10n.gameDetailDelete,
              onPressed: state.busy ? null : () => _delete(context, ref),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        ],
      ],
      body: switch ((game, state)) {
        (null, GameDetailState(notFound: true)) => EmptyState(
          icon: Icons.search_off,
          title: l10n.gameDetailNotFoundTitle,
          message: l10n.gameDetailNotFoundMessage,
        ),
        (null, GameDetailState(loadError: final _?)) => ErrorRetry(
          onRetry: ref
              .read(gameDetailControllerProvider(gameId).notifier)
              .reload,
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (final game?, _) => _Body(gameId: gameId, game: game, state: state),
      },
    );
  }

  Future<void> _copyPgn(BuildContext context, String pgn) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.l10n.gameDetailPgnCopied;
    await Clipboard.setData(ClipboardData(text: pgn));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copied)));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.libraryDeleteTitle,
      message: l10n.libraryDeleteMessage,
      cancel: l10n.libraryDeleteCancel,
      confirm: l10n.libraryDeleteConfirm,
      destructive: true,
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await ref
        .read(gameDetailControllerProvider(gameId).notifier)
        .delete();
    messenger.hideCurrentSnackBar();
    switch (outcome) {
      case GameDeleted():
        messenger.showSnackBar(SnackBar(content: Text(l10n.libraryDeleted)));
        if (context.mounted) {
          context.canPop() ? context.pop() : context.go(AppRoutes.games);
        }
      case DeleteGameFailed():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.libraryDeleteFailed)),
        );
    }
  }
}

/// The Save button of the edit form ([EditGameRequest]): stores the details
/// and goes back to the game, or stays on the form with a message. A new
/// colour on an analysed game deletes the analysis, so it asks first.
Future<void> saveEditedGame(
  BuildContext context,
  WidgetRef ref,
  String gameId,
  EditGameRequest request,
  GameMetadata metadata,
) async {
  final l10n = context.l10n;
  if (request.analysed && metadata.playerColor != request.initial.playerColor) {
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.gameDetailColorChangeTitle,
      message: l10n.gameDetailColorChangeMessage,
      cancel: l10n.libraryDeleteCancel,
      confirm: l10n.gameDetailColorChangeConfirm,
      destructive: true,
      confirmKey: const ValueKey(GameDetailIds.colorChangeConfirm),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
  }
  final messenger = ScaffoldMessenger.of(context);
  final outcome = await ref
      .read(gameDetailControllerProvider(gameId).notifier)
      .updateMetadata(metadata);
  messenger.hideCurrentSnackBar();
  switch (outcome) {
    case GameUpdated():
      messenger.showSnackBar(SnackBar(content: Text(l10n.gameDetailEditSaved)));
      if (context.mounted) {
        context.pop();
      }
    case UpdateGameColorLocked():
      messenger.showSnackBar(SnackBar(content: Text(l10n.metadataColorLocked)));
    case UpdateGameFailed():
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.gameDetailEditFailed)),
      );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.gameId, required this.game, required this.state});

  final String gameId;
  final GameSummary game;
  final GameDetailState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(trackedWorkflowsProvider)[gameId];
    final fen = state.finalFen;

    final detail = game is GameDetail ? game as GameDetail : null;

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          ref.read(gameDetailControllerProvider(gameId).notifier).reload(),
          ref.read(workflowTrackerProvider).refreshNow(),
        ]);
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          _Scoreboard(game: game, accuracy: game.accuracy),
          const SizedBox(height: AppSpacing.sm),
          _Facts(game: game, plyCount: state.plyCount),
          if (game.teacherComments != TeacherCommentsState.none) ...[
            const SizedBox(height: AppSpacing.md),
            TeacherCommentsBanners(gameId: gameId),
          ],
          if (fen != null) ...[
            const SizedBox(height: AppSpacing.md),
            _PositionAndOpening(
              fen: fen,
              playerColor: game.playerColor,
              opening: detail?.opening,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _AnalysisCard(
            gameId: gameId,
            pgn: detail?.pgn,
            playerColor: game.playerColor,
            hasAnalysis: game.hasAnalysis,
            workflow: workflow,
            // What the cached row remembers, so that a cold open of a game
            // with a stored analysis shows "Open analysis" rather than the
            // "Analyse" button.
            summary: game.workflow,
            requesting: state.requesting,
          ),
        ],
      ),
    );
  }
}

/// Both players with rating and accuracy, and the result.
class _Scoreboard extends StatelessWidget {
  const _Scoreboard({required this.game, required this.accuracy});

  final GameSummary game;

  /// Null until the engine analysis is done.
  final GameAccuracy? accuracy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final result = resultLine(l10n, game.result, game.playerColor);
    final accuracy = this.accuracy;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (accuracy != null)
              Text(
                l10n.gameDetailAccuracy,
                textAlign: TextAlign.end,
                style: theme.textTheme.labelSmall?.copyWith(color: muted),
              ),
            for (final color in PlayerColor.values)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: _PlayerLine(
                  isWhite: color == PlayerColor.white,
                  name: color == PlayerColor.white
                      ? game.whiteName ?? l10n.libraryWhite
                      : game.blackName ?? l10n.libraryBlack,
                  rating: color == PlayerColor.white
                      ? game.whiteRating
                      : game.blackRating,
                  isUser: game.playerColor == color,
                  accuracy: accuracy?.of(color),
                ),
              ),
            if (result != null) ...[
              const Divider(height: AppSpacing.lg),
              Text(result, style: theme.textTheme.titleMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlayerLine extends StatelessWidget {
  const _PlayerLine({
    required this.isWhite,
    required this.name,
    required this.rating,
    required this.isUser,
    required this.accuracy,
  });

  final bool isWhite;
  final String name;
  final int? rating;
  final bool isUser;
  final double? accuracy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    final accuracy = this.accuracy;
    final percent = accuracy == null
        ? null
        : NumberFormat.percentPattern(l10n.localeName).format(accuracy / 100);
    final weight = isUser ? FontWeight.w600 : FontWeight.w400;
    return Semantics(
      container: true,
      label:
          '${isWhite ? l10n.libraryWhite : l10n.libraryBlack}: $name'
          '${rating == null ? '' : ', $rating'}'
          '${percent == null ? '' : ', ${l10n.gameDetailAccuracy} $percent'}',
      child: ExcludeSemantics(
        child: Row(
          children: [
            // A disc with an outline reads in both themes (see WP-21).
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isWhite ? Colors.white : Colors.black,
                border: Border.all(color: theme.colorScheme.outline),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: weight,
                      ),
                    ),
                  ),
                  if (rating != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '$rating',
                      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                    ),
                  ],
                ],
              ),
            ),
            if (percent != null)
              Text(
                percent,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: weight,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Date, time control, length, event and the engine's count, side by side.
class _Facts extends StatelessWidget {
  const _Facts({required this.game, required this.plyCount});

  final GameSummary game;
  final int? plyCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final plies = plyCount;
    final review = game.engineReview;
    final facts = <(IconData, String, Color?)>[
      // The exact time for games from Chess.com and Lichess, else the date.
      if (game.playedAt case final at?)
        (Icons.event_outlined, formatGameTime(l10n, at), null)
      else if (game.playedDate case final date?)
        (Icons.event_outlined, formatGameDate(l10n, date), null),
      if (game.timeControl case final control?)
        (Icons.timer_outlined, timeControlText(l10n, control), null),
      if (plies != null && plies > 0)
        (
          Icons.format_list_numbered,
          l10n.gameDetailMoves((plies + 1) ~/ 2),
          null,
        ),
      if (review != null) ...[
        (
          Icons.error_outline,
          l10n.gameDetailMistakes(review.mistakes),
          review.mistakes > 0 ? AppColors.of(context).warning : null,
        ),
        if (review.blunders > 0)
          (
            Icons.dangerous_outlined,
            l10n.gameDetailBlunders(review.blunders),
            theme.colorScheme.error,
          ),
      ],
      if (game.eventName case final event?)
        (Icons.emoji_events_outlined, event, null),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (icon, text, color) in facts)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: color ?? theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: color ?? theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// The final position, small, with the opening beside it.
class _PositionAndOpening extends StatelessWidget {
  const _PositionAndOpening({
    required this.fen,
    required this.playerColor,
    required this.opening,
  });

  final String fen;
  final PlayerColor playerColor;
  final GameOpeningInfo? opening;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final opening = this.opening;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth * 0.45, 180.0);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BoardThumbnail(
                  fen: fen,
                  size: size,
                  orientation: playerColor == PlayerColor.black
                      ? Side.black
                      : Side.white,
                  semanticLabel: l10n.gameDetailFinalPosition,
                ),
                const SizedBox(height: AppSpacing.xs),
                ExcludeSemantics(
                  child: Text(
                    l10n.gameDetailFinalPosition,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: opening == null
                  ? Text(
                      l10n.gameDetailOpeningLater,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    )
                  : _Opening(opening: opening, playerColor: playerColor),
            ),
          ],
        );
      },
    );
  }
}

class _Opening extends StatelessWidget {
  const _Opening({required this.opening, required this.playerColor});

  final GameOpeningInfo opening;
  final PlayerColor playerColor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final name = opening.name;
    final colon = name.indexOf(':');
    final family = colon < 0 ? name : name.substring(0, colon).trim();
    final variation = colon < 0 ? null : name.substring(colon + 1).trim();
    final book = [
      ?opening.eco,
      l10n.gameDetailBookMoves((opening.theoryPlies + 1) ~/ 2),
    ].join(' · ');
    final left = switch (opening.leftTheoryBy) {
      null => l10n.gameDetailStayedInBook,
      final by when by == playerColor => l10n.gameDetailLeftBookYou,
      _ => l10n.gameDetailLeftBookOpponent,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.gameDetailOpening,
          style: theme.textTheme.labelMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: 2),
        Text(family, style: AppText.serif(context, 20)),
        if (variation != null)
          Text(variation, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        Text(book, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
        Text(left, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
      ],
    );
  }
}

/// Where the analysis of one game stands, and the one thing to do next.
///
/// Five states and no more, because the user is not supposed to know that
/// there are steps: nothing yet, running, ready, out of date, failed. The live
/// workflow comes from the tracker while it is watching the game; [summary] is
/// what the library row remembered from an earlier session, so a cold open
/// shows "Open analysis" rather than the button. Without either there is only
/// [hasAnalysis], which says whether a coach document exists.
class _AnalysisCard extends ConsumerWidget {
  const _AnalysisCard({
    required this.gameId,
    required this.pgn,
    required this.playerColor,
    required this.hasAnalysis,
    required this.workflow,
    required this.summary,
    required this.requesting,
  });

  final String gameId;

  /// The game, for the board on the phone; null until it has loaded.
  final String? pgn;
  final PlayerColor playerColor;

  /// What the server says about a stored coach document. The only thing left
  /// to go on when neither the tracker nor the library row knows the pipeline.
  final bool hasAnalysis;
  final AnalysisWorkflow? workflow;
  final GameWorkflowSummary? summary;
  final bool requesting;

  /// The state of every stage, from the best source there is.
  AnalysisStageState _stateOf(AnalysisStage stage) =>
      workflow?.stateOf(stage) ??
      summary?.stateOf(stage) ??
      AnalysisStageState.notRun;

  bool get _known => workflow != null || summary != null;

  /// The one state of the analysis: the server's own word while anybody knows
  /// it, else what a stored coach document implies.
  AnalysisWorkflowState get _state {
    final state = workflow?.workflowState ?? summary?.workflowState;
    if (state != null) {
      return state;
    }
    return hasAnalysis
        ? AnalysisWorkflowState.ready
        : AnalysisWorkflowState.idle;
  }

  bool get _coachReady =>
      _stateOf(AnalysisStage.coaching) == AnalysisStageState.ready ||
      (!_known && hasAnalysis);

  /// Something is stored that the review screen can already show, so the
  /// review can be opened while the rest is still being worked out.
  bool get _readable =>
      _coachReady ||
      AnalysisStage.engineStages.any(
        (s) => _stateOf(s) == AnalysisStageState.ready,
      );

  /// Why there is no coach text, when the server said so.
  AnalysisTargetReason? get _targetReason =>
      workflow?.targetReason ?? summary?.targetReason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final controller = ref.read(gameDetailControllerProvider(gameId).notifier);

    // Do not gate this on the cached usage numbers, however tempting: only
    // the server knows the quota, and the server is what counts the pressure
    // on it. Its mutation writes the `analysis_limit_hit` event (once per
    // person per day, inside the quota lock) when it decides not to ask the
    // coach, because the client-side event proved unreliable. An app that
    // stops asking at the limit makes that metric read zero, which looks
    // exactly like a product nobody bumps into. `UsageSummary` warns before
    // the tap; afterwards `targetReason` says what happened (LIM-2).
    void analyse() => unawaited(runAnalyse(context, controller));

    final List<Widget> children;
    switch (_state) {
      case AnalysisWorkflowState.stale:
        children = [
          _CardTitle(
            icon: Icons.history,
            color: colors.warning,
            text: l10n.gameDetailStaleTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.gameDetailStaleMessage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Identified(
            GameDetailIds.reanalyse,
            child: FilledButton.icon(
              onPressed: requesting ? null : analyse,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.gameDetailReanalyse),
            ),
          ),
        ];
      case AnalysisWorkflowState.failed:
        children = [
          _CardTitle(
            icon: Icons.error_outline,
            color: theme.colorScheme.error,
            text: l10n.gameDetailFailedTitle,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.gameDetailFailedMessage, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Identified(
            GameDetailIds.retryAnalysis,
            child: FilledButton.icon(
              onPressed: requesting ? null : analyse,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.gameDetailTryAgain),
            ),
          ),
        ];
      case AnalysisWorkflowState.analysing:
        children = [
          _CardTitle(
            icon: Icons.hourglass_top,
            text: l10n.gameDetailRunningTitle,
          ),
          const SizedBox(height: AppSpacing.md),
          _Progress(value: workflow?.progress, phase: _phaseText(l10n)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            // A notification is promised only to somebody who allowed them.
            ref.watch(pushPermissionStatusProvider).value ==
                    PushPermissionStatus.authorized
                ? l10n.gameDetailLeaveHint
                : l10n.gameDetailLeaveHintNoPush,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ];
      case AnalysisWorkflowState.ready:
        children = [
          _CardTitle(
            icon: Icons.check_circle_outline,
            color: colors.success,
            text: l10n.gameDetailReadyMessage,
          ),
          if (_targetReason case final reason? when !_coachReady) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.gameDetailNoCoach(targetReasonText(l10n, reason)),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            const UsageSummary(textAlign: TextAlign.start),
          ] else if (!_coachReady) ...[
            // The engine's result without the coach: what the server's
            // background analysis of an account leaves behind.
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.gameDetailCoachOnDemand,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            const UsageSummary(textAlign: TextAlign.start),
          ],
          // The coach on demand: the engine's work is stored, so only the
          // coach runs. Not when the quota is what stopped it.
          if (!_coachReady &&
              _targetReason != AnalysisTargetReason.limitReached) ...[
            const SizedBox(height: AppSpacing.md),
            Identified(
              GameDetailIds.askCoach,
              child: FilledButton.icon(
                onPressed: requesting ? null : analyse,
                icon: requesting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_outlined),
                label: Text(l10n.gameDetailAskCoach),
              ),
            ),
          ],
          if (_coachReady && _isUnlimited(ref)) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: Identified(
                GameDetailIds.rerunCoach,
                child: TextButton.icon(
                  onPressed: requesting
                      ? null
                      : () => unawaited(runRerunCoach(context, controller)),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.gameDetailRerunCoach),
                ),
              ),
            ),
          ],
        ];
      case AnalysisWorkflowState.idle:
      case AnalysisWorkflowState.unknown:
        children = [
          Text(l10n.gameDetailAnalyseIntro, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          const UsageSummary(textAlign: TextAlign.start),
          const SizedBox(height: AppSpacing.md),
          Identified(
            GameDetailIds.analyse,
            child: FilledButton.icon(
              onPressed: requesting ? null : analyse,
              icon: requesting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome_outlined),
              label: Text(l10n.gameDetailAnalyse),
            ),
          ),
        ];
    }

    return Semantics(
      identifier: GameDetailIds.workflowCard,
      container: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...children,
              // Shown next to the progress bar as well: the engine result is
              // in the cache long before the coach has written, and reading it
              // is the whole point of opening early.
              if (_readable) ...[
                const SizedBox(height: AppSpacing.md),
                Identified(
                  GameDetailIds.openAnalysis,
                  child: FilledButton.icon(
                    onPressed: () {
                      ref.read(analyticsProvider).track(
                        AnalyticsEvents.analysisReadyOpened,
                        {'source': 'game_detail'},
                      );
                      unawaited(context.push(AppRoutes.gameReview(gameId)));
                    },
                    icon: const Icon(Icons.school_outlined),
                    label: Text(l10n.gameDetailOpenAnalysis),
                  ),
                ),
              ],
              // Without the server: the game on the analysis board, the
              // phone's engine on every move. Always free.
              if (!_readable && pgn != null)
                if (gameLineOf(pgn!) case final line?) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Identified(
                    GameDetailIds.analyseOnDevice,
                    child: OutlinedButton.icon(
                      onPressed: () => unawaited(
                        context.push(
                          AppRoutes.analysisOfGame(
                            line.fen,
                            playerColor == PlayerColor.black
                                ? Side.black
                                : Side.white,
                            line.movesUci,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.phone_iphone),
                      label: Text(l10n.gameDetailAnalyseOnDevice),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.gameDetailAnalyseOnDeviceHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }

  bool _isUnlimited(WidgetRef ref) =>
      ref.watch(usageProvider).value?.policy == UsagePolicy.unlimited;

  /// What the app says it is doing. Named after what the user gets, not after
  /// the stage that is running.
  String _phaseText(AppLocalizations l10n) =>
      switch (_runningStage ?? _nextStage) {
        AnalysisStage.deepEvaluation => l10n.gameDetailPhaseCritical,
        AnalysisStage.coaching => l10n.gameDetailPhaseCoach,
        // Stages 1 and 2, and a stage this build does not know.
        _ => l10n.gameDetailPhaseReading,
      };

  /// Between two stages nothing is running: the stage that comes next says
  /// what the app is at. Without this the card read "Reading your game" for
  /// as long as the next stage waited, with the first results long there.
  AnalysisStage? get _nextStage {
    for (final stage in AnalysisStage.pipeline) {
      if (_stateOf(stage) != AnalysisStageState.ready) return stage;
    }
    return null;
  }

  AnalysisStage? get _runningStage {
    for (final stage in AnalysisStage.pipeline) {
      if (_stateOf(stage).isActive) return stage;
    }
    return null;
  }
}

/// How far the analysis has come, with one line saying what is happening.
///
/// Determinate whenever the server reports a number; a server that does not
/// say gets the indeterminate bar, which at least says something is moving.
class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.phase});

  final double? value;
  final String phase;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      identifier: GameDetailIds.progress,
      container: true,
      label: phase,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: value),
            const SizedBox(height: AppSpacing.sm),
            Text(
              phase,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: color ?? theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: theme.textTheme.titleMedium)),
      ],
    );
  }
}
