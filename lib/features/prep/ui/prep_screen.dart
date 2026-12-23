// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/pgn/pgn_file_picker.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/pgn_paste_dialog.dart';
import 'package:bogner_chess/features/prep/domain/opponent_import.dart';
import 'package:bogner_chess/features/prep/domain/prep_drill.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:bogner_chess/features/prep/domain/prep_tree.dart';
import 'package:bogner_chess/features/prep/ui/ai_prep_request.dart';
import 'package:bogner_chess/features/prep/ui/prep_widgets.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One prep: its game, notes, lines and drill, and the opponent's games.
class PrepScreen extends ConsumerWidget {
  const PrepScreen({required this.prepId, super.key});

  final String prepId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prep = ref.watch(gamePrepProvider(prepId));
    return switch (prep) {
      AsyncData(value: final prep?) => AppScaffold(
        title: prep.title,
        actions: [_Menu(prep: prep)],
        body: RefreshIndicator(
          onRefresh: () => ref.refresh(gamePrepProvider(prepId).future),
          // A prep from the teacher is no longer new once opened.
          child: prep.byTeacher && prep.shared
              ? CoachItemSeen(
                  prepId: prep.id,
                  child: _Body(prep: prep),
                )
              : _Body(prep: prep),
        ),
      ),
      AsyncData() || AsyncError() => AppScaffold(
        title: l10n.prepTitle,
        body: ErrorRetry(
          message: l10n.prepLoadFailed,
          onRetry: () => ref.invalidate(gamePrepProvider(prepId)),
        ),
      ),
      _ => AppScaffold(
        title: l10n.prepTitle,
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

enum _MenuAction { details, copyAsOwn, copyPgn, archive, delete }

class _Menu extends ConsumerWidget {
  const _Menu({required this.prep});

  final GamePrep prep;

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    _MenuAction action,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(prepControllerProvider);
    switch (action) {
      case _MenuAction.details:
        await context.push(AppRoutes.learnPrepFormOf(prep.id));
      case _MenuAction.copyAsOwn:
        final copy = await controller.save(GamePrepDraft.copyOf(prep));
        messenger.showSnackBar(SnackBar(content: Text(l10n.prepCopiedAsOwn)));
        if (context.mounted) {
          context.pushReplacement(AppRoutes.learnPrepOf(copy.id));
        }
      case _MenuAction.copyPgn:
        await Clipboard.setData(ClipboardData(text: prep.pgn));
        messenger.showSnackBar(SnackBar(content: Text(l10n.prepPgnCopied)));
      case _MenuAction.archive:
        await controller.archive(prep.id, archived: !prep.archived);
      case _MenuAction.delete:
        final confirmed = await showConfirmDialog(
          context,
          title: l10n.prepDeleteConfirm(prep.title),
          message: l10n.prepDeleteMessage,
          confirm: l10n.prepDelete,
          cancel: l10n.prepCancel,
          destructive: true,
        );
        if (confirmed != true) return;
        await controller.delete(prep.id);
        if (context.mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return PopupMenuButton<_MenuAction>(
      onSelected: (action) => unawaited(
        _run(context, ref, action).catchError((Object error) {
          const Log('prep').warning('menu action failed', error: error);
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.prepSaveFailed)));
          }
        }),
      ),
      itemBuilder: (context) => [
        if (prep.editable)
          PopupMenuItem(
            value: _MenuAction.details,
            child: Text(l10n.prepDetails),
          ),
        if (!prep.editable && !prep.preparing)
          PopupMenuItem(
            value: _MenuAction.copyAsOwn,
            child: Text(l10n.prepCopyAsOwn),
          ),
        if (prep.pgn.isNotEmpty)
          PopupMenuItem(
            value: _MenuAction.copyPgn,
            child: Text(l10n.prepCopyPgn),
          ),
        PopupMenuItem(
          value: _MenuAction.archive,
          child: Text(prep.archived ? l10n.prepUnarchive : l10n.prepArchive),
        ),
        PopupMenuItem(value: _MenuAction.delete, child: Text(l10n.prepDelete)),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.prep});

  final GamePrep prep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tree = PrepTree.parse(prep.pgn);
    final student = prep.color == PlayerColor.white ? Side.white : Side.black;
    final lines = tree.lines(student);
    final streaks = PrepDrill.streaksOf(prep.progress);
    final known = lines
        .where(
          (line) => line
              .studentMoves(student)
              .every(
                (n) =>
                    (streaks[moveKey(n.positionKey, n.uci)] ?? 0) >=
                    knownStreak,
              ),
        )
        .length;
    final source = prepSourceLabel(context, prep);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                prepSubtitle(context, prep),
                style: theme.textTheme.bodyLarge,
              ),
            ),
            if (source != null) PrepTag(source),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // A new prep the coach makes has nothing to show yet, nor when it
        // failed; one the coach adds to shows its lines meanwhile.
        if (prep.preparing) ...[
          _AiPreparing(prepId: prep.id, adding: prep.pgn.isNotEmpty),
          if (prep.pgn.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            ..._content(context, ref, lines, known),
          ],
        ] else if (prep.aiFailed && prep.pgn.isEmpty)
          const _AiFailed()
        else ...[
          if (prep.aiFailed) ...[
            const _AiFailed(adding: true),
            const SizedBox(height: AppSpacing.md),
          ],
          ..._content(context, ref, lines, known),
          if (prep.coachCanAdd) ...[
            const SizedBox(height: AppSpacing.md),
            _AskCoach(prep: prep),
          ],
        ],
        const SizedBox(height: AppSpacing.md),
        _OpponentCard(prep: prep),
      ],
    );
  }

  List<Widget> _content(
    BuildContext context,
    WidgetRef ref,
    List<PrepLine> lines,
    int known,
  ) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return [
      _Card(
        title: l10n.prepNotes,
        onEdit: prep.editable
            ? () => unawaited(_editNotes(context, ref))
            : null,
        child: Text(
          prep.notes.isEmpty ? l10n.prepNotesEmpty : prep.notes,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: prep.notes.isEmpty
                ? theme.colorScheme.onSurfaceVariant
                : null,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _Card(
        title: l10n.prepLines,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              lines.isEmpty
                  ? (prep.editable
                        ? l10n.prepLinesEmpty
                        : l10n.prepLinesEmptyReadOnly)
                  : l10n.prepLinesKnown(known, lines.length),
              style: theme.textTheme.bodyMedium,
            ),
            if (lines.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(value: known / lines.length),
            ],
            const SizedBox(height: AppSpacing.md),
            if (prep.editable || lines.isNotEmpty)
              Semantics(
                identifier: PrepIds.editLines,
                child: OutlinedButton.icon(
                  onPressed: () => unawaited(
                    context.push(AppRoutes.learnPrepEditorOf(prep.id)),
                  ),
                  icon: Icon(
                    prep.editable ? CupertinoIcons.pencil : CupertinoIcons.eye,
                  ),
                  label: Text(
                    prep.editable ? l10n.prepEditLines : l10n.prepViewLines,
                  ),
                ),
              ),
            if (lines.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _DrillButton(
                id: PrepIds.learn,
                prep: prep,
                mode: DrillMode.learn,
                label: l10n.prepDrillLearn,
                hint: l10n.prepDrillLearnHint,
              ),
              _DrillButton(
                id: PrepIds.recall,
                prep: prep,
                mode: DrillMode.recall,
                label: l10n.prepDrillRecall,
                hint: l10n.prepDrillRecallHint,
                primary: true,
              ),
              _DrillButton(
                id: PrepIds.check,
                prep: prep,
                mode: DrillMode.check,
                label: l10n.prepDrillCheck,
                hint: l10n.prepDrillCheckHint,
              ),
            ],
          ],
        ),
      ),
    ];
  }

  Future<void> _editNotes(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: prep.notes);
    final notes = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.prepNotes),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 4,
          maxLines: 12,
          maxLength: 10000,
          decoration: InputDecoration(hintText: l10n.prepNotesHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.prepCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.prepSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (notes == null || notes.trim() == prep.notes) return;
    try {
      await ref
          .read(prepControllerProvider)
          .save(GamePrepDraft.of(prep).withNotes(notes.trim()));
    } on Object catch (error) {
      const Log('prep').warning('notes not saved', error: error);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.prepSaveFailed)));
      }
    }
  }
}

