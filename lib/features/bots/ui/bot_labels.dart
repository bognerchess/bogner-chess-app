// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/bot_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart' show PlayerColor;
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// "Rating 1500 · Sicilian Defense: Najdorf Variation · You play White".
String botSummary(BuildContext context, Bot bot) {
  final l10n = context.l10n;
  return [
    l10n.botRating(bot.elo),
    bot.opening ?? l10n.botAnyOpening,
    switch (bot.playerColor) {
      PlayerColor.white => l10n.botSideWhite,
      PlayerColor.black => l10n.botSideBlack,
      null => l10n.botSideRandom,
    },
  ].join(' · ');
}
