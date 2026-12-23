// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_emblem.dart';
import 'package:bogner_chess/core/rewards/lane_names.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

/// The lane levels on one radar, each axis 0 to 99 (Discipline's days of the
/// last 99 share the scale). At each axis tip stand the lane's emblem, its
/// name and its level. The radar takes whatever room the tips leave, so it
/// is square and as wide as it is given.
class LaneRadar extends StatelessWidget {
  const LaneRadar({required this.levels, this.emblem = 40, super.key});

  final List<LaneLevel> levels;

  /// The emblems' size at the tips.
  final double emblem;

  static const double _gap = 4;

  double get _tipWidth => emblem * 2.1;

  // Emblem box (1.12 of the emblem, see LaneEmblem) and two short lines.
  double get _tipHeight => emblem * 1.12 + 34;

  /// The unit vector of axis [i], the first pointing up, then clockwise.
  Offset _axis(int i) {
    final angle = -math.pi / 2 + 2 * math.pi * i / levels.length;
    return Offset(math.cos(angle), math.sin(angle));
  }

  /// Where the tip box goes relative to its anchor: the box touches the
  /// anchor with the side that faces the centre.
  Alignment _tipAlignment(Offset axis) {
    final m = math.max(axis.dx.abs(), axis.dy.abs());
    return Alignment(-axis.dx / m, -axis.dy / m);
  }

  /// The largest radius at which every tip box still fits into [size].
  double _radius(Size size) {
    final c = size.center(Offset.zero);
    var r = math.min(c.dx, c.dy);
    for (var i = 0; i < levels.length; i++) {
      final u = _axis(i);
      final a = _tipAlignment(u);
      // The box spans [anchor - lead, anchor - lead + extent] on each axis.
      final leadX = _tipWidth * (a.x + 1) / 2;
      final leadY = _tipHeight * (a.y + 1) / 2;
      if (u.dx > 1e-6) {
        r = math.min(r, (size.width - c.dx - _tipWidth + leadX) / u.dx - _gap);
      } else if (u.dx < -1e-6) {
        r = math.min(r, (c.dx - leadX) / -u.dx - _gap);
      }
      if (u.dy > 1e-6) {
        r = math.min(
          r,
          (size.height - c.dy - _tipHeight + leadY) / u.dy - _gap,
        );
      } else if (u.dy < -1e-6) {
        r = math.min(r, (c.dy - leadY) / -u.dy - _gap);
      }
    }
    return math.max(r, 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: [
        for (final l in levels)
          context.l10n.rewardsLaneA11y(l.nameIn(context.l10n), l.level),
      ].join(', '),
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final center = size.center(Offset.zero);
            final radius = _radius(size);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _RadarPainter(
                      values: [for (final l in levels) l.level / 99],
                      radius: radius,
                      grid: theme.colorScheme.outlineVariant,
                      accent: AppColors.of(context).eyebrow,
                    ),
                  ),
                ),
                for (final (i, lane) in levels.indexed)
                  _placed(center, radius, i, _Tip(lane: lane, emblem: emblem)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _placed(Offset center, double radius, int i, Widget child) {
    final u = _axis(i);
    final a = _tipAlignment(u);
    final anchor = center + u * (radius + _gap);
    return Positioned(
      left: anchor.dx - _tipWidth * (a.x + 1) / 2,
      top: anchor.dy - _tipHeight * (a.y + 1) / 2,
      width: _tipWidth,
      height: _tipHeight,
      // Large text sizes shrink the tip instead of overflowing it.
      child: Align(
        alignment: a,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _tipWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// One axis tip: the emblem, the lane's name and its level.
class _Tip extends StatelessWidget {
  const _Tip({required this.lane, required this.emblem});

  final LaneLevel lane;
  final double emblem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LaneEmblem(lane: lane, size: emblem),
        Text(
          lane.nameIn(context.l10n),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.2,
          ),
        ),
        Text(
          '${lane.level}',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.1,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.values,
    required this.radius,
    required this.grid,
    required this.accent,
  });

  /// Each lane's level as a share of 99.
  final List<double> values;
  final double radius;
  final Color grid;
  final Color accent;

  Offset _point(Offset center, int i, double share) {
    final angle = -math.pi / 2 + 2 * math.pi * i / values.length;
    return center + Offset(math.cos(angle), math.sin(angle)) * (radius * share);
  }

  Path _polygon(Offset center, List<double> shares) {
    final path = Path();
    for (var i = 0; i < shares.length; i++) {
      final p = _point(center, i, shares[i]);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 3 || radius <= 0) return;
    final center = size.center(Offset.zero);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = grid;
    for (final ring in const [1 / 3, 2 / 3, 1.0]) {
      canvas.drawPath(_polygon(center, [for (final _ in values) ring]), line);
    }
    for (var i = 0; i < values.length; i++) {
      canvas.drawLine(center, _point(center, i, 1), line);
    }
    final shares = [for (final v in values) v.clamp(0.0, 1.0)];
    final shape = _polygon(center, shares);
    canvas
      ..drawPath(shape, Paint()..color = accent.withValues(alpha: 0.25))
      ..drawPath(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..color = accent,
      );
    final dot = Paint()..color = accent;
    for (var i = 0; i < shares.length; i++) {
      canvas.drawCircle(_point(center, i, shares[i]), 3, dot);
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.radius != radius ||
      old.grid != grid ||
      old.accent != accent ||
      !listEquals(old.values, values);
}
