// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/chess/move_tree.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/move_tree_editor.dart';
import 'package:bogner_chess/features/teaching/domain/game_messages.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/coach_inbox_card.dart';
import 'package:bogner_chess/features/teaching/ui/report_sheet.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A teacher's published comments on one of the user's games, read-only on
/// the board: the game as the main line, the teacher's comments and
/// variations around it.
class TeacherCommentsScreen extends ConsumerWidget {
  const TeacherCommentsScreen({
    required this.gameId,
    required this.annotationId,
    super.key,
  });

  final String gameId;
  final String annotationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final all = ref.watch(gameAnnotationsProvider(gameId));
    // Without an id (a push names only the game) the first one.
    final annotation = all.value?.annotations
        .where((a) => annotationId.isEmpty || a.id == annotationId)
        .firstOrNull;
    final teacher = annotation?.teacher?.displayName;
    return AppScaffold(
      title: teacher == null
          ? l10n.teachingTeacherCommentsTitle
          : l10n.teachingTeacherComments(teacher),
      // The value first: a reload after a push keeps the viewer and its
      // position instead of a spinner.
      body: switch ((all, annotation)) {
        (AsyncValue(value: final found?), final annotation?) => CoachItemSeen(
          key: ValueKey(annotation.id),
          annotationId: annotation.id,
          gameId: gameId,
          child: _Viewer(
            annotation: annotation,
            startingFen: found.startingFen,
            orientation: found.playerColor == PlayerColor.black
                ? Side.black
                : Side.white,
          ),
        ),
        (AsyncValue(hasValue: true), null) => Center(
          child: Text(l10n.teachingTeacherCommentsGone),
        ),
        (AsyncError(), _) => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(gameAnnotationsProvider(gameId)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.annotation,
    required this.startingFen,
    required this.orientation,
  });

  final GameAnnotation annotation;
  final String? startingFen;
  final Side orientation;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final MoveTreeEditorController _controller = MoveTreeEditorController(
    MoveTree.parse(widget.annotation.pgn, startFen: widget.startingFen),
  );

  @override
  void initState() {
    super.initState();
    // Open at the first comment on a move; a comment on the whole game shows
    // at the start anyway.
    if (_controller.tree.comment.trim().isEmpty) {
      final first = _controller.tree.commented.firstOrNull;
      if (first != null) _controller.goTo(first);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final annotation = widget.annotation;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      children: [
        if (annotation.teacher case final teacher?) ...[
          Row(
            children: [
              PlayerAvatar(player: teacher, radius: 16),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  teacher.displayName,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Offensive comments are reported where they are read
              // (App Review 1.2); the report is about the teacher.
              Semantics(
                identifier: TeachingIds.reportComments,
                child: TextButton.icon(
                  onPressed: () => unawaited(showReportSheet(context, teacher)),
                  icon: const Icon(CupertinoIcons.flag, size: 18),
                  label: Text(l10n.teachingReport),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (annotation.updated) ...[
          Text(
            l10n.teachingTeacherCommentsUpdated,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        MoveTreeEditor(
          controller: _controller,
          orientation: widget.orientation,
          editable: false,
          showNote: false,
          variationLabel: l10n.teachingSuggestionFrom(
            annotation.teacher?.displayName ?? l10n.teachingProfileGone,
          ),
          below: (_) => _CommentNavigator(controller: _controller),
        ),
        if (kGameMessagesEnabled) ...[
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () => unawaited(
              context.push(
                AppRoutes.learnTeachingThreadOf(
                  annotation.linkId,
                  annotation.gameId,
                ),
              ),
            ),
            icon: const Icon(CupertinoIcons.chat_bubble_2),
            label: Text(l10n.teachingMessages),
          ),
        ],
      ],
    );
  }
}

/// The comments as cards under the board (TEACH-23): the one at the board's
/// move highlighted with previous and next, then all of them; a tap on one
/// takes the board there.
class _CommentNavigator extends StatelessWidget {
  const _CommentNavigator({required this.controller});

  final MoveTreeEditorController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tree = controller.tree;
    final current = controller.current;
    // A comment on the whole game is the first entry, at the start (null).
    final gameNote = tree.comment.trim();
    final entries = <MoveNode?>[
      if (gameNote.isNotEmpty) null,
      ...tree.commented,
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    final at = entries.indexWhere((node) => identical(node, current));
    final here = at >= 0;
    // The next comment after the board's move, also from a move without one.
    final order = _order(tree);
    final position = current == null ? -1 : order.indexOf(current);
    final next = here
        ? (at + 1 < entries.length ? at + 1 : null)
        : entries.indexWhere(
            (node) => node != null && order.indexOf(node) > position,
          );
    final nextIndex = next == null || next < 0 ? null : next;
    String noteOf(MoveNode? node) =>
        node == null ? gameNote : context.displaySanInText(node.note);
    String labelOf(MoveNode? node) => node == null
        ? l10n.teachingGameComment
        : '${node.moveNumberLabel} ${context.displaySan(node.san)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.sm),
        if (here)
          Semantics(
            identifier: TeachingIds.currentComment,
            child: _CommentCard(
              label: labelOf(current),
              note: noteOf(current),
              variation: current != null && !tree.isMainLine(current),
              counter: l10n.teachingCommentOf(at + 1, entries.length),
              highlighted: true,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Semantics(
              identifier: TeachingIds.previousComment,
              child: IconButton.outlined(
                tooltip: l10n.teachingPreviousComment,
                onPressed: here && at > 0
                    ? () => controller.goTo(entries[at - 1])
                    : null,
                icon: const Icon(CupertinoIcons.chevron_up),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Semantics(
                identifier: TeachingIds.nextComment,
                child: FilledButton.icon(
                  onPressed: nextIndex == null
                      ? null
                      : () => controller.goTo(entries[nextIndex]),
                  icon: const Icon(CupertinoIcons.chevron_down, size: 18),
                  label: Text(
                    here || at < 0 && position >= 0
                        ? l10n.teachingNextComment
                        : l10n.teachingFirstComment,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '${l10n.teachingAllComments} (${entries.length})',
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final (i, node) in entries.indexed) ...[
          Semantics(
            identifier: TeachingIds.commentCard(i),
            button: true,
            child: _CommentCard(
              label: labelOf(node),
              note: noteOf(node),
              variation: node != null && !tree.isMainLine(node),
              highlighted: false,
              selected: i == at,
              maxLines: 3,
              onTap: () => controller.goTo(node),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  /// Every move in the order of the move text.
  static List<MoveNode> _order(MoveTree tree) {
    final all = <MoveNode>[];
    void line(List<MoveNode> siblings) {
      if (siblings.isEmpty) return;
      all.add(siblings.first);
      for (final alternative in siblings.skip(1)) {
        all.add(alternative);
        line(alternative.children);
      }
      line(siblings.first.children);
    }

    line(tree.roots);
    return all;
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.label,
    required this.note,
    required this.variation,
    required this.highlighted,
    this.counter,
    this.selected = false,
    this.maxLines,
    this.onTap,
  });

  final String label;
  final String note;
  final bool variation;

  /// The comment at the board's move, large and tinted.
  final bool highlighted;

  /// In the list: the one the board shows.
  final bool selected;
  final String? counter;
  final int? maxLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: highlighted
          ? scheme.primary.withValues(alpha: 0.1)
          : AppColors.of(context).groupCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: selected
            ? BorderSide(color: scheme.primary, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    CupertinoIcons.text_bubble_fill,
                    size: 16,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        children: [
                          if (variation)
                            TextSpan(
                              text: ' · ${l10n.teachingVariation}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (counter case final counter?)
                    Text(
                      counter,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                note,
                maxLines: maxLines,
                overflow: maxLines == null ? null : TextOverflow.ellipsis,
                style: highlighted
                    ? theme.textTheme.bodyLarge
                    : theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
