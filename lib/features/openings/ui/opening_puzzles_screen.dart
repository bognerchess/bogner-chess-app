// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session_view.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/features/openings/ui/trainer_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Tactics from games of [white]'s lines in the opening [family].
class OpeningPuzzlesScreen extends StatelessWidget {
  const OpeningPuzzlesScreen({
    required this.white,
    required this.family,
    super.key,
  });

  final bool white;
  final String family;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: context.l10n.openingPuzzlesTitle,
      body: TrainerData(
        trainerKey: trainerKeyOf(context, white: white),
        builder: (context, data) => PuzzleSessionView(
          source: OpeningPuzzleSource(
            white: white,
            openings:
                (data.families
                            .where((f) => f.opening == family)
                            .firstOrNull
                            ?.puzzleOpenings ??
                        [family])
                    .join('\n'),
          ),
          header: (run) => context.l10n.openingPuzzlesFrom(
            _variationOf(run.puzzle.opening) ?? family,
          ),
          emptyMessage: context.l10n.openingPuzzlesEmptyMessage,
        ),
      ),
    );
  }
}

/// "Italian Game: Giuoco Piano, Main Line" → "Giuoco Piano, Main Line".
String? _variationOf(String? name) {
  if (name == null) return null;
  final colon = name.indexOf(':');
  return colon < 0 ? name : name.substring(colon + 1).trim();
}
