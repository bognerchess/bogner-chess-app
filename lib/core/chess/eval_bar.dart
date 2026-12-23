// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:bogner_chess/core/analysis/eval_score.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:material_ui/material_ui.dart';

/// The vertical bar beside the board: White's share of the winning chances,
/// with White's end at the bottom when the board shows White at the bottom.
class EvalBar extends StatelessWidget {
  const EvalBar({
    super.key,
    required this.eval,
    required this.height,
    required this.orientation,
    required this.semanticLabel,
  });

  static const double width = 14;

  final EvalScore eval;
  final double height;
  final Side orientation;
  final String semanticLabel;

  /// White's share, 0 to 1, from the usual logistic curve on centipawns.
  static double whiteShare(EvalScore eval) {
    if (eval.isMate) {
      return switch (eval.mateWinner) {
        Side.white => 1,
        Side.black => 0,
        null => 0.5,
      };
    }
    final cp = eval.whitePovCentipawnsClamped();
    return 1 / (1 + math.exp(-0.00368208 * cp));
  }

  /// "+1.2", "−0.4", "M3".
  static String label(EvalScore eval) {
    if (eval.isMate) return 'M${eval.mate!.abs()}';
    final pawns = eval.whitePovCentipawnsClamped() / 100;
    final text = pawns.abs().toStringAsFixed(pawns.abs() >= 10 ? 0 : 1);
    return pawns > 0 ? '+$text' : (pawns < 0 ? '−$text' : text);
  }

  @override
  Widget build(BuildContext context) {
    const whiteColor = Color(0xFFF1EFEA);
    const blackColor = Color(0xFF45423E);
    final share = whiteShare(eval);
    final whiteAtBottom = orientation == Side.white;
    final whiteLeads = share >= 0.5;
    final text = Text(
      label(eval),
      textAlign: TextAlign.center,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: 8,
        fontWeight: FontWeight.w700,
        height: 1,
        color: whiteLeads ? blackColor : whiteColor,
      ),
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              const Positioned.fill(child: ColoredBox(color: blackColor)),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                left: 0,
                right: 0,
                top: whiteAtBottom ? height * (1 - share) : 0,
                bottom: whiteAtBottom ? 0 : height * (1 - share),
                child: const ColoredBox(color: whiteColor),
              ),
              // The number sits at the leading side's end.
              Positioned(
                left: 0,
                right: 0,
                top: whiteLeads == whiteAtBottom ? null : 3,
                bottom: whiteLeads == whiteAtBottom ? 3 : null,
                child: FittedBox(fit: BoxFit.scaleDown, child: text),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
