// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/analysis/analysis_parse_result.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/review/domain/review_controller.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/report_sheet.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The thread between a student and a teacher about one shared game: both
/// write, the newest message at the bottom. A message names the move it is
/// about; a tap on it opens the board there. Opened from the board, the
/// move on it ([ply]) goes with the next message.
class GameThreadScreen extends ConsumerStatefulWidget {
  const GameThreadScreen({
    required this.linkId,
    required this.gameId,
    this.ply,
    super.key,
  });

  final String linkId;
  final String gameId;

  /// The position after this ply; null or 0 for the whole game.
  final int? ply;

  @override
  ConsumerState<GameThreadScreen> createState() => _GameThreadScreenState();
}

class _GameThreadScreenState extends ConsumerState<GameThreadScreen> {
  final TextEditingController _text = TextEditingController();
  bool _sending = false;

  /// The move the next message is about; null for the whole game.
  late int? _ply = (widget.ply ?? 0) > 0 ? widget.ply : null;

  SharedGameKey get _key => (linkId: widget.linkId, gameId: widget.gameId);

  @override
  void initState() {
    super.initState();
    // Every load of the thread (open, push, resume, send) reads it.
    ref.listenManual(gameMessagesProvider(_key), (_, next) {
      if (next is AsyncData<List<GameMessage>> && next.value.isNotEmpty) {
        unawaited(
          ref
              .read(teachingControllerProvider)
              .markMessagesRead(_key)
              .catchError((Object _) {}),
        );
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.isEmpty || _sending) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await ref
          .read(teachingControllerProvider)
          .sendMessage(_key, body, ply: _ply);
      _text.clear();
      if (mounted) setState(() => _ply = null);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (error) {
            GameNotShared() => l10n.teachingGameNotShared,
            TeacherRequestRateLimited() => l10n.teachingTooMany,
            ContentNotAllowed() => l10n.contentNotAllowed,
            _ => l10n.teachingMessageFailed,
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final link = ref.watch(teacherLinkByIdProvider(widget.linkId));
    // Ended lessons: both sides read the thread, nobody writes.
    final ended = link?.status == TeacherLinkStatus.ended;
    final messages = ref.watch(gameMessagesProvider(_key));
    final teacher = link?.role == TeacherLinkRole.teacher;
    // The moves' names, from the game's analysis; numbers alone without it.
    final document = switch (ref
        .watch(
          reviewDataProvider(
            ReviewTarget(
              widget.gameId,
              teacherLinkId: teacher ? widget.linkId : null,
            ),
          ),
        )
        .value
        ?.result) {
      AnalysisSupported(:final document) => document,
      _ => null,
    };
    String moveOf(int ply) =>
        document?.nodeAt(ply)?.moveLabel ??
        l10n.teachingMessageMoveFallback(
          (ply + 1) ~/ 2,
          ply.isOdd ? l10n.libraryWhite : l10n.libraryBlack,
        );
    void openMove(int ply) => unawaited(
      context.push(
        teacher
            ? AppRoutes.learnTeachingStudentGameAt(
                widget.linkId,
                widget.gameId,
                ply,
              )
            : AppRoutes.gameReviewAt(widget.gameId, ply),
      ),
    );
    return AppScaffold(
      title: link == null
          ? l10n.teachingMessages
          : l10n.teachingMessagesWith(linkName(context, link)),
      actions: [
        // The student's way from the messages to their game; the teacher
        // comes from the board and goes back to it.
        if (link != null && !teacher)
          Semantics(
            identifier: TeachingIds.threadGame,
            child: IconButton(
              tooltip: l10n.teachingThreadOpenGame,
              icon: const Icon(CupertinoIcons.square_grid_2x2),
              onPressed: () =>
                  unawaited(context.push(AppRoutes.game(widget.gameId))),
            ),
          ),
      ],
      body: Column(
        children: [
          Expanded(
            child: switch (messages) {
              // The value first: a reload after a push keeps the list.
              AsyncValue(value: final list?) when list.isEmpty => Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  child: Text(
                    l10n.teachingMessagesEmpty,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              AsyncValue(value: final list?) => RefreshIndicator(
                onRefresh: () => ref.refresh(gameMessagesProvider(_key).future),
                child: ListView.builder(
                  // The newest at the bottom, where the field is.
                  reverse: true,
                  padding: const EdgeInsets.all(AppSpacing.page),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final message = list[list.length - 1 - index];
                    final ply = message.ply;
                    final author = message.author;
                    return _Bubble(
                      message: message,
                      move: ply == null || ply == 0 ? null : moveOf(ply),
                      onMove: ply == null || ply == 0
                          ? null
                          : () => openMove(ply),
                      onReport: message.mine || author == null
                          ? null
                          : () => unawaited(
                              showReportSheet(
                                context,
                                author,
                                gameMessageId: message.id,
                              ),
                            ),
                    );
                  },
                ),
              ),
              AsyncError() => ErrorRetry(
                message: l10n.teachingLoadFailed,
                onRetry: () => ref.invalidate(gameMessagesProvider(_key)),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
          if (ended)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Semantics(
                  identifier: TeachingIds.endedReadOnly,
                  child: Text(
                    l10n.teachingEndedNoChanges,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )
          else
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_ply case final ply?)
                      Semantics(
                        identifier: TeachingIds.messageMove,
                        child: InputChip(
                          avatar: const Icon(CupertinoIcons.location, size: 16),
                          label: Text(l10n.teachingMessageAbout(moveOf(ply))),
                          onDeleted: () => setState(() => _ply = null),
                          deleteButtonTooltipMessage:
                              l10n.teachingMessageWholeGame,
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            identifier: TeachingIds.messageField,
                            child: TextField(
                              controller: _text,
                              minLines: 1,
                              maxLines: 5,
                              maxLength: 2000,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: l10n.teachingMessageHint,
                                counterText: '',
                              ),
                              onSubmitted: (_) => unawaited(_send()),
                            ),
                          ),
                        ),
                        Semantics(
                          identifier: TeachingIds.sendMessage,
                          child: IconButton(
                            tooltip: l10n.teachingMessageSend,
                            onPressed: _sending
                                ? null
                                : () => unawaited(_send()),
                            icon: const Icon(CupertinoIcons.paperplane_fill),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, this.move, this.onMove, this.onReport});

  final GameMessage message;

  /// Reports the message; null on the user's own ones. Also on a long press.
  final VoidCallback? onReport;

  /// The move it is about, e.g. "12. Nf3"; null for the whole game.
  final String? move;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mine = message.mine;
    final details = [
      if (!mine) message.author?.displayName ?? l10n.teachingProfileGone,
      DateFormat.MMMd(l10n.localeName)
          .add_Hm()
          .format(message.createdAt.toLocal()),
    ].join(' · ');
    final bubble = _bubble(context, details);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        // The other person's picture beside what they wrote.
        child: switch (message.author) {
          final author? when !mine => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  right: AppSpacing.sm,
                  bottom: AppSpacing.xs,
                ),
                child: ExcludeSemantics(
                  child: PlayerAvatar(player: author, radius: 14),
                ),
              ),
              Flexible(child: bubble),
            ],
          ),
          _ => bubble,
        },
      ),
    );
  }

  Widget _bubble(BuildContext context, String details) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final mine = message.mine;
    final scheme = theme.colorScheme;
    return GestureDetector(
      onLongPress: onReport,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: mine
              ? scheme.primaryContainer
              : AppColors.of(context).groupCard,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (move case final move?) ...[
              Semantics(
                identifier: TeachingIds.messageMoveOf(message.id),
                button: true,
                child: InkWell(
                  onTap: onMove,
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.location,
                          size: 14,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.teachingMessageAbout(move),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: scheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(message.body, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    details,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (onReport case final report?) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Semantics(
                    identifier: TeachingIds.reportMessage(message.id),
                    button: true,
                    label: l10n.teachingReport,
                    child: InkWell(
                      onTap: report,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          CupertinoIcons.flag,
                          size: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
