// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/live_socket.dart';
import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/monotonic_clock.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/play/domain/live_clock.dart';
import 'package:bogner_chess/features/play/domain/play_providers.dart';
import 'package:bogner_chess/features/play/ui/play_text.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Rebuilds [builder] every 100 ms while [ticking], but only when [keyOf]
/// changes: a clock above ten seconds rebuilds once a second, and nothing
/// around it rebuilds at all. Stopped, it holds no timer.
class MonotonicTicker extends ConsumerStatefulWidget {
  const MonotonicTicker({
    required this.ticking,
    required this.keyOf,
    required this.builder,
    super.key,
  });

  final bool ticking;
  final Object Function(Duration now) keyOf;
  final Widget Function(BuildContext context, Duration now) builder;

  @override
  ConsumerState<MonotonicTicker> createState() => _MonotonicTickerState();
}

class _MonotonicTickerState extends ConsumerState<MonotonicTicker> {
  Timer? _timer;
  Object? _key;

  MonotonicClock get _clock => ref.read(monotonicClockProvider);

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(MonotonicTicker old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.ticking && _timer == null) {
      _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        final key = widget.keyOf(_clock());
        if (key != _key && mounted) setState(() {});
      });
    } else if (!widget.ticking) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = _clock();
    _key = widget.keyOf(now);
    return widget.builder(context, now);
  }
}

/// One side's clock of a live game: the time as of now, tenths under ten
/// seconds, the running clock marked, low time in the error colour.
class LiveClockFace extends StatelessWidget {
  const LiveClockFace({
    required this.clock,
    required this.side,
    required this.identifier,
    super.key,
  });

