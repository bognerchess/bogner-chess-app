// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/move_tree.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Stable ids for the simulator tool and tests.
abstract final class MoveTreeEditorIds {
  static const String comment = 'move-tree-comment';
  static const String promote = 'move-tree-promote';
  static const String delete = 'move-tree-delete';
  static const String confirmDelete = 'move-tree-confirm-delete';
  static const String back = 'move-tree-back';
  static const String forward = 'move-tree-forward';
}

/// The state of a [MoveTreeEditor]: the tree, the move on the board and
/// whether anything changed since [markSaved]. The screen around the editor
/// reads the tree from here to save it.
class MoveTreeEditorController extends ChangeNotifier {
  MoveTreeEditorController(this._tree);

  MoveTree _tree;
  MoveNode? _current;
  bool _dirty = false;

  MoveTree get tree => _tree;

  /// The move whose position is on the board; null for the start.
  MoveNode? get current => _current;
  bool get dirty => _dirty;

  /// Plays [move] on the board: goes to it when it is already there, else
  /// adds it. Nothing happens when the tree does not allow it.
  void play(NormalMove move) {
    final before = _tree.childrenOf(_current).length;
    final node = _tree.play(_current, move);
    if (node == null) return;
    _dirty = _dirty || _tree.childrenOf(_current).length > before;
    _current = node;
    notifyListeners();
  }

  void goTo(MoveNode? node) {
    _current = node;
    notifyListeners();
  }

  void back() => goTo(_current?.parent);

  void forward() {
    final children = _tree.childrenOf(_current);
    if (children.isNotEmpty) goTo(children.first);
  }

  void setComment(MoveNode node, String comment) {
    if (comment == node.comment) return;
    node.comment = comment;
    _changed();
  }

  void delete() {
    final node = _current;
    if (node == null || !_tree.canDelete(node)) return;
    _current = node.parent;
    _tree.delete(node);
    _changed();
  }

  void promote() {
    final node = _current;
    if (node == null || !_tree.canPromote(node)) return;
    _tree.promote(node);
    _changed();
  }

  /// A new tree, from an import: back to the start, unsaved.
  void replace(MoveTree tree) {
    _tree = tree;
    _current = null;
    _changed();
  }

  void markSaved() {
    _dirty = false;
    notifyListeners();
  }

  void _changed() {
    _dirty = true;
    notifyListeners();
  }
}

/// A move tree on the board: play moves to add them, tap a move to go there,
/// write a comment on any move, promote or delete a variation. The prep
/// editor and the teacher's comments on a game use it; the screen around it
/// owns saving. Read-only when [editable] is false.
class MoveTreeEditor extends ConsumerWidget {
  const MoveTreeEditor({
    required this.controller,
    required this.orientation,
    this.editable = true,
    this.below,
    this.showNote = true,
    this.variationLabel,
    super.key,
  });

  /// See [MoveTreeText.variationLabel].
  final String? variationLabel;

  /// Whether the current move's note shows under the board; off where the
  /// caller shows notes its own way.
  final bool showNote;

  final MoveTreeEditorController controller;
  final Side orientation;
  final bool editable;

  /// Shown between the comment and the moves, for the board's position: the
  /// prep editor's opponent moves.
  final Widget Function(Position position)? below;

  Future<void> _editComment(BuildContext context, MoveNode node) async {
    final comment = await showDialog<String>(
      context: context,
      builder: (context) => _CommentDialog(node: node),
    );
    if (comment != null) controller.setComment(node, comment.trim());
  }

