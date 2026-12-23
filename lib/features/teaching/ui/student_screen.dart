// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/rewards/lane_emblem.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/paged_game_list.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

enum _StudentTab { games, profile, preps }

/// One student of the user, from "Meine Schüler": the games the student
/// shares, their profile and their preps, each only as far as the student
/// shares it. Read-only.
class StudentScreen extends ConsumerStatefulWidget {
  const StudentScreen({required this.linkId, super.key});

  final String linkId;

  @override
  ConsumerState<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends ConsumerState<StudentScreen> {
  _StudentTab _tab = _StudentTab.games;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final key = (
      linkId: widget.linkId,
      language: Localizations.localeOf(context).languageCode,
    );
    final overview = ref.watch(studentOverviewProvider(key));
    // After the end the overview is gone; the teacher still reads the shared
    // games and their own preps.
    final ended = switch (ref.watch(teacherLinkByIdProvider(widget.linkId))) {
      final link? when link.status == TeacherLinkStatus.ended => link,
      _ => null,
    };
    final link = overview.value?.link ?? ended;
    return AppScaffold(
      title: link == null ? l10n.teachingStudent : linkName(context, link),
      actions: [
        if (link != null && ended == null)
          Semantics(
            identifier: TeachingIds.studentLink,
            child: IconButton(
              tooltip: l10n.teachingStudentLink,
              // The student's picture; the page behind it is about them.
              icon: switch (link.other) {
                final other? => PlayerAvatar(player: other, radius: 14),
                null => const Icon(CupertinoIcons.info_circle),
              },
              onPressed: () => unawaited(
                context.push(AppRoutes.learnTeachingLinkOf(widget.linkId)),
              ),
            ),
          ),
      ],
      body: switch (overview) {
        AsyncData(value: null) when ended != null => _EndedView(
          link: ended,
          tab: _tab == _StudentTab.preps
              ? _StudentTab.preps
              : _StudentTab.games,
          onTab: (tab) => setState(() => _tab = tab),
        ),
        AsyncData(value: null) => EmptyState(
          icon: CupertinoIcons.person_crop_circle_badge_xmark,
          title: l10n.teachingStudentGone,
        ),
        AsyncData(value: final student?) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                AppSpacing.sm,
              ),
              child: SegmentedButton<_StudentTab>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: _StudentTab.games,
                    label: Semantics(
                      identifier: TeachingIds.studentGames,
                      child: _SegmentLabel(l10n.teachingStudentGames),
                    ),
                  ),
                  ButtonSegment(
                    value: _StudentTab.profile,
                    label: Semantics(
                      identifier: TeachingIds.studentProfile,
                      child: _SegmentLabel(l10n.teachingStudentProfile),
                    ),
                  ),
                  ButtonSegment(
                    value: _StudentTab.preps,
                    label: Semantics(
                      identifier: TeachingIds.studentPreps,
                      child: _SegmentLabel(l10n.teachingStudentPreps),
                    ),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.single),
              ),
            ),
            Expanded(
              child: switch (_tab) {
                _StudentTab.games => _GamesTab(linkId: widget.linkId),
                _StudentTab.profile => _ProfileTab(student: student),
                _StudentTab.preps => _PrepsTab(link: student.link),
              },
            ),
          ],
        ),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(studentOverviewProvider(key)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// A former student, read only: the games they shared and the teacher's own
/// preps for them. Their profile and own preps closed with the lessons.
class _EndedView extends StatelessWidget {
  const _EndedView({
    required this.link,
    required this.tab,
    required this.onTab,
  });

  final TeacherLink link;
  final _StudentTab tab;
  final ValueChanged<_StudentTab> onTab;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: Semantics(
            identifier: TeachingIds.endedReadOnly,
            child: Text(
              l10n.teachingEndedReadOnlyTeacher(linkName(context, link)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.sm,
          ),
          child: SegmentedButton<_StudentTab>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: _StudentTab.games,
                label: Semantics(
                  identifier: TeachingIds.studentGames,
                  child: _SegmentLabel(l10n.teachingStudentGames),
                ),
              ),
              ButtonSegment(
                value: _StudentTab.preps,
                label: Semantics(
                  identifier: TeachingIds.studentPreps,
                  child: _SegmentLabel(l10n.teachingStudentPreps),
                ),
              ),
            ],
            selected: {tab},
            onSelectionChanged: (s) => onTab(s.single),
          ),
        ),
        Expanded(
          child: switch (tab) {
            _StudentTab.preps => _PrepsTab(link: link),
            _ => _GamesTab(linkId: link.id),
          },
        ),
      ],
    );
  }
}

