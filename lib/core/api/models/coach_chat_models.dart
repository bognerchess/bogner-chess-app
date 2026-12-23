// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/analysis/eval_score.dart';
import 'package:bogner_chess/core/game/game_date.dart';
import 'package:flutter/foundation.dart';

/// Who wrote a chat message.
enum CoachChatRole { student, coach }

/// One message of the chat with the coach about one move of a game.
@immutable
class CoachChatMessage {
  const CoachChatMessage({
    required this.id,
    required this.ply,
    required this.role,
    required this.text,
    required this.created,
    this.facts,
  });

  final String id;
  final int ply;
  final CoachChatRole role;
  final String text;
  final DateTime created;

  /// What a coach answer may refer to; null for a question, and for an answer
  /// whose facts could not be read.
  final CoachChatFacts? facts;

  bool get fromCoach => role == CoachChatRole.coach;
}

/// The positions and lines behind one coach answer, as chess-ai sent them:
/// enough to put any move the answer names on the board.
@immutable
class CoachChatFacts {
  const CoachChatFacts({
    required this.fenBefore,
    required this.fenAfter,
    required this.playedSan,
    required this.movesMentioned,
    required this.lines,
  });

  final String fenBefore;
  final String fenAfter;
  final String playedSan;
  final List<String> movesMentioned;
  final List<CoachChatLine> lines;
}

@immutable
class CoachChatLine {
  const CoachChatLine({
    required this.id,
    required this.startFen,
    required this.movesUci,
    this.eval,
  });

  final String id;
  final String startFen;
  final List<String> movesUci;

  /// The engine's eval of the line, White's point of view; null in answers
  /// from before it was sent.
  final EvalScore? eval;
}

/// One chat with the coach: the questions and answers about one move.
@immutable
class CoachConversation {
  const CoachConversation({
    required this.gameId,
    required this.ply,
    required this.moveNumber,
    required this.white,
    required this.question,
    required this.messages,
    required this.lastMessageAt,
    this.answer,
    this.opponentName,
    this.playedDate,
  });

  final String gameId;
  final int ply;
  final int moveNumber;

  /// White played the move.
  final bool white;

  /// The latest question.
  final String question;

  /// The coach's latest answer; null while there is none.
  final String? answer;
  final int messages;
  final DateTime lastMessageAt;
  final String? opponentName;
  final GameDate? playedDate;
}
