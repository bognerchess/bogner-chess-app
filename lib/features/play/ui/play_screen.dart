// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/push/ui/push_off_hint.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/play/domain/live_clock.dart';
import 'package:bogner_chess/features/play/domain/play_providers.dart';
import 'package:bogner_chess/features/play/ui/challenge_sheet.dart';
import 'package:bogner_chess/features/play/ui/play_text.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Spielen": the daily games between contacts. The user's move first, then
/// the other side's, then challenges to and from the user, then what ended
/// in the last days (a finished game opens in the library).
class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final games = ref.watch(contactGamesProvider);
    Future<void> refresh() {
      ref.invalidate(contactGameBadgeProvider);
      return ref.refresh(contactGamesProvider.future);
    }

    return AppScaffold(
      title: l10n.playTitle,
      body: switch (games) {
        AsyncValue(:final value?) => _PlayList(
          sections: PlaySections.of(value),
          onRefresh: refresh,
        ),
        AsyncError() => ErrorRetry(
          message: l10n.playLoadFailed,
          onRetry: () => ref.invalidate(contactGamesProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _PlayList extends StatelessWidget {
  const _PlayList({required this.sections, required this.onRefresh});

  final PlaySections sections;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (sections.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: Semantics(
                identifier: PlayIds.empty,
                child: EmptyState(
                  icon: CupertinoIcons.person_2,
                  title: l10n.playEmptyTitle,
                  message: l10n.playEmptyMessage,
                  actionLabel: l10n.playNewChallenge,
                  onAction: () => unawaited(pickContactAndChallenge(context)),
                ),
              ),
            ),
          ),
        ),
      );
    }
    Iterable<Widget> section(String title, List<ContactGame> games) sync* {
      if (games.isEmpty) return;
      yield TeachingSectionHeader(title);
      yield TeachingCard(
        child: Column(
          children: [
            for (final (i, game) in games.indexed) ...[
              if (i > 0) const Divider(height: 1, indent: 64),
              _GameRow(game: game),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        children: [
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            identifier: PlayIds.newChallenge,
            child: FilledButton.icon(
              onPressed: () => unawaited(pickContactAndChallenge(context)),
              icon: const Icon(CupertinoIcons.add),
              label: Text(l10n.playNewChallenge),
            ),
          ),
          // Without notifications a challenge or the user's move waits
          // unseen until the app is opened.
          PushOffHint(
            message: l10n.playPushOffHint,
            padding: const EdgeInsets.only(top: AppSpacing.sm),
          ),
          ...section(l10n.playSectionYourMove, sections.yourMove),
          ...section(l10n.playSectionTheirMove, sections.theirMove),
          ...section(l10n.playSectionIncoming, sections.incoming),
          ...section(l10n.playSectionOutgoing, sections.outgoing),
          ...section(l10n.playSectionEnded, sections.ended),
        ],
      ),
    );
  }
}

class _GameRow extends ConsumerStatefulWidget {
  const _GameRow({required this.game});

  final ContactGame game;

  @override
  ConsumerState<_GameRow> createState() => _GameRowState();
}

class _GameRowState extends ConsumerState<_GameRow> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(playErrorText(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open() {
    final game = widget.game;
    final libraryId = game.myChessGameId;
    if (game.isEnded && libraryId != null) {
      // Finished games live in the library, where they can be analysed.
      // Pushed above the list, so that back returns to it.
      unawaited(context.push(AppRoutes.game(libraryId)));
    } else {
      unawaited(context.push(AppRoutes.playGame(game.id)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final game = widget.game;
    final controller = ref.read(playControllerProvider);
    final now = ref.watch(playClockProvider)();
    final opponent = game.opponent;
    final detail = switch (game) {
      // A live game's deadline is the clock, which only its screen shows.
      ContactGame(isLive: true, isEnded: false) => gameTermsText(l10n, game),
      ContactGame(isActive: true, :final deadlineAt?) =>
        '${paceText(l10n, game)} · '
            '${deadlineText(l10n, deadlineAt, now)}',
      ContactGame(isEnded: true) => endedText(l10n, game),
      _ => gameTermsText(l10n, game),
    };
    final Widget? actions = switch (game) {
      ContactGame(isChallenge: true, challengedByMe: false) => Wrap(
        spacing: AppSpacing.sm,
        children: [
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
                        if (mounted) {
                          unawaited(
                            this.context.push(AppRoutes.playGame(started.id)),
                          );
                        }
                        controller.askForPushAfter(started);
                      }),
                    ),
              child: Text(l10n.playAccept),
            ),
          ),
          Semantics(
            identifier: PlayIds.decline(game.id),
            child: OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => unawaited(
                      _run(
                        () => controller.respondChallenge(game, accept: false),
                      ),
                    ),
              child: Text(l10n.playDecline),
            ),
          ),
        ],
      ),
      ContactGame(isChallenge: true, challengedByMe: true) => Semantics(
        identifier: PlayIds.withdraw(game.id),
        child: OutlinedButton(
          onPressed: _busy
              ? null
              : () => unawaited(_run(() => controller.cancelChallenge(game))),
          child: Text(l10n.playWithdraw),
        ),
      ),
      _ => null,
    };
    final tappable = !game.isEnded || game.myChessGameId != null;
    return Semantics(
      identifier: PlayIds.row(game.id),
      button: tappable,
      child: InkWell(
        onTap: tappable ? _open : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (opponent != null)
                PlayerAvatar(player: opponent)
              else
                const CircleAvatar(
                  radius: 20,
                  child: Icon(CupertinoIcons.person),
                ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            opponentName(l10n, game),
                            style: theme.textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (game.isLive) ...[
                          const SizedBox(width: AppSpacing.sm),
                          _LiveChip(game: game),
                        ],
                      ],
                    ),
                    Text(
                      detail,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    if (actions != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      actions,
                    ],
                  ],
                ),
              ),
              if (tappable) ...[
                const SizedBox(width: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Icon(
                    CupertinoIcons.chevron_forward,
                    size: 16,
                    color: muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Live 3 + 2" on a live game or challenge.
class _LiveChip extends StatelessWidget {
  const _LiveChip({required this.game});

  final ContactGame game;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final control = game.timeControl;
    return Semantics(
      identifier: PlayIds.liveChip,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: game.isEnded
              ? scheme.surfaceContainerHighest
              : scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        child: Text(
          control == null
              ? l10n.playLiveChip
              : '${l10n.playLiveChip} ${timeControlLabel(control)}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: game.isEnded
                ? scheme.onSurfaceVariant
                : scheme.onTertiaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
