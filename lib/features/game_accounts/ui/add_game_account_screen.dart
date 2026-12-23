// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Adds a Chess.com or Lichess account: the username is checked with the
/// site, then the account is added and the app is scoped to it.
class AddGameAccountScreen extends ConsumerStatefulWidget {
  const AddGameAccountScreen({required this.site, super.key});

  final OnlineSite site;

  @override
  ConsumerState<AddGameAccountScreen> createState() =>
      _AddGameAccountScreenState();
}

class _AddGameAccountScreenState extends ConsumerState<AddGameAccountScreen> {
  final _username = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (_busy || _username.text.trim().isEmpty) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    final outcome = await ref
        .read(gameAccountsProvider.notifier)
        .connect(widget.site, _username.text);
    if (!mounted) return;
    if (outcome == GameAccountConnectOutcome.connected) {
      context.pop();
      return;
    }
    setState(() {
      _busy = false;
      _error = switch (outcome) {
        GameAccountConnectOutcome.connected => null,
        GameAccountConnectOutcome.notFound => l10n.chessComNotFound(
          widget.site.label,
        ),
        GameAccountConnectOutcome.unavailable => l10n.chessComUnavailable(
          widget.site.label,
        ),
        GameAccountConnectOutcome.limitReached => l10n.gameAccountsLimitReached,
        GameAccountConnectOutcome.offline => l10n.gameDetailRequestOffline,
        GameAccountConnectOutcome.failed => l10n.gameAccountsAddFailed,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final site = widget.site.label;
    final key = widget.site.key;
    return AppScaffold(
      title: l10n.gameAccountsAdd(site),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Text(
            l10n.chessComConnectTitle(site),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.chessComConnectHint(site),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            identifier: '$key-username',
            child: TextField(
              controller: _username,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => unawaited(_connect()),
              decoration: InputDecoration(
                labelText: l10n.chessComUsernameLabel(site),
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            identifier: '$key-connect',
            child: FilledButton(
              onPressed: _busy ? null : () => unawaited(_connect()),
              style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.chessComConnect),
            ),
          ),
        ],
      ),
    );
  }
}
