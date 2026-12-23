// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:intl/intl.dart';

String patternName(AppLocalizations l10n, MistakePattern pattern) =>
    switch (pattern) {
      MistakePattern.ignoredThreat => l10n.mistakeIgnoredThreat,
      MistakePattern.hungPiece => l10n.mistakeHungPiece,
      MistakePattern.allowedTactic => l10n.mistakeAllowedTactic,
      MistakePattern.badTrade => l10n.mistakeBadTrade,
      MistakePattern.missedPunishment => l10n.mistakeMissedPunishment,
      MistakePattern.missedTactic => l10n.mistakeMissedTactic,
      MistakePattern.kingSafety => l10n.mistakeKingSafety,
      MistakePattern.deeperTactic => l10n.mistakeDeeperTactic,
      MistakePattern.opening => l10n.mistakeOpening,
      MistakePattern.positional => l10n.mistakePositional,
      MistakePattern.endgame => l10n.mistakeEndgame,
      MistakePattern.other => l10n.mistakeOther,
    };

String patternTip(AppLocalizations l10n, MistakePattern pattern) =>
    switch (pattern) {
      MistakePattern.ignoredThreat => l10n.mistakeIgnoredThreatTip,
      MistakePattern.hungPiece => l10n.mistakeHungPieceTip,
      MistakePattern.allowedTactic => l10n.mistakeAllowedTacticTip,
      MistakePattern.badTrade => l10n.mistakeBadTradeTip,
      MistakePattern.missedPunishment => l10n.mistakeMissedPunishmentTip,
      MistakePattern.missedTactic => l10n.mistakeMissedTacticTip,
      MistakePattern.kingSafety => l10n.mistakeKingSafetyTip,
      MistakePattern.deeperTactic => l10n.mistakeDeeperTacticTip,
      MistakePattern.opening => l10n.mistakeOpeningTip,
      MistakePattern.positional => l10n.mistakePositionalTip,
      MistakePattern.endgame => l10n.mistakeEndgameTip,
      MistakePattern.other => l10n.mistakeOtherTip,
    };

String circumstanceName(AppLocalizations l10n, MistakeCircumstance c) =>
    switch (c) {
      MistakeCircumstance.threwWin => l10n.mistakeThrewWin,
      MistakeCircumstance.tilt => l10n.mistakeTilt,
      MistakeCircumstance.timeTrouble => l10n.mistakeTimeTrouble,
      MistakeCircumstance.rushed => l10n.mistakeRushed,
    };

String circumstanceHint(AppLocalizations l10n, MistakeCircumstance c) =>
    switch (c) {
      MistakeCircumstance.threwWin => l10n.mistakeThrewWinHint,
      MistakeCircumstance.tilt => l10n.mistakeTiltHint,
      MistakeCircumstance.timeTrouble => l10n.mistakeTimeTroubleHint,
      MistakeCircumstance.rushed => l10n.mistakeRushedHint,
    };

/// The name of a game's pace: "Blitz", "Rapid", ...
String paceName(AppLocalizations l10n, TimeControlKind pace) => switch (pace) {
  TimeControlKind.classical => l10n.metadataTimeControlClassical,
  TimeControlKind.rapid => l10n.metadataTimeControlRapid,
  TimeControlKind.blitz => l10n.metadataTimeControlBlitz,
  TimeControlKind.bullet => l10n.metadataTimeControlBullet,
  TimeControlKind.other => l10n.metadataTimeControlOther,
};

/// "1,4" in German, "1.4" in English.
String perGameText(AppLocalizations l10n, double value) =>
    NumberFormat('0.0', l10n.localeName).format(value);
