// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// One side's accuracy as a small chip: a white or black dot and "87 %".
class AccuracyChip extends StatelessWidget {
  const AccuracyChip({
    required this.white,
    required this.accuracy,
    this.identifier,
    super.key,
  });

  /// White's accuracy, else Black's.
  final bool white;

  /// 0 to 100; shown rounded.
  final double accuracy;

  final String? identifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final value = accuracy.round().toString();
    return Semantics(
      container: true,
      identifier: identifier,
      label: l10n.reviewAccuracySemantics(white ? 'white' : 'black', value),
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: white
                      ? const Color(0xFFFFFFFF)
                      : const Color(0xFF1B1B1B),
                  border: Border.all(color: scheme.outline),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$value %',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
