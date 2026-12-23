// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/teaching_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/review_repository.dart';
import 'api_review_repository.dart' show AnalysisNotAvailable;

/// A student's shared game for their teacher: the coach's analysis and the
/// header, straight from the server. Nothing is cached on this device and
/// nothing is rated, because the game is not the user's.
class TeacherReviewRepository {
  const TeacherReviewRepository(this._api);

  final TeachingApi _api;

  /// Throws [AnalysisNotAvailable] when the game has no coach analysis or is
  /// not shared (any more), or an `ApiError`.
  Future<ReviewData> load(String linkId, String gameId) async {
    final (analysis, game) = await (
      _api.studentGameAnalysis(linkId, gameId),
      _api.studentGame(linkId, gameId),
    ).wait;
    if (analysis == null) throw const AnalysisNotAvailable();
    return ReviewData(
      result: analysis.parsed,
      header: GameHeaderInfo(
        white: game?.whiteName,
        black: game?.blackName,
        result: game?.result.pgn,
        date: game?.playedDate?.toLocalDateTime(),
      ),
    );
  }
}

final teacherReviewRepositoryProvider = Provider<TeacherReviewRepository>(
  (ref) => TeacherReviewRepository(ref.watch(teachingApiProvider)),
);
