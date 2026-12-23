// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/rewards/lane_point_note.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The session above the board: right, wrong, the streak and its record,
/// the Strength gained ([showStrength]) or the points over all lanes
/// ([showPoints]), and the tactics rating.
class PuzzleTallyRow extends StatelessWidget {
  const PuzzleTallyRow({
    required this.tally,
    required this.showStrength,
    this.showPoints = false,
    super.key,
  });

  final PuzzleTally tally;
  final bool showStrength;
  final bool showPoints;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final style = theme.textTheme.labelLarge;
    Widget item(IconData icon, Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
    );
    final muted = theme.colorScheme.onSurfaceVariant;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        item(
          CupertinoIcons.checkmark_circle_fill,
          colors.success,
          l10n.puzzleTallyRight(tally.right),
        ),
        item(
          CupertinoIcons.xmark_circle_fill,
          theme.colorScheme.error,
          l10n.puzzleTallyWrong(tally.wrong),
        ),
        if (tally.streak > 1)
          item(
            CupertinoIcons.flame_fill,
            colors.eyebrow,
            l10n.puzzleTallyStreak(tally.streak),
          ),
        if (tally.bestStreak case final best? when best > 0)
          item(CupertinoIcons.rosette, muted, l10n.puzzleTallyBest(best)),
        if (showStrength && !tally.isEmpty)
          item(
            CupertinoIcons.bolt_fill,
            tally.points >= 0 ? colors.success : theme.colorScheme.error,
            l10n.puzzleTallyStrength(signedPoints(context, tally.points)),
          )
        else if (showPoints && !tally.isEmpty)
          item(
            CupertinoIcons.bolt_fill,
            colors.success,
            l10n.puzzleTallyPoints(signedPoints(context, tally.points)),
          ),
        if (tally.rating case final rating?)
          item(
            CupertinoIcons.chart_bar_fill,
            muted,
            l10n.puzzleTallyRating(rating),
          ),
        if (tally.level case final level?)
          item(CupertinoIcons.speedometer, muted, l10n.puzzleTallyLevel(level)),
      ],
    );
  }
}

/// "Level up to 1560" under a puzzle of adaptive tactics: [step] is how its
/// result moved the level, now [level].
class AdaptiveLevelNote extends StatelessWidget {
  const AdaptiveLevelNote({required this.step, required this.level, super.key});

  final int step;
  final int level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final up = step >= 0;
    final color = up
        ? AppColors.of(context).success
        : theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            up
                ? CupertinoIcons.arrow_up_right
                : CupertinoIcons.arrow_down_right,
            size: 18,
            color: color,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              up ? l10n.puzzleLevelUp(level) : l10n.puzzleLevelDown(level),
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Streak 4: points ×1.2" under a solve whose points the streak raised.
class StreakBonusNote extends StatelessWidget {
  const StreakBonusNote({
    required this.factor,
    required this.streak,
    super.key,
  });

  final double factor;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final multiplier = NumberFormat(
      '0.0#',
      Localizations.localeOf(context).toString(),
    ).format(factor);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Row(
        children: [
          Icon(CupertinoIcons.flame_fill, size: 18, color: colors.eyebrow),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              context.l10n.puzzleStreakBonus(streak, multiplier),
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// "0:42 this puzzle · 12:03 session", ticking each second. The clocks are
/// the session's: they stand still while the app is in the background.
class PuzzleClockRow extends StatefulWidget {
  const PuzzleClockRow({
    required this.puzzleTime,
    required this.sessionTime,
    super.key,
  });

  final Duration Function() puzzleTime;
  final Duration Function() sessionTime;

  @override
  State<PuzzleClockRow> createState() => _PuzzleClockRowState();
}

class _PuzzleClockRowState extends State<PuzzleClockRow> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final style = theme.textTheme.labelMedium?.copyWith(
      color: muted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Row(
      children: [
        Icon(CupertinoIcons.timer, size: 14, color: muted),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            l10n.puzzleClock(
              clockText(widget.puzzleTime()),
              clockText(widget.sessionTime()),
            ),
            style: style,
          ),
        ),
      ],
    );
  }
}

/// 0:42, 12:03, 1:02:03.
String clockText(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60);
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}
