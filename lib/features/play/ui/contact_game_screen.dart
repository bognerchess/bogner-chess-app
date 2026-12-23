// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/chess/board_page.dart';
import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/device/screen_wakelock.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/piece_dot.dart';
import 'package:bogner_chess/features/play/domain/contact_game_board.dart';
import 'package:bogner_chess/features/play/domain/play_providers.dart';
import 'package:bogner_chess/features/play/domain/visible_contact_game.dart';
import 'package:bogner_chess/features/play/ui/live_widgets.dart';
import 'package:bogner_chess/features/play/ui/play_text.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One game against a contact: the board to play on, the moves, whose move
/// it is and until when (a live game: the two clocks, the first-move
/// countdown and the connection), the draw offer, resign and abort. An open
/// challenge shows its answer buttons, the user's own live challenge the
/// waiting screen; an ended game its result and the way to the library,
/// where the analysis lives.
class ContactGameScreen extends ConsumerStatefulWidget {
  const ContactGameScreen({required this.gameId, super.key});

  final String gameId;

  @override
  ConsumerState<ContactGameScreen> createState() => _ContactGameScreenState();
}

class _ContactGameScreenState extends ConsumerState<ContactGameScreen> {
  String get gameId => widget.gameId;

  /// For [dispose], where `ref` is no longer to be used.
  late final ProviderContainer _container;
  late final VisibleContactGames _visible;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    // No push banner about this game while it is on screen.
    _visible = ref.read(visibleContactGamesProvider)..show(gameId);
  }

  @override
  void didUpdateWidget(ContactGameScreen old) {
    super.didUpdateWidget(old);
    if (old.gameId != gameId) {
      _visible
        ..hide(old.gameId)
        ..show(gameId);
    }
  }

  @override
  void dispose() {
    _visible.hide(gameId);
    // Leaving the game: the list and the badge under it load once more.
    // What happened here reached them move by move, but not everything
    // (a game the list did not have yet, the other rows' deadlines).
    final container = _container;
    scheduleMicrotask(() {
      // Not while the tree is locked; and not after the app is gone.
      try {
        container
          ..invalidate(contactGamesProvider)
          ..invalidate(contactGameBadgeProvider);
      } on StateError {
        // The container was disposed with the app.
      }
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final game = ref.watch(contactGameProvider(gameId));
    return switch (game) {
      AsyncValue(value: final game?)
          when game.isLive &&
              game.challengedByMe &&
              game.startedAt == null &&
              (game.isChallenge ||
                  game.status == ContactGameStatus.declined ||
                  game.status == ContactGameStatus.cancelled ||
                  game.status == ContactGameStatus.expired) =>
        _Waiting(game: game),
      AsyncValue(value: final game?) => _Game(game: game),
      AsyncData() => AppScaffold(
        title: l10n.playTitle,
        body: EmptyState(
          icon: CupertinoIcons.question_circle,
          title: l10n.playGameGone,
        ),
      ),
      AsyncError() => AppScaffold(
        title: l10n.playTitle,
        body: ErrorRetry(
          message: l10n.playLoadFailed,
          onRetry: () => ref.invalidate(contactGameProvider(gameId)),
        ),
      ),
      _ => AppScaffold(
        title: l10n.playTitle,
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

/// The challenger's screen of an open live challenge.
class _Waiting extends ConsumerStatefulWidget {
  const _Waiting({required this.game});

  final ContactGame game;

  @override
  ConsumerState<_Waiting> createState() => _WaitingState();
}

class _WaitingState extends ConsumerState<_Waiting> {
  bool _busy = false;

  Future<void> _withdraw() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(playControllerProvider).cancelChallenge(widget.game);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(playErrorText(l10n, error))),
      );
      if (mounted) {
        unawaited(
          ref.read(contactGameProvider(widget.game.id).notifier).reload(),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: opponentName(context.l10n, widget.game),
    body: LiveWaitingView(
      game: widget.game,
      busy: _busy,
      onWithdraw: () => unawaited(_withdraw()),
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.play),
    ),
  );
}

/// A move shown at once, before the server has answered. The clocks stay
/// as the server last sent them: the user's keeps running until the server
/// has the move, as it does there.
typedef _Pending = ({Position position, Move move, String san});

/// How often a daily game whose deadline has passed is loaded again, ten
/// seconds apart, until the server has ended it.
const int _deadlineChecks = 6;

/// After this long without an answer a move is shown as not yet confirmed.
const Duration _unconfirmedAfter = Duration(milliseconds: 700);

class _Game extends ConsumerStatefulWidget {
  const _Game({required this.game});

  final ContactGame game;

  @override
  ConsumerState<_Game> createState() => _GameState();
}

class _GameState extends ConsumerState<_Game> {
  /// The ply the board shows while stepping back; null: the game as it is.
  int? _view;
  bool _flipped = false;
  _Pending? _pending;

  /// The pending move has had no answer for a moment, or is being sent
  /// again.
  bool _unconfirmed = false;
  Timer? _unconfirmedTimer;
  bool _busy = false;

  ContactGame get game => widget.game;
  late final ScreenWakelock _wakelock;
  bool _awake = false;

  @override
  void initState() {
    super.initState();
    _wakelock = ref.read(screenWakelockProvider);
    _syncWakelock();
    _syncDeadline();
  }

  @override
  void didUpdateWidget(_Game old) {
    super.didUpdateWidget(old);
    // A new move from the server: back to the live board. The own move
    // that arrived over the subscription is no longer pending.
    if (old.game.ply != game.ply) {
      _view = null;
      if (_pending != null && game.ply > old.game.ply) {
        _pending = null;
        _unconfirmed = false;
        _unconfirmedTimer?.cancel();
      }
    }
    _syncWakelock();
    _syncDeadline();
  }

  @override
  void dispose() {
    if (_awake) unawaited(_wakelock.disable());
    _unconfirmedTimer?.cancel();
    _deadlineTimer?.cancel();
    super.dispose();
  }

  /// A running live game keeps the screen on.
  void _syncWakelock() {
    final want = game.isLive && game.isActive;
    if (want == _awake) return;
    _awake = want;
    unawaited(want ? _wakelock.enable() : _wakelock.disable());
  }

  /// The deadline of the daily game the timer below waits for.
  DateTime? _deadline;
  Timer? _deadlineTimer;
  int _deadlineChecked = 0;

  /// A daily game is loaded again when its deadline passes here: the server
  /// ends it on time, and the screen must not say "deadline passed" over a
  /// board that still takes moves until somebody pulls to refresh.
  void _syncDeadline() {
    final deadline = game.isActive && !game.isLive ? game.deadlineAt : null;
    if (deadline == _deadline) return;
    _deadline = deadline;
    _deadlineChecked = 0;
    _deadlineTimer?.cancel();
    _deadlineTimer = null;
    if (deadline != null) _awaitDeadline(deadline);
  }

  void _awaitDeadline(DateTime deadline) {
    final left = deadline.difference(ref.read(playClockProvider)());
    final Duration wait;
    if (left > Duration.zero) {
      // A moment later: the server's clock may be a little behind.
      wait = left + const Duration(seconds: 1);
    } else {
      wait = Duration(seconds: _deadlineChecked == 0 ? 1 : 10);
    }
    _deadlineTimer = Timer(wait, () {
      if (!mounted) return;
      // The text of the deadline, and what the server says now.
      setState(() {});
      unawaited(_notifier.reload());
      if (++_deadlineChecked < _deadlineChecks) _awaitDeadline(deadline);
    });
  }

  ContactGameNotifier get _notifier =>
      ref.read(contactGameProvider(game.id).notifier);

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _play(ContactGameBoard board, NormalMove move) async {
    if (_pending != null || _busy || !game.isMyTurn) return;
    final before = board.live;
    final normal = before.normalizeMove(move);
    if (!before.isLegal(normal)) return;
    final (after, san) = before.makeSan(normal);
    final uci = contactMoveUci(before, move);
    final l10n = context.l10n;
    void unconfirmed() {
      if (mounted && _pending != null) setState(() => _unconfirmed = true);
    }

    _unconfirmedTimer?.cancel();
    _unconfirmedTimer = Timer(_unconfirmedAfter, unconfirmed);
    setState(() {
      _view = null;
      _unconfirmed = false;
      _pending = (position: after, move: normal, san: san);
    });
    try {
      await ref
          .read(playControllerProvider)
          .move(game, uci, onUnconfirmed: unconfirmed);
    } on Object catch (error) {
      // Back to the server's position, then the server's latest.
      if (mounted) {
        _snack(
          error is ApiNetworkError || error is TimeoutException
              ? l10n.playMoveFailed
              : playErrorText(l10n, error),
        );
        unawaited(_notifier.reload());
      }
    } finally {
      _unconfirmedTimer?.cancel();
      if (mounted) {
        setState(() {
          _pending = null;
          _unconfirmed = false;
        });
      }
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      if (mounted) {
        _snack(playErrorText(l10n, error));
        unawaited(_notifier.reload());
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm({
    required String title,
    required String message,
    required String confirm,
    required String key,
    required Future<void> Function() action,
    bool destructive = true,
  }) async {
    final l10n = context.l10n;
    final yes = await showConfirmDialog(
      context,
      title: title,
      message: message,
      confirm: confirm,
      cancel: l10n.playCancel,
      destructive: destructive,
      confirmKey: ValueKey(key),
    );
    if (yes == true && mounted) await _run(action);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final controller = ref.read(playControllerProvider);
    final now = ref.watch(playClockProvider)();
    final board = ContactGameBoard.of(game);
    final pending = _pending;
    final san = [...game.movesSan, ?pending?.san];
    final plies = san.length;
    final ply = (_view ?? plies).clamp(0, plies);
    final live = ply == plies;
    final position = live ? (pending?.position ?? board.live) : board.at(ply);
    final lastMove = live && pending != null
        ? pending.move
        : board.moveBefore(ply);
    final mySide = game.orientation == PlayerColor.black
        ? Side.black
        : Side.white;
    final bottom = _flipped ? mySide.opposite : mySide;
    final name = opponentName(l10n, game);
    final canMove =
        live && game.isActive && game.isMyTurn && pending == null && !_busy;

    final String status;
    if (game.isChallenge) {
      status = game.challengedByMe
          ? l10n.playChallengeWaiting(name)
          : l10n.playChallengesYou(name);
    } else if (game.isEnded) {
      status = endedText(l10n, game);
    } else if (pending != null && _unconfirmed) {
      status = l10n.playMoveSending;
    } else if (pending != null || !game.isMyTurn) {
      status = l10n.playTheirMove(name);
    } else {
      status = l10n.playSectionYourMove;
    }
    final deadline = game.deadlineAt;

    final liveClock = game.isLive ? game.liveClock : null;
    final opponent = game.opponent;
    Widget playerRow(Side side, String label, String clockId) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          // The other player's picture, as in the list.
          if (side != mySide && opponent != null) ...[
            PlayerAvatar(player: opponent, radius: 13),
            const SizedBox(width: AppSpacing.sm),
          ],
          // No colour before a random draw has been made.
          if (game.myColor != null) ...[
            PieceDot(
              side == Side.white ? PlayerColor.white : PlayerColor.black,
              size: 14,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (liveClock != null) ...[
            const SizedBox(width: AppSpacing.sm),
            LiveClockFace(
              clock: liveClock,
              side: side == Side.white ? PlayerColor.white : PlayerColor.black,
              identifier: clockId,
            ),
          ],
        ],
      ),
    );
    String labelOf(Side side) => side == mySide ? l10n.botYou : name;

    return AppScaffold(
      title: name,
      actions: [
        Semantics(
          identifier: PlayIds.flip,
          child: IconButton(
            tooltip: l10n.playFlip,
            onPressed: () => setState(() => _flipped = !_flipped),
            icon: const Icon(CupertinoIcons.arrow_2_circlepath),
          ),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: _notifier.reload,
        child: BoardPage(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          above: [
            _MoveStrip(
              san: san,
              current: ply,
              onSelect: (p) => setState(() => _view = p >= plies ? null : p),
            ),
          ],
          boardTop: playerRow(
            bottom.opposite,
            labelOf(bottom.opposite),
            PlayIds.clockTop,
          ),
          board: BoardView(
            position: position,
            orientation: bottom,
            interaction: canMove
                ? BoardInteraction.entry
                : BoardInteraction.readOnly,
            lastMove: lastMove,
            theme: ref.watch(boardThemeProvider),
            semanticsLabels: boardLabelsOf(l10n),
            onMove: (move) => unawaited(_play(board, move)),
          ),
          boardBottom: playerRow(bottom, labelOf(bottom), PlayIds.clockBottom),
          below: [
            // The banners come and go during a game: under the board, so
            // that the board never moves under the finger.
            if (game.isLive && game.isActive && pending == null)
              FirstMoveBanner(game: game),
            if (game.drawOffer != DrawOfferState.none && game.isActive)
              _DrawBanner(
                game: game,
                busy: _busy,
                onAnswer: (accept) => unawaited(
                  _run(() => controller.respondDrawOffer(game, accept: accept)),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              identifier: PlayIds.status,
              child: Text(
                live ? status : l10n.botViewingEarlier,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: live ? null : muted,
                ),
              ),
            ),
            if (game.isLive) ...[
              if (!game.isEnded)
                Text(
                  gameTermsText(l10n, game),
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              if (game.isActive) const ReconnectLine(),
            ] else if (game.isActive && deadline != null)
              Semantics(
                identifier: PlayIds.deadline,
                child: Text(
                  '${deadlineText(l10n, deadline, now)} · '
                  '${paceText(l10n, game)}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              )
            else if (!game.isEnded)
              Text(
                gameTermsText(l10n, game),
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              ),
            const SizedBox(height: AppSpacing.md),
            ..._actions(context, controller),
          ],
        ),
      ),
    );
  }

  List<Widget> _actions(BuildContext context, PlayController controller) {
    final l10n = context.l10n;
    final name = opponentName(l10n, game);
    if (game.isChallenge) {
      return game.challengedByMe
          ? [
              Semantics(
                identifier: PlayIds.withdraw(game.id),
                child: OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _run(() => controller.cancelChallenge(game)),
                        ),
                  child: Text(l10n.playWithdraw),
                ),
              ),
            ]
          : [
              Semantics(
                identifier: PlayIds.accept(game.id),
                child: FilledButton(
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _run(() async {
                            final started = await controller.respondChallenge(
                              game,
                              accept: true,
                            );
                            controller.askForPushAfter(started);
                          }),
                        ),
                  child: Text(l10n.playAccept),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                identifier: PlayIds.decline(game.id),
                child: OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _run(
                            () => controller.respondChallenge(
                              game,
                              accept: false,
                            ),
                          ),
                        ),
                  child: Text(l10n.playDecline),
                ),
              ),
            ];
    }
    if (game.isEnded) {
      final libraryId = game.myChessGameId;
      return [
        if (libraryId != null)
          Semantics(
            identifier: PlayIds.openInLibrary,
            child: FilledButton.icon(
              // Pushed, so that back returns to the game and the list.
              onPressed: () =>
                  unawaited(context.push(AppRoutes.game(libraryId))),
              icon: const Icon(CupertinoIcons.chart_bar_alt_fill),
              label: Text(l10n.playAnalyseInLibrary),
            ),
          ),
      ];
    }
    return [
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          // Not next to the other side's offer: the server takes an offer
          // then as accepting it, and the banner has the answer buttons.
          if (game.canOfferDraw && game.drawOffer != DrawOfferState.offeredToMe)
            Semantics(
              identifier: PlayIds.offerDraw,
              child: OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => unawaited(
                        _confirm(
                          title: l10n.playOfferDrawConfirm,
                          message: l10n.playOfferDrawMessage(name),
                          confirm: l10n.playOfferDraw,
                          key: PlayIds.confirmDraw,
                          destructive: false,
                          action: () => controller.offerDraw(game),
                        ),
                      ),
                icon: const Icon(CupertinoIcons.hand_raised),
                label: Text(l10n.playOfferDraw),
              ),
            ),
          if (game.canAbort)
            Semantics(
              identifier: PlayIds.abort,
              child: OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => unawaited(
                        _confirm(
                          title: l10n.playAbortConfirm,
                          message: l10n.playAbortMessage,
                          confirm: l10n.playAbort,
                          key: PlayIds.confirmAbort,
                          action: () => controller.abort(game),
                        ),
                      ),
                icon: const Icon(CupertinoIcons.xmark),
                label: Text(l10n.playAbort),
              ),
            )
          else
            Semantics(
              identifier: PlayIds.resign,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                onPressed: _busy
                    ? null
                    : () => unawaited(
                        _confirm(
                          title: l10n.playResignConfirm,
                          message: l10n.playResignMessage(name),
                          confirm: l10n.playResign,
                          key: PlayIds.confirmResign,
                          action: () => controller.resign(game),
                        ),
                      ),
                icon: const Icon(CupertinoIcons.flag),
                label: Text(l10n.playResign),
              ),
            ),
        ],
      ),
    ];
  }
}

