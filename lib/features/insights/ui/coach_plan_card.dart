// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/coach_plan/domain/coach_plan_controller.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifier of the card.
abstract final class CoachPlanCardIds {
  static const String card = 'overview-coach-plan';
}

/// The overview's pointer to the coach's training plan: its headline and how
/// many games came since, or an invitation before the first plan.
class CoachPlanCard extends ConsumerWidget {
  const CoachPlanCard({required this.gamesAnalysed, super.key});

  /// Analysed games of the scope now.
  final int gamesAnalysed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final state = ref.watch(
      coachPlanProvider(ref.watch(gameAccountsProvider).scope),
    );
    if (state.loading) return const SizedBox.shrink();
    final plan = state.plan;
    final since = gamesSincePlan(plan, gamesAnalysed);
    return Semantics(
      identifier: CoachPlanCardIds.card,
      container: true,
      child: Material(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go(AppRoutes.learnCoach),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(CupertinoIcons.sparkles, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.overviewCoachPlan.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        plan?.headline ?? l10n.overviewCoachPlanEmpty,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (since > 0) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.coachPlanNewGames(since),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(CupertinoIcons.chevron_forward, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
