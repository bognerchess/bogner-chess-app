// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session.dart';
import 'package:bogner_chess/core/puzzles/puzzle_session_view.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/tab_shell.dart';
import 'package:bogner_chess/features/tactics/domain/tactics_providers.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Identifiers for UI tests.
abstract final class TacticsPuzzlesIds {
  static const String focus = 'tactics-focus';
}

/// Tactics puzzles of the chosen themes (all when none) and rating range,
/// or at the adaptive level, in random order. The header shows the rating only: the themes would give
/// the solution away. Focus mode leaves only the board, the whole screen.
class TacticsPuzzlesScreen extends ConsumerStatefulWidget {
  const TacticsPuzzlesScreen({
    this.themes = const [],
    this.minRating,
    this.maxRating,
    this.adaptive = false,
    this.choice = false,
    super.key,
  });

  final List<String> themes;
  final int? minRating;
  final int? maxRating;

  /// Puzzles follow the results instead of a range.
  final bool adaptive;

  /// The move is picked out of three.
  final bool choice;

  @override
  ConsumerState<TacticsPuzzlesScreen> createState() =>
      _TacticsPuzzlesScreenState();
}

class _TacticsPuzzlesScreenState extends ConsumerState<TacticsPuzzlesScreen> {
  late final TabBarHidden _tabBar = ref.read(tabBarHiddenProvider.notifier);

  @override
  void initState() {
    super.initState();
    // The system bars and the tab bar go with the app's bar, and come back on
    // the way out. Not during the build that changed the focus.
    ref.listenManual(tacticsFocusProvider, (_, focus) {
      unawaited(
        SystemChrome.setEnabledSystemUIMode(
          focus ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
        ),
      );
      unawaited(Future.microtask(() => _tabBar.set(focus)));
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    unawaited(Future.microtask(() => _tabBar.set(false)));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final focus = ref.watch(tacticsFocusProvider);
    final focusMode = ref.read(tacticsFocusProvider.notifier);
    final view = PuzzleSessionView(
      source: TacticsPuzzleSource(
        themes: widget.themes,
        minRating: widget.minRating,
        maxRating: widget.maxRating,
        adaptive: widget.adaptive,
        choice: widget.choice,
      ),
      header: (run) => switch (run.puzzle.rating) {
        final rating? => l10n.tacticsPuzzleRating(rating),
        null => l10n.tacticsTitle,
      },
      emptyTitle: l10n.tacticsEmptyTitle,
      emptyMessage: l10n.tacticsEmptyMessage,
      doneMessage: l10n.tacticsDoneMessage,
      focus: focus,
      onExitFocus: () => focusMode.set(false),
    );
    if (focus) return Scaffold(body: view);
    return AppScaffold(
      title: widget.choice ? l10n.choiceTacticsTitle : l10n.tacticsTitle,
      actions: [
        Semantics(
          identifier: TacticsPuzzlesIds.focus,
          child: IconButton(
            tooltip: l10n.puzzleFocus,
            onPressed: () => focusMode.set(true),
            icon: const Icon(CupertinoIcons.arrow_up_left_arrow_down_right),
          ),
        ),
      ],
      body: view,
    );
  }
}
