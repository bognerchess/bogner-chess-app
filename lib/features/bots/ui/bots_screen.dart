// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/bot_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/bots/domain/bots_providers.dart';
import 'package:bogner_chess/features/bots/ui/bot_labels.dart';
import 'package:bogner_chess/features/bots/ui/bots_ids.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The bots of the selected account: play one, edit one, make a new one.
class BotsScreen extends ConsumerWidget {
  const BotsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bots = ref.watch(botsProvider);
    void create() => context.push(AppRoutes.newBotEditOf());
    return AppScaffold(
      title: l10n.botsTitle,
      actions: [
        Semantics(
          identifier: BotsIds.create,
          child: IconButton(
            tooltip: l10n.botsCreate,
            icon: const Icon(CupertinoIcons.add),
            onPressed: create,
          ),
        ),
      ],
      body: switch (bots) {
        AsyncData(value: final list) when list.isEmpty => EmptyState(
          icon: CupertinoIcons.person_2,
          title: l10n.botsTitle,
          message: l10n.botsEmpty,
          actionLabel: l10n.botsCreate,
          onAction: create,
        ),
        AsyncData(value: final list) => _BotList(bots: list),
        AsyncError() => ErrorRetry(
          message: l10n.botsLoadFailed,
          onRetry: () => ref.invalidate(botsProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _BotList extends StatelessWidget {
  const _BotList({required this.bots});

  final List<Bot> bots;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Semantics(
      identifier: BotsIds.list,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.page),
        itemCount: bots.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, i) {
          final bot = bots[i];
          return Card(
            key: ValueKey(BotsIds.bot(bot.id)),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              title: Text(bot.name, style: theme.textTheme.titleMedium),
              subtitle: Text(botSummary(context, bot)),
              onTap: () => context.push(AppRoutes.newBotPlayOf(bot.id)),
              trailing: IconButton(
                key: ValueKey(BotsIds.edit(bot.id)),
                tooltip: l10n.botsEdit,
                icon: const Icon(CupertinoIcons.slider_horizontal_3),
                onPressed: () =>
                    context.push(AppRoutes.newBotEditOf(id: bot.id)),
              ),
            ),
          );
        },
      ),
    );
  }
}