  /// Deletes [node] with everything after it. One move goes at once, as it
  /// is played again in a tap; a longer line asks first, because nothing
  /// brings it back.
  Future<void> _delete(BuildContext context, MoveNode node) async {
    final moves = _subtreeLength(node);
    if (moves > 1) {
      final l10n = context.l10n;
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.prepDeleteMoveConfirm(
          '${node.moveNumberLabel} ${context.displaySan(node.san)}',
        ),
        message: l10n.prepDeleteMoveMessage(moves),
        confirm: l10n.prepDelete,
        cancel: l10n.prepCancel,
        destructive: true,
        confirmKey: const ValueKey(MoveTreeEditorIds.confirmDelete),
      );
      if (confirmed != true) return;
    }
    // The board may have moved on while the alert was open.
    if (identical(controller.current, node)) controller.delete();
  }

  static int _subtreeLength(MoveNode node) =>
      node.children.fold(1, (sum, child) => sum + _subtreeLength(child));

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      final tree = controller.tree;
      final node = controller.current;
      final position = tree.positionAfter(node);
      final children = tree.childrenOf(node);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: BoardView(
              position: position,
              orientation: orientation,
              interaction: editable
                  ? BoardInteraction.entry
                  : BoardInteraction.readOnly,
              lastMove: node?.move,
              arrows: [
                ...arrowsOfComment(node),
                // The next moves, the main one stronger.
                for (final (i, child) in children.indexed)
                  ?BoardArrow.ofMove(
                    child.move,
                    style: i == 0
                        ? BoardArrowStyle.best
                        : BoardArrowStyle.alternative,
                    scale: i == 0 ? 1 : 0.6,
                  ),
              ],
              theme: ref.watch(boardThemeProvider),
              semanticsLabels: boardLabelsOf(l10n),
              onMove: editable ? controller.play : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Semantics(
                identifier: MoveTreeEditorIds.back,
                child: IconButton.outlined(
                  tooltip: l10n.prepBack,
                  onPressed: node == null ? null : controller.back,
                  icon: const Icon(CupertinoIcons.chevron_back),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Semantics(
                identifier: MoveTreeEditorIds.forward,
                child: IconButton.outlined(
                  tooltip: l10n.prepForward,
                  onPressed: children.isEmpty ? null : controller.forward,
                  icon: const Icon(CupertinoIcons.chevron_forward),
                ),
              ),
              const Spacer(),
              if (editable) ...[
                Semantics(
                  identifier: MoveTreeEditorIds.comment,
                  child: IconButton.outlined(
                    tooltip: l10n.prepComment,
                    onPressed: node == null
                        ? null
                        : () => unawaited(_editComment(context, node)),
                    icon: const Icon(CupertinoIcons.text_bubble),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Semantics(
                  identifier: MoveTreeEditorIds.promote,
                  child: IconButton.outlined(
                    tooltip: l10n.prepPromote,
                    onPressed: node == null || !tree.canPromote(node)
                        ? null
                        : controller.promote,
                    icon: const Icon(CupertinoIcons.arrow_up),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Semantics(
                  identifier: MoveTreeEditorIds.delete,
                  child: IconButton.outlined(
                    tooltip: l10n.prepDeleteMove,
                    onPressed: node == null || !tree.canDelete(node)
                        ? null
                        : () => unawaited(_delete(context, node)),
                    icon: const Icon(CupertinoIcons.trash),
                  ),
                ),
              ],
            ],
          ),
          if (showNote && node != null && node.note.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.displaySanInText(node.note),
              style: theme.textTheme.bodyMedium,
            ),
          ],
          if (below case final build?) build(position),
          const SizedBox(height: AppSpacing.md),
          MoveTreeText(
            tree: tree,
            current: node,
            onTap: controller.goTo,
            variationLabel: variationLabel,
          ),
        ],
      );
    },
  );
}

/// The comment of one move. Owns its text field's controller, so the field
/// outlives the dialog's closing animation.
class _CommentDialog extends StatefulWidget {
  const _CommentDialog({required this.node});

  final MoveNode node;

  @override
  State<_CommentDialog> createState() => _CommentDialogState();
}

class _CommentDialogState extends State<_CommentDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.node.comment,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final node = widget.node;
    return AlertDialog(
      title: Text(
        l10n.prepCommentOn(
          '${node.moveNumberLabel} ${context.displaySan(node.san)}',
        ),
      ),
      content: TextField(
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 10,
        maxLength: 2000,
        decoration: InputDecoration(hintText: l10n.prepCommentHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.prepCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_text.text),
          child: Text(l10n.prepSave),
        ),
      ],
    );
  }
}

