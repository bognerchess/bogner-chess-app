// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/bot_models.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/chess/board_page.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/game/game_metadata.dart' show GameResult;
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/bots/domain/bot_game.dart';
import 'package:bogner_chess/features/bots/domain/bots_providers.dart';
import 'package:bogner_chess/features/bots/ui/bots_ids.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Saves a finished game: analysed ([analyse]) or not. The new-game flow
/// does it, as for any game (consent, submit queue, analysis limit).
typedef SaveBotGame = Future<void> Function(
  BuildContext context,
  BotGameRecord record, {
  required bool analyse,
});

/// A game against the bot with [botId].
class BotGameScreen extends ConsumerWidget {
  const BotGameScreen({required this.botId, required this.onSave, super.key});

  final String botId;
  final SaveBotGame onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bot = ref.watch(botProvider(botId));
    return switch (bot) {
      AsyncData(value: final bot?) => _Game(bot: bot, onSave: onSave),
      AsyncData() || AsyncError() => AppScaffold(
        title: l10n.botsTitle,
        body: ErrorRetry(
          message: l10n.botsLoadFailed,
          onRetry: () => ref.invalidate(botsProvider),
        ),
      ),
      _ => AppScaffold(
        title: l10n.botsTitle,
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _Game extends ConsumerStatefulWidget {
  const _Game({required this.bot, required this.onSave});

  final Bot bot;
  final SaveBotGame onSave;

  @override
  ConsumerState<_Game> createState() => _GameState();
}

class _GameState extends ConsumerState<_Game> {
  /// The move the board shows while stepping back; null: the game as it is.
  int? _view;

  /// The finished game is being saved: no second save from another tap.
  bool _saving = false;

  Bot get bot => widget.bot;

  Future<void> _leave(BuildContext context) async {
    final l10n = context.l10n;
    final leave = await showConfirmDialog(
      context,
      title: l10n.botLeaveConfirm,
      message: l10n.botLeaveMessage,
      confirm: l10n.botLeave,
      cancel: l10n.botCancel,
      destructive: true,
      confirmKey: const ValueKey(BotsIds.confirmLeave),
    );
    if ((leave ?? false) && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _resign(BuildContext context, BotGame game) async {
    final l10n = context.l10n;
    final resign = await showConfirmDialog(
      context,
      title: l10n.botResignConfirm,
      message: l10n.botResignMessage(bot.name),
      confirm: l10n.botResign,
      cancel: l10n.botCancel,
      destructive: true,
      confirmKey: const ValueKey(BotsIds.confirmResign),
    );
    if (resign ?? false) game.resign();
  }

  /// Shows the board after [ply] moves; the last ply is the live game.
  void _show(int ply, int plies) =>
      setState(() => _view = ply >= plies ? null : ply.clamp(0, plies));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final provider = botGameProvider(bot);
    final state = ref.watch(provider);
    final game = ref.read(provider.notifier);
    // A new move, the bot's above all: back to the live board, as in a game
    // against a contact. Stepping back must not leave the user looking at
    // an old position while the game goes on.
    ref.listen(provider, (previous, next) {
      if (previous?.san.length != next.san.length && _view != null) {
        setState(() => _view = null);
      }
    });
    final playing = !state.over && state.san.isNotEmpty;
    final plies = state.san.length;
    final ply = _view ?? plies;
    final live = ply == plies;
    final position = state.positionAt(ply);
    final balance = MaterialBalance.of(position);

    final status = state.engineFailed
        ? l10n.botEngineFailed
        : state.over
        ? _resultText(l10n, state)
        : state.thinking
        ? l10n.botThinking(bot.name)
        : l10n.botYourMove;

    return PopScope(
      canPop: !playing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave(context));
      },
      child: AppScaffold(
        title: bot.name,
        actions: [
          if (playing)
            Semantics(
              identifier: BotsIds.resign,
              child: TextButton(
                onPressed: () => unawaited(_resign(context, game)),
                child: Text(l10n.botResign),
              ),
            ),
        ],
        body: BoardPage(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          above: [
            _MoveStrip(
              san: state.san,
              current: ply,
              onSelect: (p) => _show(p, plies),
            ),
          ],
          boardTop: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: _PlayerRow(
              name: bot.name,
              detail: l10n.botRating(bot.elo),
              side: state.userSide.opposite,
              balance: balance,
            ),
          ),
          board: BoardView(
            position: position,
            orientation: state.userSide,
            interaction: live && state.userToMove
                ? BoardInteraction.entry
                : BoardInteraction.readOnly,
            lastMove: ply == 0 ? null : state.moves[ply - 1],
            theme: ref.watch(boardThemeProvider),
            semanticsLabels: boardLabelsOf(l10n),
            onMove: game.play,
          ),
          boardBottom: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: _PlayerRow(
              name: l10n.botYou,
              side: state.userSide,
              balance: balance,
            ),
          ),
          // The game is over: what to do with it stays in sight under the
          // page, whatever the height of the phone, instead of running off
          // the end of the scrolling column.
          footer: state.over
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      identifier: BotsIds.analyse,
                      child: FilledButton(
                        onPressed: _saving
                            ? null
                            : () => unawaited(_save(context, ref, true)),
                        child: Text(l10n.botAnalyse),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            identifier: BotsIds.saveOnly,
                            child: OutlinedButton(
                              onPressed: _saving
                                  ? null
                                  : () => unawaited(_save(context, ref, false)),
                              child: Text(
                                l10n.botSaveOnly,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Semantics(
                            identifier: BotsIds.playAgain,
                            child: TextButton(
                              onPressed: _saving
                                  ? null
                                  : () {
                                      setState(() => _view = null);
                                      ref.invalidate(provider);
                                    },
                              child: Text(
                                l10n.botPlayAgain,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : null,
          below: [
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Step(
                  id: BotsIds.first,
                  label: l10n.reviewGoToStart,
                  icon: Icons.first_page,
                  onTap: ply > 0 ? () => _show(0, plies) : null,
                ),
                _Step(
                  id: BotsIds.previous,
                  label: l10n.reviewPreviousMove,
                  icon: Icons.chevron_left,
                  onTap: ply > 0 ? () => _show(ply - 1, plies) : null,
                ),
                _Step(
                  id: BotsIds.next,
                  label: l10n.reviewNextMove,
                  icon: Icons.chevron_right,
                  onTap: live ? null : () => _show(ply + 1, plies),
                ),
                _Step(
                  id: BotsIds.last,
                  label: l10n.reviewGoToEnd,
                  icon: Icons.last_page,
                  onTap: live ? null : () => _show(plies, plies),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              identifier: BotsIds.status,
              child: Text(
                live ? status : l10n.botViewingEarlier,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: live ? null : muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Saves the finished game once: a second tap while the first save runs
  /// (the consent sheet, the queue) would store the game twice.
  Future<void> _save(BuildContext context, WidgetRef ref, bool analyse) async {
    if (_saving) return;
    final state = ref.read(botGameProvider(bot));
    final record = botGameRecord(
      bot,
      state,
      playerName: switch (ref.read(authStateProvider)) {
        SignedIn(:final name) => name,
        SignedOut() => null,
      },
      eventName: context.l10n.botEventName,
    );
    setState(() => _saving = true);
    try {
      await widget.onSave(context, record, analyse: analyse);
    } finally {
      // A save that worked leads away to the library, but this screen is
      // still mounted until the next frame (and while it slides out): the
      // buttons come back only when it is still the screen on top then,
      // that is when nothing was saved.
      SchedulerBinding.instance
        ..addPostFrameCallback((_) {
          if (!mounted) return;
          if (ModalRoute.of(this.context)?.isCurrent ?? true) {
            setState(() => _saving = false);
          }
        })
        ..ensureVisualUpdate();
    }
  }

  static String _resultText(AppLocalizations l10n, BotGameState state) {
    final userWon = switch (state.result) {
      GameResult.whiteWins => state.userSide == Side.white,
      GameResult.blackWins => state.userSide == Side.black,
      _ => null,
    };
    final outcome = switch (userWon) {
      true => l10n.botWon,
      false => l10n.botLost,
      null => l10n.botDraw,
    };
    final reason = switch (state.end!) {
      BotGameEnd.checkmate => l10n.botEndCheckmate,
      BotGameEnd.stalemate => l10n.botEndStalemate,
      BotGameEnd.insufficientMaterial => l10n.botEndInsufficient,
      BotGameEnd.repetition => l10n.botEndRepetition,
      BotGameEnd.fiftyMoves => l10n.botEndFiftyMoves,
      BotGameEnd.resigned => l10n.botEndResigned,
    };
    return '$outcome · $reason';
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.id,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String id;
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: id,
    child: IconButton(
      tooltip: label,
      onPressed: onTap,
      icon: Icon(icon),
      iconSize: 28,
      constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
    ),
  );
}

/// A player above or below the board: name, the pieces they are up and
/// the lead in points.
class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.name,
    required this.side,
    required this.balance,
    this.detail,
  });

  final String name;
  final String? detail;
  final Side side;
  final MaterialBalance balance;

  static const _glyphs = {
    Role.queen: '\u265B',
    Role.rook: '\u265C',
    Role.bishop: '\u265D',
    Role.knight: '\u265E',
    Role.pawn: '\u265F',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final up = balance.of(side);
    final lead = balance.leadOf(side);
    return Row(
      children: [
        Flexible(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (detail != null)
                  TextSpan(
                    text: '  $detail',
                    style: TextStyle(color: muted),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        // U+FE0E: the text form, never the pawn emoji.
        Text(
          [for (final role in up) '${_glyphs[role]}\uFE0E'].join(),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: muted,
            fontSize: 20,
            height: 1,
            letterSpacing: -3,
          ),
        ),
        if (lead > 0) ...[
          const SizedBox(width: AppSpacing.xs),
          Text(
            '+$lead',
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        ],
      ],
    );
  }
}

/// The moves in one scrolling line, the current one marked; tap to see
/// the board after it.
class _MoveStrip extends StatefulWidget {
  const _MoveStrip({
    required this.san,
    required this.current,
    required this.onSelect,
  });

  final List<String> san;

  /// Plies shown on the board; the marked move is the one before it.
  final int current;
  final ValueChanged<int> onSelect;

  @override
  State<_MoveStrip> createState() => _MoveStripState();
}

class _MoveStripState extends State<_MoveStrip> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _currentKey = GlobalKey(debugLabel: 'current move');

  @override
  void didUpdateWidget(_MoveStrip old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current || old.san.length != widget.san.length) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        final context = _currentKey.currentContext;
        if (!mounted || context == null) return;
        unawaited(
          Scrollable.ensureVisible(
            context,
            alignment: 0.5,
            duration: const Duration(milliseconds: 150),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final style = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return SizedBox(
      height: 36,
      child: ListView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        children: [
          for (final (i, san) in widget.san.indexed) ...[
            if (i.isEven)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.sm, right: 2),
                child: Center(
                  child: Text(
                    '${i ~/ 2 + 1}.',
                    style: style?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ),
            _move(context, i, san, style),
          ],
        ],
      ),
    );
  }

  Widget _move(BuildContext context, int i, String san, TextStyle? style) {
    final scheme = Theme.of(context).colorScheme;
    final current = i + 1 == widget.current;
    return Center(
      key: current ? _currentKey : null,
      child: Semantics(
        identifier: BotsIds.move(i + 1),
        selected: current,
        child: InkWell(
          onTap: () => widget.onSelect(i + 1),
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: current ? scheme.secondaryContainer : null,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Text(
              context.displaySan(san),
              style: style?.copyWith(
                color: current ? scheme.onSecondaryContainer : scheme.onSurface,
                fontWeight: current ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
