// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_emblem.dart';
import 'package:bogner_chess/core/rewards/lane_names.dart';
import 'package:bogner_chess/core/rewards/lane_sheet.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// All lane emblems at once, four a row, each with how far its level is,
/// and a link to the levels page. A tap on an emblem explains the lane.
/// Nothing while the levels load or fail: the overview does not wait for
/// them.
class LaneStrip extends ConsumerWidget {
  const LaneStrip({super.key});

  static const int perRow = 4;

  /// Painted art stops reading much below this; above it, room is wasted.
  static const double maxEmblem = 72;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final lanes = ref.watch(rewardsProvider(language)).value?.levels;
    if (lanes == null || lanes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xs),
                child: Text(
                  l10n.rewardsTitle.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.eyebrow(context),
                ),
              ),
            ),
            Flexible(
              child: TextButton(
                onPressed: () => context.push(AppRoutes.rewards),
                child: Text(
                  l10n.rewardsStripAll,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppSpacing.xs;
            final tile = (constraints.maxWidth - gap * (perRow - 1)) / perRow;
            final emblem = (tile - 8).clamp(40.0, maxEmblem);
            return Wrap(
              alignment: WrapAlignment.center,
              spacing: gap,
              runSpacing: AppSpacing.sm,
              children: [
                for (final lane in lanes)
                  _LaneTile(lane: lane, width: tile, emblem: emblem),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LaneTile extends StatelessWidget {
  const _LaneTile({
    required this.lane,
    required this.width,
    required this.emblem,
  });

  final LaneLevel lane;
  final double width;
  final double emblem;

  /// The share of the way to the next level; Discipline its days of 99.
  double get _progress {
    final span = lane.nextLevelAt - lane.thisLevelAt;
    if (lane.lane == RewardLane.discipline) return lane.level / 99;
    if (span <= 0) return 1;
    return ((lane.points - lane.thisLevelAt) / span).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: context.l10n.rewardsLaneA11y(
        lane.nameIn(context.l10n),
        lane.level,
      ),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: () => showLaneSheet(context, lane),
        child: SizedBox(
          width: width,
          child: Column(
            children: [
              LaneEmblem(lane: lane, size: emblem),
              Text(
                lane.nameIn(context.l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 4,
                    color: AppColors.of(context).eyebrow,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
