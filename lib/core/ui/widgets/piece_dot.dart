// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:material_ui/material_ui.dart';

/// A white or a black disc for a player's colour. Not an icon: an icon takes
/// the text colour, and in the dark theme a filled icon reads as white and a
/// hollow one as black.
class PieceDot extends StatelessWidget {
  const PieceDot(this.color, {super.key, this.size = 18});

  final PlayerColor color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color == PlayerColor.white
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF000000),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1.5,
        ),
      ),
    );
  }
}
