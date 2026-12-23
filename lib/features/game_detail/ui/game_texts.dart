// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:intl/intl.dart';

export 'package:bogner_chess/core/l10n/time_control_text.dart';

/// "1-0 · You won", "½-½ · Draw", or just the token when the outcome for the
/// user is not known. Null for a game without a result.
String? resultLine(
  AppLocalizations l10n,
  GameResult result,
  PlayerColor playerColor,
) {
  if (result == GameResult.unknown) {
    return null;
  }
  final token = result == GameResult.draw ? '½-½' : result.pgn;
  final outcome = switch (result) {
    GameResult.draw => l10n.gameDetailOutcomeDraw,
    GameResult.whiteWins =>
      playerColor == PlayerColor.white
          ? l10n.gameDetailOutcomeWin
          : l10n.gameDetailOutcomeLoss,
    GameResult.blackWins =>
      playerColor == PlayerColor.black
          ? l10n.gameDetailOutcomeWin
          : l10n.gameDetailOutcomeLoss,
    GameResult.unknown => null,
  };
  return outcome == null ? token : '$token · $outcome';
}

String formatGameDate(AppLocalizations l10n, GameDate date) =>
    DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime());

/// "Sep 12, 2026 6:42 PM": the day and time a game ended, in the device's
/// time zone.
String formatGameTime(AppLocalizations l10n, DateTime playedAt) =>
    DateFormat.yMMMd(l10n.localeName).add_jm().format(playedAt.toLocal());

/// A reset instant for the limit sheet, in the device's time zone: "00:00"
/// when it is within a day, else "1 Oct, 00:00".
String formatResetAt(AppLocalizations l10n, DateTime resetAt, DateTime now) {
  final local = resetAt.toLocal();
  final time = DateFormat.jm(l10n.localeName).format(local);
  if (local.difference(now).inHours < 24) {
    return time;
  }
  return '${DateFormat.MMMd(l10n.localeName).format(local)}, $time';
}
