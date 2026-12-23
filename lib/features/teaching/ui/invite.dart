// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/share/share_card.dart';
import 'package:bogner_chess/core/storage/preferences.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/teaching/domain/invite_code.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The website's app page with the user's invite code. The website copies
/// the link before it opens the App Store, so the new app finds the code on
/// the clipboard; the code is also on the page to type.
String inviteLink(String code) =>
    Uri.parse(appLink).replace(queryParameters: {'i': code}).toString();

/// "Invite friends": shares a card with the user's invite code and link.
/// Without a profile it opens the contacts, which set one up first. Nothing
/// while the server flag is off.
class InviteFriendsTile extends ConsumerWidget {
  const InviteFriendsTile({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final me = ref.read(myPlayerProfileProvider).value;
    final code = me == null
        ? null
        : (await ref.read(myInviteProvider.future)).code;
    if (!context.mounted) return;
    if (me == null || code == null) {
      await context.push(AppRoutes.contacts);
    } else {
      await showInviteSheet(context, me, code);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(inviteFriendsEnabledProvider)) return const SizedBox();
    final l10n = context.l10n;
    return Semantics(
      identifier: TeachingIds.inviteFriends,
      child: ListTile(
        leading: const Icon(CupertinoIcons.envelope_open),
        title: Text(l10n.inviteFriends),
        subtitle: Text(l10n.inviteFriendsHint),
        trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
        onTap: () => unawaited(_open(context, ref)),
      ),
    );
  }
}

/// Shows the invite card as it will be sent, with the share button.
Future<void> showInviteSheet(BuildContext context, Player me, String code) =>
    showShareCardSheet(
      context,
      card: InviteShareCard(me: me, code: code),
      text: context.l10n.inviteShareText(code, inviteLink(code)),
    );

/// The picture of an invite: who invites, and the code to enter.
class InviteShareCard extends StatelessWidget {
  const InviteShareCard({required this.me, required this.code, super.key});

