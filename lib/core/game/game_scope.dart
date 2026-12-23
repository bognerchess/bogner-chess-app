// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Whose games the app shows: the user's own, or those of one Chess.com or
/// Lichess account, which the server fetches from the site.
library;

import 'package:flutter/foundation.dart';

/// A site whose public games the server fetches. [key] prefixes the client
/// game id of such a game (`chesscom:<id>`), and the keys of what the phone
/// stores.
enum OnlineSite {
  chessCom('chesscom', 'Chess.com'),
  lichess('lichess', 'Lichess');

  const OnlineSite(this.key, this.label);

  final String key;

  /// The site's name, only to say where games come from.
  final String label;

  /// The site whose games carry [clientGameId], or null for the user's own.
  static OnlineSite? ofClientGameId(String? clientGameId) {
    if (clientGameId == null) return null;
    for (final site in values) {
      if (clientGameId.startsWith('${site.key}:')) return site;
    }
    return null;
  }
}

/// The games the app is scoped to: the user's own, or one account on a site.
@immutable
class GameScope {
  const GameScope.own() : site = null, account = null;

  const GameScope.online(OnlineSite this.site, String this.account);

  /// Null for the user's own games.
  final OnlineSite? site;

  /// The username on [site], lower case; null for the user's own games.
  final String? account;

  bool get isOwn => site == null;

  /// How the scope is stored: `own`, or `<site>:<account>`.
  String get key => switch (site) {
    null => 'own',
    final site => '${site.key}:$account',
  };

  static GameScope? parse(String? key) {
    if (key == null) return null;
    if (key == 'own') return const GameScope.own();
    for (final site in OnlineSite.values) {
      final prefix = '${site.key}:';
      if (key.startsWith(prefix) && key.length > prefix.length) {
        return GameScope.online(site, key.substring(prefix.length));
      }
    }
    return null;
  }

  /// Whether a game with [clientGameId], played by [playerName] on the
  /// user's side of the board, belongs here. A game from a site belongs to
  /// the account whose name is on the user's side, as on the server.
  bool contains({required String? clientGameId, required String? playerName}) {
    final from = OnlineSite.ofClientGameId(clientGameId);
    if (site == null) return from == null;
    return from == site && playerName?.trim().toLowerCase() == account;
  }

  @override
  bool operator ==(Object other) =>
      other is GameScope && other.site == site && other.account == account;

  @override
  int get hashCode => Object.hash(site, account);

  @override
  String toString() => 'GameScope($key)';
}
