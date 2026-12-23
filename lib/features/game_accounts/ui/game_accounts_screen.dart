// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The user's game accounts: their own games and each Chess.com and Lichess
/// account. Picking one scopes the app to it; accounts are added and
/// removed here.
class GameAccountsScreen extends ConsumerWidget {
  const GameAccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(gameAccountsProvider);
    final controller = ref.read(gameAccountsProvider.notifier);

    Widget scopeTile(GameScope scope, {String? subtitle, Widget? trailing}) {
      final selected = state.scope == scope;
      return ListTile(
        leading: Icon(scopeIcon(scope)),
        title: Text(scopeName(l10n, scope)),
        subtitle: subtitle == null ? null : Text(subtitle),
        selected: selected,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) const Icon(CupertinoIcons.checkmark_alt),
            ?trailing,
          ],
        ),
        onTap: () => unawaited(controller.select(scope)),
      );
    }

    Future<void> confirmRemove(OnlineSite site, String account) async {
      final messenger = ScaffoldMessenger.of(context);
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.gameAccountsRemoveTitle(account),
        message: l10n.gameAccountsRemoveMessage,
        cancel: l10n.libraryDeleteCancel,
        confirm: l10n.gameAccountsRemove,
        destructive: true,
      );
      if (confirmed != true) return;
      if (!await controller.remove(site, account)) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.gameAccountsRemoveFailed)),
          );
      }
    }

    return AppScaffold(
      title: l10n.gameAccountsTitle,
      body: !state.ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              children: [
                _Group(
                  title: l10n.gameAccountsOwnSection,
                  children: [
                    scopeTile(
                      const GameScope.own(),
                      subtitle: l10n.gameAccountsOwnHint,
                    ),
                  ],
                ),
                for (final site in OnlineSite.values)
                  _Group(
                    title: site.label,
                    children: [
                      for (final account in state.of(site))
                        scopeTile(
                          GameScope.online(site, account),
                          trailing: IconButton(
                            tooltip: l10n.chessComRemoveAccount(account),
                            icon: const Icon(CupertinoIcons.trash, size: 20),
                            onPressed: () =>
                                unawaited(confirmRemove(site, account)),
                          ),
                        ),
                      ListTile(
                        leading: const Icon(CupertinoIcons.add_circled),
                        title: Text(l10n.gameAccountsAdd(site.label)),
                        onTap: () => unawaited(
                          context.push(AppRoutes.gameAccountsAdd(site.key)),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md, bottom: 6),
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                semanticsLabel: title,
                style: AppText.eyebrow(context),
              ),
            ),
          ),
          Material(
            color: AppColors.of(context).groupCard,
            borderRadius: BorderRadius.circular(AppRadii.md),
            clipBehavior: Clip.antiAlias,
            child: ListTileTheme.merge(
              iconColor: theme.colorScheme.secondary,
              selectedColor: theme.colorScheme.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, child) in children.indexed) ...[
                    if (i > 0) const Divider(height: 1, indent: 56),
                    child,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
