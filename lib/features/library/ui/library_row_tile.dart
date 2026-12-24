// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/game_models.dart'
    show TeacherCommentsState;
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/accuracy_chip.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/library_models.dart';

/// One row of the library: "White – Black", result, date and event, and the
/// status badge. The list has no final position to draw (the server's list
/// carries no moves), so the leading tile shows the result instead, tinted
/// by how it went for the user.
class LibraryRowTile extends StatelessWidget {
  const LibraryRowTile({
    required this.row,
    required this.identifier,
    required this.onTap,
    this.extra,
    super.key,
  });

  final LibraryRow row;
  final String identifier;
  final VoidCallback onTap;

  /// One more label after the status, e.g. the messages about the game.
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final players = l10n.libraryPlayersVs(
      row.whiteName ?? l10n.libraryWhite,
      row.blackName ?? l10n.libraryBlack,
    );
    final details = [
      if (row.playedDate case final date?)
        DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime())
      else
        l10n.libraryDateUnknown,
      ?row.eventName,
    ].join(' · ');

    return MergeSemantics(
      child: Semantics(
        identifier: identifier,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ResultTile(row: row),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              players,
                              style: theme.textTheme.titleMedium,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (row.hasCoachComments) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Icon(
                              CupertinoIcons.sparkles,
                              size: 20,
                              color: theme.colorScheme.primary,
                              semanticLabel: l10n.libraryCoachComments,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs + 2),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (_outcomeOf(row) case final outcome?)
                            _OutcomeLabel(outcome: outcome),
                          if (row.isBot) const _BotTag(),
                          if (row case LibraryGameRow(:final game)
                              when game.teacherComments !=
                                  TeacherCommentsState.none)
                            _CommentedTag(
                              unread:
                                  game.teacherComments ==
                                  TeacherCommentsState.unread,
                            ),
                          LibraryStatusBadge(
                            status: row.status,
                            mistakes: row.mistakes,
                          ),
                          if (row.accuracy case final accuracy?) ...[
                            AccuracyChip(white: true, accuracy: accuracy.white),
                            AccuracyChip(
                              white: false,
                              accuracy: accuracy.black,
                            ),
                          ],
                          ?extra,
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// How the game went for the user, or null when it is unknown: no result,
/// or the user's colour is not known.
String? _outcomeOf(LibraryRow row) {
  final playerColor = switch (row) {
    LibraryGameRow(:final game) => game.playerColor,
    LibraryDraftRow(:final metadata) => metadata.playerColor,
  };
  if (playerColor == null) return null;
  return switch (row.result) {
    GameResult.draw => 'draw',
    GameResult.whiteWins => playerColor == PlayerColor.white ? 'win' : 'loss',
    GameResult.blackWins => playerColor == PlayerColor.black ? 'win' : 'loss',
    GameResult.unknown => null,
  };
}

/// Marks a game played against a bot in the app.
class _BotTag extends StatelessWidget {
  const _BotTag();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.smart_toy_outlined,
            size: 14,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 3),
          Text(
            context.l10n.libraryBotGame,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Kommentiert" on a game a teacher commented (TEACH-23); filled while
/// the latest comments are unread.
class _CommentedTag extends StatelessWidget {
  const _CommentedTag({required this.unread});

  final bool unread;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ink = unread ? scheme.onPrimary : scheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: unread ? scheme.primary : scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(CupertinoIcons.text_bubble_fill, size: 13, color: ink),
          const SizedBox(width: 3),
          Text(
            unread ? l10n.teachingCommentedNew : l10n.teachingCommented,
            style: theme.textTheme.labelMedium?.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}

/// "Won", "Lost" or "Draw" in the colour of the result tile.
class _OutcomeLabel extends StatelessWidget {
  const _OutcomeLabel({required this.outcome});

  /// `win`, `loss` or `draw`.
  final String outcome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final color = switch (outcome) {
      'win' => colors.success,
      'loss' => theme.colorScheme.error,
      _ => theme.colorScheme.onSurfaceVariant,
    };
    return Text(
      context.l10n.chessComOutcome(outcome),
      style: theme.textTheme.labelMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.row});

  final LibraryRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final l10n = context.l10n;

    final playerColor = switch (row) {
      LibraryGameRow(:final game) => game.playerColor,
      LibraryDraftRow(:final metadata) => metadata.playerColor,
    };
    final won = switch (row.result) {
      GameResult.whiteWins => playerColor == PlayerColor.white,
      GameResult.blackWins => playerColor == PlayerColor.black,
      _ => null,
    };
    final decided =
        row.result == GameResult.whiteWins ||
        row.result == GameResult.blackWins;
    final (background, foreground) = switch ((decided, won)) {
      (true, true) => (colors.success, colors.onSuccess),
      (true, false) => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    final (token, spoken) = switch (row.result) {
      GameResult.whiteWins => ('1–0', l10n.metadataResultWhiteWinsA11y),
      GameResult.blackWins => ('0–1', l10n.metadataResultBlackWinsA11y),
      GameResult.draw => ('½–½', l10n.metadataResultDrawA11y),
      GameResult.unknown => ('*', l10n.metadataResultUnknown),
    };
    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Text(
              token,
              // The tile has a fixed size; the text must not grow out of it.
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.titleSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The small pill that says where a game is on its way to an analysis.
class LibraryStatusBadge extends StatelessWidget {
  const LibraryStatusBadge({required this.status, this.mistakes, super.key});

  final LibraryStatus status;

  /// When the engine's findings are known, a finished analysis says how many
  /// mistakes the user made instead of only "ready".
  final int? mistakes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final ready =
        status == LibraryStatus.engineReady ||
        status == LibraryStatus.analysisReady;
    final (IconData icon, String label, Color color) = switch (status) {
      _ when ready && mistakes == 0 => (
        Icons.check_circle_outline,
        l10n.libraryStatusMistakes(0),
        colors.success,
      ),
      _ when ready && mistakes != null => (
        Icons.check_circle_outline,
        l10n.libraryStatusMistakes(mistakes!),
        colors.warning,
      ),
      LibraryStatus.draft => (
        Icons.edit_outlined,
        l10n.libraryStatusDraft,
        scheme.onSurfaceVariant,
      ),
      LibraryStatus.waitingToUpload => (
        Icons.cloud_upload_outlined,
        l10n.libraryStatusWaiting,
        colors.warning,
      ),
      LibraryStatus.uploadFailed => (
        Icons.cloud_off_outlined,
        l10n.libraryStatusUploadFailed,
        scheme.error,
      ),
      LibraryStatus.analysing => (
        Icons.hourglass_top,
        l10n.libraryStatusAnalysing,
        scheme.primary,
      ),
      // Deliberately the same words and icon as `analysisReady`: there is
      // something to read. The coach icon of the row says whether the coach
      // has written.
      LibraryStatus.engineReady => (
        Icons.check_circle_outline,
        l10n.libraryStatusReady,
        colors.success,
      ),
      LibraryStatus.analysisReady => (
        Icons.check_circle_outline,
        l10n.libraryStatusReady,
        colors.success,
      ),
      LibraryStatus.analysisFailed => (
        Icons.error_outline,
        l10n.libraryStatusFailed,
        scheme.error,
      ),
      LibraryStatus.notAnalysed => (
        Icons.radio_button_unchecked,
        l10n.libraryStatusNotAnalysed,
        scheme.onSurfaceVariant,
      ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
