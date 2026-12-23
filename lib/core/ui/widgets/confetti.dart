// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Confetti over the whole screen, once: a burst from the top centre that
/// falls and fades, then removes itself. Nothing when the system asks for
/// less motion. It never takes a tap.
void showConfetti(BuildContext context) {
  if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => IgnorePointer(child: Confetti(onDone: entry.remove)),
  );
  overlay.insert(entry);
}

/// The burst itself; [onDone] runs when the last piece is gone.
class Confetti extends StatefulWidget {
  const Confetti({this.onDone, this.seed, super.key});

  final VoidCallback? onDone;

  /// Fixes the pieces, for tests.
  final int? seed;

  static const Duration duration = Duration(milliseconds: 3200);

  /// The brand's gold, bronze and mint, the obsidian, and white.
  static const List<Color> colors = [
    Color(0xFFFED488),
    Color(0xFF775A19),
    Color(0xFF57F2C8),
    Color(0xFF032121),
    Color(0xFFFFFFFF),
  ];

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  static const int _count = 90;

  // Its own length always: with less motion there is no confetti at all.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Confetti.duration,
    animationBehavior: AnimationBehavior.preserve,
  );
  late final List<_Piece> _pieces = _burst(math.Random(widget.seed));

  @override
  void initState() {
    super.initState();
    unawaited(
      _controller.forward().whenComplete(() {
        if (mounted) widget.onDone?.call();
      }),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static List<_Piece> _burst(math.Random random) => [
    for (var i = 0; i < _count; i++)
      _Piece(
        // Upwards and to the sides, in screen widths and heights per second.
        vx: (random.nextDouble() - 0.5) * 1.2,
        vy: -0.5 - random.nextDouble() * 0.7,
        spin: (random.nextDouble() - 0.5) * 14,
        size: 6 + random.nextDouble() * 6,
        color: Confetti.colors[random.nextInt(Confetti.colors.length)],
        delay: random.nextDouble() * 0.15,
      ),
  ];

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: CustomPaint(painter: _ConfettiPainter(_pieces, _controller)),
  );
}

class _Piece {
  const _Piece({
    required this.vx,
    required this.vy,
    required this.spin,
    required this.size,
    required this.color,
    required this.delay,
  });

  final double vx;
  final double vy;
  final double spin;
  final double size;
  final Color color;

  /// Share of the run before it leaves.
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.progress) : super(repaint: progress);

  final List<_Piece> pieces;
  final Animation<double> progress;

  /// Screen heights per second squared.
  static const double _gravity = 0.8;

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = Confetti.duration.inMilliseconds / 1000;
    final paint = Paint();
    for (final piece in pieces) {
      final run = (progress.value - piece.delay) / (1 - piece.delay);
      if (run <= 0) continue;
      final t = run * seconds;
      final x = size.width * (0.5 + piece.vx * t);
      final y = size.height * (0.12 + piece.vy * t + 0.5 * _gravity * t * t);
      if (y > size.height + piece.size) continue;
      // The last third fades out.
      final fade = run < 2 / 3 ? 1.0 : (1 - run) * 3;
      paint.color = piece.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(piece.spin * t)
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 0.55,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.pieces != pieces;
}