  final LiveClock clock;
  final PlayerColor side;
  final String identifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final running = clock.runningSide == side;
    return MonotonicTicker(
      ticking: running,
      keyOf: (now) => formatClock(readLiveClock(clock, now).of(side)),
      builder: (context, now) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final left = readLiveClock(clock, now).of(side);
        final low = isLowTime(left, clock.initialMs);
        final text = formatClock(left);
        final Color background;
        final Color foreground;
        if (running && low) {
          background = scheme.errorContainer;
          foreground = scheme.onErrorContainer;
        } else if (running) {
          background = scheme.primaryContainer;
          foreground = scheme.onPrimaryContainer;
        } else {
          background = scheme.surfaceContainerHighest;
          foreground = low ? scheme.error : scheme.onSurfaceVariant;
        }
        return Semantics(
          identifier: identifier,
          label: side == PlayerColor.white
              ? l10n.playClockWhite
              : l10n.playClockBlack,
          value: text,
          excludeSemantics: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: Text(
              text,
              style: theme.textTheme.titleMedium?.copyWith(
                color: foreground,
                fontWeight: running ? FontWeight.w700 : FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Before the clocks start: whose first move it is and how many seconds are
/// left before the game is aborted.
class FirstMoveBanner extends StatelessWidget {
  const FirstMoveBanner({required this.game, super.key});

  final ContactGame game;

  @override
  Widget build(BuildContext context) {
    final clock = game.liveClock;
    if (clock == null || clock.firstMoveMsLeft == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return MonotonicTicker(
      ticking: true,
      keyOf: (now) => countdownSeconds(
        readLiveClock(clock, now).firstMoveLeft ?? Duration.zero,
      ),
      builder: (context, now) {
        final scheme = Theme.of(context).colorScheme;
        final seconds = countdownSeconds(
          readLiveClock(clock, now).firstMoveLeft ?? Duration.zero,
        );
        final text = game.isMyTurn
            ? l10n.playFirstMoveYou(seconds)
            : l10n.playFirstMoveThem(opponentName(l10n, game), seconds);
        return Semantics(
          identifier: PlayIds.firstMove,
          child: Container(
            margin: const EdgeInsets.only(top: AppSpacing.sm),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: game.isMyTurn
                  ? scheme.tertiaryContainer
                  : scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: game.isMyTurn
                        ? scheme.onTertiaryContainer
                        : scheme.onSecondaryContainer,
                  ),
                ),
                Text(
                  l10n.playFirstMoveHint,
                  style: TextStyle(
                    color: game.isMyTurn
                        ? scheme.onTertiaryContainer
                        : scheme.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "Verbindung wird wiederhergestellt…" while the live socket is down.
class ReconnectLine extends ConsumerWidget {
  const ReconnectLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(liveConnectionProvider).value;
    final down =
        state == LiveSocketState.waiting || state == LiveSocketState.connecting;
    if (!down) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Semantics(
      identifier: PlayIds.reconnecting,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Row(
          children: [
            const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                context.l10n.playReconnecting,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A live challenge's 60 seconds, counted from when it was first seen on
/// this screen: the server's expiry is a wall-clock time, so it is read once
/// (and capped at a minute) and then counted down on the monotonic clock.
class ChallengeCountdown extends ConsumerStatefulWidget {
  const ChallengeCountdown({
    required this.game,
    required this.builder,
    super.key,
  });

  final ContactGame game;
  final Widget Function(BuildContext context, int seconds, double fraction)
  builder;

  static const Duration window = Duration(seconds: 60);

  @override
  ConsumerState<ChallengeCountdown> createState() => _ChallengeCountdownState();
}

class _ChallengeCountdownState extends ConsumerState<ChallengeCountdown> {
  late final Duration _endsAt;

  @override
  void initState() {
    super.initState();
    final now = ref.read(monotonicClockProvider)();
    var left = ChallengeCountdown.window;
    final expires = widget.game.challengeExpiresAt;
    if (expires != null) {
      final wall = expires.difference(ref.read(playClockProvider)());
      if (wall < left) left = wall.isNegative ? Duration.zero : wall;
    }
    _endsAt = now + left;
  }

  @override
  Widget build(BuildContext context) => MonotonicTicker(
    ticking: true,
    keyOf: (now) => countdownSeconds(_endsAt - now),
    builder: (context, now) {
      final left = _endsAt - now;
      final seconds = countdownSeconds(left);
      final fraction = left.isNegative
          ? 0.0
          : left.inMilliseconds / ChallengeCountdown.window.inMilliseconds;
      return widget.builder(context, seconds, fraction.clamp(0, 1));
    },
  );
}

/// The challenger's screen while a live challenge waits: "Warte auf Anna",
/// the preset, the minute running down, withdraw. Declined, withdrawn or
/// expired, it says so and leads back to the list.
class LiveWaitingView extends StatelessWidget {
  const LiveWaitingView({
    required this.game,
    required this.busy,
    required this.onWithdraw,
    required this.onBack,
    super.key,
  });

  final ContactGame game;
  final bool busy;
  final VoidCallback onWithdraw;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final name = opponentName(l10n, game);
    final open = game.isChallenge;
    return Semantics(
      identifier: PlayIds.waiting,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.xl),
            if (open)
              ChallengeCountdown(
                game: game,
                builder: (context, seconds, fraction) => Column(
                  children: [
                    SizedBox.square(
                      dimension: 120,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: fraction,
                            strokeWidth: 6,
                          ),
                          Center(
                            child: Text(
                              '$seconds',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      identifier: PlayIds.waitingCountdown,
                      child: Text(
                        l10n.playSecondsLeft(seconds),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: muted,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Icon(CupertinoIcons.clock, size: 64, color: muted),
            const SizedBox(height: AppSpacing.lg),
            if (game.opponent case final opponent?) ...[
              Center(child: PlayerAvatar(player: opponent, radius: 28)),
              const SizedBox(height: AppSpacing.sm),
            ],
            Text(
              open ? l10n.playWaitingFor(name) : endedText(l10n, game),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              gameTermsText(l10n, game),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            if (open) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.playWaitingHint,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
            const ReconnectLine(),
            const SizedBox(height: AppSpacing.xl),
            if (open)
              Semantics(
                identifier: PlayIds.withdraw(game.id),
                child: OutlinedButton(
                  onPressed: busy ? null : onWithdraw,
                  child: Text(l10n.playWithdraw),
                ),
              )
            else
              Semantics(
                identifier: PlayIds.backToList,
                child: FilledButton(
                  onPressed: onBack,
                  child: Text(l10n.playBackToList),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
