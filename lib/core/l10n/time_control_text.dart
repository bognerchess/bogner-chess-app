// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/game/time_control.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';

/// "Rapid · 15+10", or whichever half is known.
String timeControlText(AppLocalizations l10n, TimeControl control) {
  final kind = switch (control.kind) {
    TimeControlKind.classical => l10n.metadataTimeControlClassical,
    TimeControlKind.rapid => l10n.metadataTimeControlRapid,
    TimeControlKind.blitz => l10n.metadataTimeControlBlitz,
    TimeControlKind.bullet => l10n.metadataTimeControlBullet,
    TimeControlKind.other => null,
  };
  final detail = control.detail;
  if (kind == null) {
    return detail ?? l10n.metadataTimeControlOther;
  }
  return detail == null ? kind : '$kind · $detail';
}
