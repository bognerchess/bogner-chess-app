// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_emblem.dart';
import 'package:bogner_chess/core/rewards/lane_names.dart';
import 'package:bogner_chess/core/rewards/lane_sheet.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// [points] with their sign and up to two decimals, in the app's language:
/// "+1,08", "−0,4", "+1".
String signedPoints(BuildContext context, double points) => NumberFormat(
  '+#,##0.##;\u2212#,##0.##',
  Localizations.localeOf(context).toString(),
).format(points);

/// "+1.08 Strength" after a result that earned [lane] [points] (or "−0.4
/// Strength" for one that cost them): the emblem and the bar moving to the
/// new total. The levels are reloaded first, so
/// the point is in them; nothing shows until then, or when they fail.
class LanePointNote extends ConsumerStatefulWidget {
  const LanePointNote(this.lane, {required this.points, super.key});

  final RewardLane lane;
  final double points;

  @override
  ConsumerState<LanePointNote> createState() => _LanePointNoteState();
}

class _LanePointNoteState extends ConsumerState<LanePointNote> {
  /// The levels loaded before the point was saved are still around (the
  /// overview keeps them): they are reloaded once, after the first frame.
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final provider = rewardsProvider(
      Localizations.localeOf(context).languageCode,
    );
    if (!ref.exists(provider)) {
      _ready = true;
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(provider);
      setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final rewards = ref.watch(
      rewardsProvider(Localizations.localeOf(context).languageCode),
    );
    final lane = rewards.isLoading || !_ready
        ? null
        : rewards.value?.levels.where((l) => l.lane == widget.lane).firstOrNull;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      alignment: Alignment.topCenter,
      // The note comes in under the board, where a phone's page ends: once
      // it has its size the page scrolls far enough to show all of it,
      // instead of leaving it cut off by the buttons below.
      onEnd: () {
        if (!mounted || lane == null) return;
        unawaited(
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ),
        );
      },
      child: lane == null
          ? const SizedBox(width: double.infinity)
          : _Note(lane, widget.points),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.lane, this.points);

  final LaneLevel lane;
  final double points;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final previous = lane.exactPoints - points;
    final levelUp = points > 0 && lane.level > 0 && previous < lane.thisLevelAt;
    final span = lane.nextLevelAt - lane.thisLevelAt;
    final before = levelUp || span <= 0
        ? 0.0
        : ((previous - lane.thisLevelAt) / span).clamp(0.0, 1.0);
    final gained = points >= 0;
    final status = switch (lane) {
      _ when levelUp => l10n.rewardsLevelReached(lane.level),
      LaneLevel(level: >= 99) => l10n.rewardsTopLevel(lane.points),
      _ => l10n.rewardsToNext(
        (lane.nextLevelAt - lane.exactPoints).ceil(),
        lane.level + 1,
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Material(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.md),
          onTap: () => showLaneSheet(context, lane),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                LaneEmblem(lane: lane, size: 52),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.rewardsPointEarned(
                          signedPoints(context, points),
                          lane.nameIn(l10n),
                        ),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: gained
                              ? colors.success
                              : theme.colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: before, end: lane.progress),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                                value: value,
                                minHeight: 6,
                                color: colors.eyebrow,
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
                              ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        status,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
