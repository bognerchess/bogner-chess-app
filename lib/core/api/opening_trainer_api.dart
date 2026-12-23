// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/opening_trainer.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/opening_trainer_models.dart';
import 'package:bogner_chess/core/api/models/page.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/opening_trainer_models.dart';
export 'package:bogner_chess/core/api/models/page.dart';

/// The opening lines the student learns with spaced repetition.
class OpeningTrainerApi {
  OpeningTrainerApi(this._executor);

  final ApiExecutor _executor;

  /// The page size of a line's games.
  static const int pageSize = 20;

  /// How many due moves one review asks for.
  static const int reviewSize = 50;

  static Enum$OpeningColor _color(bool white) =>
      white ? Enum$OpeningColor.WHITE : Enum$OpeningColor.BLACK;

  static TrainingEffect? _effect(Fragment$TrainingEffectFields? e) => e == null
      ? null
      : TrainingEffect(
          start: e.start,
          before: MistakeRate(games: e.beforeGames, mistakes: e.beforeMistakes),
          since: MistakeRate(games: e.sinceGames, mistakes: e.sinceMistakes),
          learned: e.learned,
          moves: e.moves,
        );

  static OpeningLineGame? _game(Fragment$LineGameFields? g) => g == null
      ? null
      : OpeningLineGame(
          gameId: g.chessGameId,
          playedAt: g.playedAt,
          opponentName: g.opponentName,
          outcome:
              GameOutcome.values.asNameMap()[g.outcome] ?? GameOutcome.ongoing,
          reached: g.reached,
          kept: g.kept,
          leftBy: LineLeaver.values.asNameMap()[g.leftBy],
          playedSan: g.playedSan,
        );

  static OpeningCard _card(Fragment$TrainerCardFields c) => OpeningCard(
    key: c.key,
    fen: c.fen,
    moveUci: c.moveUci,
    moveSan: c.moveSan,
    own: c.own,
    box: c.box,
    dueAt: c.dueAt,
    note: c.note,
    opening: c.opening,
  );

  /// The trainer's first page of one colour: counts per line and family.
  /// [language] is the one the coach's notes are written in. Throws an
  /// `ApiError`.
  Future<OpeningTrainerData> trainer({
    required bool white,
    String? language,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpeningTrainer,
      operationName: 'MyOpeningTrainer',
      variables: Variables$Query$MyOpeningTrainer(
        color: _color(white),
        language: language,
      ).toJson(),
      parse: Query$MyOpeningTrainer.fromJson,
    );
    final t = data.myOpeningTrainer;
    return OpeningTrainerData(
      white: white,
      gamesCount: t.gamesCount,
      cards: t.cards,
      newCards: t.newCards,
      due: t.due,
      nextDueAt: t.nextDueAt,
      lines: [
        for (final l in t.lines)
          TrainerLine(
            index: l.index,
            name: l.name,
            eco: l.eco,
            share: l.share,
            family: l.family,
            sans: [...l.sans],
            cards: l.cards,
            learned: l.learned,
            due: l.due,
            games: l.games,
            lastKept: l.lastKept,
          ),
      ],
      families: [
        for (final f in t.families)
          TrainerFamily(
            opening: f.opening,
            lines: [...f.lines],
            learnedLines: f.learnedLines,
            due: f.due,
            puzzleOpenings: [...f.puzzleOpenings],
            effect: _effect(f.effect),
            progress: switch (f.progress) {
              final p? => OpeningFamily(
                opening: p.opening,
                cards: p.cards,
                learned: p.learned,
                trainingStartedAt: p.trainingStartedAt,
                gamesSince: p.gamesSince,
                followedInRow: p.followedInRow,
              ),
              null => null,
            },
          ),
      ],
    );
  }