/// The arrows of a move's comment (`[%cal Ge2e4]`), in the board's styles.
List<BoardArrow> arrowsOfComment(MoveNode? node) => [
  for (final shape in node?.shapes ?? const <PgnCommentShape>[])
    if (shape.from != shape.to)
      BoardArrow(
        from: shape.from,
        to: shape.to,
        style: switch (shape.color) {
          CommentShapeColor.green => BoardArrowStyle.best,
          CommentShapeColor.red => BoardArrowStyle.danger,
          CommentShapeColor.yellow ||
          CommentShapeColor.blue => BoardArrowStyle.alternative,
        },
      ),
];

/// The tree as text, as in a PGN viewer: the main line, variations in
/// brackets. Each move can be tapped; [current] is highlighted.
class MoveTreeText extends StatelessWidget {
  const MoveTreeText({
    required this.tree,
    required this.current,
    required this.onTap,
    this.variationLabel,
    super.key,
  });

  /// With a label, each variation gets an indented line of its own under
  /// the move it replaces, introduced by the label ("Vorschlag von Anna"),
  /// for readers who do not know PGN brackets; without, brackets inline.
  final String? variationLabel;

  final MoveTree tree;
  final MoveNode? current;
  final ValueChanged<MoveNode> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final tokens = <Widget>[];

    Widget text(String value, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        value,
        style: theme.textTheme.bodyMedium?.copyWith(color: color),
      ),
    );

    void move(MoveNode node, {required bool number}) {
      final selected = identical(node, current);
      final label = [
        if (number || node.mover == Side.white) node.moveNumberLabel,
        context.displaySan(node.san),
      ].join(' ');
      final noted = node.note.isNotEmpty;
      tokens.add(
        InkWell(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          onTap: () => onTap(node),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: selected
                ? BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  )
                : null,
            // A move with a note: in the accent colour with a bubble.
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: selected || noted ? FontWeight.w600 : null,
                    color: noted ? theme.colorScheme.primary : null,
                  ),
                ),
                if (noted) ...[
                  const SizedBox(width: 2),
                  Icon(
                    CupertinoIcons.text_bubble_fill,
                    size: 13,
                    color: theme.colorScheme.primary,
                    semanticLabel: context.l10n.prepComment,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    void line(List<MoveNode> siblings, {required bool number}) {
      if (siblings.isEmpty) return;
      final main = siblings.first;
      move(main, number: number);
      for (final alternative in siblings.skip(1)) {
        tokens.add(text('(', color: muted));
        move(alternative, number: true);
        line(alternative.children, number: false);
        tokens.add(text(')', color: muted));
      }
      line(main.children, number: siblings.length > 1);
    }

    final label = variationLabel;
    if (label != null) return _split(context, tokens, move, label);
    line(tree.roots, number: true);
    if (tokens.isEmpty) {
      return Text(
        context.l10n.prepEditorEmpty,
        style: theme.textTheme.bodyMedium?.copyWith(color: muted),
      );
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: tokens,
    );
  }

  /// The tree as rows: the main line wraps, each variation is a row of its
  /// own, indented under the move it replaces; variations inside it deeper.
  Widget _split(
    BuildContext context,
    List<Widget> tokens,
    void Function(MoveNode node, {required bool number}) move,
    String label,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rows = <Widget>[];
    var depth = 0;

    void flush() {
      if (tokens.isEmpty) return;
      final row = Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [...tokens],
      );
      tokens.clear();
      rows.add(
        depth == 0
            ? row
            : Container(
                margin: EdgeInsets.only(
                  left: AppSpacing.md * depth,
                  top: AppSpacing.xs,
                  bottom: AppSpacing.xs,
                ),
                padding: const EdgeInsets.only(left: AppSpacing.sm),
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: scheme.primary.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                ),
                child: row,
              ),
      );
    }

    void line(List<MoveNode> siblings, {required bool number}) {
      if (siblings.isEmpty) return;
      final main = siblings.first;
      move(main, number: number);
      for (final alternative in siblings.skip(1)) {
        flush();
        depth++;
        tokens.add(
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        );
        move(alternative, number: true);
        line(alternative.children, number: false);
        flush();
        depth--;
      }
      line(main.children, number: siblings.length > 1);
    }

    line(tree.roots, number: true);
    flush();
    if (rows.isEmpty) {
      return Text(
        context.l10n.prepEditorEmpty,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
