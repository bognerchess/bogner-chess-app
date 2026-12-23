// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/push/push_hooks.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/coach_inbox_card.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_request_row.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// The Coach tab, for everyone: what the teachers sent, newest first and a
/// page at a time, filtered to comments or preps; the open requests; the
/// students; the AI coach's plan and chats. Without a teacher it explains
/// how to connect one. Profile, teachers and contacts are behind "Verwalten".
class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  static const int pageSize = 20;

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  CoachInboxFilter _filter = CoachInboxFilter.all;
  final List<CoachInboxItem> _items = [];
  DateTime? _nextBefore;
  bool _loading = false;
  bool _loaded = false;
  Object? _error;

  /// Counts the reloads: an answer to a request from before the last one is
  /// dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  /// The first page again: after a filter change, a push, a pull, or coming
  /// back from an item (which is no longer new).
  Future<void> _reload() async {
    setState(() {
      _generation++;
      _items.clear();
      _nextBefore = null;
      _loading = false;
      _loaded = false;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(teachingApiProvider)
          .coachInbox(
            limit: CoachScreen.pageSize,
            before: _nextBefore,
            filter: _filter,
          );
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(page.items);
        _nextBefore = page.nextBefore;
        _loaded = true;
      });
    } on Object catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() => _error = error);
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _loading = false);
      }
    }
  }

  void _opened() {
    unawaited(_reload());
    // The Overview's card and the tab's badge count the same items.
    ref.invalidate(coachInboxProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A teaching push brings something new.
    ref.listen(teachingPushTickProvider, (_, _) => unawaited(_reload()));
    final open = ref.watch(teacherLinksProvider).value ?? const <TeacherLink>[];
    final requests = [
      for (final link in open)
        if (link.status == TeacherLinkStatus.requested) link,
    ];
    bool active(TeacherLink link, TeacherLinkRole role) =>
        link.role == role && link.status == TeacherLinkStatus.active;
    final hasTeacher = open.any((l) => active(l, TeacherLinkRole.student));
    final students = [
      for (final link in open)
        if (active(link, TeacherLinkRole.teacher)) link,
    ];
    // Something from a teacher shows even after the lessons ended; with no
    // link and nothing received, the card that explains connecting one.
    final noCoach =
        !hasTeacher &&
        students.isEmpty &&
        requests.isEmpty &&
        _loaded &&
        _items.isEmpty &&
        _filter == CoachInboxFilter.all;
    final showFeed =
        !noCoach && (hasTeacher || _items.isNotEmpty || students.isEmpty);
    return AppScaffold(
      largeTitle: true,
      title: l10n.coachTitle,
      actions: [
        Semantics(
          identifier: TeachingIds.coachManage,
          child: TextButton(
            onPressed: () => unawaited(context.push(AppRoutes.learnTeaching)),
            child: Text(l10n.coachManage),
          ),
        ),
      ],
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(teacherLinksProvider);
          await _reload();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xxl,
          ),
          children: [
            if (noCoach) ...[
              const _AiCoach(),
              const SizedBox(height: AppSpacing.lg),
              const _CoachPromo(),
            ],
            if (showFeed) ...[
              TeachingSectionHeader(l10n.coachFromTeacher),
              Semantics(
                identifier: TeachingIds.coachFilter,
                child: SegmentedButton<CoachInboxFilter>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: CoachInboxFilter.all,
                      label: _SegmentLabel(l10n.coachFilterAll),
                    ),
                    ButtonSegment(
                      value: CoachInboxFilter.comments,
                      label: _SegmentLabel(l10n.coachFilterComments),
                    ),
                    ButtonSegment(
                      value: CoachInboxFilter.preps,
                      label: _SegmentLabel(l10n.coachFilterPreps),
                    ),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (selected) {
                    _filter = selected.single;
                    unawaited(_reload());
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ..._feed(context),
            ],
            if (requests.isNotEmpty) ...[
              TeachingSectionHeader(l10n.teachingRequests),
              for (final link in requests) ...[
                TeacherRequestRow(link: link),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
            if (students.isNotEmpty) ...[
              TeachingSectionHeader(l10n.teachingMyStudents),
              for (final link in students) ...[
                TeacherLinkRow(link: link),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
            if (hasTeacher) ...[
              const SizedBox(height: AppSpacing.md),
              const FindCoachTile(),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (!noCoach) const _AiCoach(),
          ],
        ),
      ),
    );
  }

  List<Widget> _feed(BuildContext context) {
    final l10n = context.l10n;
    if (_items.isEmpty) {
      return [
        if (_error != null)
          ErrorRetry(
            message: l10n.teachingLoadFailed,
            onRetry: () => unawaited(_reload()),
          )
        else if (!_loaded)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          )
        else
          TeachingEmptyRow(
            _filter == CoachInboxFilter.all
                ? l10n.coachEmpty
                : l10n.coachEmptyFiltered,
          ),
      ];
    }
    return [
      Material(
        color: AppColors.of(context).groupCard,
        borderRadius: BorderRadius.circular(AppRadii.md),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in _items)
              CoachItemRow(item: item, onOpened: _opened),
          ],
        ),
      ),
      if (_error != null)
        ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => unawaited(_loadMore()),
        )
      else if (_nextBefore != null)
        Semantics(
          identifier: TeachingIds.coachLoadMore,
          child: TextButton(
            onPressed: _loading ? null : () => unawaited(_loadMore()),
            child: _loading
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.coachLoadMore),
          ),
        ),
    ];
  }
}

