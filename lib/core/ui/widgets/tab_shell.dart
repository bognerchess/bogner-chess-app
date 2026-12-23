// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The five-tab frame of the app: Overview, Games, New game, Learn, Settings. Each tab keeps
/// its own navigation stack; tapping the active tab pops it to its root.
/// For players with a teacher or a student the fifth tab is Coach (a sixth
/// branch) and Settings opens from the Overview's top bar.
///
/// The bar is the iOS tab bar: translucent over the content, thin icons, the
/// active tab in the accent colour, no pill behind it.
/// Whether a screen asks for the whole display (a focus mode): the tab bar
/// steps aside while it is true.
final tabBarHiddenProvider = NotifierProvider<TabBarHidden, bool>(
  TabBarHidden.new,
);

class TabBarHidden extends Notifier<bool> {
  @override
  bool build() => false;

  /// Called a moment after a screen changes or closes, when the app may be
  /// gone already.
  void set(bool hidden) {
    if (ref.mounted) state = hidden;
  }
}

class TabShell extends ConsumerWidget {
  const TabShell({
    super.key,
    required this.navigationShell,
    this.banner,
    this.newGameBadge,
    this.coachBadge,
  });

  final StatefulNavigationShell navigationShell;

  /// A strip between the tab's content and the navigation bar, on every tab:
  /// the submit queue's status. It takes no room while it has nothing to say.
  final Widget? banner;

  /// The count on the New game tab (what waits in Play there); none at 0.
  final ProviderListenable<int>? newGameBadge;

  /// The count on the Coach tab; none at 0.
  final ProviderListenable<int>? coachBadge;

  /// Branch indices, in the order of the destinations below and of the
  /// branches in `router.dart`.
  static const int overviewTab = 0;
  static const int gamesTab = 1;
  static const int newGameTab = 2;
  static const int learnTab = 3;
  static const int settingsTab = 4;
  static const int coachTab = 5;

  /// The bar's fifth place.
  static const int _lastItem = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final hidden = ref.watch(tabBarHiddenProvider);
    final badge = newGameBadge;
    final newGameCount = badge == null ? 0 : ref.watch(badge);
    Widget withCount(Widget icon) => newGameCount == 0
        ? icon
        : Badge.count(count: newGameCount, child: icon);
    final coachCount = switch (coachBadge) {
      final listenable? => ref.watch(listenable),
      null => 0,
    };
    Widget withCoachCount(Widget icon) =>
        coachCount == 0 ? icon : Badge.count(count: coachCount, child: icon);
    final branch = navigationShell.currentIndex;
    // Coach is the fifth item; Settings has no item of its own (the gear in
    // the Overview opens it), so the Overview stays marked there.
    final currentItem = switch (branch) {
      coachTab => _lastItem,
      settingsTab => overviewTab,
      _ => branch,
    };
    return Scaffold(
      body: banner == null
          ? navigationShell
          : Column(
              children: [
                Expanded(child: navigationShell),
                banner!,
              ],
            ),
      // Like UIKit's tab bar, the labels keep their size at large text: the
      // bar has a fixed height. (VoiceOver still reads them.)
      bottomNavigationBar: hidden
          ? null
          : MediaQuery.withNoTextScaling(
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: CupertinoTabBar(
                    currentIndex: currentItem,
                    backgroundColor: scheme.surfaceContainerLow.withValues(
                      alpha: 0.92,
                    ),
                    activeColor: scheme.primary,
                    inactiveColor: scheme.outline,
                    iconSize: 26,
                    border: Border(
                      top: BorderSide(
                        color: scheme.outlineVariant.withValues(alpha: 0.5),
                        width: 0.5,
                      ),
                    ),
                    onTap: (index) {
                      unawaited(HapticFeedback.selectionClick());
                      final target = index == _lastItem ? coachTab : index;
                      navigationShell.goBranch(
                        target,
                        initialLocation: target == branch,
                      );
                    },
                    items: [
                      BottomNavigationBarItem(
                        icon: const Icon(CupertinoIcons.chart_bar),
                        activeIcon: const Icon(CupertinoIcons.chart_bar_fill),
                        label: l10n.tabOverview,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(CupertinoIcons.square_stack_3d_up),
                        activeIcon: const Icon(
                          CupertinoIcons.square_stack_3d_up_fill,
                        ),
                        label: l10n.tabGames,
                      ),
                      BottomNavigationBarItem(
                        icon: withCount(const Icon(CupertinoIcons.plus_circle)),
                        activeIcon: withCount(
                          const Icon(CupertinoIcons.plus_circle_fill),
                        ),
                        label: l10n.tabNewGame,
                      ),
                      BottomNavigationBarItem(
                        icon: const Icon(CupertinoIcons.book),
                        activeIcon: const Icon(CupertinoIcons.book_fill),
                        label: l10n.tabLearn,
                      ),
                      BottomNavigationBarItem(
                        icon: withCoachCount(
                          const Icon(CupertinoIcons.person_2),
                        ),
                        activeIcon: withCoachCount(
                          const Icon(CupertinoIcons.person_2_fill),
                        ),
                        label: l10n.tabCoach,
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
