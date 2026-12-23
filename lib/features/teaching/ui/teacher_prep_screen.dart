// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/move_tree_editor.dart';
import 'package:bogner_chess/core/ui/widgets/pgn_paste_dialog.dart';
import 'package:bogner_chess/features/prep/domain/prep_tree.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A prep the teacher makes for one student: title, side, opponent, notes
/// and the lines in one place. The teacher's draft until shared; afterwards
/// the student trains it and every save reaches them at once.
class TeacherPrepScreen extends ConsumerWidget {
  const TeacherPrepScreen({
    required this.linkId,
    required this.prepId,
    super.key,
  });

  final String linkId;
  final String prepId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final key = (linkId: linkId, prepId: prepId);
    final prep = ref.watch(studentPrepProvider(key));
    return switch (prep) {
      // The value first: a reload keeps the editor and its unsaved changes.
      AsyncValue(value: final prep?) when prep.byTeacher => _Editor(
        linkId: linkId,
        prep: prep,
      ),
      AsyncValue(hasValue: true) => AppScaffold(
        title: l10n.teachingStudentPreps,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: Text(l10n.prepLoadFailed),
          ),
        ),
      ),
      AsyncError() => AppScaffold(
        title: l10n.teachingStudentPreps,
        body: ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(studentPrepProvider(key)),
        ),
      ),
      _ => AppScaffold(
        title: l10n.teachingStudentPreps,
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

enum _Action { share, delete }

class _Editor extends ConsumerStatefulWidget {
  const _Editor({required this.linkId, required this.prep});

  final String linkId;
  final GamePrep prep;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  static const _log = Log('teacher-prep');

  late final MoveTreeEditorController _lines = MoveTreeEditorController(
    PrepTree.parse(widget.prep.pgn),
  );
  late final TextEditingController _title = TextEditingController(
    text: widget.prep.title,
  );
  late final TextEditingController _opponent = TextEditingController(
    text: widget.prep.opponentName ?? '',
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.prep.notes,
  );
  late PlayerColor _color = widget.prep.color;

  /// What the server has.
  late GamePrep _saved = widget.prep;
  bool _busy = false;

  bool get _detailsDirty =>
      _title.text.trim() != _saved.title ||
      _opponent.text.trim() != (_saved.opponentName ?? '') ||
      _notes.text.trim() != _saved.notes ||
      _color != _saved.color;

  bool get _dirty => _lines.dirty || _detailsDirty;

  Side get _side => _color == PlayerColor.white ? Side.white : Side.black;

  /// The student's display name, from the link; "Schüler" until it loads.
  String get _studentName {
    final link = ref.read(teacherLinkByIdProvider(widget.linkId));
    return link == null
        ? context.l10n.teachingStudent
        : linkName(context, link);
  }

  @override
  void initState() {
    super.initState();
    for (final field in [_title, _opponent, _notes]) {
      field.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _lines.dispose();
    _title.dispose();
    _opponent.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<bool> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final title = _title.text.trim();
    final opponent = _opponent.text.trim();
    setState(() => _busy = true);
    try {
      final saved = await ref
          .read(teachingControllerProvider)
          .saveStudentPrep(
            widget.linkId,
            GamePrepDraft(
              id: _saved.id,
              title: title.isNotEmpty
                  ? title
                  : opponent.isNotEmpty
                  ? opponent
                  : l10n.prepDefaultTitle,
              color: _color,
              gameDate: _saved.gameDate,
              opponentName: opponent.isEmpty ? null : opponent,
              opponentRating: _saved.opponentRating,
              notes: _notes.text.trim(),
              pgn: _lines.tree.toPgn(),
            ),
          );
      _lines.markSaved();
      if (mounted) {
        setState(() => _saved = saved);
        _title.text = saved.title;
      }
      messenger.showSnackBar(SnackBar(content: Text(l10n.prepLinesSaved)));
      return true;
    } on Object catch (error, stack) {
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
      if (error is! PrepPgnInvalid && error is! ContentNotAllowed) {
        _log.warning('save failed', error: error, stackTrace: stack);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return false;
  }

  Future<void> _share() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final name = _studentName;
    if (_dirty && !await _save()) return;
    if (!mounted) return;
    setState(() => _busy = true);
    try {
      final shared = await ref
          .read(teachingControllerProvider)
          .shareStudentPrep(widget.linkId, _saved.id);
      if (mounted) setState(() => _saved = shared);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teachingPrepSharedToast(name))),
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
      title: l10n.teachingPrepDeleteConfirm,
      message: _saved.shared
          ? l10n.teachingPrepDeleteMessage(_studentName)
          : l10n.teachingPrepDeleteDraftMessage,
      confirm: l10n.teachingPrepDelete,
      cancel: l10n.teachingCancel,
      destructive: true,
      confirmKey: const ValueKey(TeachingIds.confirmDeleteStudentPrep),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(teachingControllerProvider)
          .deleteStudentPrep(widget.linkId, _saved.id);
      _lines.markSaved();
      _title.text = _saved.title;
      _opponent.text = _saved.opponentName ?? '';
      _notes.text = _saved.notes;
      _color = _saved.color;
      if (mounted) context.pop();
    } on Object catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_errorText(error))));
      if (mounted) setState(() => _busy = false);
    }
  }

  String _errorText(Object error) {
    final l10n = context.l10n;
    return switch (error) {
      PrepPgnInvalid(:final moveNumber, :final san) => l10n.prepPgnInvalid(
        moveNumber ?? 0,
        san ?? '?',
      ),
      PrepEmpty() => l10n.teachingPrepNoLines,
      TeacherRequestRateLimited() => l10n.teachingTooMany,
      ContentNotAllowed() => l10n.contentNotAllowed,
      _ => l10n.teachingActionFailed,
    };
  }

  Future<void> _importPgn() async {
    final l10n = context.l10n;
    final text = await askForPastedPgn(context);
    if (text == null || !mounted) return;
    final imported = PrepTree.parse(text);
    if (imported.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.prepPgnUnreadable)));
      return;
    }
    if (!_lines.tree.isEmpty) {
      final replace = await showConfirmDialog(
        context,
        title: l10n.prepImportReplace,
        message: l10n.prepImportReplaceMessage,
        confirm: l10n.prepImportReplaceYes,
        cancel: l10n.prepCancel,
        destructive: true,
      );
      if (replace != true) return;
    }
    _lines.replace(imported);
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    // Save is the default; a tap outside the alert stays on the screen.
    final choice = await showConfirmDialog(
      context,
      title: l10n.prepUnsaved,
      message: l10n.prepUnsavedMessage,
      confirm: l10n.prepSave,
      cancel: l10n.prepDiscard,
    );
    if (choice == null || !mounted) return;
    if (choice && !await _save()) return;
    if (!mounted) return;
    _lines.markSaved();
    _title.text = _saved.title;
    _opponent.text = _saved.opponentName ?? '';
    _notes.text = _saved.notes;
    _color = _saved.color;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // For the student's name in the status line.
    ref.watch(allTeacherLinksProvider);
    // Ended lessons: the teacher reads their prep, changes nothing.
    final readOnly = ref.watch(teacherLinkEndedProvider(widget.linkId));
    final saved = _saved;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListenableBuilder(
      listenable: _lines,
      builder: (context, _) {
        final dirty = _dirty;
        final progress = saved.progress ?? const <PrepMoveProgress>[];
        return PopScope(
          canPop: !dirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_leave());
          },
          child: AppScaffold(
            title: l10n.teachingPrepTitle,
            actions: [
              if (!readOnly) ...[
                IconButton(
                  tooltip: l10n.prepImportPgn,
                  icon: const Icon(CupertinoIcons.tray_arrow_down),
                  onPressed: _busy ? null : () => unawaited(_importPgn()),
                ),
                Semantics(
                  identifier: TeachingIds.saveStudentPrep,
                  child: TextButton(
                    onPressed: _busy || !dirty
                        ? null
                        : () => unawaited(_save()),
                    child: Text(l10n.prepSave),
                  ),
                ),
                Semantics(
                  identifier: TeachingIds.studentPrepMenu,
                  child: PopupMenuButton<_Action>(
                    enabled: !_busy,
                    icon: const Icon(CupertinoIcons.ellipsis_circle),
                    onSelected: (action) => unawaited(switch (action) {
                      _Action.share => _share(),
                      _Action.delete => _delete(),
                    }),
                    itemBuilder: (context) => [
                      if (!saved.shared)
                        PopupMenuItem(
                          value: _Action.share,
                          child: Text(l10n.teachingPrepShare(_studentName)),
                        ),
                      PopupMenuItem(
                        value: _Action.delete,
                        child: Semantics(
                          identifier: TeachingIds.deleteStudentPrep,
                          child: Text(l10n.teachingPrepDelete),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            body: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              children: [
                Text(
                  saved.shared
                      ? l10n.teachingPrepShared(_studentName)
                      : l10n.teachingPrepDraft,
                  style: muted,
                ),
                if (saved.shared) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.teachingStudentPrepProgress(
                      progress.where((p) => p.known).length,
                      progress.length,
                    ),
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
                if (readOnly) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Semantics(
                    identifier: TeachingIds.endedReadOnly,
                    child: Text(l10n.teachingEndedNoChanges, style: muted),
                  ),
                ],
                if (!saved.shared && !readOnly) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    identifier: TeachingIds.shareStudentPrep,
                    child: FilledButton.icon(
                      onPressed: _busy || _lines.tree.isEmpty
                          ? null
                          : () => unawaited(_share()),
                      icon: const Icon(CupertinoIcons.paperplane),
                      label: Text(l10n.teachingPrepShare(_studentName)),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  identifier: TeachingIds.studentPrepTitle,
                  child: TextField(
                    controller: _title,
                    readOnly: readOnly,
                    maxLength: 120,
                    decoration: InputDecoration(labelText: l10n.prepFieldTitle),
                  ),
                ),
                Text(l10n.teachingPrepSide, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<PlayerColor>(
                  segments: [
                    ButtonSegment(
                      value: PlayerColor.white,
                      label: Text(l10n.prepWhite),
                    ),
                    ButtonSegment(
                      value: PlayerColor.black,
                      label: Text(l10n.prepBlack),
                    ),
                  ],
                  selected: {_color},
                  onSelectionChanged: readOnly
                      ? null
                      : (s) => setState(() => _color = s.single),
                ),
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  identifier: TeachingIds.studentPrepOpponent,
                  child: TextField(
                    controller: _opponent,
                    readOnly: readOnly,
                    maxLength: 200,
                    decoration: InputDecoration(
                      labelText: l10n.prepFieldOpponent,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                MoveTreeEditor(
                  controller: _lines,
                  orientation: _side,
                  editable: !readOnly,
                ),
                const SizedBox(height: AppSpacing.md),
                Semantics(
                  identifier: TeachingIds.studentPrepNotes,
                  child: TextField(
                    controller: _notes,
                    readOnly: readOnly,
                    minLines: 3,
                    maxLines: 10,
                    maxLength: 10000,
                    decoration: InputDecoration(
                      labelText: l10n.prepNotes,
                      hintText: l10n.teachingPrepNotesHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
