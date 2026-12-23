// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The Lichess puzzle themes the tactics trainer offers, by group. The keys
/// are Lichess's own; `tacticsTheme` in the ARB files names them.
library;

enum TacticsThemeGroup { motifs, mates, phases }

const Map<TacticsThemeGroup, List<String>> tacticsThemes = {
  TacticsThemeGroup.motifs: [
    'fork',
    'pin',
    'skewer',
    'discoveredAttack',
    'doubleCheck',
    'hangingPiece',
    'trappedPiece',
    'sacrifice',
    'deflection',
    'attraction',
    'clearance',
    'interference',
    'xRayAttack',
    'intermezzo',
    'quietMove',
    'defensiveMove',
    'capturingDefender',
    'exposedKing',
    'kingsideAttack',
    'attackingF2F7',
    'promotion',
    'advancedPawn',
  ],
  TacticsThemeGroup.mates: [
    'mateIn1',
    'mateIn2',
    'mateIn3',
    'backRankMate',
    'smotheredMate',
    'arabianMate',
    'anastasiaMate',
    'hookMate',
  ],
  TacticsThemeGroup.phases: ['opening', 'middlegame', 'endgame'],
};

/// The rating range the slider offers, and its step.
const int tacticsMinRating = 400;
const int tacticsMaxRating = 3000;
const int tacticsRatingStep = 100;

/// Where the slider starts.
const int tacticsDefaultMin = 1000;
const int tacticsDefaultMax = 1800;
