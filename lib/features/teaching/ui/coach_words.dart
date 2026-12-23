// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';

/// The words for the fixed values of a coach profile. The server sends codes,
/// the app holds the words, so they read the same for every coach. A code
/// this build does not know is left out.
extension CoachWords on AppLocalizations {
  /// The languages a coach can teach in, in the filter's order, each by its
  /// own name.
  static const List<String> languageCodes = ['de', 'en', 'fr'];
  static const List<String> formatCodes = ['online', 'inPerson'];
  static const List<String> levelCodes = [
    'beginner',
    'intermediate',
    'club',
    'advanced',
  ];

  String? coachLanguage(String code) => switch (code) {
    'de' => 'Deutsch',
    'en' => 'English',
    'fr' => 'Français',
    _ => null,
  };

  String? coachFormat(String code) => switch (code) {
    'online' => coachFormatOnline,
    'inPerson' => coachFormatInPerson,
    _ => null,
  };

  String? coachLevel(String code) => switch (code) {
    'beginner' => coachLevelBeginner,
    'intermediate' => coachLevelIntermediate,
    'club' => coachLevelClub,
    'advanced' => coachLevelAdvanced,
    _ => null,
  };

  String? coachAgeGroup(String code) => switch (code) {
    'kids' => coachAgeKids,
    'juniors' => coachAgeJuniors,
    'adults' => coachAgeAdults,
    _ => null,
  };

  String? coachSpecialization(String code) => switch (code) {
    'openings' => coachFocusOpenings,
    'middlegame' => coachFocusMiddlegame,
    'endgames' => coachFocusEndgames,
    'tactics' => coachFocusTactics,
    'strategy' => coachFocusStrategy,
    'calculation' => coachFocusCalculation,
    'visualization' => coachFocusVisualization,
    'gameAnalysis' => coachFocusGameAnalysis,
    'tournamentPrep' => coachFocusTournamentPrep,
    'blitz' => coachFocusBlitz,
    _ => null,
  };

  /// FIDE's trainer titles go by their names in every language; a national
  /// licence by who issued it.
  String coachLicence(String code, String? issuer) => switch (code) {
    'FST' => 'FIDE Senior Trainer',
    'FT' => 'FIDE Trainer',
    'FI' => 'FIDE Instructor',
    'DI' => 'FIDE Developmental Instructor',
    'NI' => 'FIDE National Instructor',
    'national' => issuer ?? code,
    _ => code,
  };
}