  final Player me;
  final String code;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ShareCardFrame(
      title: l10n.inviteShareCardTitle,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final colors = AppColors.of(context);
          final muted = theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PlayerAvatar(player: me, radius: 28),
              const SizedBox(height: AppSpacing.sm),
              Text(
                me.displayName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.inviteCodeLabel.toUpperCase(),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.eyebrow,
                  letterSpacing: 2,
                ),
              ),
              Text(
                code,
                textAlign: TextAlign.center,
                style: AppText.serif(
                  context,
                  32,
                ).copyWith(color: colors.eyebrow, letterSpacing: 4),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.inviteShareCardHint,
                textAlign: TextAlign.center,
                style: muted,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Preferences key: the user said no one invited them.
const String kInvitedByDismissedKey = 'invite.dismissed';

/// Preferences key: the Overview card looked on the clipboard by itself once.
/// Only once, since iOS asks each time an app reads it.
const String kInvitePasteTriedKey = 'invite.pasteTried';

/// True once the user answered "No one" on the Overview card.
final invitedByDismissedProvider =
    AsyncNotifierProvider<InvitedByDismissedNotifier, bool>(
      InvitedByDismissedNotifier.new,
    );

class InvitedByDismissedNotifier extends AsyncNotifier<bool> {
  static const _log = Log('invite');

  @override
  Future<bool> build() async {
    try {
      return await ref
              .read(preferencesProvider)
              .getBool(kInvitedByDismissedKey) ??
          false;
    } on Object catch (error) {
      _log.warning('could not read $kInvitedByDismissedKey: $error');
      return false;
    }
  }

  Future<void> dismiss() async {
    state = const AsyncData(true);
    try {
      await ref.read(preferencesProvider).setBool(kInvitedByDismissedKey, true);
    } on Object catch (error) {
      _log.warning('could not write $kInvitedByDismissedKey: $error');
    }
  }
}

/// "Did someone invite you?" on the Overview, in the first 30 days of a new
/// account. The first time it shows with a profile it looks on the clipboard
/// for the invite link the website copied; after that "Paste invite" or the
/// typed code. The user confirms the person it belongs to. Gone once someone
/// is confirmed, after "No one", and while the flag is off.
class InvitedByCard extends ConsumerStatefulWidget {
  const InvitedByCard({super.key});

  @override
  ConsumerState<InvitedByCard> createState() => _InvitedByCardState();
}

class _InvitedByCardState extends ConsumerState<InvitedByCard> {
  static const _log = Log('invite');

  final TextEditingController _controller = TextEditingController();
  bool _autoPasteStarted = false;
  bool _busy = false;
  String? _error;

  /// The person whose code was found, and the code, until confirmed.
  (Player, String)? _found;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Once per install: the clipboard, without a tap. iOS asks first.
  Future<void> _autoPaste() async {
    try {
      final preferences = ref.read(preferencesProvider);
      if (await preferences.getBool(kInvitePasteTriedKey) ?? false) return;
      await preferences.setBool(kInvitePasteTriedKey, true);
      // Asks nothing; an empty clipboard needs no question.
      if (!await Clipboard.hasStrings()) return;
    } on Object catch (error) {
      _log.warning('no automatic paste: $error');
      return;
    }
    await _paste(quiet: true);
  }

  Future<void> _paste({bool quiet = false}) async {
    final l10n = context.l10n;
    final code = InviteCodes.find(
      (await Clipboard.getData(Clipboard.kTextPlain))?.text,
    );
    if (!mounted) return;
    if (code == null) {
      if (!quiet) setState(() => _error = l10n.invitedByNoCode);
      return;
    }
    _controller.text = code;
    await _lookUp(code);
  }

  Future<void> _lookUp(String text) async {
    final l10n = context.l10n;
    final code = InviteCodes.find(text);
    if (code == null) {
      setState(() => _error = l10n.invitedByUnknownCode);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final player = await ref
          .read(teachingApiProvider)
          .playerByInviteCode(code);
      final me = ref.read(myPlayerProfileProvider).value;
      if (!mounted) return;
      setState(() {
        if (player == null) {
          _error = l10n.invitedByUnknownCode;
        } else if (player.playerRef == me?.playerRef) {
          _error = l10n.invitedByOwnCode;
        } else {
          _found = (player, code);
        }
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = inviteErrorText(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm(Player inviter, String code) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(teachingControllerProvider).claimInvite(inviter, code);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.invitedByDone(inviter.displayName))),
      );
    } on Object catch (error) {
      if (mounted) setState(() => _error = inviteErrorText(l10n, error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(inviteFriendsEnabledProvider) ||
        ref.watch(invitedByDismissedProvider).value != false ||
        ref.watch(myInviteProvider).value?.canClaim != true) {
      return const SizedBox();
    }
    // Asked for only once the card may show; nothing until it is known, as the
    // card says what to do next.
    final profile = ref.watch(myPlayerProfileProvider);
    if (!profile.hasValue) return const SizedBox();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasProfile = profile.value != null;
    if (hasProfile && !_autoPasteStarted) {
      _autoPasteStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_autoPaste());
      });
    }
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Semantics(
      identifier: TeachingIds.invitedByCard,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: TeachingCard(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.invitedByTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                if (_found case (final inviter, final code)) ...[
                  Row(
                    children: [
                      PlayerAvatar(player: inviter, radius: 22),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.invitedByFound(inviter.displayName),
                              style: theme.textTheme.bodyLarge,
                            ),
                            Text('@${inviter.handle}', style: muted),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    identifier: TeachingIds.invitedByConfirm,
                    child: FilledButton(
                      onPressed: _busy
                          ? null
                          : () => unawaited(_confirm(inviter, code)),
                      child: Text(l10n.invitedByConfirm),
                    ),
                  ),
                  if (_error case final error?) _ErrorLine(error),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () => setState(() {
                        _found = null;
                        _error = null;
                        _controller.clear();
                      }),
                      child: Text(l10n.invitedByOtherCode),
                    ),
                  ),
                ] else ...[
                  Text(
                    hasProfile
                        ? l10n.invitedByBody
                        : l10n.invitedByNeedsProfile,
                    style: muted,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (!hasProfile)
                    FilledButton(
                      onPressed: () =>
                          unawaited(context.push(AppRoutes.contacts)),
                      child: Text(l10n.invitedByCreateProfile),
                    )
                  else ...[
                    Semantics(
                      identifier: TeachingIds.invitedByPaste,
                      child: FilledButton.icon(
                        onPressed: _busy ? null : () => unawaited(_paste()),
                        icon: const Icon(CupertinoIcons.doc_on_clipboard),
                        label: Text(l10n.invitedByPaste),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      identifier: TeachingIds.invitedByCode,
                      child: TextField(
                        controller: _controller,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp('[A-Za-z0-9]'),
                          ),
                          LengthLimitingTextInputFormatter(InviteCodes.length),
                          TextInputFormatter.withFunction(
                            (_, value) =>
                                value.copyWith(text: value.text.toUpperCase()),
                          ),
                        ],
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: l10n.invitedByCodeHint,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppRadii.md),
                          ),
                        ),
                        onSubmitted: (text) => unawaited(_lookUp(text)),
                      ),
                    ),
                    if (_error case final error?) _ErrorLine(error),
                  ],
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Semantics(
                      identifier: TeachingIds.invitedByNoOne,
                      child: TextButton(
                        onPressed: () => unawaited(
                          ref
                              .read(invitedByDismissedProvider.notifier)
                              .dismiss(),
                        ),
                        child: Text(l10n.invitedByNoOne),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const _ErrorLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}

/// The words for a failed claim.
String inviteErrorText(AppLocalizations l10n, Object error) => switch (error) {
  ApiRejected(messageKey: 'web_api_errors.invite_too_late') =>
    l10n.invitedByTooLate,
  ApiRejected(messageKey: 'web_api_errors.invite_already_claimed') =>
    l10n.invitedByAlreadyClaimed,
  _ => contactErrorText(l10n, error),
};
