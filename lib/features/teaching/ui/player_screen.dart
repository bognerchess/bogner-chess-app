// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_emblem.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/play/play.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/report_sheet.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_request_row.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_request_sheet.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A public profile, found by its exact username: the search result and the
/// contact's page. Adds or removes the contact, reports or blocks the person.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({required this.handle, super.key});

  /// Normalized.
  final String handle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final player = ref.watch(playerByHandleProvider(handle));
    final me = ref.watch(myPlayerProfileProvider).value;
    return AppScaffold(
      title: '@$handle',
      // Report and block stay in reach below the profile, however long it
      // is: at the end of the list the fold cut them in half.
      bottomBar: switch (player) {
        AsyncData(value: final found?) when found.playerRef != me?.playerRef =>
          _SafetyBar(player: found),
        _ => null,
      },
      body: switch (player) {
        AsyncData(value: final found?) => _Profile(player: found),
        AsyncData(value: null) => EmptyState(
          icon: CupertinoIcons.person_crop_circle_badge_xmark,
          title: l10n.teachingNotFound,
          message: l10n.teachingNotFoundHint,
        ),
        AsyncError(error: PlayerSearchRateLimited()) => ErrorRetry(
          message: l10n.teachingSearchRateLimited,
          onRetry: () => ref.invalidate(playerByHandleProvider(handle)),
        ),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(playerByHandleProvider(handle)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Profile extends ConsumerStatefulWidget {
  const _Profile({required this.player});

  final Player player;

  @override
  ConsumerState<_Profile> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<_Profile> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() change) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await change();
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(contactErrorText(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    final l10n = context.l10n;
    final player = widget.player;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.teachingRemoveContactConfirm(player.displayName),
      message: l10n.teachingRemoveContactMutualMessage(player.displayName),
      confirm: l10n.teachingRemove,
      cancel: l10n.teachingCancel,
      destructive: true,
      confirmKey: const ValueKey(TeachingIds.confirmRemove),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => ref.read(teachingControllerProvider).removeContact(player),
    );
  }

  Future<void> _unblock() async {
    final l10n = context.l10n;
    final player = widget.player;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.teachingUnblockConfirm(player.displayName),
      message: l10n.teachingUnblockMessage,
      confirm: l10n.teachingUnblock,
      cancel: l10n.teachingCancel,
      confirmKey: const ValueKey(TeachingIds.confirmUnblock),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => ref.read(teachingControllerProvider).unblockPlayer(player),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final player = widget.player;
    final me = ref.watch(myPlayerProfileProvider).value;
    final isMe = me != null && me.playerRef == player.playerRef;
    final lanes = player.lanes ?? const [];
    final status = player.contactStatus;
    // The incoming request, to decline it by its id.
    final incoming = status == ContactStatus.requestReceived
        ? ref
              .watch(contactRequestsProvider)
              .value
              ?.where(
                (r) => r.incoming && r.other.playerRef == player.playerRef,
              )
              .firstOrNull
        : null;
    final controller = ref.read(teachingControllerProvider);
    // Only open links come back, at most one per pair.
    final link = ref
        .watch(teacherLinksProvider)
        .value
        ?.where((l) => l.other?.playerRef == player.playerRef)
        .firstOrNull;
    final linkText = switch (link) {
      null => null,
      TeacherLink(status: TeacherLinkStatus.requested, role: final role) =>
        role == TeacherLinkRole.student
            ? l10n.teachingRequestSent
            : l10n.teachingAsksYou,
      TeacherLink(role: TeacherLinkRole.student) => l10n.teachingIsYourTeacher,
      TeacherLink() => l10n.teachingIsYourStudent,
    };
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Center(
          child: isMe
              ? OwnPictureButton(me: player, radius: 40)
              : PlayerAvatar(player: player, radius: 40),
        ),
        if (isMe)
          Center(
            child: Semantics(
              identifier: TeachingIds.changePicture,
              child: TextButton(
                onPressed: () =>
                    unawaited(context.push(AppRoutes.contactsPicture)),
                child: Text(l10n.teachingPictureChange),
              ),
            ),
          )
        else
          const SizedBox(height: AppSpacing.md),
        Text(
          player.displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        Text(
          '@${player.handle}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (isMe ||
            player.blockedByMe ||
            status != ContactStatus.none ||
            linkText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            [
              if (isMe)
                l10n.teachingThisIsYou
              else if (player.blockedByMe)
                l10n.teachingBlocked
              else
                ?switch (status) {
                  ContactStatus.contact => l10n.teachingIsContact,
                  ContactStatus.requestSent => l10n.teachingRequestSent,
                  ContactStatus.requestReceived => l10n.teachingContactAsksYou,
                  ContactStatus.none => null,
                },
              ?linkText,
            ].join(' · '),
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
        if (lanes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.teachingLevels, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final lane in lanes)
                LaneEmblem(lane: lane.toLaneLevel(), size: 72),
            ],
          ),
        ],
        if (!isMe && player.blockedByMe) ...[
          const SizedBox(height: AppSpacing.xl),
          Semantics(
            identifier: TeachingIds.unblock,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : () => unawaited(_unblock()),
              icon: const Icon(CupertinoIcons.nosign),
              label: Text(l10n.teachingUnblock),
            ),
          ),
        ] else if (!isMe) ...[
          const SizedBox(height: AppSpacing.xl),
          // A daily game: challenge the contact, or open what is running.
          PlayProfileButton(player: player),
          // An open teacher request between the two is answered here too.
          if (link?.status == TeacherLinkStatus.requested) ...[
            TeacherRequestRow(link: link!),
            const SizedBox(height: AppSpacing.md),
          ],
          // Only a coach of the directory takes a teacher request.
          if (link == null && player.coachSlug != null) ...[
            Semantics(
              identifier: TeachingIds.askTeacher,
              child: FilledButton.icon(
                onPressed: _busy
                    ? null
                    : () => unawaited(showTeacherRequestSheet(context, player)),
                icon: const Icon(CupertinoIcons.person_2),
                label: Text(l10n.teachingAskTeacher),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          ...switch (status) {
            ContactStatus.contact => [
              Semantics(
                identifier: TeachingIds.removeContact,
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => unawaited(_remove()),
                  icon: const Icon(CupertinoIcons.person_badge_minus),
                  label: Text(l10n.teachingRemoveContact),
                ),
              ),
            ],
            ContactStatus.requestSent => [
              Semantics(
                identifier: TeachingIds.withdrawContactRequest,
                child: OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _run(() => controller.removeContact(player)),
                        ),
                  icon: const Icon(CupertinoIcons.xmark),
                  label: Text(l10n.teachingWithdrawContactRequest),
                ),
              ),
            ],
            ContactStatus.requestReceived => [
              Semantics(
                identifier: TeachingIds.acceptContact,
                child: FilledButton.icon(
                  // Asking back accepts.
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _run(() => controller.addContact(player)),
                        ),
                  icon: const Icon(CupertinoIcons.person_badge_plus),
                  label: Text(l10n.teachingAccept),
                ),
              ),
              if (incoming != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  identifier: TeachingIds.declineContact,
                  child: OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => unawaited(
                            _run(
                              () => controller.respondContactRequest(
                                incoming,
                                accept: false,
                              ),
                            ),
                          ),
                    child: Text(l10n.teachingDecline),
                  ),
                ),
              ],
            ],
            ContactStatus.none => [
              Semantics(
                identifier: TeachingIds.addContact,
                child: FilledButton.icon(
                  onPressed: _busy
                      ? null
                      : () => unawaited(
                          _run(() => controller.addContact(player)),
                        ),
                  icon: const Icon(CupertinoIcons.person_badge_plus),
                  label: Text(l10n.teachingSendContactRequest),
                ),
              ),
            ],
          },
        ],
      ],
    );
  }
}

/// Report and block, pinned below a profile that is not the user's own.
class _SafetyBar extends ConsumerWidget {
  const _SafetyBar({required this.player});

  final Player player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        Semantics(
          identifier: TeachingIds.report,
          child: TextButton.icon(
            onPressed: () => unawaited(showReportSheet(context, player)),
            icon: const Icon(CupertinoIcons.flag),
            label: Text(l10n.teachingReport),
          ),
        ),
        if (!player.blockedByMe)
          Semantics(
            identifier: TeachingIds.block,
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: () => unawaited(confirmAndBlock(context, ref, player)),
              icon: const Icon(CupertinoIcons.nosign),
              label: Text(l10n.teachingBlock),
            ),
          ),
      ],
    );
  }
}
