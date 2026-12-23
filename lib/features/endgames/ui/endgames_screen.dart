// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/opening_models.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_thumbnail.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/paged_column.dart';
import 'package:bogner_chess/core/ui/widgets/trainer_panel.dart';
import 'package:bogner_chess/features/endgames/domain/endgames_providers.dart';
import 'package:bogner_chess/features/endgames/ui/endgame_trainer_screen.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The key of the endgame phase as a whole, the overview at the top.
const String _allEndgames = 'endgame';

/// The name of an endgame topic; the key itself for one this app does not
/// know yet.
String endgameTopicName(AppLocalizations l10n, String topic) => switch (topic) {
  'endgame' => l10n.endgameTopicEndgame,
  'queen_mate' => l10n.endgameTopicQueenMate,
  'rook_mate' => l10n.endgameTopicRookMate,
  'square_rule' => l10n.endgameTopicSquareRule,
  'king_pawn' => l10n.endgameTopicKingPawn,
  'stalemate_trap' => l10n.endgameTopicStalemateTrap,
  'queen_vs_pawn' => l10n.endgameTopicQueenVsPawn,
  'pawn_endgame' => l10n.endgameTopicPawnEndgame,
  'knight_vs_pawn' => l10n.endgameTopicKnightVsPawn,
  'rook_vs_pawn' => l10n.endgameTopicRookVsPawn,
  'wrong_rook_pawn' => l10n.endgameTopicWrongRookPawn,
  'lucena' => l10n.endgameTopicLucena,
  'philidor' => l10n.endgameTopicPhilidor,
  'rook_endgame' => l10n.endgameTopicRookEndgame,
  'opposite_bishops' => l10n.endgameTopicOppositeBishops,
  'queen_endgame' => l10n.endgameTopicQueenEndgame,
  _ => topic,
};

/// What to know in an endgame topic, in one line; null for an unknown one.
String? endgameTopicTip(AppLocalizations l10n, String topic) => switch (topic) {
  'endgame' => l10n.endgameTopicEndgameTip,
  'queen_mate' => l10n.endgameTopicQueenMateTip,
  'rook_mate' => l10n.endgameTopicRookMateTip,
  'square_rule' => l10n.endgameTopicSquareRuleTip,
  'king_pawn' => l10n.endgameTopicKingPawnTip,
  'stalemate_trap' => l10n.endgameTopicStalemateTrapTip,
  'queen_vs_pawn' => l10n.endgameTopicQueenVsPawnTip,
  'pawn_endgame' => l10n.endgameTopicPawnEndgameTip,
  'knight_vs_pawn' => l10n.endgameTopicKnightVsPawnTip,
  'rook_vs_pawn' => l10n.endgameTopicRookVsPawnTip,
  'wrong_rook_pawn' => l10n.endgameTopicWrongRookPawnTip,
  'lucena' => l10n.endgameTopicLucenaTip,
  'philidor' => l10n.endgameTopicPhilidorTip,
  'rook_endgame' => l10n.endgameTopicRookEndgameTip,
  'opposite_bishops' => l10n.endgameTopicOppositeBishopsTip,
  'queen_endgame' => l10n.endgameTopicQueenEndgameTip,
  _ => null,
};

String _valueName(AppLocalizations l10n, EndgameValue value) => switch (value) {
  EndgameValue.win => l10n.endgamesValueWin,
  EndgameValue.draw => l10n.endgamesValueDraw,
  EndgameValue.loss => l10n.endgamesValueLoss,
};

Color _keptColor(BuildContext context, double percent) {
  final colors = AppColors.of(context);
  if (percent >= 80) return colors.success;
  if (percent >= 50) return colors.warning;
  return Theme.of(context).colorScheme.error;
}

