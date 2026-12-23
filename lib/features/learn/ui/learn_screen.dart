// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The Learn tab: the panels to learn from, one per kind of material.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      largeTitle: true,
      title: l10n.tabLearn,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          _Panel(
            icon: CupertinoIcons.sparkles,
            title: l10n.learnCoachTitle,
            subtitle: l10n.learnCoachSubtitle,
            location: AppRoutes.learnCoach,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Panel(
            icon: CupertinoIcons.scope,
            title: l10n.learnExercisesTitle,
            subtitle: l10n.learnExercisesSubtitle,
            location: AppRoutes.learnExercises,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Courses are hidden until there is more than one good one; the
          // routes under /learn/courses stay.
          _Panel(
            icon: CupertinoIcons.bolt,
            title: l10n.learnTacticsTitle,
            subtitle: l10n.learnTacticsSubtitle,
            location: AppRoutes.learnTactics,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Panel(
            icon: CupertinoIcons.search,
            title: l10n.learnMistakesTitle,
            subtitle: l10n.learnMistakesSubtitle,
            location: AppRoutes.learnMistakes,
          ),
          const SizedBox(height: AppSpacing.sm),
          // One way in: the openings page leads to the trainer.
          _Panel(
            icon: CupertinoIcons.book,
            title: l10n.learnOpeningsTitle,
            subtitle: l10n.learnOpeningsSubtitle,
            location: AppRoutes.learnOpenings,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Panel(
            icon: CupertinoIcons.person_crop_rectangle,
            title: l10n.learnPrepTitle,
            subtitle: l10n.learnPrepSubtitle,
            location: AppRoutes.learnPrep,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Panel(
            icon: CupertinoIcons.person_2,
            title: l10n.learnTeachingTitle,
            subtitle: l10n.learnTeachingSubtitle,
            location: AppRoutes.learnTeaching,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Panel(
            icon: CupertinoIcons.flag,
            title: l10n.learnEndgamesTitle,
            subtitle: l10n.learnEndgamesSubtitle,
            location: AppRoutes.learnEndgames,
          ),
          const SizedBox(height: AppSpacing.sm),
          _Panel(
            icon: CupertinoIcons.chat_bubble_2,
            title: l10n.learnConversationsTitle,
            subtitle: l10n.learnConversationsSubtitle,
            location: AppRoutes.learnConversations,
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.location,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String location;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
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
        onTap: () => context.go(location),
      ),
    );
  }
}
