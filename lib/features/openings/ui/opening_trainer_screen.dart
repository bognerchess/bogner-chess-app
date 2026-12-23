// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:bogner_chess/features/openings/domain/openings_providers.dart';
import 'package:bogner_chess/features/openings/ui/trainer_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the trainer's screens.
abstract final class OpeningTrainerIds {
  static const String info = 'opening-trainer-info';
  static const String review = 'opening-trainer-review';
  static const String show = 'opening-trainer-show';
  static const String back = 'opening-trainer-back';
  static const String forward = 'opening-trainer-forward';
  static const String check = 'opening-trainer-check';
  static const String games = 'opening-trainer-games';
  static const String familyGames = 'opening-trainer-family-games';
  static const String puzzles = 'opening-trainer-puzzles';
  static const String ask = 'opening-trainer-ask';
  static const String analyse = 'opening-trainer-analyse';
}

/// The opening trainer of one colour on one page: the repetition when moves
/// are due, then each opening with its lines, learned or still to learn.
class OpeningTrainerScreen extends ConsumerStatefulWidget {
  const OpeningTrainerScreen({this.white = true, this.family, super.key});

  /// The colour shown first.
  final bool white;

  /// The opening family shown alone, e.g. from its own page.
  final String? family;

  @override
  ConsumerState<OpeningTrainerScreen> createState() =>
      _OpeningTrainerScreenState();
}

class _OpeningTrainerScreenState extends ConsumerState<OpeningTrainerScreen> {
  late bool _white = widget.white;

