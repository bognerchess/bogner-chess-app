// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/push/push_platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tells the native push handler which contact game is on screen (null:
/// none), so that a notification about it is not shown as a banner over it
/// while the app is in the foreground. Method `setVisibleContactGame` of the
/// push channel, next to `setVisibleGame` for the review. Tests override it.
final visibleContactGameReporterProvider =
    Provider<Future<void> Function(String? gameId)>(
      (ref) =>
          (gameId) =>
              const MethodChannel(ChannelPushPlatform.methodChannelName)
                  .invokeMethod<void>('setVisibleContactGame', gameId),
    );

/// The contact games whose screens are open, the top one last.
final visibleContactGamesProvider = Provider<VisibleContactGames>(
  (ref) => VisibleContactGames(ref.watch(visibleContactGameReporterProvider)),
);

/// Screens come and go in no fixed order (a push opens a game while another
/// one, or the same one, is still being taken down), so the open ones are
/// kept as a list and the last one is what is reported.
class VisibleContactGames {
  VisibleContactGames(this._report);

  final Future<void> Function(String? gameId) _report;
  final List<String> _open = [];
  String? _reported;

  /// The screen of [gameId] came on.
  void show(String gameId) {
    _open.add(gameId);
    _sync();
  }

  /// One screen of [gameId] went away.
  void hide(String gameId) {
    final index = _open.lastIndexOf(gameId);
    if (index >= 0) _open.removeAt(index);
    _sync();
  }

  void _sync() {
    final top = _open.lastOrNull;
    if (top == _reported) return;
    _reported = top;
    // Without the native side (tests, another platform) banners are simply
    // not suppressed.
    unawaited(_report(top).catchError((Object _) {}));
  }
}
