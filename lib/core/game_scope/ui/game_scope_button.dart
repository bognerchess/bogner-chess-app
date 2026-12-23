// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The menu's value for "manage accounts".
const Object _manage = #manageGameAccounts;

/// The account the screen shows, as a button under the title: it opens a
/// menu of every account and the way to manage them.
class GameScopeButton extends ConsumerWidget {
  const GameScopeButton({super.key});

  /// Accessibility identifier of the button.
  static const String id = 'game-scope';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accounts = ref.watch(gameAccountsProvider);
    final scope = accounts.scope;
    final primary = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.xs,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          identifier: id,
          child: PopupMenuButton<Object>(
            tooltip: l10n.gameAccountsSwitch,
            initialValue: scope,
            onSelected: (picked) {
              if (picked is GameScope) {
                unawaited(
                  ref.read(gameAccountsProvider.notifier).select(picked),
                );
              } else {
                unawaited(context.push(AppRoutes.gameAccounts));
              }
            },
            itemBuilder: (context) => [
              for (final option in accounts.scopes)
                PopupMenuItem<Object>(
                  value: option,
                  child: _ScopeLabel(scope: option),
                ),
              const PopupMenuDivider(),
              PopupMenuItem<Object>(
                value: _manage,
                child: Row(
                  children: [
                    const Icon(CupertinoIcons.person_2, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: Text(l10n.gameAccountsManage)),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(scopeIcon(scope), size: 20, color: primary),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      scopeName(l10n, scope),
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: primary,
                      ),
                    ),
                  ),
                  if (scope.site case final site?) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      site.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.xs),
                  Icon(CupertinoIcons.chevron_down, size: 14, color: primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScopeLabel extends StatelessWidget {
  const _ScopeLabel({required this.scope});

  final GameScope scope;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Icon(scopeIcon(scope), size: 20),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: Text(scopeName(l10n, scope))),
        if (scope.site case final site?) ...[
          const SizedBox(width: AppSpacing.xs),
          Text(
            site.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

/// "Meine Partien", or the username.
String scopeName(AppLocalizations l10n, GameScope scope) =>
    scope.account ?? l10n.gameAccountsOwn;

IconData scopeIcon(GameScope scope) => switch (scope.site) {
  null => CupertinoIcons.person_crop_circle,
  OnlineSite.chessCom || OnlineSite.lichess => CupertinoIcons.globe,
};
