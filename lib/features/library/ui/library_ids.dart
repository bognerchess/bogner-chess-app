// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Semantics identifiers of the library (`accessibilityIdentifier` on iOS).
abstract final class LibraryIds {
  static const String search = 'library-search';
  static const String dateFilter = 'library-date-filter';
  static const String botFilter = 'library-bot-filter';
  static const String banner = 'library-banner';
  static const String fetching = 'library-fetching';
  static const String list = 'library-list';

  static String game(String gameId) => 'library-game-$gameId';
  static String draft(String draftId) => 'library-draft-$draftId';
  static String month(String key) => 'library-month-$key';
}
