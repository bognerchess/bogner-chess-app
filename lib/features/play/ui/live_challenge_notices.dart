// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/push/push_hooks.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/play/domain/play_providers.dart';
import 'package:bogner_chess/features/play/ui/live_widgets.dart';
import 'package:bogner_chess/features/play/ui/play_text.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The user's challenge events while the app is open, on whatever screen is
/// showing. A live challenge to the user comes up as a banner at the top
/// with accept (straight into the game) and decline; it goes away when it is
/// withdrawn, expires or is answered elsewhere. Every event loads the Play
/// list and badge again. It sits in `MaterialApp.builder` like
/// `AnalysisNotices`.
class LiveChallengeNotices extends ConsumerStatefulWidget {
  const LiveChallengeNotices({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LiveChallengeNotices> createState() =>
      _LiveChallengeNoticesState();
}

class _LiveChallengeNoticesState extends ConsumerState<LiveChallengeNotices> {
  ContactGame? _incoming;
  bool _busy = false;

  /// Challenges that were answered or ran out here: not shown again.
  final Set<String> _done = {};

  bool _isShowing(String gameId) {
    final config = ref.read(routerProvider).routerDelegate.currentConfiguration;
    return config.matches.isNotEmpty &&
        config.last.matchedLocation == AppRoutes.playGame(gameId);
  }

  void _onEvent(ContactGameEvent event) {
    ref
      ..invalidate(contactGamesProvider)
      ..invalidate(contactGameBadgeProvider);
    final game = event.game;
    if (event.kind == ContactGameEventKind.received &&
        game != null &&
        game.isLive &&
        game.isChallenge &&
        !_isShowing(game.id)) {
      setState(() => _incoming = game);
    } else if (game != null && game.id == _incoming?.id) {
      setState(() => _incoming = null);
    }
  }

  /// A Play push arrived in the foreground. The push of a live challenge
  /// gets no system banner there, because this one has the answer buttons;
  /// so when the event did not come over the socket (it was down), the
  /// challenge is looked up and shown from here.
  Future<void> _onPush() async {
    final List<ContactGame> games;
    try {
      games = await ref.read(contactGamesApiProvider).myGames();
    } on Object {
      return;
    }
    if (!mounted) return;
    final now = ref.read(playClockProvider)();
    final game = games
        .where(
          (g) =>
              g.isLive &&
              g.isChallenge &&
              !g.challengedByMe &&
              !_done.contains(g.id) &&
              (g.challengeExpiresAt?.isAfter(now) ?? true),
        )
        .firstOrNull;
    if (game == null || game.id == _incoming?.id || _isShowing(game.id)) {
      return;
    }
    setState(() => _incoming = game);
  }

  Future<void> _answer(ContactGame game, {required bool accept}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final router = ref.read(routerProvider);
    _done.add(game.id);
    setState(() => _busy = true);
    try {
      final answered = await ref
          .read(playControllerProvider)
          .respondChallenge(game, accept: accept);
      if (accept) unawaited(router.push(AppRoutes.playGame(answered.id)));
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(playErrorText(l10n, error))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _incoming = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(contactGameEventsProvider, (previous, next) {
        if (next case AsyncData(:final value)) _onEvent(value);
      })
      ..listen(playPushTickProvider, (_, _) => unawaited(_onPush()));
    final incoming = _incoming;
    return Stack(
      children: [
        widget.child,
        if (incoming != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: _Banner(
                  key: ValueKey(incoming.id),
                  game: incoming,
                  busy: _busy,
                  onAnswer: (accept) =>
                      unawaited(_answer(incoming, accept: accept)),
                  onExpired: () => setState(() {
                    _done.add(incoming.id);
                    _incoming = null;
                  }),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.game,
    required this.busy,
    required this.onAnswer,
    required this.onExpired,
    super.key,
  });

  final ContactGame game;
  final bool busy;
  final ValueChanged<bool> onAnswer;
  final VoidCallback onExpired;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      identifier: PlayIds.liveBanner,
      container: true,
      child: Material(
        elevation: 6,
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ChallengeCountdown(
            game: game,
            builder: (context, seconds, fraction) {
              if (seconds == 0) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => onExpired(),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (game.opponent case final opponent?) ...[
                        PlayerAvatar(player: opponent),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.playLiveChallengeTitle(
                                opponentName(l10n, game),
                              ),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.onTertiaryContainer,
                              ),
                            ),
                            Text(
                              '${paceText(l10n, game)} · '
                              '${l10n.playSecondsLeft(seconds)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onTertiaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    alignment: WrapAlignment.end,
                    children: [
                      Semantics(
                        identifier: PlayIds.bannerDecline(game.id),
                        child: OutlinedButton(
                          onPressed: busy ? null : () => onAnswer(false),
                          child: Text(l10n.playDecline),
                        ),
                      ),
                      Semantics(
                        identifier: PlayIds.bannerAccept(game.id),
                        child: FilledButton(
                          onPressed: busy ? null : () => onAnswer(true),
                          child: Text(l10n.playAccept),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
