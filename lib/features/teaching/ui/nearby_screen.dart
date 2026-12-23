// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/nearby/nearby_discovery.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/profile_form.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// "In der Nähe": both people open this screen, each phone announces its
/// username, and one tap adds the other as a contact. Announcing runs only
/// while the screen is open and the app is in the foreground.
class NearbyScreen extends ConsumerWidget {
  const NearbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(myPlayerProfileProvider);
    return AppScaffold(
      title: l10n.teachingNearby,
      body: switch (profile) {
        AsyncData(value: final me?) => _Nearby(me: me),
        AsyncData(value: null) => ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Text(l10n.teachingNearbyNeedsHandle),
            const SizedBox(height: AppSpacing.lg),
            const ProfileForm(),
          ],
        ),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(myPlayerProfileProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Nearby extends ConsumerStatefulWidget {
  const _Nearby({required this.me});

  final Player me;

  @override
  ConsumerState<_Nearby> createState() => _NearbyState();
}

class _NearbyState extends ConsumerState<_Nearby> {
  late final AppForeground _foreground;
  StreamSubscription<NearbyEvent>? _subscription;
  final Map<int, NearbyFound> _found = {};
  NearbyFailed? _failure;

  /// Handles being added right now.
  final Set<String> _adding = {};

  @override
  void initState() {
    super.initState();
    _foreground = AppForeground(
      onChanged: (visible) => visible ? _start() : unawaited(_stop()),
    );
    if (AppForeground.isForeground) _start();
    // The list behind "already in your contacts" may be old: the home keeps
    // it while it is open below this screen.
    unawaited(
      Future.microtask(() {
        if (mounted) ref.invalidate(contactsProvider);
      }),
    );
  }

  @override
  void didUpdateWidget(_Nearby old) {
    super.didUpdateWidget(old);
    final me = widget.me;
    if (me.handle != old.me.handle || me.displayName != old.me.displayName) {
      unawaited(_stop().then((_) => _start()));
    }
  }

  @override
  void dispose() {
    _foreground.dispose();
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  void _start() {
    if (_subscription != null || !mounted) return;
    setState(() => _failure = null);
    _subscription = ref
        .read(nearbyDiscoveryProvider)
        .discover(handle: widget.me.handle, displayName: widget.me.displayName)
        .listen(_onEvent);
  }

  Future<void> _stop() async {
    final subscription = _subscription;
    _subscription = null;
    if (mounted) setState(_found.clear);
    await subscription?.cancel();
  }

  void _onEvent(NearbyEvent event) {
    if (!mounted) return;
    setState(() {
      switch (event) {
        case NearbyFound():
          _found[event.id] = event;
        case NearbyLost(:final id):
          _found.remove(id);
        case NearbyFailed():
          _failure = event;
      }
    });
  }

  Future<void> _add(NearbyFound person) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adding.add(person.handle));
    try {
      final added = await ref
          .read(teachingControllerProvider)
          .addContactByHandle(person.handle);
      if (!added) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.teachingNearbyGone)),
        );
      }
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(contactErrorText(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _adding.remove(person.handle));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final me = widget.me;
    final contacts = {
      for (final contact in ref.watch(contactsProvider).value ?? <Player>[])
        contact.handle,
    };
    final requested = {
      for (final request
          in ref.watch(contactRequestsProvider).value ?? <ContactRequest>[])
        if (!request.incoming) request.other.handle,
    };
    // One row per person, even when found under several announcements.
    final people = <String, NearbyFound>{
      for (final person in _found.values)
        if (person.handle != me.handle) person.handle: person,
    }.values.toList()..sort((a, b) => a.displayName.compareTo(b.displayName));
    final failure = _failure;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text(l10n.teachingNearbyIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.teachingNearbyVisibleAs(me.displayName, me.handle),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (failure != null)
          Text(
            failure.unsupported
                ? l10n.teachingNearbyUnsupported
                : l10n.teachingNearbyFailed,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.error,
            ),
          )
        else ...[
          for (final person in people) ...[
            _PersonRow(
              person: person,
              isContact: contacts.contains(person.handle),
              requested: requested.contains(person.handle),
              adding: _adding.contains(person.handle),
              onAdd: () => unawaited(_add(person)),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CupertinoActivityIndicator(),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    l10n.teachingNearbySearching,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.person,
    required this.isContact,
    required this.requested,
    required this.adding,
    required this.onAdd,
  });

  final NearbyFound person;
  final bool isContact;

  /// The user sent this person a request that is still open.
  final bool requested;
  final bool adding;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = person.displayName.isEmpty
        ? person.handle
        : person.displayName;
    return TeachingCard(
      child: ListTile(
        leading: PlayerAvatar.named(
          displayName: person.displayName,
          handle: person.handle,
        ),
        title: Text(name),
        subtitle: Text(switch ((isContact, requested)) {
          (true, _) =>
            '@${person.handle} · ${l10n.teachingNearbyAlreadyContact}',
          (_, true) => '@${person.handle} · ${l10n.teachingNearbyRequested}',
          _ => '@${person.handle}',
        }),
        trailing: isContact || requested
            ? Icon(
                isContact
                    ? CupertinoIcons.checkmark_circle_fill
                    : CupertinoIcons.clock,
                color: theme.colorScheme.primary,
              )
            : Semantics(
                identifier: TeachingIds.nearbyAdd,
                child: FilledButton(
                  onPressed: adding ? null : onAdd,
                  child: adding
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.teachingNearbyAdd),
                ),
              ),
      ),
    );
  }
}
