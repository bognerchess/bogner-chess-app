// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/conversations/domain/conversations_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The chats with the coach about games of the account picked in the menu,
/// the most recent first. A chat
/// opens the review at its move with the chat on top.
class ConversationsScreen extends ConsumerWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final Widget body = switch (ref.watch(coachConversationsProvider)) {
      AsyncData(:final value) when value.isEmpty => EmptyState(
        icon: CupertinoIcons.chat_bubble_2,
        title: l10n.conversationsEmptyTitle,
        message: l10n.conversationsEmptyMessage,
        actionLabel: l10n.insightsEmptyAction,
        onAction: () => context.go(AppRoutes.games),
      ),
      AsyncData(:final value) => RefreshIndicator(
        onRefresh: () => ref.refresh(coachConversationsProvider.future),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          itemCount: value.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) => _ConversationCard(value[index]),
        ),
      ),
      AsyncError() => ErrorRetry(
        onRetry: () => ref.invalidate(coachConversationsProvider),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return AppScaffold(
      largeTitle: true,
      title: l10n.learnConversationsTitle,
      body: Column(
        children: [
          const GameScopeButton(),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _ConversationCard extends ConsumerWidget {
  const _ConversationCard(this.conversation);

  final CoachConversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final c = conversation;
    final details = [
      l10n.conversationsMove(c.moveNumber, c.white ? 'white' : 'black'),
      if (c.opponentName case final name? when name.isNotEmpty)
        l10n.insightsVersus(name),
      if (c.playedDate case final date?)
        DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime()),
    ].join(' · ');
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          // The game's page goes under the review, so back from the chat
          // shows the whole game before this list.
          unawaited(context.push(AppRoutes.game(c.gameId)));
          await context.push(AppRoutes.gameReviewChat(c.gameId, c.ply));
          if (context.mounted) ref.invalidate(coachConversationsProvider);
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      c.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    DateFormat.MMMd(l10n.localeName)
                        .format(c.lastMessageAt.toLocal()),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                c.answer ?? l10n.conversationsNoAnswer,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: c.answer == null ? muted : null,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      details,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ),
                  Text(
                    l10n.conversationsMessages(c.messages),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(CupertinoIcons.chevron_forward, size: 16, color: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
