// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/chess/move_tree.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The teachers' published comments on one of the user's games, one banner
/// each, with "Lesen" straight to them. Nothing while there are none.
class TeacherCommentsBanners extends ConsumerWidget {
  const TeacherCommentsBanners({required this.gameId, super.key});

  final String gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final annotations =
        ref.watch(gameAnnotationsProvider(gameId)).value?.annotations ??
        const [];
    if (annotations.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        children: [
          for (final annotation in annotations)
            TeacherCommentsBanner(gameId: gameId, annotation: annotation),
        ],
      ),
    );
  }
}

class TeacherCommentsBanner extends StatelessWidget {
  const TeacherCommentsBanner({
    required this.gameId,
    required this.annotation,
    super.key,
  });

  final String gameId;
  final GameAnnotation annotation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tree = MoveTree.parse(annotation.pgn);
    final count = tree.commented.length + (tree.comment.trim().isEmpty ? 0 : 1);
    final teacher = annotation.teacher;
    void open() => unawaited(
      context.push(AppRoutes.gameTeacherComments(gameId, annotation.id)),
    );
    return Semantics(
      identifier: TeachingIds.commentsBanner(annotation.id),
      button: true,
      child: Material(
        color: scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                if (teacher != null)
                  PlayerAvatar(player: teacher, radius: 18)
                else
                  Icon(
                    CupertinoIcons.text_bubble_fill,
                    size: 22,
                    color: scheme.primary,
                  ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.teachingCommentsBanner(
                          teacher?.displayName ?? l10n.teachingProfileGone,
                          count,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      // Like the Coach card: new until read, "updated" when
                      // it is a changed version.
                      if (annotation.seenAt == null)
                        Text(
                          annotation.updated
                              ? l10n.coachUpdated
                              : l10n.coachNew,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(
                  onPressed: open,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(l10n.teachingCommentsRead),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
