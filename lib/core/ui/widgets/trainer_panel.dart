// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Panels and tags of the trainers (openings, endgames), and when a
/// repetition is due.
library;

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// "in 1 hour", "tomorrow", "on 3 Nov".
String whenText(AppLocalizations l10n, DateTime at) {
  final local = at.toLocal();
  final now = DateTime.now();
  final hours = local.difference(now).inMinutes / 60;
  if (hours < 20) {
    return l10n.openingTrainerInHours(hours.ceil().clamp(1, 20));
  }
  final days = DateTime(
    local.year,
    local.month,
    local.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (days == 1) return l10n.openingTrainerTomorrow;
  return l10n.openingTrainerOn(DateFormat.MMMd(l10n.localeName).format(local));
}

/// A tappable panel: icon, title, a line below.
class TrainerPanel extends StatelessWidget {
  const TrainerPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.identifier,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? identifier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      identifier: identifier,
      child: Material(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          leading: Icon(icon, color: theme.colorScheme.primary),
          title: Text(title, style: theme.textTheme.titleMedium),
          subtitle: Text(subtitle),
          trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
          onTap: onTap,
        ),
      ),
    );
  }
}

class TrainerTag extends StatelessWidget {
  const TrainerTag(this.text, {this.color, super.key});

  final String text;

  /// The tag's colour; the theme's primary when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(color: tint),
      ),
    );
  }
}
