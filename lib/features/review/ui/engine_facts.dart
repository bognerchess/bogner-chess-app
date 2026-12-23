// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/analysis/analysis_document.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:material_ui/material_ui.dart';

/// What the engine says about the position on the board, each number with a
/// caption that says what it means: a row under the board on a phone, a
/// column beside it on a wide screen. Only numbers the analysis document
/// carries; nothing is recomputed here.
class EngineFacts extends StatelessWidget {
  const EngineFacts({
    super.key,
    required this.node,
    this.atStart = false,
    this.inRow = false,
  });

  /// The move on the board; at the start position the first move of the
  /// game, whose "before" numbers describe the start.
  final AnalysisNode node;

  /// The board shows the position before [node].
  final bool atStart;

  /// The facts side by side, each caption on at most two lines.
  final bool inRow;

  /// The height of the row at text scale 1.
  static const double rowHeight = 60;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The server's win chance is the mover's; the other side has the rest.
    final mover = (atStart ? node.winPctBefore : node.winPctAfter).round();
    final white = node.side == Side.white ? mover : 100 - mover;

    // At the start, and for the move played, the engine's choice at the
    // position before the move: the best move, and another good one.
    final played = node.best == null;
    final best = node.best?.san ?? node.san;
    final alternative = node.variations
        .where((v) => v.kind == VariationKind.alternative && v.moves.isNotEmpty)
        .map((v) => v.moves.first.san)
        .where((san) => san != best)
        .firstOrNull;

    // In the row the long captions get a short form; VoiceOver keeps the
    // long one.
    final facts = <(String, String, String?)>[
      (
        '$white : ${100 - white}',
        l10n.engineFactChances,
        l10n.engineFactChancesShort,
      ),
      (
        context.displaySanInText(best),
        played && !atStart ? l10n.engineFactPlayedBest : l10n.engineFactBest,
        null,
      ),
      if (alternative != null)
        (
          context.displaySanInText(alternative),
          l10n.engineFactAlternative,
          null,
        ),
      if (node.human case final human?)
        (
          '${(human.bestProb * 100).round()} %',
          l10n.engineFactFound,
          l10n.engineFactFoundShort,
        ),
    ];
    if (inRow) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (value, caption, short) in facts)
            Flexible(
              child: _Fact(
                value,
                short ?? caption,
                label: caption,
                inRow: true,
              ),
            ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (value, caption, _) in facts) _Fact(value, caption),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.value, this.caption, {this.label, this.inRow = false});

  final String value;
  final String caption;

  /// What VoiceOver reads after the value; the caption when null.
  final String? label;
  final bool inRow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      label: '$value, ${label ?? caption}',
      excludeSemantics: true,
      child: Padding(
        padding: inRow
            ? const EdgeInsetsDirectional.only(top: 4, end: AppSpacing.md)
            : const EdgeInsets.only(bottom: AppSpacing.sm + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.fade,
              style: theme.textTheme.titleMedium?.copyWith(
                height: 1.1,
                color: AppColors.of(context).eyebrow,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              maxLines: inRow ? 2 : null,
              overflow: inRow ? TextOverflow.ellipsis : null,
              style: theme.textTheme.labelSmall?.copyWith(
                height: 1.2,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
