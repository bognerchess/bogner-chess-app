// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// From a move a chat answer names to the position the board shows for it.
library;

import 'package:bogner_chess/core/api/models/coach_chat_models.dart';
import 'package:dartchess/dartchess.dart';

import 'mention_resolver.dart';
import 'mentioned_moves.dart';

/// The target of every move of the answer's `moves_mentioned` that can be
/// found: the played move, else the first line that contains it, after that
/// move. Lines are replayed with dartchess; anything illegal ends a line. A
/// move that is found nowhere stays plain text.
Map<String, PositionTarget> chatMoveTargets(
  CoachChatFacts facts, {
  String text = '',
}) {
  final targets = <String, PositionTarget>{};
  final before = _position(facts.fenBefore);
  final after = _position(facts.fenAfter);
  final played = before?.parseSan(facts.playedSan);
  if (after != null && facts.movesMentioned.contains(facts.playedSan)) {
    targets[facts.playedSan] = PositionTarget(after, lastMove: played);
  }
  final replayed = [for (final line in facts.lines) _replay(line) ?? const []];
  final hits = resolveMentions(
    text: text,
    mentioned: [
      for (final san in facts.movesMentioned)
        if (sanCore(san) != sanCore(facts.playedSan)) san,
    ],
    lines: [
      for (final line in replayed) [for (final step in line) step.san],
    ],
  );
  for (final MapEntry(key: san, value: hit) in hits.entries) {
    final step = replayed[hit.line][hit.index - 1];
    targets[san] = PositionTarget(
      step.position,
      lastMove: step.move,
      eval: facts.lines[hit.line].eval,
    );
  }
  return targets;
}

typedef _Step = ({String san, Move move, Position position});

List<_Step>? _replay(CoachChatLine line) {
  var position = _position(line.startFen);
  if (position == null) return null;
  final steps = <_Step>[];
  for (final uci in line.movesUci) {
    final move = Move.parse(uci);
    if (move == null || !position!.isLegal(move)) break;
    final (next, san) = position.makeSan(move);
    steps.add((san: san, move: move, position: next));
    position = next;
  }
  return steps;
}

Position? _position(String fen) {
  try {
    return Chess.fromSetup(Setup.parseFen(fen));
  } on FenException {
    return null;
  } on PositionSetupException {
    return null;
  }
}
