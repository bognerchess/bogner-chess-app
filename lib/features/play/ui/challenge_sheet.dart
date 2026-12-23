// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/play/domain/live_clock.dart';
import 'package:bogner_chess/features/play/domain/play_providers.dart';
import 'package:bogner_chess/features/play/ui/play_text.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Herausfordern" on a contact's profile: a daily game (days per move) or a
/// live game (one of the presets), the colour, then send. Pops with the new
/// challenge, or null. A live challenge then opens its waiting screen.
Future<ContactGame?> showChallengeSheet(BuildContext context, Player player) =>
    showModalBottomSheet<ContactGame>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ChallengeSheet(player: player),
    );

class ChallengeSheet extends ConsumerStatefulWidget {
  const ChallengeSheet({required this.player, super.key});

  final Player player;

  /// What the server accepts.
  static const List<int> days = [1, 3, 7];

  @override
  ConsumerState<ChallengeSheet> createState() => _ChallengeSheetState();
}

class _ChallengeSheetState extends ConsumerState<ChallengeSheet> {
  int _days = 3;
  bool _live = false;
  ContactTimeControl _control = ContactTimeControl.blitz3x2;
  ContactGameColor _color = ContactGameColor.random;
  bool _busy = false;

  Future<void> _send() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(playControllerProvider);
    setState(() => _busy = true);
    try {
      final game = await controller.challenge(
        widget.player,
        daysPerMove: _live ? null : _days,
        timeControl: _live ? _control : null,
        color: _color,
      );
      // A live challenge has its own screen, which says it is waiting.
      if (!_live) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.playChallengeSent)));
      }
      // Swiped away meanwhile: the route below must not be popped.
      if (mounted) navigator.pop(game);
      controller.askForPushAfter(game);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(playErrorText(l10n, error))),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.playChallengeTitle(widget.player.displayName),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (live, label, id) in [
                (false, l10n.playKindDaily, PlayIds.kindDaily),
                (true, l10n.playKindLive, PlayIds.kindLive),
              ])
                Semantics(
                  identifier: id,
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _live == live,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _live = live),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (!_live) ...[
            Text(l10n.playDaysLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final days in ChallengeSheet.days)
                  Semantics(
                    identifier: PlayIds.days(days),
                    child: ChoiceChip(
                      label: Text(l10n.playDaysOption(days)),
                      selected: _days == days,
                      onSelected: _busy
                          ? null
                          : (_) => setState(() => _days = days),
                    ),
                  ),
              ],
            ),
          ] else ...[
            Text(l10n.playTimeControlLabel, style: theme.textTheme.titleSmall),
            for (final category in ContactTimeCategory.values) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                timeCategoryText(l10n, category),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final control in ContactTimeControl.values)
                    if (control.category == category)
                      Semantics(
                        identifier: PlayIds.timeControl(control),
                        child: ChoiceChip(
                          label: Text(timeControlLabel(control)),
                          selected: _control == control,
                          onSelected: _busy
                              ? null
                              : (_) => setState(() => _control = control),
                        ),
                      ),
                ],
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.playColorLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (color, label) in [
                (ContactGameColor.white, l10n.playColorWhite),
                (ContactGameColor.black, l10n.playColorBlack),
                (ContactGameColor.random, l10n.playColorRandom),
              ])
                Semantics(
                  identifier: PlayIds.color(color.name),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _color == color,
                    onSelected: _busy
                        ? null
                        : (_) => setState(() => _color = color),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            identifier: PlayIds.sendChallenge,
            child: FilledButton(
              onPressed: _busy ? null : () => unawaited(_send()),
              child: Text(l10n.playSendChallenge),
            ),
          ),
        ],
      ),
    );
  }
}