/// One line, shrunk to fit: "Vorbereitung" is long for a third of a phone.
class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}

/// The shared games, newest first.
class _GamesTab extends ConsumerWidget {
  const _GamesTab({required this.linkId});

  final String linkId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final threads = {
      for (final thread
          in ref.watch(gameMessageThreadsProvider(linkId)).value ??
              const <GameMessageThread>[])
        thread.gameId: thread,
    };
    return PagedGameList(
      extraOf: (game) => switch (threads[game.id]) {
        final thread? => MessageCountLabel(thread: thread),
        null => null,
      },
      load: (after) => ref
          .read(teachingApiProvider)
          .studentGames(linkId, first: PagedGameList.pageSize, after: after),
      emptyTitle: l10n.teachingStudentGamesEmpty,
      emptyMessage: l10n.teachingStudentGamesEmptyHint,
      onTap: (context, game) {
        if (!game.hasAnalysis) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(l10n.teachingStudentGameNoAnalysis)),
            );
          return;
        }
        unawaited(
          context.push(AppRoutes.learnTeachingStudentGameOf(linkId, game.id)),
        );
      },
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.student});

  final StudentOverview student;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final levels = student.levels;
    if (levels == null) {
      return EmptyState(
        icon: CupertinoIcons.lock,
        title: l10n.teachingStudentProfileHidden,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        TeachingCard(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(CupertinoIcons.flame),
                title: Text(l10n.teachingStudentStreak),
                trailing: Text(
                  l10n.teachingStudentDays(student.streakDays ?? 0),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(CupertinoIcons.rosette),
                title: Text(l10n.teachingStudentLongestStreak),
                trailing: Text(
                  l10n.teachingStudentDays(student.longestStreakDays ?? 0),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(CupertinoIcons.bolt),
                title: Text(l10n.teachingStudentTactics),
                trailing: Text(
                  '${student.tacticsRating ?? '–'}',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.teachingLevels, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final level in levels)
              SizedBox(
                width: 96,
                child: Column(
                  children: [
                    LaneEmblem(lane: level, size: 80),
                    Text(
                      level.label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PrepsTab extends ConsumerWidget {
  const _PrepsTab({required this.link});

  final TeacherLink link;

  /// Ended lessons: the teacher reads their preps, makes no new ones.
  bool get _readOnly => link.status == TeacherLinkStatus.ended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final linkId = link.id;
    final preps = ref.watch(studentPrepsProvider(linkId));
    final me = ref.watch(myPlayerProfileProvider).value?.playerRef;
    final header = [
      if (!_readOnly)
        Semantics(
          identifier: TeachingIds.createStudentPrep,
          child: FilledButton.icon(
            onPressed: () => unawaited(_create(context, ref, linkId)),
            icon: const Icon(CupertinoIcons.add),
            label: Text(l10n.teachingPrepCreate),
          ),
        ),
      if (!_readOnly && !link.sharePreps) ...[
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.teachingStudentPrepsOnlyYours,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.md),
    ];
    return switch (preps) {
      AsyncData(value: final list) => RefreshIndicator(
        onRefresh: () => ref.refresh(studentPrepsProvider(linkId).future),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            ...header,
            if (list.isEmpty)
              Text(
                l10n.teachingStudentPrepsEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            for (final prep in list) ...[
              _PrepRow(
                linkId: linkId,
                prep: prep,
                mine:
                    prep.byTeacher &&
                    me != null &&
                    prep.author?.playerRef == me,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
      AsyncError() => ErrorRetry(
        message: l10n.teachingLoadFailed,
        onRetry: () => ref.invalidate(studentPrepsProvider(linkId)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  /// A new prep for the student, empty or a copy of one of the teacher's own;
  /// the editor opens on it.
  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    String linkId,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final source = await showModalBottomSheet<GamePrepDraft>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _CreatePrepSheet(),
    );
    if (source == null || !context.mounted) return;
    try {
      final prep = await ref
          .read(teachingControllerProvider)
          .saveStudentPrep(linkId, source);
      if (context.mounted) {
        unawaited(
          context.push(AppRoutes.learnTeachingStudentPrepOf(linkId, prep.id)),
        );
      }
    } on Object {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.teachingActionFailed)),
      );
    }
  }
}

/// Where a new prep for the student starts: empty, or from one of the
/// teacher's own preps (its lines, notes and opponent).
class _CreatePrepSheet extends ConsumerWidget {
  const _CreatePrepSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final own = ref.watch(gamePrepsProvider(false));
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            0,
            AppSpacing.page,
            AppSpacing.lg,
          ),
          children: [
            Text(l10n.teachingPrepCreate, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              identifier: TeachingIds.newStudentPrep,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(CupertinoIcons.doc),
                title: Text(l10n.teachingPrepNew),
                onTap: () => Navigator.of(context).pop(
                  GamePrepDraft(
                    title: l10n.prepDefaultTitle,
                    color: PlayerColor.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.teachingPrepFromMine, style: theme.textTheme.titleSmall),
            switch (own) {
              AsyncData(value: final list) when list.isEmpty => Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  l10n.teachingPrepFromMineNone,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              AsyncData(value: final list) => Column(
                children: [
                  for (final prep in list)
                    if (prep.pgn.isNotEmpty)
                      Semantics(
                        identifier: TeachingIds.copyOwnPrep(prep.id),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(CupertinoIcons.doc_on_doc),
                          title: Text(prep.title),
                          subtitle: prep.opponentName == null
                              ? null
                              : Text(prep.opponentName!),
                          onTap: () =>
                              Navigator.of(context)
                                  .pop(GamePrepDraft.copyOf(prep)),
                        ),
                      ),
                ],
              ),
              AsyncError() => Text(l10n.teachingLoadFailed),
              _ => const Padding(
                padding: EdgeInsets.all(AppSpacing.md),
                child: Center(child: CircularProgressIndicator()),
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _PrepRow extends StatelessWidget {
  const _PrepRow({
    required this.linkId,
    required this.prep,
    required this.mine,
  });

  final String linkId;
  final GamePrep prep;

  /// The caller made it for the student: it opens in their editor.
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = [
      if (mine) ...[
        prep.shared
            ? l10n.teachingPrepSharedShort
            : l10n.teachingPrepDraftShort,
        if (prep.shared)
          switch (prep.seenAt) {
            final seenAt? => l10n.teachingPrepSeen(
              DateFormat.MMMd(l10n.localeName).format(seenAt.toLocal()),
            ),
            null => l10n.teachingPrepNotSeen,
          },
      ] else if (prep.byTeacher)
        l10n.prepSourceTeacher(
          prep.author?.displayName ?? l10n.teachingProfileGone,
        ),
      ?prep.opponentName,
      if (prep.gameDate case final date?)
        DateFormat.yMMMd(l10n.localeName).format(date.toLocalDateTime()),
    ].join(' · ');
    return TeachingCard(
      child: ListTile(
        title: Text(prep.title),
        subtitle: details.isEmpty ? null : Text(details),
        trailing: Icon(
          mine ? CupertinoIcons.pencil : CupertinoIcons.chevron_forward,
          size: 18,
        ),
        onTap: () => unawaited(
          mine
              ? context.push(
                  AppRoutes.learnTeachingStudentPrepOf(linkId, prep.id),
                )
              : showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  builder: (_) =>
                      _PrepProgressSheet(linkId: linkId, prep: prep),
                ),
        ),
      ),
    );
  }
}

/// How far the student has drilled one prep.
class _PrepProgressSheet extends ConsumerWidget {
  const _PrepProgressSheet({required this.linkId, required this.prep});

  final String linkId;
  final GamePrep prep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final detail = ref.watch(
      studentPrepProvider((linkId: linkId, prepId: prep.id)),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(prep.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            switch (detail) {
              AsyncData(value: final full?) => Text(
                l10n.teachingStudentPrepProgress(
                  full.progress?.where((p) => p.known).length ?? 0,
                  full.progress?.length ?? 0,
                ),
                style: theme.textTheme.bodyLarge,
              ),
              AsyncData() => Text(l10n.teachingStudentPrepsHidden),
              AsyncError() => Text(l10n.teachingLoadFailed),
              _ => const Center(child: CircularProgressIndicator()),
            },
            if (prep.notes.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(prep.notes, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
