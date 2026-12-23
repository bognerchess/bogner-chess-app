// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter/widgets.dart';

import 'board_slot.dart';

/// A page built around one board: what goes above it, the board, and what
/// goes below it.
///
/// Narrow or portrait: one scrolling column, the board in a [BoardSlot].
/// Wide landscape (an iPad on its side): the board on the left, as tall as
/// the page allows, and [above] and [below] scroll in a column beside it.
/// [boardTop] and [boardBottom] stay with the board in both layouts (the
/// player rows of a game, for example). [footer] stays at the bottom of the
/// page, outside the scrolling: buttons that must not move when the content
/// above them grows.
class BoardPage extends StatelessWidget {
  const BoardPage({
    super.key,
    required this.board,
    this.above = const [],
    this.below = const [],
    this.boardTop,
    this.boardBottom,
    this.footer,
    this.padding = EdgeInsets.zero,
  });

  /// Wider than tall and wide enough for a board plus a readable column.
  static bool isWide(Size size) =>
      size.width > size.height && size.width >= 700;

  /// Share of the page width the board column takes at most when wide.
  static const boardShare = 0.58;

  final Widget board;
  final List<Widget> above;
  final List<Widget> below;
  final Widget? boardTop;
  final Widget? boardBottom;
  final Widget? footer;
  final EdgeInsets padding;

  /// [footer] under [content], with the page's side padding.
  Widget _withFooter(Widget content, {double left = 0, double? right}) {
    final footer = this.footer;
    if (footer == null) return content;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: content),
        SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              left,
              AppSpacing.sm,
              right ?? padding.right,
              AppSpacing.sm,
            ),
            child: footer,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (!isWide(constraints.biggest)) {
        return _withFooter(
          ListView(
            padding: footer == null
                ? padding
                : padding.copyWith(bottom: AppSpacing.sm),
            children: [
              ...above,
              if (above.isNotEmpty) const SizedBox(height: AppSpacing.sm),
              ?boardTop,
              BoardSlot(child: board),
              ?boardBottom,
              ...below,
            ],
          ),
          left: padding.left,
        );
      }
      final inner = padding.deflateSize(constraints.biggest);
      final side = math.min(inner.width * boardShare, inner.height);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              padding.left,
              padding.top,
              AppSpacing.lg,
              padding.top,
            ),
            child: SizedBox(
              width: side,
              child: Column(
                children: [
                  ?boardTop,
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: AspectRatio(aspectRatio: 1, child: board),
                    ),
                  ),
                  ?boardBottom,
                ],
              ),
            ),
          ),
          Expanded(
            child: _withFooter(
              ListView(
                padding: EdgeInsets.fromLTRB(
                  0,
                  padding.top,
                  padding.right,
                  footer == null ? padding.bottom : AppSpacing.sm,
                ),
                children: [...above, ...below],
              ),
            ),
          ),
        ],
      );
    },
  );
}
