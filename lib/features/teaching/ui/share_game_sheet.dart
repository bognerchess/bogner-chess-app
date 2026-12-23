// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// "Mit Lehrer teilen" in the app bar of a game and its review: only when the
/// user has a teacher. Opens [showShareGameSheet].
class ShareWithTeacherButton extends ConsumerWidget {
  const ShareWithTeacherButton({required this.gameId, super.key});

  final String gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(myTeachersProvider).isEmpty) return const SizedBox.shrink();
    final shared = ref.watch(gameSharesProvider(gameId)).value?.isNotEmpty;
    return Semantics(
      identifier: TeachingIds.shareGame,
      child: IconButton(
        tooltip: context.l10n.teachingShareGame,
        icon: Icon(
          shared == true
              ? CupertinoIcons.person_2_fill
              : CupertinoIcons.person_2,
        ),
        onPressed: () => unawaited(showShareGameSheet(context, gameId)),
      ),
    );
  }
}

/// One switch for all the caller's coaches: on means every coach sees this
/// game with its analysis. Most students have one coach; with several, a game
/// goes to all of them. Takes effect at once.
Future<void> showShareGameSheet(BuildContext context, String gameId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ShareSheet(gameId: gameId),
    );

class _ShareSheet extends ConsumerStatefulWidget {
  const _ShareSheet({required this.gameId});

  final String gameId;

  @override
  ConsumerState<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<_ShareSheet> {
  /// The value the switch goes to while it is being changed.
  bool? _pending;

  Future<void> _set(List<TeacherLink> teachers, {required bool shared}) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.teachingActionFailed;
    setState(() => _pending = shared);
    try {
      await ref
          .read(teachingControllerProvider)
          .setGameSharedWithAll(teachers, widget.gameId, shared: shared);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final teachers = ref.watch(myTeachersProvider);
    final shares = ref.watch(gameSharesProvider(widget.gameId));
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
            Text(l10n.teachingShareGame, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.teachingShareGameHint, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            switch (shares) {
              // On when every coach has it; a coach who came later gets it
              // by switching on again.
              AsyncData(value: final shared) => TeachingCard(
                child: Semantics(
                  identifier: TeachingIds.shareGameSwitch,
                  child: SwitchListTile.adaptive(
                    value:
                        _pending ??
                        teachers.every((link) => shared.contains(link.id)),
                    onChanged: _pending != null
                        ? null
                        : (on) => unawaited(_set(teachers, shared: on)),
                    title: Text(l10n.teachingShareGameSwitch),
                    subtitle: Text(
                      teachers
                          .map((link) => linkName(context, link))
                          .join(', '),
                    ),
                  ),
                ),
              ),
              AsyncError() => ErrorRetry(
                message: l10n.teachingLoadFailed,
                onRetry: () =>
                    ref.invalidate(gameSharesProvider(widget.gameId)),
              ),
              _ => const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ],
        ),
      ),
    );
  }
}
