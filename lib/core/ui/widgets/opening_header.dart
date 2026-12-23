// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_thumbnail.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// [name] with its ECO range [eco] after it, smaller and muted.
Widget openingNameWithEco(
  BuildContext context,
  String name,
  String? eco,
  TextStyle? style,
) {
  if (eco == null) return Text(name, style: style);
  final muted = Theme.of(context).colorScheme.onSurfaceVariant;
  return Text.rich(
    TextSpan(
      children: [
        TextSpan(text: name),
        TextSpan(
          text: '  $eco',
          style: style?.copyWith(
            color: muted,
            fontSize: (style.fontSize ?? 14) * 0.8,
          ),
        ),
      ],
    ),
    style: style,
  );
}

/// Green from 90 %, amber from 80 %, red below.
Color openingAccuracyColor(BuildContext context, double accuracy) {
  final colors = AppColors.of(context);
  if (accuracy >= 90) return colors.success;
  if (accuracy >= 80) return colors.warning;
  return Theme.of(context).colorScheme.error;
}

/// An opening as the openings page shows it, and the overview the same: the
/// position on a small board, the name with its ECO range, a line about the
/// games, and the accuracy with its bar.
class OpeningHeader extends ConsumerWidget {
  const OpeningHeader({
    required this.name,
    required this.white,
    required this.gamesText,
    this.fen,
    this.eco,
    this.accuracy,
    this.boardSize = 88,
    super.key,
  });

  final String name;

  /// The player had White: the board from White's side.
  final bool white;

  /// The opening's position; an empty square while unknown.
  final String? fen;
  final String? eco;
  final String gamesText;
  final double? accuracy;
  final double boardSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (fen case final fen?)
          BoardThumbnail(
            fen: fen,
            size: boardSize,
            orientation: white ? Side.white : Side.black,
            theme: ref.watch(boardThemeProvider),
            semanticLabel: context.l10n.openingsPositionLabel(name),
          )
        else
          SizedBox.square(
            dimension: boardSize,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              openingNameWithEco(
                context,
                name,
                eco,
                theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                gamesText,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              if (accuracy case final accuracy?) ...[
                const SizedBox(height: AppSpacing.md),
                OpeningAccuracy(accuracy: accuracy),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// "92 % accuracy" with a bar in the accuracy's colour.
class OpeningAccuracy extends StatelessWidget {
  const OpeningAccuracy({required this.accuracy, super.key});

  final double accuracy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = openingAccuracyColor(context, accuracy);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                NumberFormat.percentPattern(l10n.localeName)
                    .format(accuracy / 100),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  l10n.openingsAccuracyLabel,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (accuracy / 100).clamp(0, 1),
              minHeight: 6,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}