  /// Line [line] of one colour, to learn it: its moves with notes in
  /// [language], its cards and its record. Throws an `ApiError`.
  Future<OpeningLineDetail> line({
    required bool white,
    required int line,
    String? language,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpeningLine,
      operationName: 'MyOpeningLine',
      variables: Variables$Query$MyOpeningLine(
        color: _color(white),
        line: line,
        language: language,
      ).toJson(),
      parse: Query$MyOpeningLine.fromJson,
    );
    final l = data.myOpeningLine;
    return OpeningLineDetail(
      index: l.index,
      line: OpeningLine(
        name: l.name,
        eco: l.eco,
        share: l.share,
        moves: [
          for (final m in l.moves)
            OpeningLineMove(uci: m.uci, san: m.san, card: m.card, note: m.note),
        ],
      ),
      cards: [for (final c in l.cards) _card(c)],
      games: l.games,
      current: _game(l.current),
      best: _game(l.best),
      worst: _game(l.worst),
      effect: _effect(l.effect),
      chart: [for (final g in l.chart) ?_game(g)],
      nextLine: l.nextLine,
    );
  }

  /// The games along line [line], newest first, one page after [after].
  /// Throws an `ApiError`.
  Future<ResultPage<OpeningLineGame>> lineGames({
    required bool white,
    required int line,
    String? after,
    int first = pageSize,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpeningLineGames,
      operationName: 'MyOpeningLineGames',
      variables: Variables$Query$MyOpeningLineGames(
        color: _color(white),
        line: line,
        first: first,
        after: after,
      ).toJson(),
      parse: Query$MyOpeningLineGames.fromJson,
    );
    final c = data.myOpeningLineGames;
    return ResultPage(
      items: [
        for (final g in c?.nodes ?? const <Fragment$LineGameFields>[])
          ?_game(g),
      ],
      hasNextPage: c?.pageInfo.hasNextPage ?? false,
      endCursor: c?.pageInfo.endCursor,
      totalCount: c?.totalCount,
    );
  }

  /// The due moves of one colour, the longest overdue first. Throws an
  /// `ApiError`.
  Future<OpeningReview> review({
    required bool white,
    String? language,
    int first = reviewSize,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpeningReview,
      operationName: 'MyOpeningReview',
      variables: Variables$Query$MyOpeningReview(
        color: _color(white),
        language: language,
        first: first,
      ).toJson(),
      parse: Query$MyOpeningReview.fromJson,
    );
    final r = data.myOpeningReview;
    return OpeningReview(
      due: r.due,
      nextDueAt: r.nextDueAt,
      items: [
        for (final i in r.items)
          ReviewItem(
            card: _card(i.card),
            lineName: i.lineName,
            movesBefore: [
              for (final m in i.movesBefore)
                OpeningLineMove(uci: m.uci, san: m.san),
            ],
            otherMoves: [...i.otherMoves],
          ),
      ],
    );
  }

  /// Both colours' training for the overview. Throws an `ApiError`.
  Future<Map<bool, OpeningTrainingStatus>> status() async {
    final data = await _executor.query(
      document: documentNodeQueryMyOpeningTrainingStatus,
      operationName: 'MyOpeningTrainingStatus',
      parse: Query$MyOpeningTrainingStatus.fromJson,
    );
    return {
      for (final s in data.myOpeningTrainingStatus)
        s.color == 'white': OpeningTrainingStatus(
          white: s.color == 'white',
          families: s.families,
          learnedFamilies: s.learnedFamilies,
          due: s.due,
          newCards: s.newCards,
        ),
    };
  }

  /// Records how the position [key] went; returns when it is due again.
  /// Throws an `ApiError`.
  Future<DateTime?> record({
    required bool white,
    required String key,
    required OpeningCardResult result,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRecordOpeningCard,
      operationName: 'RecordOpeningCard',
      variables: Variables$Mutation$RecordOpeningCard(
        input: Input$RecordOpeningCardInput(
          color: _color(white),
          key: key,
          utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
          result: switch (result) {
            OpeningCardResult.learned ||
            OpeningCardResult.shown => Enum$ExerciseResult.REVEALED,
            OpeningCardResult.recalled => Enum$ExerciseResult.SOLVED_FIRST_TRY,
            OpeningCardResult.missed => Enum$ExerciseResult.MISSED,
          },
        ),
      ).toJson(),
      parse: Mutation$RecordOpeningCard.fromJson,
    );
    final payload = data.recordOpeningCard;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    return payload.openingCardProgress?.dueAt;
  }
}
