// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/push/push_hooks.dart';
import 'package:bogner_chess/features/prep/domain/opponent_import.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The user's preps, the next games first; with the archived ones when the
/// argument is true. Loads again on a teaching push (a shared prep).
final gamePrepsProvider = FutureProvider.autoDispose
    .family<List<GamePrep>, bool>((ref, includeArchived) {
      ref
        ..watch(authStateProvider)
        ..watch(teachingPushTickProvider);
      return ref
          .read(gamePrepApiProvider)
          .list(includeArchived: includeArchived);
    });

/// One prep with its drill progress; null when it is gone.
final gamePrepProvider = FutureProvider.autoDispose.family<GamePrep?, String>((
  ref,
  id,
) {
  ref.watch(authStateProvider);
  return ref.read(gamePrepApiProvider).get(id);
});

/// The user's opponent records.
final opponentsProvider = FutureProvider.autoDispose<List<Opponent>>((ref) {
  ref.watch(authStateProvider);
  return ref.read(gamePrepApiProvider).opponents();
});

/// How many games of an opponent are imported.
final opponentGamesProvider = FutureProvider.autoDispose
    .family<OpponentGameCounts?, String>((ref, opponentId) {
      ref.watch(authStateProvider);
      return ref.read(gamePrepApiProvider).opponentGames(opponentId);
    });

/// The opening tree of an opponent with one colour (their side).
final opponentTreeProvider = FutureProvider.autoDispose
    .family<OpponentTree?, ({String opponentId, PlayerColor color})>((
      ref,
      key,
    ) {
      ref.watch(authStateProvider);
      return ref
          .read(gamePrepApiProvider)
          .opponentTree(key.opponentId, key.color);
    });

final prepControllerProvider = Provider<PrepController>(PrepController.new);

/// Changes to preps and opponents; refreshes what shows them.
class PrepController {
  PrepController(this._ref);

  final Ref _ref;

  /// Stores [draft]. Throws [PrepPgnInvalid] or an `ApiError`.
  Future<GamePrep> save(GamePrepDraft draft) async {
    final prep = await _ref.read(gamePrepApiProvider).save(draft);
    _ref
      ..invalidate(gamePrepsProvider)
      ..invalidate(gamePrepProvider(prep.id));
    return prep;
  }

  /// Asks the AI coach for a prep against [opponentId]. Throws an `ApiError`;
  /// see `GamePrepApi.requestAi` for the refusals.
  Future<GamePrep> requestAi({
    required String opponentId,
    required PlayerColor color,
    String? title,
    GameDate? gameDate,
    String? language,
  }) async {
    final prep = await _ref
        .read(gamePrepApiProvider)
        .requestAi(
          opponentId: opponentId,
          color: color,
          title: title,
          gameDate: gameDate,
          language: language,
        );
    _ref.invalidate(gamePrepsProvider);
    return prep;
  }

  /// Asks the AI coach to add to prep [id]. Throws an `ApiError`; see
  /// `GamePrepApi.requestAiUpdate` for the refusals.
  Future<GamePrep> requestAiUpdate(String id, {String? language}) async {
    final prep = await _ref
        .read(gamePrepApiProvider)
        .requestAiUpdate(id, language: language);
    _ref
      ..invalidate(gamePrepsProvider)
      ..invalidate(gamePrepProvider(id));
    return prep;
  }

  Future<void> archive(String id, {required bool archived}) async {
    await _ref.read(gamePrepApiProvider).archive(id, archived: archived);
    _ref
      ..invalidate(gamePrepsProvider)
      ..invalidate(gamePrepProvider(id));
  }

  Future<void> delete(String id) async {
    await _ref.read(gamePrepApiProvider).delete(id);
    _ref.invalidate(gamePrepsProvider);
  }

  /// A new opponent record.
  Future<Opponent> createOpponent({
    required String firstName,
    required String lastName,
    FidePlayer? fide,
  }) async {
    final opponent = await _ref
        .read(gamePrepApiProvider)
        .createOpponent(
          firstName: firstName,
          lastName: lastName,
          fideId: fide?.fideId,
          title: fide?.title,
          federation: fide?.federation,
          standardRating: fide?.standardRating,
          rapidRating: fide?.rapidRating,
          blitzRating: fide?.blitzRating,
        );
    _ref.invalidate(opponentsProvider);
    return opponent;
  }

  /// Imports [games] in batches the server accepts and returns the counts
  /// after the last one.
  Future<OpponentGameCounts> importGames(
    String opponentId,
    List<OpponentGameDraft> games,
  ) async {
    final api = _ref.read(gamePrepApiProvider);
    var added = 0;
    OpponentGameCounts? counts;
    for (var start = 0; start < games.length; start += importBatchSize) {
      final batch = games.sublist(
        start,
        (start + importBatchSize).clamp(0, games.length),
      );
      counts = await api.importOpponentGames(opponentId, batch);
      added += counts.added;
    }
    _ref
      ..invalidate(opponentGamesProvider(opponentId))
      ..invalidate(opponentTreeProvider);
    final last = counts ?? await api.opponentGames(opponentId);
    return OpponentGameCounts(
      opponentId: opponentId,
      white: last?.white ?? 0,
      black: last?.black ?? 0,
      lastPlayedOn: last?.lastPlayedOn,
      added: added,
    );
  }
}
