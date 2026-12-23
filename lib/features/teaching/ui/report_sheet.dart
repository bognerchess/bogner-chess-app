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
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The longest description the server takes.
const int reportDetailsMaxLength = 1000;

/// Reports [player], or their message [gameMessageId]; optionally blocks
/// them too. Shows the thank-you snack bar itself. True when sent.
Future<bool?> showReportSheet(
  BuildContext context,
  Player player, {
  String? gameMessageId,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    // With the keyboard open the sheet grows to the top: it stops below the
    // status bar.
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) =>
        _ReportSheet(player: player, gameMessageId: gameMessageId),
  );
  if (sent ?? false) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.teachingReportSent)));
  }
  return sent;
}

/// Asks first, then blocks [player]. True when blocked; errors show as a
/// snack bar.
Future<bool> confirmAndBlock(
  BuildContext context,
  WidgetRef ref,
  Player player,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showConfirmDialog(
    context,
    title: l10n.teachingBlockConfirm(player.displayName),
    message: l10n.teachingBlockMessage(player.displayName),
    confirm: l10n.teachingBlock,
    cancel: l10n.teachingCancel,
    destructive: true,
    confirmKey: const ValueKey(TeachingIds.confirmBlock),
  );
  if (confirmed != true) return false;
  try {
    await ref.read(teachingControllerProvider).blockPlayer(player);
    return true;
  } on Object catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(contactErrorText(l10n, error))),
    );
    return false;
  }
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.player, this.gameMessageId});

  final Player player;
  final String? gameMessageId;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  final TextEditingController _details = TextEditingController();
  ReportReason? _reason;
  bool _alsoBlock = false;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _send(ReportReason reason) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(teachingControllerProvider);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final details = _details.text.trim();
      await controller.reportPlayer(
        widget.player,
        reason: reason,
        details: details.isEmpty ? null : details,
        gameMessageId: widget.gameMessageId,
      );
      // The report is filed: a failed block must not invite sending it
      // again.
      if (_alsoBlock) {
        try {
          await controller.blockPlayer(widget.player);
        } on Object {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.teachingActionFailed)),
          );
        }
      }
      navigator.pop(true);
      return;
    } on ReportRateLimited {
      _error = l10n.teachingReportRateLimited;
    } on Object {
      _error = l10n.teachingReportFailed;
    }
    if (mounted) setState(() => _sending = false);
  }

  static String _reasonText(AppLocalizations l10n, ReportReason reason) =>
      switch (reason) {
        ReportReason.harassment => l10n.teachingReportReasonHarassment,
        ReportReason.spam => l10n.teachingReportReasonSpam,
        ReportReason.inappropriate => l10n.teachingReportReasonInappropriate,
        ReportReason.other => l10n.teachingReportReasonOther,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = widget.player.displayName;
    final reason = _reason;
    final title = Text(
      widget.gameMessageId == null
          ? l10n.teachingReportTitle(name)
          : l10n.teachingReportMessageTitle(name),
      style: theme.textTheme.titleLarge,
    );
    final send = Semantics(
      identifier: TeachingIds.sendReport,
      child: FilledButton(
        onPressed: _sending || reason == null
            ? null
            : () => unawaited(_send(reason)),
        child: _sending
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(l10n.teachingReportSend),
      ),
    );
    // The title and the send button stay; what is between them scrolls when
    // the keyboard leaves too little room.
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title,
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final option in ReportReason.values)
                      Semantics(
                        identifier: TeachingIds.reportReason(option.name),
                        selected: option == reason,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(_reasonText(l10n, option)),
                          trailing: option == reason
                              ? Icon(
                                  CupertinoIcons.checkmark_alt,
                                  color: theme.colorScheme.primary,
                                )
                              : null,
                          onTap: _sending
                              ? null
                              : () => setState(() => _reason = option),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Semantics(
                      identifier: TeachingIds.reportDetails,
                      child: TextField(
                        controller: _details,
                        enabled: !_sending,
                        minLines: 2,
                        maxLines: 5,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(
                            reportDetailsMaxLength,
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.teachingReportDetails,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    if (!widget.player.blockedByMe)
                      Semantics(
                        identifier: TeachingIds.reportAlsoBlock,
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.teachingReportAlsoBlock),
                          value: _alsoBlock,
                          onChanged: _sending
                              ? null
                              : (value) => setState(() => _alsoBlock = value),
                        ),
                      ),
                  ],
                ),
              ),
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
            const SizedBox(height: AppSpacing.md),
            send,
          ],
        ),
      ),
    );
  }
}