  @override
  void initState() {
    super.initState();
    // Fresh on every visit: the overview keeps the repertoires loaded, and
    // the coach's notes are written in the background after a rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final white in [true, false]) {
        ref.invalidate(
          openingTrainerProvider(trainerKeyOf(context, white: white)),
        );
      }
    });
  }

  /// Opens [location]; the counts load again on the way back.
  Future<void> _open(String location, TrainerKey key) async {
    await context.push(location);
    if (mounted) {
      ref
        ..invalidate(openingTrainerProvider(key))
        ..invalidate(openingTrainingStatusProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final key = trainerKeyOf(context, white: _white);
    return AppScaffold(
      title: l10n.openingTrainerTitle,
      actions: [
        Semantics(
          identifier: OpeningTrainerIds.info,
          child: IconButton(
            tooltip: l10n.openingTrainerInfoTitle,
            icon: const Icon(CupertinoIcons.info_circle),
            onPressed: () => showInfoDialog(
              context,
              title: l10n.openingTrainerInfoTitle,
              message: l10n.openingTrainerInfoText,
              close: l10n.openingTrainerInfoClose,
            ),
          ),
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              0,
            ),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(l10n.openingTrainerWhite),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(l10n.openingTrainerBlack),
                ),
              ],
              selected: {_white},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _white = s.first),
            ),
          ),
          Expanded(
            child: TrainerData(
              trainerKey: key,
              builder: (context, data) => _Home(
                data: data,
                white: _white,
                family: _white == widget.white ? widget.family : null,
                open: (location) => _open(location, key),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Home extends ConsumerStatefulWidget {
  const _Home({
    required this.data,
    required this.white,
    required this.open,
    this.family,
  });

  final OpeningTrainerData data;
  final bool white;
  final void Function(String location) open;

  /// The only opening shown at first, e.g. from its own page.
  final String? family;

  @override
  ConsumerState<_Home> createState() => _HomeState();
}

class _HomeState extends ConsumerState<_Home> {
  /// The one opening shown, until the student asks for all.
  late String? _only = widget.family;

  @override
  void didUpdateWidget(_Home old) {
    super.didUpdateWidget(old);
    if (old.family != widget.family) _only = widget.family;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final white = widget.white;
    final open = widget.open;
    // The games of each opening, all of them as the trainer counts them.
    final played = ref.watch(openingsProvider(null)).value?.openings;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final due = data.due;
    final groups = {
      for (final f in data.families)
        (f.opening ?? l10n.openingTrainerUnnamed): f,
    };
    final only = _only;
    if (only != null && groups.containsKey(only)) {
      groups.removeWhere((family, _) => family != only);
    }
    // Hundreds of lines: built as they scroll into view.
    final items = <Widget>[
      // The repetition: one button when moves are due.
      if (due > 0)
        TrainerPanel(
          identifier: OpeningTrainerIds.review,
          icon: CupertinoIcons.arrow_2_squarepath,
          title: l10n.openingTrainerReviewTitle,
          subtitle: l10n.openingTrainerReviewDue(due),
          onTap: () => open(AppRoutes.learnOpeningReviewOf(white: white)),
        )
      else if (data.nextDueAt case final next?)
        Text(
          l10n.openingTrainerNothingDue(whenText(l10n, next)),
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
      for (final MapEntry(key: family, value: group) in groups.entries) ...[
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(family, style: AppText.serif(context, 22)),
              if (played
                      ?.where((o) => o.name == family && o.white == white)
                      .firstOrNull
                  case final games?)
                _FamilyGames(
                  games: games,
                  onOpen: () => unawaited(
                    context.push(
                      AppRoutes.learnOpeningOf(white: white, name: family),
                    ),
                  ),
                ),
              Text(
                l10n.openingTrainerFamilyLines(
                  group.learnedLines,
                  group.lines.length,
                ),
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ],
          ),
        ),
        // What training changed in the games of this opening.
        if (group.effect case final effect?) ...[
          TrainingEffectCard(effect: effect),
          const SizedBox(height: AppSpacing.sm),
        ],
        // Tactics from games of this opening's lines.
        if (group.opening != null) ...[
          TrainerPanel(
            identifier: OpeningTrainerIds.puzzles,
            icon: CupertinoIcons.bolt,
            title: l10n.openingPuzzlesEntry,
            subtitle: l10n.openingPuzzlesEntrySubtitle,
            onTap: () => open(
              AppRoutes.learnOpeningPuzzlesOf(white: white, family: family),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        for (final index in group.lines) ...[
          _LineTile(
            line: data.lines[index],
            onTap: () =>
                open(AppRoutes.learnOpeningLineOf(white: white, line: index)),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ],
      if (only != null && groups.length == 1)
        Center(
          child: TextButton(
            onPressed: () => setState(() => _only = null),
            child: Text(l10n.openingsAll),
          ),
        ),
    ];
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.page),
      itemCount: items.length,
      itemBuilder: (context, index) => items[index],
    );
  }
}

/// An opening's games: how many and the score, the way to them.
class _FamilyGames extends StatelessWidget {
  const _FamilyGames({required this.games, required this.onOpen});

  final OpeningSummary games;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final accuracy = games.accuracy;
    return Row(
      children: [
        Expanded(
          child: Text(
            [
              l10n.openingsGames(games.games),
              l10n.openingsRecord(games.wins, games.draws, games.losses),
              if (accuracy != null) l10n.openingsAccuracy(accuracy.round()),
            ].join(' · '),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        ),
        Semantics(
          identifier: OpeningTrainerIds.familyGames,
          child: TextButton(
            onPressed: onOpen,
            child: Text(l10n.openingTrainerFamilyGames),
          ),
        ),
      ],
    );
  }
}

/// "Italian Game: Giuoco Piano" → ("Italian Game", "Giuoco Piano"); a name
/// without a variation is both.
(String, String) _split(AppLocalizations l10n, String? name) {
  if (name == null) {
    return (l10n.openingTrainerUnnamed, l10n.openingTrainerUnnamed);
  }
  final colon = name.indexOf(':');
  if (colon < 0) return (name, name);
  return (name.substring(0, colon).trim(), name.substring(colon + 1).trim());
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, required this.onTap});

  final TrainerLine line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final learned = line.learned;
    final (_, variation) = _split(l10n, line.name);
    final success = AppColors.of(context).success;
    final state = line.state;
    final tag = switch (state) {
      LineState.fresh => TrainerTag(l10n.openingTrainerTagNew),
      LineState.partly => null,
      LineState.learned => TrainerTag(
        l10n.openingTrainerLineLearned,
        color: success,
      ),
    };
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        title: Row(
          children: [
            Expanded(child: Text(variation, style: theme.textTheme.titleSmall)),
            if (tag != null) ...[const SizedBox(width: AppSpacing.sm), tag],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              movesText(context, line.sans),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            // How many of the student's moves of the line are learned.
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: line.cards == 0 ? 0 : learned / line.cards,
                minHeight: 6,
                color: state == LineState.learned ? success : null,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 2),
            Text(l10n.openingTrainerLineMoves(learned, line.cards)),
            Text(
              line.games == 0
                  ? l10n.openingTrainerLineNeverPlayed
                  : l10n.openingTrainerLinePlayed(
                      line.games,
                      line.lastKept ?? 0,
                      line.cards,
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
        onTap: onTap,
      ),
    );
  }
}
