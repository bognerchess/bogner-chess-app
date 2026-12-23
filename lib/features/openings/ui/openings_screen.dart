// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/opening_header.dart';
import 'package:bogner_chess/core/ui/widgets/paged_sliver.dart';
import 'package:bogner_chess/core/ui/widgets/result_bar.dart';
import 'package:bogner_chess/features/openings/domain/opening_overview.dart';
import 'package:bogner_chess/features/openings/domain/opening_ranking.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:bogner_chess/features/openings/domain/openings_providers.dart';
import 'package:bogner_chess/features/openings/ui/trainer_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the screen.
abstract final class OpeningsIds {
  static const String allOpenings = 'openings-all';
  static const String white = 'openings-white';
  static const String black = 'openings-black';
  static const String train = 'openings-train';
  static const String tactics = 'openings-tactics';
  static const String bot = 'openings-bot';
  static const String nameFilter = 'openings-name-filter';
  static const String sort = 'openings-sort';
}

/// The last move number of a line that followed the book for [plies] plies.
int _theoryMove(num plies) => ((plies + 1) / 2).floor();

/// The openings of the player's analysed games: per colour and opening
/// family, how often, with what result, how accurately and how long in
/// theory, and the games behind it.
class OpeningsScreen extends ConsumerWidget {
  const OpeningsScreen({this.white, this.family, super.key});

  /// The colour shown first; null for the one with more games.
  final bool? white;

