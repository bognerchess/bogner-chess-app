// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// An active teacher link, from either side. The student switches what the
/// teacher sees; either side ends the lessons.
class TeacherLinkScreen extends ConsumerWidget {
  const TeacherLinkScreen({required this.linkId, super.key});

  final String linkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final links = ref.watch(teacherLinksProvider);
    final link = links.value
        ?.where((l) => l.id == linkId && l.status == TeacherLinkStatus.active)
        .firstOrNull;
    return AppScaffold(
      title: switch (link?.role) {
        TeacherLinkRole.teacher => l10n.teachingStudentTitle,
        TeacherLinkRole.student || null => l10n.teachingTeacherTitle,
      },
      body: switch (links) {
        // The value first: a reload keeps the page and its switches.
        AsyncValue(hasValue: true) when link != null => _LinkView(link: link),
        AsyncValue(hasValue: true) => EmptyState(
          icon: CupertinoIcons.person_2,
          title: l10n.teachingEnded,
        ),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(teacherLinksProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _LinkView extends ConsumerStatefulWidget {
  const _LinkView({required this.link});

  final TeacherLink link;

  @override
  ConsumerState<_LinkView> createState() => _LinkViewState();
}

class _LinkViewState extends ConsumerState<_LinkView> {
  bool _busy = false;

  // A switch shows its new position until the reloaded link arrives.
  bool? _shareProfile;
  bool? _sharePreps;

  @override
  void didUpdateWidget(_LinkView old) {
    super.didUpdateWidget(old);
    if (old.link != widget.link) {
      _shareProfile = null;
      _sharePreps = null;
    }
  }

  Future<void> _run(Future<void> Function() change) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await change();
    } on Object {
      if (mounted) {
        setState(() {
          _shareProfile = null;
          _sharePreps = null;
        });
      }
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teachingActionFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _setSharing({bool? profile, bool? preps}) {
    setState(() {
      _shareProfile = profile ?? _shareProfile;
      _sharePreps = preps ?? _sharePreps;
    });
    unawaited(
      _run(
        () => ref
            .read(teachingControllerProvider)
            .setSharing(widget.link, shareProfile: profile, sharePreps: preps),
      ),
    );
  }

  Future<void> _end() async {
    final l10n = context.l10n;
    final link = widget.link;
    final name = linkName(context, link);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.teachingEndConfirm(name),
      message: link.role == TeacherLinkRole.student
          ? l10n.teachingEndMessageStudent(name)
          : l10n.teachingEndMessageTeacher(name),
      confirm: l10n.teachingEnd,
      cancel: l10n.teachingCancel,
      destructive: true,
      confirmKey: const ValueKey(TeachingIds.confirmEnd),
    );
    if (confirmed != true || !mounted) return;
    var ended = false;
    await _run(() async {
      await ref.read(teachingControllerProvider).end(link);
      ended = true;
    });
    if (ended && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final link = widget.link;
    final other = link.other;
    final name = linkName(context, link);
    final since = DateFormat.yMMMd(l10n.localeName)
        .format((link.respondedAt ?? link.requestedAt).toLocal());
    final isStudent = link.role == TeacherLinkRole.student;
    return RefreshIndicator(
      onRefresh: () => ref.refresh(teacherLinksProvider.future),
      child: _content(context, link, other, name, since, isStudent: isStudent),
    );
  }

  Widget _content(
    BuildContext context,
    TeacherLink link,
    Player? other,
    String name,
    String since, {
    required bool isStudent,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      // Shorter than the screen and still to be pulled.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        TeachingCard(
          child: ListTile(
            leading: other == null ? null : PlayerAvatar(player: other),
            title: Text(name, style: theme.textTheme.titleMedium),
            subtitle: Text(
              [
                if (other != null) '@${other.handle}',
                l10n.teachingSince(since),
              ].join(' · '),
            ),
            trailing: other == null
                ? null
                : const Icon(CupertinoIcons.chevron_forward, size: 18),
            onTap: other == null
                ? null
                : () => unawaited(
                    context.push(AppRoutes.learnTeachingPlayerOf(other.handle)),
                  ),
          ),
        ),
        if (isStudent) ...[
          const SizedBox(height: AppSpacing.md),
          Semantics(
            identifier: TeachingIds.sharedGames,
            child: TeachingCard(
              child: ListTile(
                leading: const Icon(CupertinoIcons.square_stack_3d_up),
                title: Text(l10n.teachingSharedGames),
                trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
                onTap: () => unawaited(
                  context.push(AppRoutes.learnTeachingSharedOf(link.id)),
                ),
              ),
            ),
          ),
          TeachingSectionHeader(l10n.teachingWhatTheySee(name)),
          SharingSwitches(
            shareProfile: _shareProfile ?? link.shareProfile,
            sharePreps: _sharePreps ?? link.sharePreps,
            onProfile: _busy ? null : (value) => _setSharing(profile: value),
            onPreps: _busy ? null : (value) => _setSharing(preps: value),
          ),
        ] else ...[
          TeachingSectionHeader(l10n.teachingWhatTheyShare(name)),
          TeachingCard(
            child: Column(
              children: [
                _SharedRow(
                  title: l10n.teachingShareProfile,
                  hint: l10n.teachingShareProfileHint,
                  shared: link.shareProfile,
                ),
                const Divider(height: 1),
                _SharedRow(
                  title: l10n.teachingSharePreps,
                  hint: l10n.teachingSharePrepsHint,
                  shared: link.sharePreps,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          identifier: TeachingIds.endLink,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            onPressed: _busy ? null : () => unawaited(_end()),
            icon: const Icon(CupertinoIcons.xmark_circle),
            label: Text(l10n.teachingEnd),
          ),
        ),
      ],
    );
  }
}

class _SharedRow extends StatelessWidget {
  const _SharedRow({
    required this.title,
    required this.hint,
    required this.shared,
  });

  final String title;
  final String hint;
  final bool shared;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(title),
      subtitle: Text(hint),
      trailing: Text(
        shared ? l10n.teachingShared : l10n.teachingNotShared,
        style: TextStyle(
          color: shared ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
