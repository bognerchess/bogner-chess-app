// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/share/share_card.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/confetti.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String _language(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

/// Earned ones newest first.
List<Achievement> _earned(Iterable<Achievement> all) =>
    [...all.where((a) => a.earned)]
      ..sort((a, b) => b.earnedAt!.compareTo(a.earnedAt!));

/// A badge's picture: in colour once earned, grey while open, a dark
/// silhouette with a question mark while it is a secret. A badge this build
/// has no picture for shows a rosette.
class AchievementPicture extends StatelessWidget {
  const AchievementPicture({
    required this.achievement,
    required this.size,
    super.key,
  });

  final Achievement achievement;
  final double size;

  static const _grey = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 0.45, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final picture = Image.asset(
      achievement.asset,
      width: size,
      height: size,
      errorBuilder: (_, _, _) => SizedBox.square(
        dimension: size,
        child: Icon(
          CupertinoIcons.rosette,
          size: size * 0.7,
          color: AppColors.of(context).eyebrow,
        ),
      ),
    );
    if (achievement.earned) return picture;
    if (!achievement.secret) {
      return ColorFiltered(colorFilter: _grey, child: picture);
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        ColorFiltered(
          colorFilter: ColorFilter.mode(
            muted.withValues(alpha: 0.35),
            BlendMode.srcIn,
          ),
          child: picture,
        ),
        Text(
          '?',
          style: TextStyle(
            fontSize: size * 0.4,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.surface,
          ),
        ),
      ],
    );
  }
}

/// The badges on the levels page: how many are earned, the newest ones, and
/// the way to all of them.
class AchievementsCard extends StatelessWidget {
  const AchievementsCard({required this.achievements, super.key});