/// On a contact's profile: "Herausfordern", and the running game or open
/// challenge with them when there is one (both when there are both). An
/// open challenge replaces the button, since the server takes only one open
/// challenge per pair; a running game does not, more games with the same
/// person may run side by side. Nothing for someone who is not a contact.
class PlayProfileButton extends ConsumerWidget {
  const PlayProfileButton({required this.player, super.key});

  final Player player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final (:running, :challenge) = ref.watch(
      openContactGamesWithProvider(player.playerRef),
    );
    // Any open challenge between the two blocks a new one, whether or not
    // a game is running as well.
    final canChallenge =
        player.isContact && !player.blockedByMe && challenge == null;
    Widget show(ContactGame game, String id, {required bool primary}) =>
        _spaced(
          Semantics(
            identifier: id,
            child: (primary ? FilledButton.icon : OutlinedButton.icon)(
              onPressed: () =>
                  unawaited(context.push(AppRoutes.playGame(game.id))),
              icon: const Icon(Icons.sports_esports_outlined),
              label: Text(
                game.isActive ? l10n.playShowGame : l10n.playShowChallenge,
              ),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (running != null)
          show(running, PlayIds.showGame, primary: !canChallenge),
        if (challenge != null)
          show(challenge, PlayIds.showChallenge, primary: running == null),
        if (canChallenge)
          _spaced(
            Semantics(
              identifier: PlayIds.challenge,
              child: FilledButton.icon(
                onPressed: () => unawaited(challengeAndOpen(context, player)),
                icon: const Icon(Icons.sports_esports_outlined),
                label: Text(l10n.playChallenge),
              ),
            ),
          ),
      ],
    );
  }

  static Widget _spaced(Widget button) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: button,
  );
}

/// The challenge sheet for [player]; a live challenge then opens its
/// waiting screen.
Future<void> challengeAndOpen(BuildContext context, Player player) async {
  final game = await showChallengeSheet(context, player);
  if (game != null && game.isLive && context.mounted) {
    unawaited(context.push(AppRoutes.playGame(game.id)));
  }
}

/// "Neue Partie" in Spielen: pick a contact, then the challenge sheet.
/// Without contacts, the way to find some.
Future<void> pickContactAndChallenge(BuildContext context) async {
  final player = await showModalBottomSheet<Player>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => const ContactPickerSheet(),
  );
  if (player != null && context.mounted) {
    await challengeAndOpen(context, player);
  }
}

/// The user's contacts to challenge. Someone with an open challenge between
/// the two is shown but cannot be picked.
class ContactPickerSheet extends ConsumerWidget {
  const ContactPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final contacts = ref.watch(contactsProvider);
    final games = ref.watch(contactGamesProvider).value ?? const [];
    bool challengeOpen(Player p) =>
        games.any((g) => g.isChallenge && g.opponent?.playerRef == p.playerRef);
    final Widget body = switch (contacts) {
      AsyncData(value: final list) when list.isEmpty => Padding(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.playNoContacts, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              identifier: PlayIds.findContacts,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(context.push(AppRoutes.contacts));
                },
                child: Text(l10n.playEmptyAction),
              ),
            ),
          ],
        ),
      ),
      AsyncData(value: final list) => ListView(
        shrinkWrap: true,
        children: [
          for (final p in list)
            Semantics(
              identifier: PlayIds.pickContact(p.handle),
              child: ListTile(
                leading: PlayerAvatar(player: p),
                title: Text(p.displayName),
                subtitle: Text(
                  challengeOpen(p) ? l10n.playChallengePending : '@${p.handle}',
                ),
                enabled: !challengeOpen(p),
                onTap: () => Navigator.of(context).pop(p),
              ),
            ),
        ],
      ),
      AsyncError() => Padding(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Text(l10n.teachingLoadFailed),
      ),
      _ => const Padding(
        padding: EdgeInsets.all(AppSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      ),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Text(l10n.playPickContact, style: theme.textTheme.titleLarge),
        ),
        const SizedBox(height: AppSpacing.sm),
        Flexible(child: body),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