/// The endgames of the player's analysed games: per endgame type, how often
/// it came up and whether the player kept what the position was worth.
class EndgamesScreen extends ConsumerWidget {
  const EndgamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scope = ref.watch(gameAccountsProvider).scope;
    final endgames = ref.watch(endgamesProvider(scope));
    final Widget body = switch (endgames) {
      // Value first: a reload keeps the page instead of a spinner.
      AsyncValue(:final value?) => _Endgames(scope: scope, summary: value),
      AsyncError() => ErrorRetry(
        onRetry: () => ref.invalidate(endgamesProvider(scope)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(title: context.l10n.learnEndgamesTitle, body: body);
  }
}

class _Endgames extends ConsumerWidget {
  const _Endgames({required this.scope, required this.summary});

  final GameScope scope;
  final EndgameSourceSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final all = summary.topics
        .where((t) => t.topic == _allEndgames)
        .firstOrNull;
    final topics = [...summary.topics.where((t) => t.topic != _allEndgames)];
    final pending = summary.pending > 0
        ? Text(
            l10n.endgamesPending(summary.pending),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        : null;

    if (all == null) {
      return Column(
        children: [
          const GameScopeButton(),
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              0,
            ),
            child: _TrainerEntry(),
          ),
          if (pending != null)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: pending,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.refresh(endgamesProvider(scope).future),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: constraints.maxHeight,
                    child: EmptyState(
                      icon: CupertinoIcons.flag,
                      title: l10n.endgamesEmptyTitle,
                      message: l10n.endgamesEmptyMessage,
                      actionLabel: l10n.insightsEmptyAction,
                      onAction: () => context.go(AppRoutes.games),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        const GameScopeButton(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(endgamesProvider(scope).future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              children: [
                const _TrainerEntry(),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.endgamesSummary(all.games, summary.games),
                  style: theme.textTheme.bodyLarge,
                ),
                if (pending != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  pending,
                ],
                const SizedBox(height: AppSpacing.md),
                _TopicCard(scope: scope, topic: all, board: false),
                for (final topic in topics) ...[
                  const SizedBox(height: AppSpacing.md),
                  _TopicCard(scope: scope, topic: topic, board: true),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The way into the trainer: drills and tactics for every topic, reached in
/// a game or not.
class _TrainerEntry extends StatelessWidget {
  const _TrainerEntry();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TrainerPanel(
      identifier: EndgameTrainerIds.entry,
      icon: CupertinoIcons.flag_fill,
      title: l10n.endgameTrainerEntry,
      subtitle: l10n.endgameTrainerEntrySubtitle,
      onTap: () => context.push(AppRoutes.learnEndgameTrainer),
    );
  }
}

class _TopicCard extends ConsumerStatefulWidget {
  const _TopicCard({
    required this.scope,
    required this.topic,
    required this.board,
  });

  final GameScope scope;
  final EndgameTopic topic;

  /// Show the position of the latest game; not for all endgames together.
  final bool board;

  @override
  ConsumerState<_TopicCard> createState() => _TopicCardState();
}

class _TopicCardState extends ConsumerState<_TopicCard> {
  static const double _boardSize = 88;

  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.bodySmall?.copyWith(color: muted);
    final name = endgameTopicName(l10n, topic.topic);
    final tip = endgameTopicTip(l10n, topic.topic);
    final latestFen = topic.latestFen;
    final outcomes = [
      if (topic.winning > 0)
        l10n.endgamesConverted(topic.converted, topic.winning),
      if (topic.level > 0) l10n.endgamesHeld(topic.held, topic.level),
      if (topic.losing > 0) l10n.endgamesSaved(topic.saved, topic.losing),
    ];
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          onExpansionChanged: (open) => setState(() => _open = open),
          showTrailingIcon: false,
          tilePadding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.board && latestFen != null) ...[
                BoardThumbnail(
                  fen: latestFen,
                  size: _boardSize,
                  orientation: topic.latestWhite ?? true
                      ? Side.white
                      : Side.black,
                  theme: ref.watch(boardThemeProvider),
                  semanticLabel: l10n.openingsPositionLabel(name),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.endgamesReached(topic.games), style: small),
                    const SizedBox(height: AppSpacing.md),
                    _Kept(percent: topic.keptPercent),
                  ],
                ),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tip != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(tip, style: theme.textTheme.bodyMedium),
              ],
              if (outcomes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                for (final line in outcomes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text(line, style: theme.textTheme.bodyMedium),
                  ),
              ],
              if (topic.gamesWithErrors > 0)
                Text(
                  l10n.endgamesErrors(topic.gamesWithErrors),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.endgamesShowGames,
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
          // A topic's games a page at a time, loaded once it is opened.
          children: [
            if (_open)
              PagedColumn<EndgameGame>(
                load: (after) => ref
                    .read(endgamesApiProvider)
                    .games(widget.scope, topic.topic, after: after),
                itemBuilder: (context, game) => _GameRow(game: game),
              ),
          ],
        ),
      ),
    );
  }
}

/// The share of games where the player kept the position's value, as a
/// large percentage with a bar.
class _Kept extends StatelessWidget {
  const _Kept({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final color = _keptColor(context, percent);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                NumberFormat.percentPattern(l10n.localeName)
                    .format(percent / 100),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  l10n.endgamesKeptLabel,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0, 1),
              minHeight: 6,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameRow extends StatelessWidget {
  const _GameRow({required this.game});

  final EndgameGame game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final details = [
      if (game.exact) l10n.endgamesExact,
      if (game.opponentName case final name? when name.isNotEmpty)
        l10n.insightsVersus(name),
      if (game.playedDate case final date?)
        DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime()),
    ].join(' · ');
    final worse = game.exitValue.index > game.entryValue.index;
    final better = game.exitValue.index < game.entryValue.index;
    final (icon, color) = worse
        ? (CupertinoIcons.arrow_down_circle_fill, theme.colorScheme.error)
        : better
        ? (CupertinoIcons.arrow_up_circle_fill, colors.success)
        : (CupertinoIcons.checkmark_circle_fill, colors.success);
    final change = l10n.endgamesChange(
      _valueName(l10n, game.entryValue),
      _valueName(l10n, game.exitValue),
    );
    // The first move that made it worse, else where the endgame began.
    final ply = (game.errorPlies.firstOrNull ?? game.entryPly).clamp(
      1,
      1 << 16,
    );
    final result = switch (game.result) {
      OpeningResult.win => l10n.openingsResultWin,
      OpeningResult.draw => l10n.openingsResultDraw,
      OpeningResult.loss => l10n.openingsResultLoss,
      OpeningResult.unfinished => l10n.openingsResultUnfinished,
    };
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      leading: Icon(icon, color: color, size: 20),
      title: Text(change, style: theme.textTheme.bodyLarge),
      subtitle: Text(details.isEmpty ? result : '$result · $details'),
      trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
      // The game's page goes under the review, so back from the move shows
      // the whole game before the list.
      onTap: () {
        unawaited(context.push(AppRoutes.game(game.gameId)));
        unawaited(context.push(AppRoutes.gameReviewAt(game.gameId, ply)));
      },
    );
  }
}
