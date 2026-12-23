// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/move_tree_editor.dart';
import 'package:bogner_chess/core/ui/widgets/pgn_paste_dialog.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:bogner_chess/features/prep/domain/prep_tree.dart';
import 'package:bogner_chess/features/prep/ui/prep_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The prep's lines on the board: play moves to add them, tap a move to go
/// there, write a comment on any move, import a PGN. Read-only for a prep
/// the user did not make.
class PrepEditorScreen extends ConsumerWidget {
  const PrepEditorScreen({required this.prepId, super.key});

  final String prepId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final prep = ref.watch(gamePrepProvider(prepId));
    return switch (prep) {
      AsyncData(value: final prep?) => _Editor(prep: prep),
      AsyncData() || AsyncError() => AppScaffold(
        title: l10n.prepEditLines,
        body: ErrorRetry(
          message: l10n.prepLoadFailed,
          onRetry: () => ref.invalidate(gamePrepProvider(prepId)),
        ),
      ),
      _ => AppScaffold(
        title: l10n.prepEditLines,
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({required this.prep});

  final GamePrep prep;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  static const _log = Log('prep-editor');

  late final MoveTreeEditorController _editor = MoveTreeEditorController(
    PrepTree.parse(widget.prep.pgn),
  );
  bool _busy = false;

  bool get _editable => widget.prep.editable;

  Side get _student =>
      widget.prep.color == PlayerColor.white ? Side.white : Side.black;

  @override
  void dispose() {
    _editor.dispose();
    super.dispose();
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
    if (!_editor.tree.isEmpty) {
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
    _editor.replace(imported);
  }

  Future<bool> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(prepControllerProvider)
          .save(GamePrepDraft.of(widget.prep).withPgn(_editor.tree.toPgn()));
      _editor.markSaved();
      messenger.showSnackBar(SnackBar(content: Text(l10n.prepLinesSaved)));
      return true;
    } on PrepPgnInvalid catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.prepPgnInvalid(error.moveNumber ?? 0, error.san ?? '?'),
          ),
        ),
      );
    } on Object catch (error, stack) {
      _log.warning('save failed', error: error, stackTrace: stack);
      messenger.showSnackBar(SnackBar(content: Text(l10n.prepSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return false;
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    // Save is the default; a tap outside the alert stays in the editor.
    final choice = await showConfirmDialog(
      context,
      title: l10n.prepUnsaved,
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
    final opponentId = widget.prep.opponentId;
    final theirSide = widget.prep.color.opposite;

    return ListenableBuilder(
      listenable: _editor,
      builder: (context, _) => PopScope(
        canPop: !_editor.dirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_leave());
        },
        child: AppScaffold(
          title: _editable ? l10n.prepEditLines : l10n.prepViewLines,
          actions: [
            if (_editable) ...[
              IconButton(
                tooltip: l10n.prepImportPgn,
                icon: const Icon(CupertinoIcons.tray_arrow_down),
                onPressed: _busy ? null : () => unawaited(_importPgn()),
              ),
              Semantics(
                identifier: PrepIds.saveLines,
                child: TextButton(
                  onPressed: _busy || !_editor.dirty
                      ? null
                      : () => unawaited(_save()),
                  child: Text(l10n.prepSave),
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
              MoveTreeEditor(
                controller: _editor,
                orientation: _student,
                editable: _editable,
                below: opponentId == null
                    ? null
                    : (position) => Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: _OpponentMoves(
                          opponentId: opponentId,
                          theirSide: theirSide,
                          position: position,
                          onPlay: _editable ? _editor.play : null,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the opponent played in the board's position, from their imported
/// games; a tap adds the move.
class _OpponentMoves extends ConsumerWidget {
  const _OpponentMoves({
    required this.opponentId,
    required this.theirSide,
    required this.position,
    required this.onPlay,
  });

  final String opponentId;
  final PlayerColor theirSide;
  final Position position;
  final ValueChanged<NormalMove>? onPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tree = ref.watch(
      opponentTreeProvider((opponentId: opponentId, color: theirSide)),
    );
    final muted = theme.colorScheme.onSurfaceVariant;
    return switch (tree) {
      AsyncData(value: final tree?) when tree.games > 0 => () {
        final moves = tree.movesAt(position.fen);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.prepOpponentHere(tree.games),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            if (moves.isEmpty)
              Text(
                l10n.prepOpponentHereNone,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final move in moves.take(6))
                    ActionChip(
                      label: Text(
                        [
                          context.displaySan(move.san),
                          l10n.prepOpponentMoveGames(move.games),
                          if (move.scored > 0)
                            '${(move.score / move.scored * 100).round()} %',
                        ].join(' · '),
                      ),
                      onPressed: onPlay == null
                          ? null
                          : () {
                              if (Move.parse(move.uci)
                                  case final NormalMove m) {
                                onPlay!(m);
                              }
                            },
                    ),
                ],
              ),
          ],
        );
      }(),
      AsyncData() => Text(
        l10n.prepOpponentGamesNoneYet,
        style: theme.textTheme.bodySmall?.copyWith(color: muted),
      ),
      AsyncError() => Text(
        l10n.prepLoadFailed,
        style: theme.textTheme.bodySmall,
      ),
      _ => const LinearProgressIndicator(),
    };
  }
}
