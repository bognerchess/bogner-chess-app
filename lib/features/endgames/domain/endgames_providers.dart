// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/endgames_api.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:bogner_chess/features/library/domain/owner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/endgames_api.dart'
    show EndgameGame, EndgameSourceSummary, EndgameTopic, EndgameValue;

/// The endgames of one scope, counted on the server. Loaded when first
/// watched and again whenever the app comes back to the foreground, since a
/// finished analysis adds to it.
final endgamesProvider = FutureProvider.autoDispose
    .family<EndgameSourceSummary, GameScope>((ref, scope) {
      ref.watch(currentOwnerProvider);
      final lifecycle = AppForeground(onResume: ref.invalidateSelf);
      ref.onDispose(lifecycle.dispose);
      return ref.watch(endgamesApiProvider).myEndgames(scope);
    }, retry: (_, _) => null);
