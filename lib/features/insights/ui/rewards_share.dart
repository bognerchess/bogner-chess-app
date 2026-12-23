// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/share/share_card.dart';
import 'package:bogner_chess/features/insights/ui/lane_radar.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the radar's share card as it will be sent, with a button that
/// shares it.
Future<void> showRewardsShareSheet(
  BuildContext context,
  List<LaneLevel> levels,
) => showShareCardSheet(
  context,
  card: RewardsShareCard(levels: levels),
  text: context.l10n.rewardsShareText(appLink),
);

/// The radar's picture: the lanes with their emblems.
class RewardsShareCard extends StatelessWidget {
  const RewardsShareCard({required this.levels, super.key});

  final List<LaneLevel> levels;

  @override
  Widget build(BuildContext context) => ShareCardFrame(
    title: context.l10n.rewardsShareCardTitle,
    child: LaneRadar(levels: levels),
  );
}
