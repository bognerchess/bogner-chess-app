// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/pgn/pgn_import.dart';

/// Games the server takes per import call.
const int importBatchSize = 500;

/// The games of a PGN file sorted by whether the opponent played in them.
class OpponentImportPlan {
  const OpponentImportPlan({
    required this.games,
    required this.notTheirs,
    required this.unreadable,
  });

  /// The opponent's games, with their side.
  final List<OpponentGameDraft> games;

  /// Games without the opponent's name in White or Black.
  final int notTheirs;

  /// Games that did not replay.
  final int unreadable;
}

/// Finds the opponent's games in [pgn] by their last name in the White or
/// Black tag (case and accents of the first letters do not matter much in
/// databases, so the match is on the lower-case last name). A file without
/// player tags is taken as the opponent's games with [fallbackColor].
OpponentImportPlan planOpponentImport(
  String pgn, {
  required Opponent opponent,
  PlayerColor? fallbackColor,
}) {
  final parsed = parsePgnText(pgn);
  final name = _normalised(opponent.lastName);
  final games = <OpponentGameDraft>[];
  var notTheirs = 0;
  var unreadable = 0;
  for (final game in parsed.games) {
    switch (game) {
      case PgnRejectedGame():
        unreadable++;
      case final PgnImportedGame game:
        if (game.sanMoves.isEmpty) {
          unreadable++;
          continue;
        }
        final white = _normalised(game.headers['White'] ?? '');
        final black = _normalised(game.headers['Black'] ?? '');
        final PlayerColor? color;
        if (name.isNotEmpty && white.contains(name) && !black.contains(name)) {
          color = PlayerColor.white;
        } else if (name.isNotEmpty &&
            black.contains(name) &&
            !white.contains(name)) {
          color = PlayerColor.black;
        } else if (white.isEmpty && black.isEmpty) {
          color = fallbackColor;
        } else {
          color = null;
        }
        if (color == null) {
          notTheirs++;
          continue;
        }
        final event = game.headers['Event']?.trim();
        games.add(
          OpponentGameDraft(
            color: color,
            moves: game.movetext,
            result: game.result == '*' ? null : game.result,
            playedOn: GameDate.tryParsePgn(game.headers['Date']),
            event: event == null || event.isEmpty || event == '?'
                ? null
                : event.length > 200
                ? event.substring(0, 200)
                : event,
          ),
        );
    }
  }
  return OpponentImportPlan(
    games: games,
    notTheirs: notTheirs,
    unreadable: unreadable + (parsed.error == null ? 0 : 1),
  );
}

String _normalised(String name) => name.trim().toLowerCase();
