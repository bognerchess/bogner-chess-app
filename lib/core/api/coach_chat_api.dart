// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:convert';

import 'package:bogner_chess/core/analysis/eval_score.dart';
import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/coach_chat.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/coach_chat_models.dart';
import 'package:bogner_chess/core/api/scalars.dart';
import 'package:bogner_chess/core/game/game_scope.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/coach_chat_models.dart';

/// The chat with the coach about one move of an analysed game.
class CoachChatApi {
  CoachChatApi(this._executor);

  final ApiExecutor _executor;

  /// The thread about [ply] of [gameId], oldest first. Throws an `ApiError`.
  Future<List<CoachChatMessage>> thread(String gameId, int ply) async {
    final data = await _executor.query(
      document: documentNodeQueryCoachChat,
      operationName: 'CoachChat',
      variables: Variables$Query$CoachChat(
        chessGameId: gameId,
        ply: ply,
      ).toJson(),
      parse: Query$CoachChat.fromJson,
    );
    return [for (final message in data.coachChat) _message(message)];
  }

  /// The user's chats about games of [scope], one per move, the most
  /// recently active first. Throws an `ApiError`.
  Future<List<CoachConversation>> conversations(GameScope scope) async {
    final data = await _executor.query(
      document: documentNodeQueryMyCoachConversations,
      operationName: 'MyCoachConversations',
      variables: Variables$Query$MyCoachConversations(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
      ).toJson(),
      parse: Query$MyCoachConversations.fromJson,
    );
    return [
      for (final c in data.myCoachConversations)
        CoachConversation(
          gameId: c.chessGameId,
          ply: c.ply,
          moveNumber: c.moveNumber,
          white: c.color == 'white',
          question: c.question,
          answer: c.answer,
          messages: c.messages,
          lastMessageAt: c.lastMessageAt,
          opponentName: c.opponentName,
          playedDate: localDateFromJson(c.playedDate),
        ),
    ];
  }

  /// Asks [question] about [ply] and returns the coach's answer. The model
  /// call takes a few seconds. Throws an `ApiError`; a refusal (rate limit,
  /// consent, unverified email) is an `ApiRejected` with its typename.
  Future<CoachChatMessage> ask({
    required String gameId,
    required int ply,
    required String question,
    required String language,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationAskCoach,
      operationName: 'AskCoach',
      variables: Variables$Mutation$AskCoach(
        input: Input$AskCoachInput(
          chessGameId: gameId,
          ply: ply,
          question: question,
          language: language,
        ),
      ).toJson(),
      parse: Mutation$AskCoach.fromJson,
      timeout: const Duration(seconds: 90),
    );
    final payload = data.askCoach;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      throw error.toRejected();
    }
    final message = payload.coachChatMessage;
    if (message == null) {
      throw emptyPayload('AskCoach');
    }
    return _message(message);
  }

  /// The thread about the last of [moves] (SAN from the start) of
  /// [white]'s opening line, oldest first. Throws an `ApiError`.
  Future<List<CoachChatMessage>> openingThread({
    required bool white,
    required List<String> moves,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryOpeningCoachChat,
      operationName: 'OpeningCoachChat',
      variables: Variables$Query$OpeningCoachChat(
        color: white ? Enum$OpeningColor.WHITE : Enum$OpeningColor.BLACK,
        moves: moves,
      ).toJson(),
      parse: Query$OpeningCoachChat.fromJson,
    );
    return [
      for (final message in data.openingCoachChat)
        _openingMessage(message, moves.length),
    ];
  }

  /// Asks [question] about the last of [moves] of [white]'s opening line;
  /// the coach runs the engine on the position and on the moves the question
  /// names. Throws an `ApiError`, a refusal as an `ApiRejected`.
  Future<CoachChatMessage> askOpening({
    required bool white,
    required List<String> moves,
    required String question,
    required String language,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationAskOpeningCoach,
      operationName: 'AskOpeningCoach',
      variables: Variables$Mutation$AskOpeningCoach(
        input: Input$AskOpeningCoachInput(
          color: white ? Enum$OpeningColor.WHITE : Enum$OpeningColor.BLACK,
          moves: moves,
          question: question,
          language: language,
        ),
      ).toJson(),
      parse: Mutation$AskOpeningCoach.fromJson,
      timeout: const Duration(seconds: 90),
    );
    final payload = data.askOpeningCoach;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      throw error.toRejected();
    }
    final message = payload.openingCoachMessage;
    if (message == null) {
      throw emptyPayload('AskOpeningCoach');
    }
    return _openingMessage(message, moves.length);
  }

  static CoachChatMessage _openingMessage(
    Fragment$OpeningCoachMessageFields message,
    int ply,
  ) => CoachChatMessage(
    id: message.id,
    ply: ply,
    role: message.role == 'coach' ? CoachChatRole.coach : CoachChatRole.student,
    text: message.text,
    created: message.created,
    facts: _facts(message.linesJson),
  );

  static CoachChatMessage _message(Fragment$CoachChatMessageFields message) =>
      CoachChatMessage(
        id: message.id,
        ply: message.ply,
        role: message.role == 'coach'
            ? CoachChatRole.coach
            : CoachChatRole.student,
        text: message.text,
        created: message.created,
        facts: _facts(message.linesJson),
      );

  /// `{"cp": 35}` or `{"mate": -3}`; null for anything else.
  static EvalScore? _eval(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final cp = json['cp'];
    final mate = json['mate'];
    if (cp is int && mate == null) return EvalScore.cp(cp);
    if (mate is int && cp == null && mate != 0) return EvalScore.mate(mate);
    return null;
  }

  /// Tolerant: anything that does not read leaves the answer without facts,
  /// and its moves plain text.
  static CoachChatFacts? _facts(String? json) {
    if (json == null) return null;
    try {
      final root = jsonDecode(json);
      if (root is! Map<String, dynamic>) return null;
      final lines = <CoachChatLine>[];
      for (final line in root['lines'] as List? ?? const []) {
        if (line is! Map<String, dynamic>) continue;
        final id = line['id'];
        final start = line['start_fen'];
        if (id is! String || start is! String) continue;
        lines.add(
          CoachChatLine(
            id: id,
            startFen: start,
            movesUci: [
              for (final move in line['moves'] as List? ?? const [])
                if (move is Map<String, dynamic> && move['uci'] is String)
                  move['uci'] as String,
            ],
            eval: _eval(line['eval']),
          ),
        );
      }
      final before = root['fen_before'];
      final after = root['fen_after'];
      final played = root['played_san'];
      if (before is! String || after is! String || played is! String) {
        return null;
      }
      return CoachChatFacts(
        fenBefore: before,
        fenAfter: after,
        playedSan: played,
        movesMentioned: [
          for (final san in root['moves_mentioned'] as List? ?? const [])
            if (san is String) san,
        ],
        lines: lines,
      );
    } on FormatException {
      return null;
    }
  }
}
