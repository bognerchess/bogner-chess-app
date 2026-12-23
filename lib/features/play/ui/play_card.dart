// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/play/domain/play_providers.dart';
import 'package:bogner_chess/features/play/ui/play_text.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What waits for the user in Play, in words: the games where it is their
/// move and the new challenges. Empty when nothing waits.
List<String> playBadgeDetail(AppLocalizations l10n, ContactGameBadge badge) => [
  if (badge.myTurn > 0) l10n.playCardYourMove(badge.myTurn),
  if (badge.incomingChallenges > 0)
    l10n.playCardChallenges(badge.incomingChallenges),
];

/// "Gegen einen Kontakt spielen" in the New game tab, styled like the other
/// choices there: the games where it is the user's move and the new
/// challenges (the server's badge); a tap opens Spielen.
class PlayCard extends ConsumerWidget {
  const PlayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final badge =
        ref.watch(contactGameBadgeProvider).value ?? ContactGameBadge.zero;
    final detail = playBadgeDetail(l10n, badge);
    return Semantics(
      identifier: PlayIds.card,
      button: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(context.push(AppRoutes.play)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(Icons.people_outline, size: 36, color: scheme.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.newGamePlayContact,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        detail.isEmpty
                            ? l10n.newGamePlayContactHint
                            : detail.join(' · '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: detail.isEmpty
                              ? scheme.onSurfaceVariant
                              : scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (badge.total > 0) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    child: Text(
                      '${badge.total}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: AppSpacing.sm),
                Icon(Icons.chevron_right, color: scheme.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
