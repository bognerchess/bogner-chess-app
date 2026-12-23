// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Stable ids for the simulator tool and integration tests.
abstract final class PrepIds {
  static const String create = 'prep-create';
  static const String fromCoach = 'prep-from-coach';
  static String newTag(String prepId) => 'prep-new-$prepId';
  static const String title = 'prep-title';
  static const String save = 'prep-save';
  static const String opponent = 'prep-opponent';
  static const String editLines = 'prep-edit-lines';
  static const String learn = 'prep-learn';
  static const String recall = 'prep-recall';
  static const String check = 'prep-check';
  static const String importGames = 'prep-import-games';
  static const String saveLines = 'prep-save-lines';
  static const String comment = 'prep-comment';
  static const String aiCreate = 'prep-ai-create';
  static const String aiPreparing = 'prep-ai-preparing';
  static const String aiAsk = 'prep-ai-ask';
  static const String aiFailed = 'prep-ai-failed';
}

/// "Sa., 7. Nov. 2026" in the user's language.
String prepDateLabel(BuildContext context, GameDate date) =>
    DateFormat.yMMMEd(context.l10n.localeName).format(date.toLocalDateTime());

/// One line under a prep's title: side, opponent, rating, date.
String prepSubtitle(BuildContext context, GamePrep prep) {
  final l10n = context.l10n;
  return [
    if (prep.color == PlayerColor.white)
      l10n.prepWithWhite
    else
      l10n.prepWithBlack,
    if (prep.opponentName case final name?)
      prep.opponentRating == null ? name : '$name (${prep.opponentRating})',
    if (prep.gameDate case final date?) prepDateLabel(context, date),
  ].join(' · ');
}

/// A small label: who made the prep, or the state of a line.
class PrepTag extends StatelessWidget {
  const PrepTag(this.text, {this.color, this.filled = false, super.key});

  final String text;
  final Color? color;

  /// Solid, for what is new.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.primary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: filled ? tint : tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          text,
          style: theme.textTheme.labelSmall?.copyWith(
            color: filled ? theme.colorScheme.onPrimary : tint,
            fontWeight: filled ? FontWeight.w600 : null,
          ),
        ),
      ),
    );
  }
}

/// The label of who made a prep that is not the user's own; null for theirs.
String? prepSourceLabel(BuildContext context, GamePrep prep) =>
    switch (prep.source) {
      PrepSource.student => null,
      PrepSource.ai => context.l10n.prepSourceAi,
      PrepSource.coach => context.l10n.prepSourceCoach,
      PrepSource.teacher => context.l10n.prepSourceTeacher(
        prep.author?.displayName ?? context.l10n.teachingProfileGone,
      ),
    };
