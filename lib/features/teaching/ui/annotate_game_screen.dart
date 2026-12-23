// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/chess/move_tree.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/move_tree_editor.dart';
import 'package:bogner_chess/features/teaching/domain/game_messages.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The teacher's comments on a game a student shared: the game's moves stay
/// the main line, comments go on any move, variations off it. Saved as a
/// draft, shown to the student when published.
class AnnotateGameScreen extends ConsumerWidget {
  const AnnotateGameScreen({
    required this.linkId,
    required this.gameId,
    super.key,
  });

  final String linkId;
  final String gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (linkId: linkId, gameId: gameId);
    final draft = ref.watch(annotationDraftProvider(key));
    return switch (draft) {
      // The value first: a reload keeps the editor and its unsaved comments.
      AsyncValue(value: final draft?) => _Editor(sharedKey: key, draft: draft),
      AsyncValue(hasValue: true) => AppScaffold(
        title: l10n.teachingAnnotateTitle,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: Text(l10n.teachingGameNotShared),
          ),
        ),
      ),
      AsyncError() => AppScaffold(
        title: l10n.teachingAnnotateTitle,
        body: ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(annotationDraftProvider(key)),
        ),
      ),
      _ => AppScaffold(
        title: l10n.teachingAnnotateTitle,
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

enum _Action { publish, delete }

class _Editor extends ConsumerStatefulWidget {
  const _Editor({required this.sharedKey, required this.draft});

  final SharedGameKey sharedKey;
  final AnnotationDraft draft;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  static const _log = Log('annotate-game');

  late final MoveTreeEditorController _editor = MoveTreeEditorController(
    _initialTree(),
  );

  /// What the server has: null before the first save.
  late GameAnnotation? _saved = widget.draft.annotation;
  bool _busy = false;

  /// The teacher's comments so far, or the game's moves alone: without its
  /// clock comments and any variations the import brought along.
  MoveTree _initialTree() {
    final draft = widget.draft;
    final fen = draft.startingFen;
    final tree = switch (draft.annotation) {
      final annotation? => MoveTree.parse(annotation.pgn, startFen: fen),
      null => _mainLineOnly(MoveTree.parse(draft.rawPgn, startFen: fen)),
    };
    return tree..lockMainLine = true;
  }

  static MoveTree _mainLineOnly(MoveTree tree) {
    tree.comment = '';
    var siblings = tree.roots;
    while (siblings.isNotEmpty) {
      siblings.removeRange(1, siblings.length);
      final node = siblings.first
        ..comment = ''
        ..nags = [];
      siblings = node.children;
    }
    return tree;
  }

  /// The student's display name, from the link; "Schüler" until it loads.
  String get _studentName {
    final link = ref.read(teacherLinkByIdProvider(widget.sharedKey.linkId));
    return link == null
        ? context.l10n.teachingStudent
        : linkName(context, link);
  }

  @override
  void dispose() {
    _editor.dispose();
    super.dispose();
  }

  Future<bool> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final saved = await ref
          .read(teachingControllerProvider)
          .saveAnnotation(widget.sharedKey, _editor.tree.toPgn());
      _editor.markSaved();
      if (mounted) setState(() => _saved = saved);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teachingAnnotationSaved)),
      );
      return true;
    } on Object catch (error, stack) {
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
      if (error is! AnnotationNotTheGame && error is! AnnotationPgnInvalid) {
        _log.warning('save failed', error: error, stackTrace: stack);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return false;
  }

  Future<void> _publish() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final name = _studentName;
    setState(() => _busy = true);
    try {
      final published = await ref
          .read(teachingControllerProvider)
          .publishAnnotation(widget.sharedKey);
      if (mounted) setState(() => _saved = published);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teachingAnnotationPublishedToast(name))),
      );
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.teachingAnnotationDeleteConfirm,
      message: l10n.teachingAnnotationDeleteMessage(_studentName),
      confirm: l10n.teachingAnnotationDelete,
      cancel: l10n.teachingCancel,
      destructive: true,
      confirmKey: const ValueKey(TeachingIds.confirmDeleteAnnotation),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(teachingControllerProvider)
          .deleteAnnotation(widget.sharedKey);
      _editor.markSaved();
      if (mounted) context.pop();
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorText(Object error) {
    final l10n = context.l10n;
    return switch (error) {
      AnnotationNotTheGame() => l10n.teachingAnnotationNotTheGame,
      AnnotationPgnInvalid(:final moveNumber, :final san) =>
        l10n.prepPgnInvalid(moveNumber ?? 0, san ?? '?'),
      GameNotShared() => l10n.teachingGameNotShared,
      TeacherRequestRateLimited() => l10n.teachingTooMany,
      ContentNotAllowed() => l10n.contentNotAllowed,
      _ => l10n.teachingActionFailed,
    };
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    // Save is the default; a tap outside the alert stays on the screen.
    final choice = await showConfirmDialog(
      context,
      title: l10n.teachingAnnotationUnsaved,
      message: l10n.prepUnsavedMessage,
      confirm: l10n.prepSave,
      cancel: l10n.prepDiscard,
    );
    if (choice == null || !mounted) return;
    if (choice && !await _save()) return;
    if (mounted) {
      _editor.markSaved();
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // For the student's name in the status line.
    ref.watch(allTeacherLinksProvider);
    // Ended lessons: the teacher reads their comments, changes nothing.
    final readOnly = ref.watch(
      teacherLinkEndedProvider(widget.sharedKey.linkId),
    );
    final saved = _saved;
    final game = widget.draft.game;
    final orientation = game.playerColor == PlayerColor.white
        ? Side.white
        : Side.black;
    return ListenableBuilder(
      listenable: _editor,
      builder: (context, _) {
        final dirty = _editor.dirty;
        final status = switch (saved) {
          null => l10n.teachingAnnotationNew,
          GameAnnotation(published: false) => l10n.teachingAnnotationDraft,
          GameAnnotation(:final seenAt?) => l10n.teachingAnnotationSeen(
            _studentName,
            DateFormat.MMMd(l10n.localeName).format(seenAt.toLocal()),
          ),
          _ => l10n.teachingAnnotationNotSeen(_studentName),
        };
        return PopScope(
          canPop: !dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_leave());
          },
          child: AppScaffold(
            title: l10n.teachingAnnotateTitle,
            actions: [
              if (!readOnly)
                Semantics(
                  identifier: TeachingIds.saveAnnotation,
                  child: TextButton(
                    onPressed: _busy || !dirty
                        ? null
                        : () => unawaited(_save()),
                    child: Text(l10n.prepSave),
                  ),
                ),
              if (saved != null && !readOnly)
                Semantics(
                  identifier: TeachingIds.annotationMenu,
                  child: PopupMenuButton<_Action>(
                    enabled: !_busy,
                    icon: const Icon(CupertinoIcons.ellipsis_circle),
                    onSelected: (action) => unawaited(switch (action) {
                      _Action.publish => _publish(),
                      _Action.delete => _delete(),
                    }),
                    itemBuilder: (context) => [
                      if (!saved.published)
                        PopupMenuItem(
                          value: _Action.publish,
                          enabled: !dirty,
                          child: Semantics(
                            identifier: TeachingIds.publishAnnotation,
                            child: Text(l10n.teachingAnnotationPublish),
                          ),
                        ),
                      PopupMenuItem(
                        value: _Action.delete,
                        child: Semantics(
                          identifier: TeachingIds.deleteAnnotation,
                          child: Text(l10n.teachingAnnotationDelete),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            body: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              children: [
                if (readOnly)
                  Semantics(
                    identifier: TeachingIds.endedReadOnly,
                    child: Text(
                      l10n.teachingEndedNoChanges,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                Text(
                  [
                    game.whiteName ?? l10n.libraryWhite,
                    game.blackName ?? l10n.libraryBlack,
                  ].join(' – '),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  status,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                MoveTreeEditor(
                  controller: _editor,
                  orientation: orientation,
                  editable: !readOnly,
                ),
                if (!readOnly) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.teachingAnnotationHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                if (saved != null &&
                    !saved.published &&
                    !dirty &&
                    !readOnly) ...[
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: _busy ? null : () => unawaited(_publish()),
                    icon: const Icon(CupertinoIcons.paperplane),
                    label: Text(l10n.teachingAnnotationPublish),
                  ),
                ],
                if (kGameMessagesEnabled) ...[
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: () => unawaited(
                      context.push(
                        AppRoutes.learnTeachingThreadOf(
                          widget.sharedKey.linkId,
                          widget.sharedKey.gameId,
                        ),
                      ),
                    ),
                    icon: const Icon(CupertinoIcons.chat_bubble_2),
                    label: Text(l10n.teachingMessages),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
