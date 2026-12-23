// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/handle_rules.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/invite.dart';
import 'package:bogner_chess/features/teaching/ui/profile_form.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_request_row.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The Overview's top-bar button to the contacts, with the number of open
/// requests to the user as a badge.
class ContactsButton extends ConsumerWidget {
  const ContactsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final incoming = ref.watch(incomingContactRequestCountProvider);
    return Semantics(
      identifier: TeachingIds.contactsButton,
      child: IconButton(
        tooltip: incoming == 0
            ? l10n.teachingContacts
            : l10n.teachingContactsWithRequests(incoming),
        icon: Badge(
          isLabelVisible: incoming > 0,
          label: Text('$incoming'),
          child: const Icon(CupertinoIcons.person_2),
        ),
        onPressed: () => unawaited(context.push(AppRoutes.contacts)),
      ),
    );
  }
}

/// The contacts: on the first visit the username form, afterwards the own
/// username to pass on, the search, people nearby and the list.
class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(myPlayerProfileProvider);
    return AppScaffold(
      title: l10n.teachingContacts,
      body: switch (profile) {
        AsyncData(value: null) => const ProfileSetup(),
        AsyncData(value: final me?) => _Contacts(me: me),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(myPlayerProfileProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Contacts extends ConsumerWidget {
  const _Contacts({required this.me});

  final Player me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final contacts = ref.watch(contactsProvider);
    final requests = ref.watch(contactRequestsProvider).value ?? const [];
    final teacherRequests = [
      for (final link
          in ref.watch(teacherLinksProvider).value ?? const <TeacherLink>[])
        if (link.status == TeacherLinkStatus.requested) link,
    ];
    return RefreshIndicator(
      onRefresh: () async {
        ref
          ..invalidate(myPlayerProfileProvider)
          ..invalidate(contactsProvider)
          ..invalidate(contactRequestsProvider)
          ..invalidate(teacherLinksProvider);
        await ref.read(contactsProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.sm,
          AppSpacing.page,
          AppSpacing.xxl,
        ),
        children: [
          TeachingCard(
            child: ListTile(
              leading: PlayerAvatar(player: me),
              title: Text(me.displayName, style: theme.textTheme.titleMedium),
              subtitle: Text('@${me.handle}'),
              trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
              onTap: () => unawaited(
                context.push(AppRoutes.contactsPlayerOf(me.handle)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const _SearchField(),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            identifier: TeachingIds.nearby,
            child: TeachingCard(
              child: ListTile(
                leading: const Icon(CupertinoIcons.dot_radiowaves_left_right),
                title: Text(l10n.teachingNearby),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
                onTap: () => unawaited(context.push(AppRoutes.contactsNearby)),
              ),
            ),
          ),
          if (ref.watch(inviteFriendsEnabledProvider)) ...[
            const SizedBox(height: AppSpacing.sm),
            const TeachingCard(child: InviteFriendsTile()),
          ],
          if (requests.isNotEmpty || teacherRequests.isNotEmpty) ...[
            Semantics(
              identifier: TeachingIds.contactRequests,
              child: TeachingSectionHeader(l10n.teachingContactRequests),
            ),
            // Teacher requests to the user first, then the user's own.
            for (final link in [
              ...teacherRequests.where(
                (l) => l.role == TeacherLinkRole.teacher,
              ),
              ...teacherRequests.where(
                (l) => l.role != TeacherLinkRole.teacher,
              ),
            ]) ...[
              TeacherRequestRow(link: link),
              const SizedBox(height: AppSpacing.sm),
            ],
            // Incoming first: those wait for the user.
            for (final request in [
              ...requests.where((r) => r.incoming),
              ...requests.where((r) => !r.incoming),
            ]) ...[
              _RequestRow(request: request),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
          TeachingSectionHeader(l10n.teachingContacts),
          ...switch (contacts) {
            AsyncValue(value: final list?) when list.isEmpty => [
              TeachingEmptyRow(l10n.teachingContactsEmptyRequests),
            ],
            AsyncValue(value: final list?) => [
              for (final contact in list) ...[
                _PlayerRow(player: contact),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
            AsyncError() => [
              ErrorRetry(
                message: l10n.teachingLoadFailed,
                onRetry: () => ref.invalidate(contactsProvider),
              ),
            ],
            _ => [
              const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
          },
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            identifier: TeachingIds.blockedPlayers,
            child: TeachingCard(
              child: ListTile(
                leading: const Icon(CupertinoIcons.nosign),
                title: Text(l10n.teachingBlockedPlayers),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
                onTap: () => unawaited(context.push(AppRoutes.contactsBlocked)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField();

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search() {
    final handle = HandleRules.normalize(_controller.text);
    if (handle.isEmpty) return;
    _controller.clear();
    unawaited(context.push(AppRoutes.contactsPlayerOf(handle)));
  }

  @override
  Widget build(BuildContext context) => Semantics(
    identifier: TeachingIds.search,
    child: TextField(
      controller: _controller,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: handleInputFormatters,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: context.l10n.teachingSearchHint,
        prefixIcon: const Icon(CupertinoIcons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      onSubmitted: (_) => _search(),
    ),
  );
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context) => TeachingCard(
    child: ListTile(
      leading: PlayerAvatar(player: player),
      title: Text(player.displayName),
      subtitle: Text('@${player.handle}'),
      trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
      onTap: () =>
          unawaited(context.push(AppRoutes.contactsPlayerOf(player.handle))),
    ),
  );
}

/// An open contact request: an incoming one with Accept and Decline, an
/// outgoing one that says it was sent. Both open the person's page.
class _RequestRow extends ConsumerStatefulWidget {
  const _RequestRow({required this.request});

  final ContactRequest request;

  @override
  ConsumerState<_RequestRow> createState() => _RequestRowState();
}

class _RequestRowState extends ConsumerState<_RequestRow> {
  bool _busy = false;

  Future<void> _respond({required bool accept}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(teachingControllerProvider)
          .respondContactRequest(widget.request, accept: accept);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(contactErrorText(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final request = widget.request;
    final other = request.other;
    void open() =>
        unawaited(context.push(AppRoutes.contactsPlayerOf(other.handle)));
    if (!request.incoming) {
      return TeachingCard(
        child: ListTile(
          leading: PlayerAvatar(player: other),
          title: Text(other.displayName),
          subtitle: Text('@${other.handle} · ${l10n.teachingRequestSent}'),
          trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
          onTap: open,
        ),
      );
    }
    return TeachingCard(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: open,
              child: Row(
                children: [
                  PlayerAvatar(player: other),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.teachingContactRequestIncoming(
                            other.displayName,
                          ),
                          style: theme.textTheme.bodyLarge,
                        ),
                        Text(
                          '@${other.handle}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Semantics(
                  identifier: TeachingIds.declineContact,
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => unawaited(_respond(accept: false)),
                    child: Text(l10n.teachingDecline),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Semantics(
                  identifier: TeachingIds.acceptContact,
                  child: FilledButton(
                    onPressed: _busy
                        ? null
                        : () => unawaited(_respond(accept: true)),
                    child: Text(l10n.teachingAccept),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
