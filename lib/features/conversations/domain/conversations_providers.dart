// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/coach_chat_api.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/features/library/domain/owner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/coach_chat_api.dart'
    show CoachConversation;

/// The signed-in user's chats with the coach about games of the account
/// picked in the menu, the most recently active first. Loaded when first
/// watched and again when the app comes back.
final coachConversationsProvider =
    FutureProvider.autoDispose<List<CoachConversation>>((ref) {
      ref.watch(currentOwnerProvider);
      final scope = ref.watch(gameAccountsProvider.select((a) => a.scope));
      final lifecycle = AppForeground(onResume: ref.invalidateSelf);
      ref.onDispose(lifecycle.dispose);
      return ref.watch(coachChatApiProvider).conversations(scope);
    }, retry: (_, _) => null);
