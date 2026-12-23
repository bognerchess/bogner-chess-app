// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session_view.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/tactics/domain/tactics_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Every tactics puzzle the student solved, the latest first, loaded a page
/// at a time as the list scrolls. A puzzle opens on the analysis board.
class SolvedPuzzlesScreen extends ConsumerWidget {
  const SolvedPuzzlesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(solvedPuzzlesProvider);
    final notifier = ref.read(solvedPuzzlesProvider.notifier);
    return AppScaffold(
      title: l10n.tacticsSolvedTitle,
      body: switch (state) {
        SolvedPuzzles(items: [], loading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        SolvedPuzzles(items: [], error: _?) => ErrorRetry(
          onRetry: () => ref.invalidate(solvedPuzzlesProvider),
        ),
        SolvedPuzzles(items: []) => EmptyState(
          icon: CupertinoIcons.checkmark_seal,
          title: l10n.tacticsSolvedEmptyTitle,
          message: l10n.tacticsSolvedEmptyMessage,
        ),
        _ => ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          itemCount: state.items.length + (state.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            if (i >= state.items.length) {
              // The end of what is loaded: the next page.
              if (state.error == null) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => notifier.more(),
                );
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return ErrorRetry(onRetry: notifier.more);
            }
            return _SolvedTile(solved: state.items[i]);
          },
        ),
      },
    );
  }
}

class _SolvedTile extends StatelessWidget {
  const _SolvedTile({required this.solved});

  final SolvedPuzzle solved;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final run = runOf(solved.puzzle);
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString())
        .format(solved.solvedAt.toLocal());
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      leading: Icon(
        solved.clean
            ? CupertinoIcons.checkmark_seal_fill
            : CupertinoIcons.checkmark_circle,
        color: solved.clean ? colors.success : theme.colorScheme.primary,
      ),
      title: Text(
        l10n.tacticsSolvedLine(solved.puzzle.rating ?? 0, date),
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        [
          solved.clean
              ? l10n.tacticsSolvedClean
              : l10n.tacticsSolvedAfterMistake,
          if (run != null)
            '${l10n.tacticsSolvedReplay}: ${puzzleSolutionText(context, run)}',
        ].join('\n'),
      ),
      isThreeLine: run != null,
      trailing: run == null
          ? null
          : const Icon(CupertinoIcons.chevron_forward, size: 18),
      onTap: run == null
          ? null
          : () => unawaited(
              context.push(AppRoutes.analysisOf(run.start.fen, run.side)),
            ),
    );
  }
}
