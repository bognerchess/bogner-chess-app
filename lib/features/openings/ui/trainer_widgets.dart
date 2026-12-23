// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Pieces shared by the screens of the opening trainer.
library;

import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

export 'package:bogner_chess/core/ui/widgets/trainer_panel.dart';

/// The repertoire of [white], with notes in the app's language.
TrainerKey trainerKeyOf(BuildContext context, {required bool white}) =>
    (white: white, language: Localizations.localeOf(context).languageCode);

/// The repertoire of [trainerKey] once loaded, else loading, an error or
/// the empty state. A reload keeps showing the last data.
class TrainerData extends ConsumerWidget {
  const TrainerData({
    required this.trainerKey,
    required this.builder,
    super.key,
  });

  final TrainerKey trainerKey;
  final Widget Function(BuildContext context, OpeningTrainerData data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final data = ref.watch(openingTrainerProvider(trainerKey));
    if (data.value case final value?) {
      if (value.cards == 0) {
        return EmptyState(
          icon: CupertinoIcons.book,
          title: l10n.openingTrainerEmptyTitle,
          message: l10n.openingTrainerEmptyMessage,
        );
      }
      return builder(context, value);
    }
    if (data.hasError) {
      return ErrorRetry(
        onRetry: () => ref.invalidate(openingTrainerProvider(trainerKey)),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// "1. e4 e5 2. Nf3": [sans] from the start, in the app's piece letters,
/// with [tail] ("?") appended at the next move number when given.
String movesText(BuildContext context, List<String> sans, {String? tail}) {
  final parts = <String>[];
  for (var i = 0; i < sans.length; i++) {
    final san = context.displaySan(sans[i]);
    parts.add(i.isEven ? '${i ~/ 2 + 1}. $san' : san);
  }
  if (tail != null) {
    final ply = sans.length;
    parts.add(ply.isEven ? '${ply ~/ 2 + 1}. $tail' : '…$tail');
  }
  return parts.join(' ');
}

/// The full name of a line, on up to two lines. The room for two lines is
/// always kept, so the board below never moves.
class LineTitle extends StatelessWidget {
  const LineTitle(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall!;
    final line = MediaQuery.textScalerOf(context)
        .scale((style.fontSize ?? 14) * (style.height ?? 1.4));
    return SizedBox(
      height: line * 2,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Text(
          name,
          style: style,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// The moves so far in one line, scrolled to the latest: a long line never
/// wraps, so the board below never moves.
class MovesStrip extends StatelessWidget {
  const MovesStrip(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true,
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        maxLines: 1,
        softWrap: false,
      ),
    );
  }
}

/// "3. Lc4" or "3… Sc6": the move at [ply] (0-based) with its number.
String numberedMove(BuildContext context, int ply, String san) {
  final number = ply ~/ 2 + 1;
  return '$number${ply.isEven ? '.' : '…'} ${context.displaySan(san)}';
}

/// Mistakes per game before training and since, and the moves trained.
class TrainingEffectCard extends StatelessWidget {
  const TrainingEffectCard({required this.effect, super.key});

  final TrainingEffect effect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final success = AppColors.of(context).success;
    final error = theme.colorScheme.error;
    final before = effect.before;
    final since = effect.since;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _RateColumn(
                  label: l10n.openingTrainerEffectBefore,
                  rate: before,
                  color: before.mistakes > 0 ? error : success,
                  empty: l10n.openingTrainerEffectGames(0),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Icon(CupertinoIcons.arrow_right, size: 18, color: muted),
              ),
              Expanded(
                child: _RateColumn(
                  label: l10n.openingTrainerEffectSince,
                  rate: since,
                  color: since.mistakes == 0 || effect.improved
                      ? success
                      : error,
                  empty: effect.start == null
                      ? l10n.openingTrainerEffectNotStarted
                      : l10n.openingTrainerEffectGames(0),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.openingTrainerEffectTrained(effect.learned, effect.moves),
            style: theme.textTheme.bodyMedium,
          ),
          Text(
            l10n.openingTrainerEffectHint,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

/// "Since training · 33 % mistakes · 3 games".
class _RateColumn extends StatelessWidget {
  const _RateColumn({
    required this.label,
    required this.rate,
    required this.color,
    required this.empty,
  });

  final String label;
  final MistakeRate rate;
  final Color color;

  /// Shown under a dash when there is no game.
  final String empty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final percent = rate.percent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelMedium?.copyWith(color: muted)),
        Text(
          percent == null ? '–' : l10n.openingTrainerEffectRate(percent),
          style: theme.textTheme.titleMedium?.copyWith(
            color: percent == null ? null : color,
          ),
        ),
        Text(
          percent == null ? empty : l10n.openingTrainerEffectGames(rate.games),
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}
