// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// "Von Sebastian" on the Overview (TEACH-21): the comments and preps a
/// teacher sent that the user has not opened yet, each one tap from its
/// content. With nothing new it keeps the newest item, so the way in stays.
/// Nothing for players who never got anything from a teacher.
class CoachInboxCard extends ConsumerWidget {
  const CoachInboxCard({super.key});

  /// New items listed; the rest is counted.
  static const int shown = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inbox = ref.watch(coachInboxProvider).value;
    if (inbox == null || inbox.items.isEmpty) return const SizedBox.shrink();
    final fresh = [
      for (final item in inbox.items)
        if (item.isNew) item,
    ];
    final rows = fresh.isEmpty ? inbox.items.take(1) : fresh.take(shown);
    final teachers = {for (final item in rows) item.teacher?.displayName};
    final title = switch (teachers.length) {
      1 when teachers.first != null => l10n.coachCardTitle(teachers.first!),
      _ => l10n.coachCardTitleAny,
    };
    final newCount = inbox.summary.newCount;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        identifier: TeachingIds.coachInbox,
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppText.serif(context, 22),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (newCount > 0)
                        _Tag(text: l10n.coachNewCount(newCount), strong: true),
                    ],
                  ),
                ),
                for (final item in rows) CoachItemRow(item: item),
                if (fresh.isNotEmpty && newCount > rows.length)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      0,
                    ),
                    child: Text(
                      l10n.coachMore(newCount - rows.length),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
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

/// One item a teacher sent: comments on a game or a prep; a tap opens it.
class CoachItemRow extends StatelessWidget {
  const CoachItemRow({required this.item, this.onOpened, super.key});

  final CoachInboxItem item;

  /// After the opened screen closed again.
  final VoidCallback? onOpened;

  String? get _location => switch (item) {
    CoachInboxItem(isPrep: true, :final prepId?) => AppRoutes.learnPrepOf(
      prepId,
    ),
    CoachInboxItem(:final gameId?, :final annotationId?) =>
      AppRoutes.gameTeacherComments(gameId, annotationId),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (headline, detail, meta) = item.isPrep
        ? _prepText(context)
        : _commentsText(context);
    final location = _location;
    return Semantics(
      identifier: TeachingIds.coachItem(item.annotationId ?? item.prepId ?? ''),
      button: true,
      child: InkWell(
        onTap: location == null
            ? null
            : () => unawaited(_open(context, location)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              switch (item.teacher) {
                final teacher? => PlayerAvatar(player: teacher, radius: 18),
                null => Icon(
                  item.isPrep
                      ? CupertinoIcons.flag_fill
                      : CupertinoIcons.text_bubble_fill,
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
                      headline,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (meta != null)
                      Text(
                        meta,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (item.isNew) ...[
                const SizedBox(width: AppSpacing.sm),
                _Tag(
                  text: item.updated ? l10n.coachUpdated : l10n.coachNew,
                  strong: false,
                ),
              ],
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

  Future<void> _open(BuildContext context, String location) async {
    await context.push(location);
    onOpened?.call();
  }

  /// "Partie gegen Muster", "14. Dd2: „Spiele hier …“", "6 Kommentare".
  (String, String?, String?) _commentsText(BuildContext context) {
    final l10n = context.l10n;
    final white = item.whiteName ?? l10n.libraryWhite;
    final black = item.blackName ?? l10n.libraryBlack;
    final headline = switch (item.playerColor) {
      PlayerColor.white => l10n.coachGameAgainst(black),
      PlayerColor.black => l10n.coachGameAgainst(white),
      _ => '$white – $black',
    };
    final detail = switch ((item.firstCommentMove, item.firstComment)) {
      (final move?, final text?) => '$move: $text',
      (null, final text?) => text,
      _ => null,
    };
    final count = item.commentCount;
    return (
      headline,
      detail,
      count == null || count == 0 ? null : l10n.coachCommentCount(count),
    );
  }

  /// "Vorbereitung: Gegen Meier", "gegen Meier · 14. Dez.".
  (String, String?, String?) _prepText(BuildContext context) {
    final l10n = context.l10n;
    final day = switch (DateTime.tryParse(item.gameDate ?? '')) {
      final date? => DateFormat.MMMd(l10n.localeName).format(date),
      null => null,
    };
    final against = switch (item.opponentName) {
      final name? when name.isNotEmpty => l10n.coachPrepAgainst(name),
      _ => null,
    };
    final meta = [?against, ?day].join(' · ');
    return (
      l10n.coachPrepTitle(item.prepTitle ?? ''),
      null,
      meta.isEmpty ? null : meta,
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.strong});

  final String text;

  /// Filled for the card's count, outlined for a row.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: strong ? scheme.primary : null,
        border: strong ? null : Border.all(color: scheme.primary),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelMedium?.copyWith(
          color: strong ? scheme.onPrimary : scheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Marks a teacher's comments ([annotationId]) or prep ([prepId]) as opened
/// once, when [child] is first shown.
class CoachItemSeen extends ConsumerStatefulWidget {
  const CoachItemSeen({
    required this.child,
    this.annotationId,
    this.prepId,
    this.gameId,
    super.key,
  });

  final String? annotationId;
  final String? prepId;

  /// The game of the comments, so its row and banner say "read" at once.
  final String? gameId;
  final Widget child;

  @override
  ConsumerState<CoachItemSeen> createState() => _CoachItemSeenState();
}

class _CoachItemSeenState extends ConsumerState<CoachItemSeen> {
  @override
  void initState() {
    super.initState();
    unawaited(
      ref
          .read(teachingControllerProvider)
          .markCoachItemSeen(
            annotationId: widget.annotationId,
            prepId: widget.prepId,
            gameId: widget.gameId,
          ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
