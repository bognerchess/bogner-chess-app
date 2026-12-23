// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The opening trainer: the student's repertoire of one colour. Lines are
/// learned with the coach (see `line_study.dart`); their moves then come back
/// here, one position at a time, with spaced repetition.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/opening_trainer_api.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/rewards/rewards_providers.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/opening_trainer_api.dart'
    show
        GameOutcome,
        LineLeaver,
        LineState,
        MistakeRate,
        OpeningCard,
        OpeningFamily,
        OpeningLine,
        OpeningLineDetail,
        OpeningLineGame,
        OpeningLineMove,
        OpeningReview,
        OpeningTrainerData,
        OpeningTrainingStatus,
        ReviewItem,
        TrainerFamily,
        TrainerLine,
        TrainingEffect;

/// Which repertoire: the colour, and the language of the coach's notes.
typedef TrainerKey = ({bool white, String language});

/// The trainer's first page of one colour: counts per line and family.
final openingTrainerProvider = FutureProvider.autoDispose
    .family<OpeningTrainerData, TrainerKey>(
      (ref, key) => ref
          .watch(openingTrainerApiProvider)
          .trainer(white: key.white, language: key.language),
      retry: (_, _) => null,
    );

/// The due moves of one colour, the longest overdue first.
final openingReviewProvider = FutureProvider.autoDispose
    .family<OpeningReview, TrainerKey>(
      (ref, key) => ref
          .watch(openingTrainerApiProvider)
          .review(white: key.white, language: key.language),
      retry: (_, _) => null,
    );

/// Both colours' opening training for the overview, by colour (true:
/// White).
final openingTrainingStatusProvider =
    FutureProvider.autoDispose<Map<bool, OpeningTrainingStatus>>(
      (ref) => ref.watch(openingTrainerApiProvider).status(),
      retry: (_, _) => null,
    );

/// One position to repeat: [card], reached through the moves [before] of
/// the line [lineName].
@immutable
class TrainerItem {
  const TrainerItem({
    required this.card,
    required this.before,
    required this.position,
    required this.move,
    this.lineName,
    this.otherMoves = const [],
    this.again = false,
  });

  final OpeningCard card;
  final String? lineName;

  /// The line's moves before the position.
  final List<OpeningLineMove> before;

  /// The position of [card], the student to move.
  final Position position;

  /// The move to play there.
  final NormalMove move;

  /// The student's moves of other lines in this position (UCI).
  final List<String> otherMoves;

  /// Missed earlier in the session and played once more; not recorded again.
  final bool again;

  /// The moves before the position, as SAN.
  List<String> get movesBefore => [for (final m in before) m.san];

  TrainerItem once() => TrainerItem(
    card: card,
    before: before,
    position: position,
    move: move,
    lineName: lineName,
    otherMoves: otherMoves,
    again: true,
  );
}

/// [item] on the board; null when its moves do not replay (never expected:
/// chess-ai builds the lines legally).
TrainerItem? itemOf(ReviewItem item) {
  try {
    Position position = Chess.initial;
    for (final m in item.movesBefore) {
      final move = Move.parse(m.uci);
      if (move == null || !position.isLegal(move)) return null;
      position = position.play(move);
    }
    final move = Move.parse(item.card.moveUci);
    if (move is! NormalMove || !position.isLegal(move)) return null;
    return TrainerItem(
      card: item.card,
      before: item.movesBefore,
      position: position,
      move: move,
      lineName: item.lineName,
      otherMoves: item.otherMoves,
    );
  } on Object {
    return null;
  }
}

/// The session's queue: the due positions as the server ordered them, the
/// longest overdue first. New moves are not here: they are learned with
/// their line first.
List<TrainerItem> queueOf(OpeningReview review) => [
  for (final i in review.items) ?itemOf(i),
];

enum TrainerStatus {
  /// Waiting for the move.
  playing,

  /// A wrong move: the right one is shown now; play it.
  wrong,

  /// The student's move of another of their lines in this position: not
  /// wrong, but this line's move is asked for; try again.
  otherLine,

  /// Played: on to the next one.
  done,
}

@immutable
class OpeningTrainerState {
  const OpeningTrainerState({
    this.items = const [],
    this.index = 0,
    this.status = TrainerStatus.playing,
    this.position,
    this.lastMove,
    this.missed = false,
    this.recalled = 0,
    this.nextDueAt,
  });

  final List<TrainerItem> items;
  final int index;
  final TrainerStatus status;
  final Position? position;
  final NormalMove? lastMove;

  /// The current position was missed (or shown) in this try.
  final bool missed;

  /// Moves played from memory at the first try, this session.
  final int recalled;

  /// The earliest time a position of this session is due again.
  final DateTime? nextDueAt;

  TrainerItem? get item => index < items.length ? items[index] : null;

  bool get finished => index >= items.length;

