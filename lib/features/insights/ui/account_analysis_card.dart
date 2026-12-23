// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// How far the server's background analysis of a Chess.com or Lichess
/// account is, and the way to ask for more of its games.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/game_accounts_api.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/insights/domain/insights_providers.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the card and its sheet.
abstract final class AccountAnalysisIds {
  static const String card = 'account-analysis';
  static const String more = 'account-analysis-more';
  static const String loaded = 'account-analysis-loaded';

  static String option(String key) => 'account-analysis-option-$key';
}

/// "12 of 30 games analysed", a bar, and "Analyse more games". While the
/// server works, it asks again every [poll], so the bar and the statistics
/// below it fill in on their own.
class AccountAnalysisCard extends ConsumerStatefulWidget {
  const AccountAnalysisCard({
    required this.scope,
    required this.account,
    super.key,
  });

  static const Duration poll = Duration(seconds: 15);

  final GameScope scope;
  final RemoteGameAccount account;

  @override
  ConsumerState<AccountAnalysisCard> createState() =>
      _AccountAnalysisCardState();
}

class _AccountAnalysisCardState extends ConsumerState<AccountAnalysisCard> {
  Timer? _timer;

  GameAccountAnalysisProgress? get _progress => widget.account.analysisProgress;

  @override
  void initState() {
    super.initState();
    _schedule();
  }

  @override
  void didUpdateWidget(AccountAnalysisCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule() {
    final working = _progress?.inProgress ?? false;
    if (!working) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(AccountAnalysisCard.poll, (_) => _refresh());
    }
  }

  /// Asks for the progress again; the scope's summary loads again only when
  /// more games are analysed than before, never just because time passed.
  Future<void> _refresh() async {
    final before = _progress?.analysedGames;
    try {
      await ref.read(gameAccountsProvider.notifier).refresh();
    } on ApiError {
      return;
    }
    if (!mounted) return;
    final after = ref
        .read(gameAccountsProvider)
        .remote[widget.scope]
        ?.analysisProgress
        ?.analysedGames;
    if (after != before) ref.invalidate(mistakeSummaryProvider);
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    if (progress == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final target = progress.targetGames;
    final done = progress.settledGames.clamp(0, target);
    return Semantics(
      identifier: AccountAnalysisIds.card,
      container: true,
      child: Material(
        color: colors.groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.overviewAnalysisProgress(progress.analysedGames, target),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.sm),
                child: LinearProgressIndicator(
                  value: target == 0 ? 1 : done / target,
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                progress.inProgress
                    ? l10n.overviewAnalysisRunning
                    : l10n.overviewAnalysisDone,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (progress.limited) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.overviewAnalysisLimited(progress.freeGamesLimit),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  identifier: AccountAnalysisIds.more,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => unawaited(
                      showAnalysisRangeSheet(
                        context,
                        scope: widget.scope,
                        account: widget.account,
                      ),
                    ),
                    child: Text(l10n.overviewAnalyseMore),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One choice of the sheet.
/// The account's games once analysed: how many, and a tap to load more.
class AccountGamesButton extends StatelessWidget {
  const AccountGamesButton({
    required this.scope,
    required this.account,
    super.key,
  });

  final GameScope scope;
  final RemoteGameAccount account;

  @override
  Widget build(BuildContext context) {
    final progress = account.analysisProgress;
    if (progress == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      identifier: AccountAnalysisIds.loaded,
      child: Material(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(
            CupertinoIcons.tray_arrow_down,
            color: theme.colorScheme.primary,
          ),
          title: Text(l10n.overviewGamesLoaded(progress.analysedGames)),
          subtitle: Text(l10n.overviewAnalyseMore),
          trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
          onTap: () => unawaited(
            showAnalysisRangeSheet(context, scope: scope, account: account),
          ),
        ),
      ),
    );
  }
}

enum _Range { last30, last50, sixMonths, all }

/// Which games of [account] the server should analyse: the last 30, the last
/// 50, the last six months, or all. Says how many are analysed for free.
Future<void> showAnalysisRangeSheet(
  BuildContext context, {
  required GameScope scope,
  required RemoteGameAccount account,
}) => showModalBottomSheet<void>(
  context: context,
  // Above the tab bar, not under it.
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => _RangeSheet(scope: scope, account: account),
);

class _RangeSheet extends ConsumerStatefulWidget {
  const _RangeSheet({required this.scope, required this.account});

  final GameScope scope;
  final RemoteGameAccount account;

  @override
  ConsumerState<_RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends ConsumerState<_RangeSheet> {
  bool _saving = false;

  _Range? get _current => switch (widget.account.analysisMode) {
    GameAccountAnalysisMode.recent => switch (widget.account.analysisCount) {
      30 => _Range.last30,
      50 => _Range.last50,
      _ => null,
    },
    GameAccountAnalysisMode.since => _Range.sixMonths,
    GameAccountAnalysisMode.all => _Range.all,
  };

  Future<void> _pick(_Range range) async {
    if (_saving) return;
    setState(() => _saving = true);
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(gameAccountsProvider.notifier);
    final saved = switch (range) {
      _Range.last30 => await controller.setAnalysis(
        widget.scope,
        GameAccountAnalysisMode.recent,
        count: 30,
      ),
      _Range.last50 => await controller.setAnalysis(
        widget.scope,
        GameAccountAnalysisMode.recent,
        count: 50,
      ),
      _Range.sixMonths => await controller.setAnalysis(
        widget.scope,
        GameAccountAnalysisMode.since,
        since: DateTime.now().subtract(const Duration(days: 182)),
      ),
      _Range.all => await controller.setAnalysis(
        widget.scope,
        GameAccountAnalysisMode.all,
      ),
    };
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) {
      ref.invalidate(mistakeSummaryProvider);
      navigator.pop();
    } else {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.analysisRangeFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final progress = widget.account.analysisProgress;
    final available = progress?.availableGames;
    final current = _current;

    Widget option(_Range range, String title) => Semantics(
      identifier: AccountAnalysisIds.option(range.name),
      selected: range == current,
      child: ListTile(
        enabled: !_saving,
        title: Text(title),
        trailing: range == current
            ? Icon(Icons.check, color: theme.colorScheme.primary)
            : null,
        onTap: () => unawaited(_pick(range)),
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: Text(
                l10n.analysisRangeTitle,
                style: theme.textTheme.titleLarge,
              ),
            ),
            option(_Range.last30, l10n.analysisRangeRecent(30)),
            option(_Range.last50, l10n.analysisRangeRecent(50)),
            option(_Range.sixMonths, l10n.analysisRangeSixMonths),
            option(
              _Range.all,
              available == null
                  ? l10n.analysisRangeAllUnknown
                  : l10n.analysisRangeAll(available),
            ),
            if (_saving) const LinearProgressIndicator(minHeight: 2),
            if (progress != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  0,
                ),
                child: Text(
                  l10n.analysisRangeFreeNote(progress.freeGamesLimit),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
