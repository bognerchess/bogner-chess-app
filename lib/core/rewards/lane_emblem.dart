// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:material_ui/material_ui.dart';

/// A lane's emblem for its tier (`assets/lanes/<lane>_<tier>.png`, wood at
/// level 1 to legendary at 99), with the level drawn on a coin at its foot
/// and a ring around the coin that fills towards the next level. The art
/// never carries the number, so one image serves every level of a tier.
/// Sizes and colours: `assets/lanes/PROVENANCE.md`.
class LaneEmblem extends StatelessWidget {
  const LaneEmblem({required this.lane, this.size = 96, super.key});

  final LaneLevel lane;

  /// The emblem's width and height; painted art needs about 96 to read.
  final double size;

  static String assetOf(RewardLane lane, int tier) =>
      'assets/lanes/${lane.asset}_${tier.toString().padLeft(2, '0')}.png';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final coin = _CoinColors.of(lane.tier);
    // The coin is centred at 90 % of the emblem's height, so the box is a
    // little taller than the emblem.
    return SizedBox(
      width: size,
      height: size * 1.12,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          // The shields' faces are near-black: a soft light behind them in
          // dark mode keeps their outline from melting into the background.
          if (dark)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.14),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          Image.asset(
            assetOf(lane.lane, lane.tier),
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => SizedBox(
              width: size,
              height: size,
              child: Icon(
                Icons.shield_outlined,
                size: size * 0.7,
                color: coin.ring,
              ),
            ),
          ),
          Positioned(
            top: size * 0.68,
            child: CustomPaint(
              size: Size.square(size * 0.44),
              painter: _CoinPainter(
                level: lane.level,
                progress: lane.progress,
                colors: coin,
                ringTrack: dark
                    ? Colors.white.withValues(alpha: 0.18)
                    : Colors.black.withValues(alpha: 0.12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The coin's colours per tier, as in `PROVENANCE.md`.
class _CoinColors {
  const _CoinColors(this.ring, this.face, this.number);

  final Color ring;
  final Color face;
  final Color number;

  static const _gold = _CoinColors(
    Color(0xFF775A19),
    Color(0xFFFED488),
    Color(0xFF032121),
  );

  static _CoinColors of(int tier) => switch (tier) {
    < 10 => const _CoinColors(
      Color(0xFF5C3A1E),
      Color(0xFFC48C5A),
      Color(0xFF28180A),
    ),
    < 20 => const _CoinColors(
      Color(0xFF5C4414),
      Color(0xFFB2803C),
      Color(0xFF1E1405),
    ),
    < 30 => const _CoinColors(
      Color(0xFF32363A),
      Color(0xFF787E84),
      Color(0xFF0F1214),
    ),
    < 40 => const _CoinColors(
      Color(0xFF464C52),
      Color(0xFFBEC6CE),
      Color(0xFF14181C),
    ),
    < 50 => const _CoinColors(
      Color(0xFF787C82),
      Color(0xFFE8EAEE),
      Color(0xFF1E2024),
    ),
    < 99 => _gold,
    _ => const _CoinColors(
      Color(0xFF032121),
      Color(0xFF57F2C8),
      Color(0xFF032121),
    ),
  };
}

class _CoinPainter extends CustomPainter {
  _CoinPainter({
    required this.level,
    required this.progress,
    required this.colors,
    required this.ringTrack,
  });

  final int level;
  final double progress;
  final _CoinColors colors;
  final Color ringTrack;

  static const _mint = Color(0xFF57F2C8);
  static const _outline = Color(0xFF032121);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.width / 2;
    final ringWidth = outer * 0.16;
    final ringRadius = outer - ringWidth / 2;
    final coinRadius = outer - ringWidth - outer * 0.04;

    // The progress ring: a faint track, the filled part in mint from the top.
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, ringRadius, ring..color = ringTrack);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringRadius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        ring..color = _mint,
      );
    }

    // The coin: outline, rim in the tier's metal, face, number.
    final rim = coinRadius * 0.14;
    canvas
      ..drawCircle(center, coinRadius + 1.5, Paint()..color = _outline)
      ..drawCircle(center, coinRadius, Paint()..color = colors.ring)
      ..drawCircle(center, coinRadius - rim, Paint()..color = colors.face);

    final text = TextPainter(
      text: TextSpan(
        text: '$level',
        style: TextStyle(
          color: colors.number,
          fontWeight: FontWeight.w800,
          // Two digits always fit inside the face.
          fontSize: coinRadius * (level >= 10 ? 0.95 : 1.1),
          height: 1,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, center - Offset(text.width / 2, text.height / 2));
  }

  @override
  bool shouldRepaint(_CoinPainter old) =>
      old.level != level ||
      old.progress != progress ||
      old.colors != colors ||
      old.ringTrack != ringTrack;
}
