// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The coach's training plan for the games the app is scoped to: loaded from
/// the server, and written anew on request.
library;

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/training_plan_api.dart';
import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/features/analysis_status/domain/mobile_config_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/training_plan_api.dart'
    show TrainingFocus, TrainingFocusKind, TrainingKind, TrainingPlan;

@immutable
class CoachPlanState {
  const CoachPlanState({
    this.plan,
    this.loading = true,
    this.writing = false,
    this.error,
  });

  /// The newest plan; null before the first.
  final TrainingPlan? plan;

  /// The plan is being fetched.
  final bool loading;

  /// The coach is writing a new plan.
  final bool writing;

  /// The last request that failed: loading or writing.
  final ApiError? error;
}

/// After this many newly analysed games the plan offers to be written anew.
const int coachPlanStaleAfter = 10;

/// Analysed games since [plan] was written, given the scope's [gamesAnalysed]
/// now; 0 without a plan.
int gamesSincePlan(TrainingPlan? plan, int? gamesAnalysed) {
  if (plan == null || gamesAnalysed == null) return 0;
  final since = gamesAnalysed - plan.gamesAnalysed;
  return since < 0 ? 0 : since;
}

final coachPlanProvider = NotifierProvider.autoDispose
    .family<CoachPlanController, CoachPlanState, GameScope>(
      CoachPlanController.new,
    );

class CoachPlanController extends Notifier<CoachPlanState> {
  CoachPlanController(this.scope);

  final GameScope scope;

  static const _log = Log('coach-plan');

  @override
  CoachPlanState build() {
    unawaited(_load());
    return const CoachPlanState();
  }

  Future<void> _load() async {
    try {
      final plan = await ref.read(trainingPlanApiProvider).plan(scope);
      if (!ref.mounted) return;
      state = CoachPlanState(plan: plan, loading: false);
    } on ApiError catch (error) {
      _log.warning('plan failed', error: error);
      if (!ref.mounted) return;
      state = CoachPlanState(loading: false, error: error);
    }
  }

  /// Asks the coach for a new plan in the app's [languageCode] when the coach
  /// writes it; the old plan stays shown until the new one is in.
  Future<void> write({required String languageCode}) async {
    if (state.writing) return;
    state = CoachPlanState(plan: state.plan, loading: false, writing: true);
    try {
      final language = coachLanguageOf(
        ref.read(mobileConfigProvider).value,
        languageCode,
      );
      final plan = await ref
          .read(trainingPlanApiProvider)
          .request(scope, language: language);
      if (!ref.mounted) return;
      state = CoachPlanState(plan: plan, loading: false);
    } on ApiError catch (error) {
      _log.warning('write failed', error: error);
      if (!ref.mounted) return;
      state = CoachPlanState(plan: state.plan, loading: false, error: error);
    }
  }
}
