// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// An open teacher request: to the user (accept, decline) or from the user
/// (withdraw). On the teaching home, in the contacts and on the other
/// person's profile.
class TeacherRequestRow extends ConsumerStatefulWidget {
  const TeacherRequestRow({required this.link, super.key});

  final TeacherLink link;

  @override
  ConsumerState<TeacherRequestRow> createState() => _TeacherRequestRowState();
}

class _TeacherRequestRowState extends ConsumerState<TeacherRequestRow> {
  bool _busy = false;

  Future<void> _run(Future<void> Function(TeachingController) change) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await change(ref.read(teachingControllerProvider));
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teachingActionFailed)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// A decline blocks a new request for 7 days, so it asks first.
  Future<void> _decline() async {
    final l10n = context.l10n;
    final name = linkName(context, widget.link);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.teachingDeclineConfirm(name),
      message: l10n.teachingDeclineMessage(name),
      confirm: l10n.teachingDecline,
      cancel: l10n.teachingCancel,
      destructive: true,
      confirmKey: const ValueKey(TeachingIds.confirmDecline),
    );
    if (confirmed != true || !mounted) return;
    await _run((c) => c.respond(widget.link, accept: false));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final link = widget.link;
    final other = link.other;
    final name = linkName(context, link);
    final incoming = link.role == TeacherLinkRole.teacher;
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
            Row(
              children: [
                if (other != null) ...[
                  PlayerAvatar(player: other),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        incoming
                            ? l10n.teachingRequestIncoming(name)
                            : l10n.teachingRequestOutgoing(name),
                        style: theme.textTheme.bodyLarge,
                      ),
                      if (other != null)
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
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (incoming) ...[
                  Semantics(
                    identifier: TeachingIds.decline,
                    child: TextButton(
                      onPressed: _busy ? null : () => unawaited(_decline()),
                      child: Text(l10n.teachingDecline),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Semantics(
                    identifier: TeachingIds.accept,
                    child: FilledButton(
                      onPressed: _busy
                          ? null
                          : () => unawaited(
                              _run((c) => c.respond(link, accept: true)),
                            ),
                      child: Text(l10n.teachingAccept),
                    ),
                  ),
                ] else
                  Semantics(
                    identifier: TeachingIds.withdraw,
                    child: TextButton(
                      onPressed: _busy
                          ? null
                          : () => unawaited(_run((c) => c.end(link))),
                      child: Text(l10n.teachingWithdraw),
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