  final List<Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final earned = _earned(achievements);
    final total = achievements.length;
    return Semantics(
      button: true,
      label:
          '${l10n.achievementsTitle}, '
          '${l10n.achievementsCount(earned.length, total)}',
      excludeSemantics: true,
      child: Material(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.achievements),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.achievementsCount(earned.length, total),
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_right,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : earned.length / total,
                    minHeight: 6,
                    color: AppColors.of(context).eyebrow,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (earned.isEmpty)
                  Text(
                    l10n.achievementsNoneEarned,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      const side = 56.0;
                      const gap = AppSpacing.sm;
                      final fit = ((constraints.maxWidth + gap) / (side + gap))
                          .floor();
                      return Row(
                        children: [
                          for (final (i, a) in earned.take(fit).indexed) ...[
                            if (i > 0) const SizedBox(width: gap),
                            AchievementPicture(achievement: a, size: side),
                          ],
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Every badge in one grid, in catalogue order: earned ones in colour, open
/// ones grey with their progress, secret ones as "???". A tap opens the badge.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = rewardsProvider(_language(context));
    final Widget body = switch (ref.watch(provider)) {
      // Value first: a reload keeps the page instead of a spinner.
      AsyncValue(:final value?) => _Grid(achievements: value.achievements),
      AsyncError() => ErrorRetry(onRetry: () => ref.invalidate(provider)),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(title: context.l10n.achievementsTitle, body: body);
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.achievements});

  final List<Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Catalogue order: the server's order within each category.
    final order = AchievementCategory.values;
    final sorted = [...achievements]
      ..sort(
        (a, b) =>
            order.indexOf(a.category).compareTo(order.indexOf(b.category)),
      );
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md + AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          sliver: SliverToBoxAdapter(
            child: Text(
              context.l10n.achievementsCount(
                sorted.where((a) => a.earned).length,
                sorted.length,
              ),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 96,
              mainAxisExtent: 118,
              crossAxisSpacing: AppSpacing.sm,
            ),
            itemCount: sorted.length,
            itemBuilder: (context, i) => _Tile(achievement: sorted[i]),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final a = achievement;
    final counter = !a.earned && !a.secret && a.target > 1;
    return Semantics(
      button: true,
      label: a.earned
          ? l10n.achievementsTileEarned(a.name)
          : l10n.achievementsTileOpen(a.name),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: () => showAchievementSheet(context, a),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xs),
            AchievementPicture(achievement: a, size: 64),
            const SizedBox(height: AppSpacing.xs),
            Text(
              a.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: a.earned ? null : theme.colorScheme.onSurfaceVariant,
                fontWeight: a.isNew ? FontWeight.w700 : null,
              ),
            ),
            if (counter) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: a.progress / a.target,
                    minHeight: 3,
                    color: AppColors.of(context).eyebrow,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String? _rarityLabel(AppLocalizations l10n, AchievementRarity r) => switch (r) {
  AchievementRarity.common => l10n.achievementsRarityCommon,
  AchievementRarity.rare => l10n.achievementsRarityRare,
  AchievementRarity.epic => l10n.achievementsRarityEpic,
  AchievementRarity.legendary => l10n.achievementsRarityLegendary,
  AchievementRarity.unknown => null,
};

/// One badge: its picture, rarity, what it takes, and the date it was earned
/// with a way to share it, or how far along it is.
Future<void> showAchievementSheet(
  BuildContext context,
  Achievement achievement,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _AchievementSheet(achievement: achievement),
);

class _AchievementSheet extends StatelessWidget {
  const _AchievementSheet({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final a = achievement;
    final rarity = _rarityLabel(l10n, a.rarity);
    final muted = theme.colorScheme.onSurfaceVariant;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: AchievementPicture(achievement: a, size: 160)),
            const SizedBox(height: AppSpacing.md),
            if (rarity != null && !a.secret)
              Text(
                rarity.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppText.eyebrow(context),
              ),
            Text(
              a.name,
              textAlign: TextAlign.center,
              style: AppText.serif(context, 26),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              a.description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: AppSpacing.md),
            if (a.earnedAt case final at?) ...[
              Text(
                l10n.achievementsEarnedOn(
                  DateFormat.yMMMd(l10n.localeName).format(at.toLocal()),
                ),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: () => showShareCardSheet(
                  context,
                  card: AchievementShareCard(achievement: a),
                  text: l10n.achievementsShareText(a.name, appLink),
                ),
                icon: const Icon(CupertinoIcons.share),
                label: Text(l10n.achievementsShareButton),
              ),
            ] else if (a.target > 1 && !a.secret) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: a.progress / a.target,
                  minHeight: 6,
                  color: AppColors.of(context).eyebrow,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.rewardsProgress(a.progress, a.target),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A shared badge: its picture large, with name and what it took.
class AchievementShareCard extends StatelessWidget {
  const AchievementShareCard({required this.achievement, super.key});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) => ShareCardFrame(
    title: context.l10n.achievementsShareCardTitle,
    child: Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AchievementPicture(achievement: achievement, size: 190),
            const SizedBox(height: AppSpacing.sm),
            Text(
              achievement.name,
              textAlign: TextAlign.center,
              style: AppText.serif(context, 24),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// The badges earned since the last look, one page each: swipe through
/// them, each with what it was earned for. The day the badges arrive, a
/// player who has trained for months gets one sheet, not a sheet per badge.
/// Confetti over it as it opens.
Future<void> showNewAchievementsSheet(
  BuildContext context,
  List<Achievement> fresh,
) {
  final sheet = showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _NewAchievementsSheet(fresh: _earned(fresh)),
  );
  // After the sheet's route, so on top of it.
  showConfetti(context);
  return sheet;
}

class _NewAchievementsSheet extends StatefulWidget {
  const _NewAchievementsSheet({required this.fresh});

  final List<Achievement> fresh;

  @override
  State<_NewAchievementsSheet> createState() => _NewAchievementsSheetState();
}

class _NewAchievementsSheetState extends State<_NewAchievementsSheet> {
  final PageController _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fresh = widget.fresh;
    final last = _page >= fresh.length - 1;
    final height = MediaQuery.sizeOf(context).height;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.achievementsNewTitle(fresh.length),
              textAlign: TextAlign.center,
              style: AppText.serif(context, 26),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: (height * 0.4).clamp(280.0, 360.0),
              child: PageView(
                controller: _pages,
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  for (final a in fresh) _NewAchievementPage(achievement: a),
                ],
              ),
            ),
            if (fresh.length > 1) ...[
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                label: l10n.achievementsNewPage(_page + 1, fresh.length),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < fresh.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _page ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: last
                  ? () => Navigator.of(context).pop()
                  : () => unawaited(
                      _pages.nextPage(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      ),
                    ),
              child: Text(
                last ? l10n.achievementsNewDone : l10n.achievementsNewNext,
              ),
            ),
            TextButton(
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                unawaited(router.push(AppRoutes.achievements));
              },
              child: Text(l10n.achievementsShowAll),
            ),
          ],
        ),
      ),
    );
  }
}

/// One new badge: picture, rarity, name, what it was earned for and when.
class _NewAchievementPage extends StatelessWidget {
  const _NewAchievementPage({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final a = achievement;
    final rarity = _rarityLabel(l10n, a.rarity);
    return SingleChildScrollView(
      child: Column(
        children: [
          AchievementPicture(achievement: a, size: 140),
          const SizedBox(height: AppSpacing.sm),
          if (rarity != null)
            Text(rarity.toUpperCase(), style: AppText.eyebrow(context)),
          Text(
            a.name,
            textAlign: TextAlign.center,
            style: AppText.serif(context, 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.achievementsEarnedFor.toUpperCase(),
            style: AppText.eyebrow(context),
          ),
          const SizedBox(height: 2),
          Text(
            a.description,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          if (a.earnedAt case final at?) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.achievementsEarnedOn(
                DateFormat.yMMMd(l10n.localeName).format(at.toLocal()),
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ],
      ),
    );
  }
}
