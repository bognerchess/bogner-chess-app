// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/features/analysis_status/domain/workflow_tracker_providers.dart';
import 'package:bogner_chess/features/library/domain/games_repository.dart';
import 'package:bogner_chess/features/library/domain/owner.dart';
import 'package:bogner_chess/features/teaching/domain/game_messages.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/paged_game_list.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show BuildContext, Widget;

/// The student's own games shared with one teacher, the most recently
/// shared first. A tap opens the messages about the game when there are
/// any, else the game.
class SharedGamesScreen extends ConsumerStatefulWidget {
  const SharedGamesScreen({required this.linkId, super.key});

  final String linkId;

  @override
  ConsumerState<SharedGamesScreen> createState() => _SharedGamesScreenState();
}

class _SharedGamesScreenState extends ConsumerState<SharedGamesScreen> {
  /// What the library remembers about the analysis of each listed game. The
  /// server's summary alone calls a game "not analysed" whose analysis this
  /// device has already fetched.
  final Map<String, GameWorkflowSummary> _remembered = {};

  Future<GamesPage> _load(String? after) async {
    final page = await ref
        .read(teachingApiProvider)
        .mySharedGames(
          widget.linkId,
          first: PagedGameList.pageSize,
          after: after,
        );
    final owner = ref.read(currentOwnerProvider);
    if (owner != null) {
      final games = ref.read(gamesRepositoryProvider);
      for (final game in page.games) {
        final workflow = (await games.cached(owner, game.id))?.workflow;
        if (workflow != null) _remembered[game.id] = workflow;
      }
    }
    return page;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final linkId = widget.linkId;
    final link = ref
        .watch(teacherLinksProvider)
        .value
        ?.where((l) => l.id == linkId)
        .firstOrNull;
    final threads = {
      if (kGameMessagesEnabled)
        for (final thread
            in ref.watch(gameMessageThreadsProvider(linkId)).value ??
                const <GameMessageThread>[])
          thread.gameId: thread,
    };
    // An analysis that is running or has just arrived.
    final live = ref.watch(trackedWorkflowsProvider);
    return AppScaffold(
      title: link == null
          ? l10n.teachingSharedGames
          : l10n.teachingSharedWith(linkName(context, link)),
      body: PagedGameList(
        load: _load,
        emptyTitle: l10n.teachingSharedGamesEmpty,
        emptyMessage: l10n.teachingSharedGamesEmptyHint,
        extraOf: (game) => switch (threads[game.id]) {
          final thread? => MessageCountLabel(thread: thread),
          null => null,
        },
        workflowOf: (game) => switch (live[game.id]) {
          final workflow? => GameWorkflowSummary.of(workflow),
          null => _remembered[game.id],
        },
        // The row says "2 messages · 1 new": that is what the tap opens. The
        // thread leads on to the game.
        onTap: (context, game) => unawaited(
          context.push(
            threads.containsKey(game.id)
                ? AppRoutes.learnTeachingThreadOf(linkId, game.id)
                : AppRoutes.game(game.id),
          ),
        ),
      ),
    );
  }
}
