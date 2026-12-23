// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Whole percentages of [wins], [draws] and [losses] that add up to 100
/// (largest remainder); all 0 without games.
(int, int, int) resultShares(int wins, int draws, int losses) {
  final total = wins + draws + losses;
  if (total == 0) return (0, 0, 0);
  final exact = [
    for (final n in [wins, draws, losses]) n * 100 / total,
  ];
  final shares = [for (final e in exact) e.floor()];
  final order = [0, 1, 2]
    ..sort((a, b) => (exact[b] - shares[b]).compareTo(exact[a] - shares[a]));
  var missing = 100 - shares.fold(0, (sum, s) => sum + s);
  for (final i in order) {
    if (missing == 0) break;
    shares[i]++;
    missing--;
  }
  return (shares[0], shares[1], shares[2]);
}

/// Won, drawn and lost games as one bar, with the percentages under it.
class ResultBar extends StatelessWidget {
  const ResultBar({
    required this.wins,
    required this.draws,
    required this.losses,
    this.showRates = true,
    super.key,
  });

  final int wins;
  final int draws;
  final int losses;

  /// The percentages under the bar; off where the counts stand next to it.
  final bool showRates;

  @override
  Widget build(BuildContext context) {
    if (wins + draws + losses == 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final (won, drawn, lost) = resultShares(wins, draws, losses);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 6,
            child: Row(
              // An empty ColoredBox is only as tall as it must be: stretch it.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wins > 0)
                  Expanded(
                    flex: wins,
                    child: ColoredBox(color: colors.success),
                  ),
                if (draws > 0)
                  Expanded(
                    flex: draws,
                    child: ColoredBox(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                if (losses > 0)
                  Expanded(
                    flex: losses,
                    child: ColoredBox(color: theme.colorScheme.error),
                  ),
              ],
            ),
          ),
        ),
        if (showRates) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            context.l10n.openingsRates(won, drawn, lost),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
