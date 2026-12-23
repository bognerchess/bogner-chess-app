// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/coach_chat_api.dart';
import 'package:bogner_chess/core/coach_usage/coach_usage_provider.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/features/analysis_status/domain/mobile_config_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which thread: one move of one game.
/// What a chat is about: a move of an analysed game or of an opening line.
sealed class CoachChatKey {
  const CoachChatKey();

  /// The ply of the move on the board, 1-based.
  int get ply;
}

/// A move of an analysed game.
@immutable
final class GameMoveChat extends CoachChatKey {
  const GameMoveChat({required this.gameId, required this.ply});

  final String gameId;
  @override
  final int ply;

  @override
  bool operator ==(Object other) =>
      other is GameMoveChat && other.gameId == gameId && other.ply == ply;

  @override
  int get hashCode => Object.hash(gameId, ply);
}

/// The last of [moves] (SAN from the start) of [white]'s opening line.
@immutable
final class OpeningMoveChat extends CoachChatKey {
  const OpeningMoveChat({required this.white, required this.moves});

  final bool white;
  final List<String> moves;

  @override
  int get ply => moves.length;

  @override
  bool operator ==(Object other) =>
      other is OpeningMoveChat &&
      other.white == white &&
      listEquals(other.moves, moves);

  @override
  int get hashCode => Object.hash(white, Object.hashAll(moves));
}

@immutable
class CoachChatState {
  const CoachChatState({
    this.messages = const [],
    this.loading = true,
    this.pendingQuestion,
    this.error,
  });

  /// Oldest first.
  final List<CoachChatMessage> messages;

  /// The thread is being fetched.
  final bool loading;

  /// The question on its way to the coach; shown at the end of the thread
  /// while the answer is written.
  final String? pendingQuestion;

  /// The last request that failed: loading the thread or asking.
  final ApiError? error;

  bool get sending => pendingQuestion != null;
}

final coachChatControllerProvider = NotifierProvider.autoDispose
    .family<CoachChatController, CoachChatState, CoachChatKey>(
      CoachChatController.new,
    );

class CoachChatController extends Notifier<CoachChatState> {
  CoachChatController(this.key);

  final CoachChatKey key;

  static const _log = Log('coach-chat');

  /// Longest question the server accepts.
  static const int maxQuestionLength = 500;

  /// The thread's first fetch; [explain] waits for it.
  late Future<void> _loaded;

  @override
  CoachChatState build() {
    _loaded = _load();
    return const CoachChatState();
  }

  Future<void> _load() async {
    try {
      final api = ref.read(coachChatApiProvider);
      final messages = await switch (key) {
        GameMoveChat(:final gameId, :final ply) => api.thread(gameId, ply),
        OpeningMoveChat(:final white, :final moves) => api.openingThread(
          white: white,
          moves: moves,
        ),
      };
      if (!ref.mounted) return;
      state = CoachChatState(messages: messages, loading: false);
    } on ApiError catch (error) {
      _log.warning('thread failed', error: error);
      if (!ref.mounted) return;
      state = CoachChatState(loading: false, error: error);
    }
  }

  /// The quick "explain this move": asks [question] once the thread is in,
  /// unless the thread already holds an answer (then it is just shown).
  Future<void> explain(String question, {required String languageCode}) async {
    await _loaded;
    if (!ref.mounted || state.error != null || state.messages.isNotEmpty) {
      return;
    }
    await ask(question, languageCode: languageCode);
  }

  /// Sends [question]; the answer is appended when it arrives. [languageCode]
  /// is the app's language, which the coach answers in when it can.
  Future<void> ask(String question, {required String languageCode}) async {
    final text = question.trim();
    if (text.isEmpty || state.sending) return;
    state = CoachChatState(
      messages: state.messages,
      loading: false,
      pendingQuestion: text,
    );
    try {
      final language = coachLanguageOf(
        ref.read(mobileConfigProvider).value,
        languageCode,
      );
      final api = ref.read(coachChatApiProvider);
      final answer = await switch (key) {
        GameMoveChat(:final gameId, :final ply) => api.ask(
          gameId: gameId,
          ply: ply,
          question: text,
          language: language,
        ),
        OpeningMoveChat(:final white, :final moves) => api.askOpening(
          white: white,
          moves: moves,
          question: text,
          language: language,
        ),
      };
      if (!ref.mounted) return;
      final asked = CoachChatMessage(
        id: '${answer.id}-question',
        ply: key.ply,
        role: CoachChatRole.student,
        text: text,
        created: answer.created,
      );
      state = CoachChatState(
        messages: [...state.messages, asked, answer],
        loading: false,
      );
      // The usage numbers of the game now include this answer.
      if (key case GameMoveChat(:final gameId)) {
        ref.invalidate(coachUsageProvider(gameId));
      }
    } on ApiError catch (error) {
      _log.warning('ask failed', error: error);
      if (!ref.mounted) return;
      state = CoachChatState(
        messages: state.messages,
        loading: false,
        error: error,
      );
    }
  }
}