  /// The opening family open and scrolled to, e.g. from the trainer.
  final String? family;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(gameAccountsProvider).scope;
    final openings = ref.watch(openingsProvider(scope));
    final Widget body = switch (openings) {
      AsyncValue(:final value?) => _Openings(
        summary: value,
        white: white,
        family: family,
      ),
      AsyncError() => ErrorRetry(
        onRetry: () => ref.invalidate(openingsProvider(scope)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(title: context.l10n.learnOpeningsTitle, body: body);
  }
}

/// One opening of the student's: its record, the training of it and its
/// details, and its games under them, a page at a time from the server.
class OpeningScreen extends ConsumerWidget {
  const OpeningScreen({required this.name, required this.white, super.key});

  final String name;
  final bool white;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scope = ref.watch(gameAccountsProvider).scope;
    final openings = ref.watch(openingsProvider(scope));
    final opening = openings.value?.openings
        .where((o) => o.name == name && o.white == white)
        .firstOrNull;
    final trainer = ref
        .watch(openingTrainerProvider(trainerKeyOf(context, white: white)))
        .value;
    final Widget body = switch ((openings, opening)) {
      (_, final opening?) => CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.md,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OpeningCard(
                    opening: opening,
                    trainer: trainer,
                    standalone: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _Details(opening: opening),
                ],
              ),
            ),
          ),
          PagedSliver<OpeningGame>(
            key: ValueKey((scope, name, white)),
            load: (after) => ref
                .read(openingsApiProvider)
                .openingGames(scope, family: name, white: white, after: after),
            itemBuilder: (context, game, _) => _GameRow(
              game: game,
              family: opening.name,
              white: opening.white,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
      (AsyncData(), null) => EmptyState(
        icon: CupertinoIcons.book,
        title: l10n.openingsEmptyTitle,
        message: l10n.openingsNoneForColor,
      ),
      (AsyncError(), _) => ErrorRetry(
        onRetry: () => ref.invalidate(openingsProvider(scope)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(
      title: name,
      actions: [
        Semantics(
          identifier: OpeningsIds.allOpenings,
          child: IconButton(
            tooltip: l10n.openingsAll,
            onPressed: () => context.go(
              AppRoutes.learnOpeningsOf(white: white, family: name),
            ),
            icon: const Icon(CupertinoIcons.list_bullet),
          ),
        ),
      ],
      body: body,
    );
  }
}

class _Openings extends ConsumerStatefulWidget {
  const _Openings({required this.summary, this.white, this.family});

  /// The openings of the scope the app is set to.
  final OpeningSourceSummary summary;
  final bool? white;
  final String? family;

  @override
  ConsumerState<_Openings> createState() => _OpeningsState();
}

class _OpeningsState extends ConsumerState<_Openings> {
  /// The colour picked; until then the one asked for or with more games.
  late bool? _white = widget.white;

  /// Only this opening; all when null.
  String? _name;
  OpeningSort _sort = OpeningSort.mostPlayed;

  /// The card of the opening asked for, scrolled to once.
  final _target = GlobalKey();
  bool _scrolled = false;

  void _scrollToTarget() {
    if (_scrolled || widget.family == null) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _target.currentContext;
      // Only the page on top scrolls; one under another route stays.
      if (target == null ||
          !target.mounted ||
          ModalRoute.of(target)?.isCurrent == false) {
        return;
      }
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final summary = widget.summary;

    if (summary.openings.isEmpty) {
      return Column(
        children: [
          const GameScopeButton(),
          Expanded(
            child: EmptyState(
              icon: CupertinoIcons.book,
              title: l10n.openingsEmptyTitle,
              message: l10n.openingsEmptyMessage,
              actionLabel: l10n.insightsEmptyAction,
              onAction: () => context.go(AppRoutes.games),
            ),
          ),
        ],
      );
    }

    int gamesWith({required bool white}) => summary.openings
        .where((o) => o.white == white)
        .fold(0, (sum, o) => sum + o.games);
    final white = _white ?? gamesWith(white: true) >= gamesWith(white: false);
    final ofColour = summary.openings.where((o) => o.white == white).toList();
    // A name of the other colour's openings does not filter this one's.
    final name = ofColour.any((o) => o.name == _name) ? _name : null;
    final shown = [
      for (final o in sortOpenings(ofColour, _sort))
        if (name == null || o.name == name) o,
    ];
    // The trainer's lines of this colour, for each opening's training.
    final trainer = ref
        .watch(openingTrainerProvider(trainerKeyOf(context, white: white)))
        .value;
    _scrollToTarget();

    return Column(
      children: [
        const GameScopeButton(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(
              openingsProvider(ref.read(gameAccountsProvider).scope).future,
            ),
            // A column, not a lazy list: the opening asked for is scrolled to.
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.openingsSummary(
                      summary.games,
                      summary.openings.length,
                    ),
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _TrainerCard(white: white),
                  const SizedBox(height: AppSpacing.md),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: true,
                        label: Semantics(
                          identifier: OpeningsIds.white,
                          child: Text(l10n.openingsWithWhite),
                        ),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Semantics(
                          identifier: OpeningsIds.black,
                          child: Text(l10n.openingsWithBlack),
                        ),
                      ),
                    ],
                    selected: {white},
                    onSelectionChanged: (value) =>
                        setState(() => _white = value.single),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (ofColour.length > 1) ...[
                    _Filters(
                      names: [for (final o in ofColour) o.name]..sort(),
                      name: name,
                      sort: _sort,
                      onName: (value) => setState(() => _name = value),
                      onSort: (value) => setState(() => _sort = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (shown.isEmpty)
                    Text(
                      l10n.openingsNoneForColor,
                      style: theme.textTheme.bodyLarge,
                    ),
                  for (final opening in shown) ...[
                    _OpeningCard(
                      key: opening.name == widget.family ? _target : null,
                      opening: opening,
                      trainer: trainer,
                      expanded: opening.name == widget.family,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Which openings and in what order: one by name (the menu narrows as one
/// types), and the sort.
class _Filters extends StatelessWidget {
  const _Filters({
    required this.names,
    required this.name,
    required this.sort,
    required this.onName,
    required this.onSort,
  });

  final List<String> names;
  final String? name;
  final OpeningSort sort;
  final ValueChanged<String?> onName;
  final ValueChanged<OpeningSort> onSort;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: OpeningsIds.nameFilter,
          child: DropdownMenu<String>(
            // A new key when cleared from outside, so the field shows it.
            key: ValueKey(name),
            expandedInsets: EdgeInsets.zero,
            // Empty while every opening shows, so typing starts at once;
            // "All openings" is the hint and the entry that clears it.
            initialSelection: name,
            hintText: l10n.openingsFilterAll,
            enableFilter: true,
            requestFocusOnTap: true,
            leadingIcon: const Icon(CupertinoIcons.search, size: 18),
            label: Text(l10n.openingsFilterName),
            onSelected: (value) =>
                onName(value == null || value.isEmpty ? null : value),
            dropdownMenuEntries: [
              DropdownMenuEntry(value: '', label: l10n.openingsFilterAll),
              for (final n in names) DropdownMenuEntry(value: n, label: n),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          identifier: OpeningsIds.sort,
          child: DropdownMenu<OpeningSort>(
            expandedInsets: EdgeInsets.zero,
            initialSelection: sort,
            leadingIcon: const Icon(CupertinoIcons.sort_down, size: 18),
            label: Text(l10n.openingsSortLabel),
            onSelected: (value) => value == null ? null : onSort(value),
            dropdownMenuEntries: [
              for (final s in OpeningSort.values)
                DropdownMenuEntry(
                  value: s,
                  label: switch (s) {
                    OpeningSort.mostPlayed => l10n.openingsSortMostPlayed,
                    OpeningSort.bestScore => l10n.openingsSortBest,
                    OpeningSort.worstScore => l10n.openingsSortWorst,
                    OpeningSort.accuracy => l10n.openingsSortAccuracy,
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OpeningCard extends ConsumerStatefulWidget {
  const _OpeningCard({
    required this.opening,
    required this.trainer,
    this.expanded = false,
    this.standalone = false,
    super.key,
  });

  /// On the opening's own page: always open, the games listed under it.
  final bool standalone;

  final OpeningSummary opening;

  /// The trainer's lines of the opening's colour; null while loading.
  final OpeningTrainerData? trainer;

  /// Open at first, showing the games.
  final bool expanded;

  @override
  ConsumerState<_OpeningCard> createState() => _OpeningCardState();
}

class _OpeningCardState extends ConsumerState<_OpeningCard> {
  static const double _boardSize = 88;

  late bool _open = widget.expanded;

  @override
  Widget build(BuildContext context) {
    final opening = widget.opening;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final games = opening.games;
    // The numbers count the latest games only.
    final recent = opening.recentGames;
    final position = ref.watch(openingPositionProvider(opening.name));
    final header = OpeningHeader(
      name: opening.name,
      white: opening.white,
      fen: position?.fen,
      eco: opening.ecoRange,
      gamesText: recent < games
          ? l10n.openingsRecentGames(games, recent)
          : l10n.openingsGames(games),
      accuracy: opening.accuracy,
      boardSize: _boardSize,
    );
    final summary = [
      const SizedBox(height: AppSpacing.md),
      _Record(opening: opening),
      const SizedBox(height: AppSpacing.sm),
      ResultBar(
        wins: opening.wins,
        draws: opening.draws,
        losses: opening.losses,
        showRates: false,
      ),
      const SizedBox(height: AppSpacing.lg),
      _GamesGoal(games: games),
      if (widget.trainer case final trainer?) ...[
        const SizedBox(height: AppSpacing.md),
        _Training(family: opening.name, white: opening.white, data: trainer),
      ],
    ];
    if (widget.standalone) {
      return Material(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, ...summary],
          ),
        ),
      );
    }
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        // No divider lines around the expanded games.
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: widget.expanded,
          onExpansionChanged: (open) => setState(() => _open = open),
          // The toggle is the row at the bottom, not an arrow beside it all.
          showTrailingIcon: false,
          tilePadding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
          title: header,
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...summary,
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.openingsGamesAndDetails,
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    _open
                        ? CupertinoIcons.chevron_up
                        : CupertinoIcons.chevron_down,
                    size: 14,
                    color: muted,
                  ),
                ],
              ),
            ],
          ),
          children: [
            _Details(opening: opening),
            // The games themselves on the opening's own page, a page at a
            // time: an opening can have hundreds.
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TextButton(
                onPressed: () => unawaited(
                  context.push(
                    AppRoutes.learnOpeningOf(
                      white: opening.white,
                      name: opening.name,
                    ),
                  ),
                ),
                child: Text(l10n.openingsAllGames(games)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wins, draws and losses as three numbers.
class _Record extends StatelessWidget {
  const _Record({required this.opening});

  final OpeningSummary opening;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    Widget stat(int value, String label, Color color) => Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: theme.textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
            // One line always: a long word ("Niederlagen") shrinks, never
            // breaks in the middle.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        stat(opening.wins, l10n.openingsWins, colors.success),
        stat(
          opening.draws,
          l10n.openingsDraws,
          theme.colorScheme.onSurfaceVariant,
        ),
        stat(opening.losses, l10n.openingsLosses, theme.colorScheme.error),
      ],
    );
  }
}

/// The next number of games to reach with the opening, and how far it is.
class _GamesGoal extends StatelessWidget {
  const _GamesGoal({required this.games});

  final int games;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final goal = nextOpeningGameGoal(games);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                CupertinoIcons.flag_fill,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.openingsGoalGames(goal),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l10n.openingsGoalProgress(games, goal),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (games / goal).clamp(0, 1),
              minHeight: 6,
              color: theme.colorScheme.primary,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.openingsGoalLeft(goal - games),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The finer numbers, shown with the games: accuracy, theory, mistakes.
class _Details extends StatelessWidget {
  const _Details({required this.opening});

  final OpeningSummary opening;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final recent = opening.recentGames;
    final leftFirst = opening.leftTheoryFirst;
    final theoryMove = _theoryMove(opening.theoryPlies);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            theoryMove == 0
                ? l10n.openingsNoTheory
                : l10n.openingsTheoryAverage(theoryMove),
            style: small,
          ),
          if (leftFirst > 0)
            Text(l10n.openingsLeftFirst(leftFirst, recent), style: small),
          if (opening.mistakes > 0)
            Text(l10n.openingsMistakes(opening.mistakes), style: small),
        ],
      ),
    );
  }
}

class _GameRow extends StatelessWidget {
  const _GameRow({
    required this.game,
    required this.family,
    required this.white,
  });

  final OpeningGame game;
  final String family;

  /// The player had White.
  final bool white;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final variation = game.openingName.startsWith('$family:')
        ? game.openingName.substring(family.length + 1).trim()
        : game.openingName;
    final theory = game.theoryPlies == 0
        ? l10n.openingsNoTheory
        : switch (game.leftTheoryWhite) {
            null => l10n.openingsTheoryUntil(_theoryMove(game.theoryPlies)),
            final leftWhite =>
              '${l10n.openingsTheoryUntil(_theoryMove(game.theoryPlies))}, '
                  '${leftWhite == white ? l10n.openingsYouLeft : l10n.openingsOpponentLeft}',
          };
    final details = [
      if (game.opponentName case final name? when name.isNotEmpty)
        l10n.insightsVersus(name),
      if (game.playedDate case final date?)
        DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime()),
    ].join(' · ');
    final (icon, color, label) = switch (game.result) {
      OpeningResult.win => (
        CupertinoIcons.checkmark_circle_fill,
        colors.success,
        l10n.openingsResultWin,
      ),
      OpeningResult.draw => (
        CupertinoIcons.minus_circle_fill,
        theme.colorScheme.onSurfaceVariant,
        l10n.openingsResultDraw,
      ),
      OpeningResult.loss => (
        CupertinoIcons.xmark_circle_fill,
        theme.colorScheme.error,
        l10n.openingsResultLoss,
      ),
      OpeningResult.unfinished => (
        CupertinoIcons.circle,
        theme.colorScheme.onSurfaceVariant,
        l10n.openingsResultUnfinished,
      ),
    };
    final accuracy = game.accuracy;
    // The first move out of theory, or the last one of a game that never
    // left it.
    final ply = game.leftTheoryWhite == null
        ? game.theoryPlies.clamp(1, 1 << 16)
        : game.theoryPlies + 1;
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      leading: Icon(icon, color: color, size: 20, semanticLabel: label),
      title: openingNameWithEco(
        context,
        variation,
        game.eco,
        theme.textTheme.bodyLarge,
      ),
      subtitle: Text(details.isEmpty ? theory : '$theory\n$details'),
      isThreeLine: details.isNotEmpty,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (accuracy != null)
            Text(
              NumberFormat.percentPattern(l10n.localeName)
                  .format(accuracy / 100),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: openingAccuracyColor(context, accuracy),
              ),
            ),
          const SizedBox(width: AppSpacing.xs),
          const Icon(CupertinoIcons.chevron_forward, size: 18),
        ],
      ),
      // The game's page goes under the review, so back from the move shows
      // the whole game before the list.
      onTap: () {
        unawaited(context.push(AppRoutes.game(game.gameId)));
        unawaited(context.push(AppRoutes.gameReviewAt(game.gameId, ply)));
      },
    );
  }
}

/// The way into the opening trainer, with the colour picked here.
class _TrainerCard extends StatelessWidget {
  const _TrainerCard({required this.white});

  final bool white;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(
          CupertinoIcons.arrow_2_squarepath,
          color: theme.colorScheme.primary,
        ),
        title: Text(l10n.learnOpeningTrainerTitle),
        subtitle: Text(l10n.learnOpeningTrainerSubtitle),
        trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
        onTap: () =>
            context.push(AppRoutes.learnOpeningTrainerOf(white: white)),
      ),
    );
  }
}