/// Settings in the Overview's top bar: the tab bar's fifth place is Coach.
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: TeachingIds.settingsButton,
      child: IconButton(
        tooltip: context.l10n.tabSettings,
        icon: const Icon(CupertinoIcons.gear),
        onPressed: () => context.go(AppRoutes.settings),
      ),
    );
  }
}

/// The AI coach's own places: the training plan and the chats about moves.
class _AiCoach extends StatelessWidget {
  const _AiCoach();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    Widget row(
      String id,
      IconData icon,
      String title,
      String subtitle,
      String location,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        identifier: id,
        child: TeachingCard(
          child: ListTile(
            leading: Icon(icon, color: theme.colorScheme.primary),
            title: Text(title, style: theme.textTheme.titleMedium),
            subtitle: Text(subtitle),
            trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
            onTap: () => context.go(location),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TeachingSectionHeader(l10n.prepSourceAi),
        row(
          TeachingIds.coachAiPlan,
          CupertinoIcons.sparkles,
          l10n.learnCoachTitle,
          l10n.learnCoachSubtitle,
          AppRoutes.learnCoach,
        ),
        row(
          TeachingIds.coachAiChats,
          CupertinoIcons.chat_bubble_2,
          l10n.learnConversationsTitle,
          l10n.learnConversationsSubtitle,
          AppRoutes.learnConversations,
        ),
      ],
    );
  }
}

/// No teacher yet: what a human coach brings, and the way to one.
class _CoachPromo extends StatelessWidget {
  const _CoachPromo();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      identifier: TeachingIds.coachPromo,
      child: Material(
        color: scheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(CupertinoIcons.person_2_fill, color: scheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.coachPromoTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.coachPromoBody, style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                identifier: TeachingIds.coachPromoFind,
                child: FilledButton.icon(
                  onPressed: () => unawaited(context.push(AppRoutes.coaches)),
                  icon: const Icon(CupertinoIcons.search),
                  label: Text(l10n.coachPromoFind),
                ),
              ),
              Semantics(
                identifier: TeachingIds.coachApply,
                child: TextButton(
                  // Coaches apply on the website; we check them before
                  // listing them.
                  onPressed: () => unawaited(
                    launchUrl(
                      coachApplyUrl(l10n.localeName),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                  child: Text(l10n.coachPromoTeacher),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line, smaller when the language's word is long.
class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, softWrap: false),
  );
}

/// The website's contact form, where coaches apply: German or English.
Uri coachApplyUrl(String languageCode) => Uri.parse(
  languageCode.startsWith('de')
      ? 'https://www.bognerchess.com/contact'
      : 'https://www.bognerchess.com/en/contact/',
);