  /// The move is shown: after a wrong move.
  bool get showsMove => item != null && status == TrainerStatus.wrong;
}

/// The session of one repertoire.
final openingTrainerSessionProvider = NotifierProvider.autoDispose
    .family<OpeningTrainerSession, OpeningTrainerState, TrainerKey>(
      OpeningTrainerSession.new,
    );

class OpeningTrainerSession extends Notifier<OpeningTrainerState> {
  OpeningTrainerSession(this.key);

  final TrainerKey key;

  /// How long a played move stays on the board before the next position.
  static const Duration advanceAfter = Duration(milliseconds: 1000);

  Timer? _advance;

  static const _log = Log('opening-trainer');

  @override
  OpeningTrainerState build() {
    ref.onDispose(() => _advance?.cancel());
    final review = ref.watch(openingReviewProvider(key)).value;
    if (review == null) return const OpeningTrainerState();
    final items = queueOf(review);
    return OpeningTrainerState(
      items: items,
      position: items.isEmpty ? null : items.first.position,
    );
  }

  /// The student's [move] in the current position.
  void play(NormalMove move) {
    final item = state.item;
    if (item == null || state.status == TrainerStatus.done) return;
    final position = item.position;
    final normal = position.normalizeMove(move) as NormalMove;
    if (normal != position.normalizeMove(item.move) &&
        _isOtherLine(item, normal)) {
      state = _with(status: TrainerStatus.otherLine);
      return;
    }
    if (normal != position.normalizeMove(item.move)) {
      if (!state.missed && !item.again) _record(item, OpeningCardResult.missed);
      state = _with(status: TrainerStatus.wrong, missed: true);
      return;
    }
    final result = item.again || state.missed
        ? null
        : OpeningCardResult.recalled;
    if (result != null) _record(item, result);
    // Missed in this session: once more at the end.
    final items = state.missed && !item.again
        ? [...state.items, item.once()]
        : state.items;
    state = OpeningTrainerState(
      items: items,
      index: state.index,
      status: TrainerStatus.done,
      position: position.play(normal),
      lastMove: normal,
      missed: state.missed,
      recalled: state.recalled + (result == OpeningCardResult.recalled ? 1 : 0),
      nextDueAt: state.nextDueAt,
    );
    // On to the next position by itself once the move was seen.
    final index = state.index;
    _advance?.cancel();
    _advance = Timer(advanceAfter, () {
      if (ref.mounted &&
          state.index == index &&
          state.status == TrainerStatus.done) {
        next();
      }
    });
  }

  /// Shows the move without a try: the position starts again.
  void show() {
    final item = state.item;
    if (item == null || state.status != TrainerStatus.playing) {
      return;
    }
    if (!item.again) _record(item, OpeningCardResult.shown);
    state = _with(status: TrainerStatus.wrong, missed: true);
  }

  void next() {
    _advance?.cancel();
    final index = state.index + 1;
    state = OpeningTrainerState(
      items: state.items,
      index: index,
      position: index < state.items.length ? state.items[index].position : null,
      recalled: state.recalled,
      nextDueAt: state.nextDueAt,
    );
  }

  /// [move] is the student's own move of another card in the same position:
  /// another opening of theirs, not a mistake.
  bool _isOtherLine(TrainerItem item, NormalMove move) {
    final position = item.position;
    for (final uci in item.otherMoves) {
      final other = Move.parse(uci);
      if (other is NormalMove && position.normalizeMove(other) == move) {
        return true;
      }
    }
    return false;
  }

  OpeningTrainerState _with({required TrainerStatus status, bool? missed}) =>
      OpeningTrainerState(
        items: state.items,
        index: state.index,
        status: status,
        position: state.item?.position,
        missed: missed ?? state.missed,
        recalled: state.recalled,
        nextDueAt: state.nextDueAt,
      );

  /// Tells the server how the position went. A failure only means it comes
  /// back as it was; it never stops the session.
  void _record(TrainerItem item, OpeningCardResult result) {
    unawaited(() async {
      try {
        final dueAt = await ref
            .read(openingTrainerApiProvider)
            .record(white: key.white, key: item.card.key, result: result);
        if (!ref.mounted) return;
        ref
          ..invalidate(rewardsProvider)
          ..invalidate(dailyQuestsProvider)
          ..invalidate(openingTrainingStatusProvider);
        final earliest = state.nextDueAt;
        if (dueAt != null && (earliest == null || dueAt.isBefore(earliest))) {
          state = OpeningTrainerState(
            items: state.items,
            index: state.index,
            status: state.status,
            position: state.position,
            lastMove: state.lastMove,
            missed: state.missed,
            recalled: state.recalled,
            nextDueAt: dueAt,
          );
        }
      } on ApiError catch (error) {
        _log.warning('recording a result failed', error: error);
      }
    }());
  }
}