/// The AI coach is still at work: says so and asks the server again every
/// few seconds until the lines are there.
class _AiPreparing extends ConsumerStatefulWidget {
  const _AiPreparing({required this.prepId, required this.adding});

  final String prepId;

  /// The coach adds to lines that are there.
  final bool adding;

  @override
  ConsumerState<_AiPreparing> createState() => _AiPreparingState();
}

class _AiPreparingState extends ConsumerState<_AiPreparing> {
  static const _interval = Duration(seconds: 5);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_interval, (_) {
      ref.invalidate(gamePrepProvider(widget.prepId));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      identifier: PrepIds.aiPreparing,
      child: _Card(
        title: widget.adding
            ? l10n.prepAiAddingTitle
            : l10n.prepAiPreparingTitle,
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.prepAiPreparingBody,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AiFailed extends StatelessWidget {
  const _AiFailed({this.adding = false});

  /// The coach could not add to lines that are there; they are unchanged.
  final bool adding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      identifier: PrepIds.aiFailed,
      child: _Card(
        title: adding ? l10n.prepAiAddFailedTitle : l10n.prepAiFailedTitle,
        child: Text(
          adding ? l10n.prepAiAddFailedBody : l10n.prepAiFailedBody,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}

/// The AI coach goes through the prep: adds the opponent's replies and its
/// own moves, notes the moves without a note, and puts a better move next to
/// a weak one. The user's moves and notes stay.
class _AskCoach extends ConsumerStatefulWidget {
  const _AskCoach({required this.prep});

  final GamePrep prep;

  @override
  ConsumerState<_AskCoach> createState() => _AskCoachState();
}

class _AskCoachState extends ConsumerState<_AskCoach> {
  bool _busy = false;

  Future<void> _ask() async {
    setState(() => _busy = true);
    try {
      // The page shows the coach at work once the prep comes back.
      await sendAiPrepRequest(
        context,
        ref,
        (language) => ref
            .read(prepControllerProvider)
            .requestAiUpdate(widget.prep.id, language: language),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return _Card(
      title: l10n.prepAiAskTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.prepAiAskBody, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            identifier: PrepIds.aiAsk,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : () => unawaited(_ask()),
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(CupertinoIcons.sparkles),
              label: Text(l10n.prepAiAskButton),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrillButton extends StatelessWidget {
  const _DrillButton({
    required this.id,
    required this.prep,
    required this.mode,
    required this.label,
    required this.hint,
    this.primary = false,
  });

  final String id;
  final GamePrep prep;
  final DrillMode mode;
  final String label;
  final String hint;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open() =>
        unawaited(context.push(AppRoutes.learnPrepDrillOf(prep.id, mode.name)));
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Semantics(
        identifier: id,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (primary)
              FilledButton(onPressed: open, child: Text(label))
            else
              OutlinedButton(onPressed: open, child: Text(label)),
            Padding(
              padding: const EdgeInsets.only(top: 2, left: 4),
              child: Text(
                hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The opponent's games for the prep: how many, and an import of a PGN file.
class _OpponentCard extends ConsumerWidget {
  const _OpponentCard({required this.prep});

  final GamePrep prep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final opponentId = prep.opponentId;
    if (opponentId == null) {
      return _Card(
        title: l10n.prepOpponentGames,
        child: Text(
          prep.editable
              ? l10n.prepOpponentGamesNoOpponent
              : l10n.prepOpponentGamesNone,
          style: theme.textTheme.bodyMedium,
        ),
      );
    }
    final counts = ref.watch(opponentGamesProvider(opponentId));
    final theirSide = prep.color.opposite;
    return _Card(
      title: l10n.prepOpponentGames,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(switch (counts) {
            AsyncData(value: final c?) => l10n.prepOpponentGamesCount(
              c.ofColor(theirSide),
              theirSide == PlayerColor.white ? l10n.prepWhite : l10n.prepBlack,
              c.total,
            ),
            AsyncError() => l10n.prepLoadFailed,
            _ => '…',
          }, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.prepOpponentGamesHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            identifier: PrepIds.importGames,
            child: OutlinedButton.icon(
              onPressed: () => unawaited(_import(context, ref, opponentId)),
              icon: const Icon(CupertinoIcons.tray_arrow_down),
              label: Text(l10n.prepOpponentImport),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _import(
    BuildContext context,
    WidgetRef ref,
    String opponentId,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final text = await _askForPgn(context, ref);
    if (text == null || !context.mounted) return;
    final opponents = await ref.read(opponentsProvider.future);
    final opponent = opponents.where((o) => o.id == opponentId).firstOrNull;
    if (opponent == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.prepLoadFailed)));
      return;
    }
    final plan = planOpponentImport(
      text,
      opponent: opponent,
      fallbackColor: prep.color.opposite,
    );
    if (plan.games.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.prepOpponentImportNone(opponent.lastName))),
      );
      return;
    }
    try {
      final counts = await ref
          .read(prepControllerProvider)
          .importGames(opponentId, plan.games);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.prepOpponentImported(
              counts.added,
              plan.notTheirs + plan.unreadable,
            ),
          ),
        ),
      );
    } on Object catch (error) {
      const Log('prep').warning('opponent import failed', error: error);
      messenger.showSnackBar(SnackBar(content: Text(l10n.prepSaveFailed)));
    }
  }
}

/// Lets the user paste a PGN or choose a file; null when cancelled.
Future<String?> _askForPgn(BuildContext context, WidgetRef ref) async {
  final l10n = context.l10n;
  final choice = await showModalBottomSheet<String>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(CupertinoIcons.doc_on_clipboard),
            title: Text(l10n.prepPgnPaste),
            onTap: () => Navigator.of(context).pop('paste'),
          ),
          ListTile(
            leading: const Icon(CupertinoIcons.folder),
            title: Text(l10n.prepPgnFile),
            onTap: () => Navigator.of(context).pop('file'),
          ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return null;
  if (choice == 'paste') return askForPastedPgn(context);
  final pick = await ref.read(pgnFilePickerProvider).pick();
  if (!context.mounted) return null;
  switch (pick) {
    case PgnFilePicked(:final text):
      return text;
    case PgnFileCancelled():
      return null;
    case PgnFileTooLarge() || PgnFileUnreadable():
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.prepPgnUnreadable)));
      return null;
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child, this.onEdit});

  final String title;
  final Widget child;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
                if (onEdit != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: context.l10n.prepEdit,
                    icon: const Icon(CupertinoIcons.pencil, size: 18),
                    onPressed: onEdit,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            child,
          ],
        ),
      ),
    );
  }
}
