// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/coach_directory_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/coach_words.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The coaches we listed, newest filter first: by teaching language, online
/// or in person, and level. The next page loads as the last coach comes into
/// view.
class CoachDirectoryScreen extends ConsumerStatefulWidget {
  const CoachDirectoryScreen({super.key});

  static const int pageSize = 20;

  @override
  ConsumerState<CoachDirectoryScreen> createState() =>
      _CoachDirectoryScreenState();
}

class _CoachDirectoryScreenState extends ConsumerState<CoachDirectoryScreen> {
  final List<CoachCard> _coaches = [];
  CoachFilter _filter = const CoachFilter();
  int? _nextOffset;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  /// An answer to a request from before the last reload is dropped.
  int _generation = 0;
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A page that does not fill the screen gives no scroll to load the next
  /// one on: load it now.
  void _fillScreen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (_scroll.position.extentAfter < 400) unawaited(_loadMore());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_coaches.isEmpty && _hasMore && !_loading && _error == null) {
      unawaited(_loadMore());
    }
  }

  Future<void> _reload() async {
    setState(() {
      _generation++;
      _coaches.clear();
      _nextOffset = null;
      _hasMore = true;
      _loading = false;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final generation = _generation;
    final language = Localizations.localeOf(context).languageCode;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(teachingApiProvider)
          .coachDirectory(
            language: language,
            filter: _filter,
            limit: CoachDirectoryScreen.pageSize,
            offset: _nextOffset,
          );
      if (!mounted || generation != _generation) return;
      setState(() {
        _coaches.addAll(page.items);
        _nextOffset = page.nextOffset;
        _hasMore = page.nextOffset != null;
        _loading = false;
      });
      if (_hasMore) _fillScreen();
    } on Object catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _setFilter(CoachFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    unawaited(_reload());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final children = <Widget>[
      Text(
        l10n.coachDirectoryIntro,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _Filters(filter: _filter, onChanged: _setFilter),
      const SizedBox(height: AppSpacing.md),
      for (final coach in _coaches) ...[
        _CoachCardTile(coach: coach),
        const SizedBox(height: AppSpacing.sm),
      ],
      // Both fill the height they get; in the list they get a fixed one.
      if (_error != null)
        SizedBox(
          height: 240,
          child: ErrorRetry(onRetry: () => unawaited(_loadMore())),
        )
      else if (_loading)
        const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (_coaches.isEmpty)
        SizedBox(
          height: 240,
          child: EmptyState(
            icon: CupertinoIcons.person_2,
            title: l10n.coachDirectoryEmpty,
            message: _filter.isEmpty ? null : l10n.coachDirectoryEmptyHint,
          ),
        ),
    ];
    return AppScaffold(
      title: l10n.coachDirectoryTitle,
      body: RefreshIndicator(
        onRefresh: _reload,
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 400) unawaited(_loadMore());
            return false;
          },
          child: ListView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.page),
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Teaching language and format as chips, the level as a menu.
class _Filters extends StatelessWidget {
  const _Filters({required this.filter, required this.onChanged});

  final CoachFilter filter;
  final ValueChanged<CoachFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final level = filter.level;
    return Semantics(
      identifier: TeachingIds.directoryFilter,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          for (final code in CoachWords.languageCodes)
            FilterChip(
              label: Text(l10n.coachLanguage(code)!),
              selected: filter.teachingLanguage == code,
              onSelected: (on) => onChanged(
                CoachFilter(
                  teachingLanguage: on ? code : null,
                  format: filter.format,
                  level: filter.level,
                ),
              ),
            ),
          for (final code in CoachWords.formatCodes)
            FilterChip(
              label: Text(l10n.coachFormat(code)!),
              selected: filter.format == code,
              onSelected: (on) => onChanged(
                CoachFilter(
                  teachingLanguage: filter.teachingLanguage,
                  format: on ? code : null,
                  level: filter.level,
                ),
              ),
            ),
          PopupMenuButton<String?>(
            onSelected: (code) => onChanged(
              CoachFilter(
                teachingLanguage: filter.teachingLanguage,
                format: filter.format,
                level: code,
              ),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(child: Text(l10n.coachFilterAnyLevel)),
              for (final code in CoachWords.levelCodes)
                PopupMenuItem(value: code, child: Text(l10n.coachLevel(code)!)),
            ],
            child: Chip(
              label: Text(
                level == null ? l10n.coachFilterLevel : l10n.coachLevel(level)!,
              ),
              avatar: const Icon(CupertinoIcons.chevron_down, size: 14),
              backgroundColor: level == null
                  ? null
                  : Theme.of(context).colorScheme.secondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _CoachCardTile extends ConsumerWidget {
  const _CoachCardTile({required this.coach});

  final CoachCard coach;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // The caller's own coaches and open requests carry a mark.
    final status = [
      for (final link
          in ref.watch(teacherLinksProvider).value ?? <TeacherLink>[])
        if (link.role == TeacherLinkRole.student &&
            link.other?.coachSlug == coach.slug)
          link.status,
    ].firstOrNull;
    final facts = [
      if (coach.currentElo case final elo?) l10n.coachCardElo(elo),
      l10n.coachSinceYear('${coach.coachingSince}'),
      if (coach.formats.contains('online')) l10n.coachFormatOnline,
      ?coach.city,
      coach.languages.map((code) => code.toUpperCase()).join(' '),
    ];
    return Semantics(
      identifier: TeachingIds.directoryCoach(coach.slug),
      child: TeachingCard(
        child: InkWell(
          onTap: () =>
              unawaited(context.push(AppRoutes.coachesProfileOf(coach.slug))),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CoachPortrait(url: coach.portraitUrl, size: 64),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CoachName(
                        name: coach.name,
                        title: coach.title,
                        style: theme.textTheme.titleMedium,
                      ),
                      if (switch (status) {
                            TeacherLinkStatus.active => l10n.coachIsYours,
                            TeacherLinkStatus.requested => l10n.coachRequested,
                            _ => null,
                          }
                          case final mark?)
                        Text(
                          mark,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.of(context).eyebrow,
                          ),
                        ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        coach.headline,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        facts.join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (coach.hasVideo)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.sm),
                    child: Icon(
                      CupertinoIcons.play_circle,
                      semanticLabel: l10n.coachHasVideo,
                      color: theme.colorScheme.primary,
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

/// A coach's portrait in a circle; grey while it loads or when it fails.
class CoachPortrait extends StatelessWidget {
  const CoachPortrait({required this.url, required this.size, super.key});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          excludeFromSemantics: true,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : ColoredBox(color: fill),
          errorBuilder: (context, error, stack) => ColoredBox(
            color: fill,
            child: Icon(CupertinoIcons.person_fill, size: size / 2),
          ),
        ),
      ),
    );
  }
}

/// The FIDE title in the eyebrow colour before the name.
class CoachName extends StatelessWidget {
  const CoachName({
    required this.name,
    required this.title,
    this.style,
    this.textAlign,
    super.key,
  });

  final String name;
  final String? title;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        if (title case final title?)
          TextSpan(
            text: '$title ',
            style: TextStyle(
              color: AppColors.of(context).eyebrow,
              fontWeight: FontWeight.w700,
            ),
          ),
        TextSpan(text: name),
      ],
    ),
    style: style,
    textAlign: textAlign,
  );
}
