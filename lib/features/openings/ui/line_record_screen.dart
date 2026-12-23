// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/paged_sliver.dart';
import 'package:bogner_chess/features/openings/domain/line_record.dart';
import 'package:bogner_chess/features/openings/domain/line_study.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:bogner_chess/features/openings/ui/trainer_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One line in the student's games: latest, best and worst, a bar per game
/// from old to new, and every game with where it left the line.
class LineRecordScreen extends ConsumerWidget {
  const LineRecordScreen({required this.white, required this.line, super.key});

  final bool white;
  final int line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lineKey = (trainer: trainerKeyOf(context, white: white), line: line);
    final detail = ref.watch(openingLineProvider(lineKey));
    return AppScaffold(
      title: l10n.openingTrainerLineGames,
      body: switch (detail) {
        // The games along a line come from the server: a game analysed since
        // shows after a pull.
        AsyncValue(value: final value?) => RefreshIndicator(
          onRefresh: () => ref.refresh(openingLineProvider(lineKey).future),
          child: _Record(white: white, detail: value),
        ),
        AsyncError() => ErrorRetry(
          onRetry: () => ref.invalidate(openingLineProvider(lineKey)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Record extends ConsumerWidget {
  const _Record({required this.white, required this.detail});

  final bool white;
  final OpeningLineDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final opening = detail.line;
    final total = detail.cards.length;
    LineGame? of(OpeningLineGame? game) =>
        game == null ? null : LineGame(game: game, total: total);
    final title = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        0,
      ),
      child: Text(
        opening.name ?? l10n.openingTrainerUnnamed,
        style: AppText.serif(context, 22),
      ),
    );
    if (detail.games == 0) {
      // Scrollable although it fits, so that it can be pulled to refresh.
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: constraints.maxHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title,
                Expanded(
                  child: EmptyState(
                    icon: CupertinoIcons.book,
                    title: l10n.openingTrainerLineNeverPlayed,
                    message: l10n.openingTrainerRecordEmptyMessage,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final effect = detail.effect;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverList.list(
          children: [
            title,
            if (effect != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  0,
                ),
                child: TrainingEffectCard(effect: effect),
              ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: l10n.openingTrainerRecordCurrent,
                      game: of(detail.current),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _Stat(
                      label: l10n.openingTrainerRecordBest,
                      game: of(detail.best),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _Stat(
                      label: l10n.openingTrainerRecordWorst,
                      game: of(detail.worst),
                      empty: l10n.openingTrainerRecordNoMistake,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: _Chart(
                games: [for (final g in detail.chart) ?of(g)],
                trainingStart: effect?.start,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
        // Every game along the line, a page at a time.
        PagedSliver<OpeningLineGame>(
          load: (after) => ref
              .read(openingTrainerApiProvider)
              .lineGames(white: white, line: detail.index, after: after),
          itemBuilder: (context, game, _) => _GameRow(
            game: LineGame(game: game, total: total),
            line: opening,
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: AppSpacing.xl)),
      ],
    );
  }
}

/// "Best: 4 of 4 moves right".
class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.game, this.empty});

  final String label;
  final LineGame? game;

  /// Shown when there is no game, under a dash.
  final String? empty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final game = this.game;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            game == null
                ? '–'
                : l10n.openingTrainerRecordKept(game.kept, game.total),
            style: theme.textTheme.titleMedium?.copyWith(
              color: game == null ? null : _colorOf(context, game),
            ),
          ),
          Text(
            game == null ? (empty ?? '') : l10n.openingTrainerRecordMovesRight,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

/// Red for the student's mistake, green for the whole line, else neutral.
Color _colorOf(BuildContext context, LineGame game) {
  final theme = Theme.of(context);
  if (game.mistake) return theme.colorScheme.error;
  if (game.whole) return AppColors.of(context).success;
  return theme.colorScheme.primary;
}

/// A bar per game, old to new, as high as the moves it kept to; a marker
/// where training started.
class _Chart extends StatelessWidget {
  const _Chart({required this.games, required this.trainingStart});

  /// Oldest first.
  final List<LineGame> games;
  final DateTime? trainingStart;

  static const double _height = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final start = trainingStart;
    final before = start == null
        ? -1
        : games.indexWhere((g) => !g.game.playedAt.isBefore(start));
    // A marker only between games: some before training, some after.
    final marker = before > 0 ? before : -1;
    final bars = <Widget>[
      for (final (i, game) in games.indexed) ...[
        if (i == marker)
          Container(
            width: 2,
            height: _height,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            color: theme.colorScheme.outline,
          ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 24),
              child: Container(
                height:
                    _height *
                    (game.total == 0 ? 0 : game.kept / game.total).clamp(
                      0.06,
                      1.0,
                    ),
                decoration: BoxDecoration(
                  color: _colorOf(context, game),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: bars,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.openingTrainerRecordChart,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
        if (marker > 0)
          Row(
            children: [
              Container(width: 2, height: 12, color: theme.colorScheme.outline),
              const SizedBox(width: AppSpacing.xs),
              Text(
                l10n.openingTrainerRecordTrainingStart,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
      ],
    );
  }
}

class _GameRow extends StatelessWidget {
  const _GameRow({required this.game, required this.line});

  final LineGame game;
  final OpeningLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final g = game.game;
    final reached = g.reached;
    final what = switch (g.leftBy) {
      LineLeaver.student => l10n.openingTrainerGameMistake(
        reached ~/ 2 + 1,
        context.displaySan(g.playedSan ?? '?'),
        context.displaySan(
          reached < line.moves.length ? line.moves[reached].san : '?',
        ),
      ),
      LineLeaver.opponent => l10n.openingTrainerGameOpponentLeft(
        reached ~/ 2 + 1,
      ),
      null when game.whole => l10n.openingTrainerGameWhole,
      null => l10n.openingTrainerGameEnded((reached - 1) ~/ 2 + 1),
    };
    final outcome = switch (g.outcome) {
      GameOutcome.win => l10n.openingTrainerOutcomeWin,
      GameOutcome.loss => l10n.openingTrainerOutcomeLoss,
      GameOutcome.draw => l10n.openingTrainerOutcomeDraw,
      GameOutcome.ongoing => l10n.openingTrainerOutcomeOngoing,
    };
    final date = DateFormat.yMMMd(l10n.localeName).format(g.playedAt.toLocal());
    // The move off the line, or the last one on it.
    final ply = g.leftBy == null ? reached.clamp(1, 1 << 16) : reached + 1;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      leading: Icon(
        game.mistake
            ? CupertinoIcons.xmark_circle_fill
            : CupertinoIcons.checkmark_circle_fill,
        color: _colorOf(context, game),
      ),
      title: Text(what, style: theme.textTheme.bodyLarge),
      subtitle: Text(
        '$date · ${g.opponentName ?? l10n.openingTrainerGameOpponent} · '
        '$outcome',
      ),
      trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
      // The game's page goes under the review, as from the openings page.
      onTap: () {
        unawaited(context.push(AppRoutes.game(g.gameId)));
        unawaited(context.push(AppRoutes.gameReviewAt(g.gameId, ply)));
      },
    );
  }
}
