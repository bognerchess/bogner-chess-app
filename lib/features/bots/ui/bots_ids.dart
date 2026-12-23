// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Accessibility identifiers of the bot screens, for tests and UI automation.
abstract final class BotsIds {
  static const String create = 'bots-create';
  static const String list = 'bots-list';
  static const String name = 'bot-name';
  static const String elo = 'bot-elo';
  static const String opening = 'bot-opening';
  static const String lines = 'bot-lines';
  static const String save = 'bot-save';
  static const String delete = 'bot-delete';
  static const String status = 'bot-game-status';
  static const String resign = 'bot-game-resign';
  static const String analyse = 'bot-game-analyse';
  static const String saveOnly = 'bot-game-save-only';
  static const String playAgain = 'bot-game-again';
  static const String confirmResign = 'bot-game-confirm-resign';
  static const String confirmLeave = 'bot-game-confirm-leave';
  static const String confirmDelete = 'bot-confirm-delete';

  static const String first = 'bot-game-first';
  static const String previous = 'bot-game-previous';
  static const String next = 'bot-game-next';
  static const String last = 'bot-game-last';

  /// The move that leads to the board after [ply] plies.
  static String move(int ply) => 'bot-game-move-$ply';

  static String bot(String id) => 'bot-$id';
  static String edit(String id) => 'bot-edit-$id';
}
