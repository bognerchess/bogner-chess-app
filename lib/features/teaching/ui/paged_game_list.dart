// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_models.dart';
import 'package:bogner_chess/core/api/models/stage_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/empty_state.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/library/domain/library_models.dart';
import 'package:bogner_chess/features/library/library.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A list of games in the library's rows, a page at a time: the next page
/// loads as its last row comes into view; pull to reload.
class PagedGameList extends StatefulWidget {
  const PagedGameList({
    required this.load,
    required this.onTap,
    required this.emptyTitle,
    this.emptyMessage,
    this.extraOf,
    this.workflowOf,
    super.key,
  });

  static const int pageSize = 30;

  /// One page after the cursor (null: the first).
  final Future<GamesPage> Function(String? after) load;
  final void Function(BuildContext context, GameSummary game) onTap;
  final String emptyTitle;
  final String? emptyMessage;

  /// One more label on a game's row, e.g. its messages.
  final Widget? Function(GameSummary game)? extraOf;

  /// What this device knows about a game's analysis beyond the server's
  /// summary, for the row's badge; only for the user's own games.
  final GameWorkflowSummary? Function(GameSummary game)? workflowOf;

  @override
  State<PagedGameList> createState() => _PagedGameListState();
}

class _PagedGameListState extends State<PagedGameList> {
  final List<GameSummary> _games = [];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  /// Counts the reloads: an answer to a request from before the last one is
  /// dropped, it belongs to a list that is gone.
  int _generation = 0;
  bool _nextPageScheduled = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadMore());
  }

  Future<void> _reload() async {
    setState(() {
      _generation++;
      _games.clear();
      _cursor = null;
      _hasMore = true;
      // Whatever is still in flight no longer counts.
      _loading = false;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.load(_cursor);
      if (!mounted || generation != _generation) return;
      setState(() {
        _games.addAll(page.games);
        _cursor = page.endCursor;
        _hasMore = page.hasNextPage;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  /// Asks for the next page once the frame is done: the last row is built
  /// during layout, where the state must not change.
  void _scheduleNextPage() {
    if (_nextPageScheduled || _loading || _error != null) return;
    _nextPageScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nextPageScheduled = false;
      // A page that failed waits for the retry row, not for the next frame.
      if (mounted && _error == null) unawaited(_loadMore());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_games.isEmpty) {
      return switch ((_loading, _error)) {
        (true, _) => const Center(child: CircularProgressIndicator()),
        (_, _?) => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => unawaited(_reload()),
        ),
        // The empty state scrolls by itself, so it can be pulled.
        _ => RefreshIndicator(
          onRefresh: _reload,
          child: EmptyState(
            icon: CupertinoIcons.square_stack_3d_up,
            title: widget.emptyTitle,
            message: widget.emptyMessage,
          ),
        ),
      };
    }
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        itemCount: _games.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _games.length) {
            if (_error != null) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Text(l10n.teachingLoadFailed, textAlign: TextAlign.center),
                    TextButton.icon(
                      onPressed: () => unawaited(_loadMore()),
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              );
            }
            // The last row asks for the next page as it comes into view.
            _scheduleNextPage();
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final game = _games[index];
          return LibraryRowTile(
            row: LibraryGameRow(game, workflow: widget.workflowOf?.call(game)),
            identifier: TeachingIds.studentGame(game.id),
            onTap: () => widget.onTap(context, game),
            extra: widget.extraOf?.call(game),
          );
        },
      ),
    );
  }
}
