// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/coach_usage.graphql.dart';
import 'package:bogner_chess/core/api/models/coach_usage_models.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/coach_usage_models.dart';

/// Tokens and cost of the coach per game. The server decides who may see it.
class CoachUsageApi {
  CoachUsageApi(this._executor);

  final ApiExecutor _executor;

  /// Null when the caller may not see usage. Throws an `ApiError`.
  Future<CoachUsage?> usage(String gameId) async {
    final data = await _executor.query(
      document: documentNodeQueryCoachUsage,
      operationName: 'CoachUsage',
      variables: Variables$Query$CoachUsage(chessGameId: gameId).toJson(),
      parse: Query$CoachUsage.fromJson,
    );
    final usage = data.coachUsage;
    if (usage == null) return null;
    CoachUsagePart? part(
      int tokensIn,
      int tokensOut,
      double? cost,
      String? model,
    ) => CoachUsagePart(
      tokensIn: tokensIn,
      tokensOut: tokensOut,
      costUsd: cost,
      modelId: model,
    );
    return CoachUsage(
      analysis: switch (usage.analysis) {
        null => null,
        final a => part(a.tokensIn, a.tokensOut, a.costUsd, a.modelId),
      },
      chat: switch (usage.chat) {
        null => null,
        final c => part(c.tokensIn, c.tokensOut, c.costUsd, c.modelId),
      },
      chatAnswers: usage.chatAnswers,
    );
  }
}