/// How far the opening is trained: lines learned and moves due, and the way
/// into the trainer at this opening.
class _Training extends StatelessWidget {
  const _Training({
    required this.family,
    required this.white,
    required this.data,
  });

  final String family;
  final bool white;
  final OpeningTrainerData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final group = data.families.where((f) => f.opening == family).firstOrNull;
    final lines = group?.lines ?? const <int>[];
    final tactics = _action(
      identifier: OpeningsIds.tactics,
      icon: CupertinoIcons.bolt,
      label: l10n.openingsTactics,
      onPressed: () => unawaited(
        context.push(
          AppRoutes.learnOpeningPuzzlesOf(white: white, family: family),
        ),
      ),
    );
    final playBot = _action(
      identifier: OpeningsIds.bot,
      icon: Icons.smart_toy_outlined,
      label: l10n.openingsPlayBot,
      onPressed: () => unawaited(
        context.push(AppRoutes.newBotEditOf(opening: family, white: white)),
      ),
    );
    if (lines.isEmpty) {
      // No lines of its own, but puzzles from games of the opening.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.openingsNotTrained,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.sm),
          _ActionRow(children: [tactics, playBot]),
        ],
      );
    }
    final learned = group?.learnedLines ?? 0;
    final due = group?.due ?? 0;
    // The text on a line of its own, the buttons under it: beside a button
    // the text broke in the middle of its second part.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              CupertinoIcons.arrow_2_squarepath,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: AppSpacing.xs),
            // Stacked: joined with " · " the line broke in the middle.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.openingTrainerFamilyLines(learned, lines.length),
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (due > 0)
                    Text(
                      l10n.openingTrainerReviewDue(due),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        _ActionRow(
          children: [
            _action(
              identifier: OpeningsIds.train,
              icon: CupertinoIcons.play_fill,
              label: l10n.openingsTrain,
              onPressed: () => unawaited(
                context.push(
                  AppRoutes.learnOpeningTrainerOf(white: white, family: family),
                ),
              ),
            ),
            tactics,
            playBot,
          ],
        ),
      ],
    );
  }
}

/// Actions stacked, each the full width: side by side, a long German label
/// ("Gegen Bot spielen") had to shrink next to a short one.
class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        child,
      ],
    ],
  );
}

/// A tonal button whose label shrinks rather than wraps.
Widget _action({
  required String identifier,
  required IconData icon,
  required String label,
  required VoidCallback onPressed,
}) => Semantics(
  identifier: identifier,
  child: FilledButton.tonalIcon(
    onPressed: onPressed,
    icon: Icon(icon, size: 18),
    label: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, maxLines: 1, softWrap: false),
    ),
  ),
);
