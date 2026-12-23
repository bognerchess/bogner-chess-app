// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Asks [teacher] (a contact) to be the user's teacher, with the two
/// sharing switches. True when the request went out.
Future<bool?> showTeacherRequestSheet(BuildContext context, Player teacher) =>
    showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _RequestSheet(teacher: teacher),
    );

class _RequestSheet extends ConsumerStatefulWidget {
  const _RequestSheet({required this.teacher});

  final Player teacher;

  @override
  ConsumerState<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends ConsumerState<_RequestSheet> {
  bool _shareProfile = true;
  bool _sharePreps = true;
  bool _sending = false;
  String? _error;

  Future<void> _send() async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(teachingControllerProvider)
          .requestTeacher(
            widget.teacher,
            shareProfile: _shareProfile,
            sharePreps: _sharePreps,
          );
      navigator.pop(true);
      return;
    } on TeacherRequestTooSoon catch (error) {
      _error = switch (error.allowedAt) {
        final at? => l10n.teachingRequestTooSoon(
          DateFormat.yMMMd(l10n.localeName).format(at.toLocal()),
        ),
        null => l10n.teachingRequestTooSoonLater,
      };
    } on TeacherRequestRateLimited {
      _error = l10n.teachingRequestRateLimited;
    } on Object {
      _error = l10n.teachingActionFailed;
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = widget.teacher.displayName;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.teachingAskTitle(name),
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.teachingAskIntro(name),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            SharingSwitches(
              shareProfile: _shareProfile,
              sharePreps: _sharePreps,
              onProfile: _sending
                  ? null
                  : (value) => setState(() => _shareProfile = value),
              onPreps: _sending
                  ? null
                  : (value) => setState(() => _sharePreps = value),
            ),
            if (_error case final error?) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                error,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Semantics(
              identifier: TeachingIds.sendRequest,
              child: FilledButton(
                onPressed: _sending ? null : () => unawaited(_send()),
                child: _sending
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.teachingSendRequest),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
