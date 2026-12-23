// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/progress_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';

/// The name of [lane] in the app's language. The server sends a label too,
/// but only in the languages it knows; the lanes are a fixed set, so the app
/// names them itself and every screen says the same word. [fallback] is for
/// a lane this build does not know.
String laneNameOf(AppLocalizations l10n, RewardLane lane, {String? fallback}) =>
    lane == RewardLane.unknown
    ? fallback ?? ''
    : l10n.rewardsLaneName(lane.name);

extension LaneLevelName on LaneLevel {
  /// The lane's name in the app's language; the server's label for a lane
  /// this build does not know.
  String nameIn(AppLocalizations l10n) =>
      laneNameOf(l10n, lane, fallback: label);
}
