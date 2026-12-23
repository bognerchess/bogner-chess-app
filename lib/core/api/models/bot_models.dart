// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/game/game_metadata.dart' show PlayerColor;
import 'package:flutter/foundation.dart';

/// A bot the user made: Maia 3 at [elo], optionally playing [opening].
@immutable
class Bot {
  const Bot({
    required this.id,
    required this.name,
    required this.elo,
    this.playerColor,
    this.opening,
    this.openingLineOnly = false,
  });

  /// What [toJson] wrote; null for anything else.
  static Bot? fromJson(Object? json) => switch (json) {
    {'id': final String id, 'name': final String name, 'elo': final int elo} =>
      Bot(
        id: id,
        name: name,
        elo: elo,
        playerColor: PlayerColor.fromWireName(json['playerColor']),
        opening: switch (json['opening']) {
          final String opening => opening,
          _ => null,
        },
        openingLineOnly: json['openingLineOnly'] == true,
      ),
    _ => null,
  };

  static const int minElo = 600;
  static const int maxElo = 2600;

  final String id;
  final String name;
  final int elo;

  /// The side the user plays; null: random each game.
  final PlayerColor? playerColor;

  /// An opening name from the bot's book ("Sicilian Defense" or
  /// "Sicilian Defense: Najdorf Variation"); null: no opening.
  final String? opening;

  /// True: the bot plays just the line named [opening]. False: any line
  /// under that name, a different one from game to game.
  final bool openingLineOnly;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'elo': elo,
    'playerColor': ?playerColor?.wireName,
    'opening': ?opening,
    if (openingLineOnly) 'openingLineOnly': true,
  };

  @override
  bool operator ==(Object other) =>
      other is Bot &&
      other.id == id &&
      other.name == name &&
      other.elo == elo &&
      other.playerColor == playerColor &&
      other.opening == opening &&
      other.openingLineOnly == openingLineOnly;

  @override
  int get hashCode =>
      Object.hash(id, name, elo, playerColor, opening, openingLineOnly);
}

/// What the editor saves: a new bot when [id] is null.
@immutable
class BotDraft {
  const BotDraft({
    this.id,
    required this.name,
    required this.elo,
    this.playerColor,
    this.opening,
    this.openingLineOnly = false,
  });

  final String? id;
  final String name;
  final int elo;
  final PlayerColor? playerColor;
  final String? opening;
  final bool openingLineOnly;
}
