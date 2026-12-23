// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// "Neue Nachrichten" on the Overview: the threads with unread messages from
/// a teacher or a student, a tap opens one. Nothing while there are none.
class UnreadMessagesCard extends ConsumerWidget {
  const UnreadMessagesCard({super.key});

  /// Threads listed; the rest is counted.
  static const int shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final threads = ref.watch(unreadMessageThreadsProvider);
    if (threads.isEmpty) return const SizedBox.shrink();
    final links = {
      for (final link
          in ref.watch(teacherLinksProvider).value ?? const <TeacherLink>[])
        link.id: link,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        identifier: TeachingIds.unreadMessages,
        child: Material(
          color: AppColors.of(context).groupCard,
          borderRadius: BorderRadius.circular(AppRadii.md),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Text(
                    l10n.teachingUnreadTitle,
                    style: AppText.serif(context, 22),
                  ),
                ),
                for (final thread in threads.take(shown))
                  _ThreadRow(
                    thread: thread,
                    name: switch (links[thread.linkId]) {
                      final link? => linkName(context, link),
                      null => thread.latest.author?.displayName,
                    },
                    // Unread ones are the other person's.
                    person: links[thread.linkId]?.other ?? thread.latest.author,
                  ),
                if (threads.length > shown)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      0,
                    ),
                    child: Text(
                      l10n.teachingUnreadMore(threads.length - shown),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({
    required this.thread,
    required this.name,
    required this.person,
  });

  final GameMessageThread thread;
  final String? name;

  /// Who wrote; null when their profile is gone.
  final Player? person;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final game = [
      thread.whiteName ?? l10n.libraryWhite,
      thread.blackName ?? l10n.libraryBlack,
    ].join(' – ');
    return Semantics(
      identifier: TeachingIds.unreadThread(thread.linkId, thread.gameId),
      button: true,
      child: InkWell(
        onTap: () => unawaited(
          context.push(
            AppRoutes.learnTeachingThreadOf(thread.linkId, thread.gameId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              switch (person) {
                final person? => PlayerAvatar(player: person, radius: 18),
                null => Icon(
                  CupertinoIcons.chat_bubble_2_fill,
                  size: 22,
                  color: scheme.primary,
                ),
              },
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name ?? l10n.teachingProfileGone,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      thread.latest.body,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      game,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: Text(
                  '${thread.unreadCount}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
