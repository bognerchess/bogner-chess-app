// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/core/ui/widgets/piece_dot.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:bogner_chess/features/prep/ui/prep_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The user's game preps: the next games first, archived ones on request.
class PrepListScreen extends ConsumerStatefulWidget {
  const PrepListScreen({super.key});

  @override
  ConsumerState<PrepListScreen> createState() => _PrepListScreenState();
}

class _PrepListScreenState extends ConsumerState<PrepListScreen> {
  bool _archived = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final preps = ref.watch(gamePrepsProvider(_archived));
    return AppScaffold(
      title: l10n.prepTitle,
      actions: [
        IconButton(
          tooltip: _archived ? l10n.prepHideArchived : l10n.prepShowArchived,
          icon: Icon(
            _archived
                ? CupertinoIcons.archivebox_fill
                : CupertinoIcons.archivebox,
          ),
          onPressed: () => setState(() => _archived = !_archived),
        ),
      ],
      floatingActionButton: Semantics(
        identifier: PrepIds.create,
        child: FloatingActionButton.extended(
          onPressed: () => unawaited(context.push(AppRoutes.learnPrepForm)),
          icon: const Icon(CupertinoIcons.add),
          label: Text(l10n.prepNew),
        ),
      ),
      body: switch (preps) {
        AsyncData(value: final list) when list.isEmpty => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(
              l10n.prepEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
        AsyncData(value: final list) => RefreshIndicator(
          onRefresh: () => ref.refresh(gamePrepsProvider(_archived).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.page,
              AppSpacing.page,
              96,
            ),
            children: _rows(context, list),
          ),
        ),
        AsyncError() => ErrorRetry(
          message: l10n.prepLoadFailed,
          onRetry: () => ref.invalidate(gamePrepsProvider(_archived)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// What teachers gave the user first, under their own heading, new ones on
/// top; then the rest in the server's order.
List<Widget> _rows(BuildContext context, List<GamePrep> list) {
  final fromCoach = [
    for (final prep in list)
      if (!prep.archived &&
          ((prep.byTeacher && prep.shared) || prep.source == PrepSource.coach))
        prep,
  ];
  final rest = [
    for (final prep in list)
      if (!fromCoach.contains(prep)) prep,
  ];
  // Stable: new ones first, otherwise the list order stays.
  final ordered = [
    ...fromCoach.where((p) => p.newFromTeacher),
    ...fromCoach.where((p) => !p.newFromTeacher),
  ];
  Widget header(String text, {String? identifier}) => Semantics(
    identifier: identifier,
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
  List<Widget> tiles(List<GamePrep> preps, {bool fromCoach = false}) => [
    for (final prep in preps) ...[
      _PrepTile(prep: prep, inCoachSection: fromCoach),
      const SizedBox(height: AppSpacing.sm),
    ],
  ];
  if (ordered.isEmpty) return tiles(rest);
  return [
    header(context.l10n.coachFromTeacher, identifier: PrepIds.fromCoach),
    ...tiles(ordered, fromCoach: true),
    if (rest.isNotEmpty) ...[
      const SizedBox(height: AppSpacing.md),
      header(context.l10n.prepOwnSection),
      ...tiles(rest),
    ],
  ];
}

class _PrepTile extends StatelessWidget {
  const _PrepTile({required this.prep, this.inCoachSection = false});

  final GamePrep prep;

  /// Under "Von deinem Coach": the coach's own tag would repeat the heading.
  final bool inCoachSection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final source = inCoachSection && prep.source == PrepSource.coach
        ? null
        : prepSourceLabel(context, prep);
    return Material(
      color: AppColors.of(context).groupCard,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        // A disc with an outline: a plain black icon vanishes on the dark
        // theme's card.
        leading: Semantics(
          label: prep.color == PlayerColor.white
              ? context.l10n.libraryWhite
              : context.l10n.libraryBlack,
          child: PieceDot(prep.color, size: 24),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(prep.title, style: theme.textTheme.titleMedium),
            ),
            if (prep.newFromTeacher) ...[
              const SizedBox(width: AppSpacing.sm),
              Semantics(
                identifier: PrepIds.newTag(prep.id),
                child: PrepTag(context.l10n.coachNew, filled: true),
              ),
            ],
            if (source != null) ...[
              const SizedBox(width: AppSpacing.sm),
              PrepTag(source),
            ],
            if (prep.preparing) ...[
              const SizedBox(width: AppSpacing.sm),
              PrepTag(context.l10n.prepAiPreparingTag),
            ],
            if (prep.archived) ...[
              const SizedBox(width: AppSpacing.sm),
              PrepTag(context.l10n.prepArchivedTag),
            ],
          ],
        ),
        subtitle: Text(prepSubtitle(context, prep)),
        trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
        onTap: () => unawaited(context.push(AppRoutes.learnPrepOf(prep.id))),
      ),
    );
  }
}
