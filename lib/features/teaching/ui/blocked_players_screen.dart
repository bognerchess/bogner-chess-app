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
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The people the user blocked, each with Unblock.
class BlockedPlayersScreen extends ConsumerWidget {
  const BlockedPlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final blocked = ref.watch(blockedPlayersProvider);
    return AppScaffold(
      title: l10n.teachingBlockedPlayers,
      body: switch (blocked) {
        // The value first: a reload keeps the list.
        AsyncValue(value: final list?) when list.isEmpty => RefreshIndicator(
          onRefresh: () => ref.refresh(blockedPlayersProvider.future),
          child: PullableFill(
            child: EmptyState(
              icon: CupertinoIcons.nosign,
              title: l10n.teachingBlockedPlayersEmpty,
            ),
          ),
        ),
        AsyncValue(value: final list?) => RefreshIndicator(
          onRefresh: () => ref.refresh(blockedPlayersProvider.future),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.page),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => _BlockedRow(player: list[index]),
          ),
        ),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(blockedPlayersProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _BlockedRow extends ConsumerStatefulWidget {
  const _BlockedRow({required this.player});

  final Player player;

  @override
  ConsumerState<_BlockedRow> createState() => _BlockedRowState();
}

class _BlockedRowState extends ConsumerState<_BlockedRow> {
  bool _busy = false;

  Future<void> _unblock() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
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
    setState(() => _busy = true);
    try {
      await ref.read(teachingControllerProvider).unblockPlayer(player);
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
    final player = widget.player;
    return TeachingCard(
      child: ListTile(
        leading: PlayerAvatar(player: player),
        title: Text(player.displayName),
        subtitle: Text('@${player.handle}'),
        trailing: Semantics(
          identifier: TeachingIds.unblock,
          child: TextButton(
            onPressed: _busy ? null : () => unawaited(_unblock()),
            child: Text(context.l10n.teachingUnblock),
          ),
        ),
      ),
    );
  }
}
