// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:convert';

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/training_plan.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/training_plan_models.dart';
import 'package:bogner_chess/core/game/game_scope.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/training_plan_models.dart';

/// The coach's training plan per scope of the user's analysed games.
class TrainingPlanApi {
  TrainingPlanApi(this._executor);

  final ApiExecutor _executor;

  /// The newest plan for [scope]; null before the first. Throws an `ApiError`.
  Future<TrainingPlan?> plan(GameScope scope) async {
    final data = await _executor.query(
      document: documentNodeQueryMyTrainingPlan,
      operationName: 'MyTrainingPlan',
      variables: Variables$Query$MyTrainingPlan(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
      ).toJson(),
      parse: Query$MyTrainingPlan.fromJson,
    );
    final plan = data.myTrainingPlan;
    return plan == null ? null : _plan(plan);
  }

  /// Asks the coach for a new plan for [scope]; the model call takes a few
  /// seconds. Throws an `ApiError`; a refusal (rate limit, consent, unverified
  /// email) is an `ApiRejected` with its typename.
  Future<TrainingPlan> request(
    GameScope scope, {
    required String language,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRequestTrainingPlan,
      operationName: 'RequestTrainingPlan',
      variables: Variables$Mutation$RequestTrainingPlan(
        input: Input$RequestTrainingPlanInput(
          source: mistakeGameSourceOf(scope),
          account: scope.account,
          language: language,
        ),
      ).toJson(),
      parse: Mutation$RequestTrainingPlan.fromJson,
      timeout: const Duration(seconds: 90),
    );
    final payload = data.requestTrainingPlan;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      throw error.toRejected();
    }
    final plan = payload.coachTrainingPlan;
    if (plan == null) {
      throw emptyPayload('RequestTrainingPlan');
    }
    return _plan(plan);
  }

  static TrainingPlan _plan(Fragment$CoachTrainingPlanFields plan) =>
      TrainingPlan(
        id: plan.id,
        gamesAnalysed: plan.gamesAnalysed,
        headline: plan.headline,
        summary: plan.summary,
        focus: focusFromJson(plan.focusJson),
        nextStep: plan.nextStep,
        created: plan.created,
      );

  /// Tolerant: an entry that does not read is left out.
  static List<TrainingFocus> focusFromJson(String json) {
    try {
      final root = jsonDecode(json);
      if (root is! List) return const [];
      return [
        for (final item in root)
          if (item case {
            'title': final String title,
            'text': final String text,
            'kind': final String kind,
            'ref': final String ref,
            'training': final String training,
          })
            TrainingFocus(
              title: title,
              text: text,
              kind: TrainingFocusKind.values.firstWhere(
                (k) => k.name == kind,
                orElse: () => TrainingFocusKind.unknown,
              ),
              ref: ref,
              training: _training[training] ?? TrainingKind.unknown,
            ),
      ];
    } on FormatException {
      return const [];
    }
  }

  static const _training = {
    'tactics': TrainingKind.tactics,
    'calculation': TrainingKind.calculation,
    'blunder_check': TrainingKind.blunderCheck,
    'opening_study': TrainingKind.openingStudy,
    'endgame_practice': TrainingKind.endgamePractice,
    'slow_games': TrainingKind.slowGames,
    'game_review': TrainingKind.gameReview,
    'time_management': TrainingKind.timeManagement,
  };
}