/// The open draw offer: the user's (it stands until the other side moves or
/// answers) or the other side's, with accept and decline.
class _DrawBanner extends StatelessWidget {
  const _DrawBanner({
    required this.game,
    required this.busy,
    required this.onAnswer,
  });

  final ContactGame game;
  final bool busy;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final toMe = game.drawOffer == DrawOfferState.offeredToMe;
    return Semantics(
      identifier: PlayIds.drawBanner,
      child: Container(
        margin: const EdgeInsets.only(top: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              toMe
                  ? l10n.playDrawOfferedToMe(opponentName(l10n, game))
                  : l10n.playDrawOfferedByMe,
              style: TextStyle(color: scheme.onSecondaryContainer),
            ),
            if (toMe) ...[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  Semantics(
                    identifier: PlayIds.acceptDraw,
                    child: FilledButton(
                      onPressed: busy ? null : () => onAnswer(true),
                      child: Text(l10n.playAccept),
                    ),
                  ),
                  Semantics(
                    identifier: PlayIds.declineDraw,
                    child: OutlinedButton(
                      onPressed: busy ? null : () => onAnswer(false),
                      child: Text(l10n.playDecline),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The moves in one scrolling line, the current one marked; tap to see the
/// board after it.
class _MoveStrip extends StatefulWidget {
  const _MoveStrip({
    required this.san,
    required this.current,
    required this.onSelect,
  });

  final List<String> san;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  State<_MoveStrip> createState() => _MoveStripState();
}

class _MoveStripState extends State<_MoveStrip> {
  final GlobalKey _currentKey = GlobalKey(debugLabel: 'current move');

  @override
  void initState() {
    super.initState();
    _reveal();
  }

  @override
  void didUpdateWidget(_MoveStrip old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current || old.san.length != widget.san.length) {
      _reveal();
    }
  }

  void _reveal() => SchedulerBinding.instance.addPostFrameCallback((_) {
    final context = _currentKey.currentContext;
    if (!mounted || context == null) return;
    unawaited(Scrollable.ensureVisible(context, alignment: 0.5));
  });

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
            Center(
              key: i + 1 == widget.current ? _currentKey : null,
              child: Semantics(
                identifier: PlayIds.move(i + 1),
                selected: i + 1 == widget.current,
                child: InkWell(
                  onTap: () => widget.onSelect(i + 1),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: i + 1 == widget.current
                          ? scheme.secondaryContainer
                          : null,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Text(
                      context.displaySan(san),
                      style: style?.copyWith(
                        fontWeight: i + 1 == widget.current
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
