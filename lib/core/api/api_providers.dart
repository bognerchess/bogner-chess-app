// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:bogner_chess/config/env.dart';
import 'package:bogner_chess/core/api/account_api.dart';
import 'package:bogner_chess/core/api/analysis_api.dart';
import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/bots_api.dart';
import 'package:bogner_chess/core/api/coach_chat_api.dart';
import 'package:bogner_chess/core/api/coach_usage_api.dart';
import 'package:bogner_chess/core/api/config_api.dart';
import 'package:bogner_chess/core/api/contact_games_api.dart';
import 'package:bogner_chess/core/api/courses_api.dart';
import 'package:bogner_chess/core/api/devices_api.dart';
import 'package:bogner_chess/core/api/email_account_api.dart';
import 'package:bogner_chess/core/api/endgame_drills_api.dart';
import 'package:bogner_chess/core/api/endgames_api.dart';
import 'package:bogner_chess/core/api/events_api.dart';
import 'package:bogner_chess/core/api/exercises_api.dart';
import 'package:bogner_chess/core/api/game_accounts_api.dart';
import 'package:bogner_chess/core/api/game_prep_api.dart';
import 'package:bogner_chess/core/api/games_api.dart';
import 'package:bogner_chess/core/api/legal_api.dart';
import 'package:bogner_chess/core/api/live_socket.dart';
import 'package:bogner_chess/core/api/mistakes_api.dart';
import 'package:bogner_chess/core/api/opening_puzzles_api.dart';
import 'package:bogner_chess/core/api/opening_trainer_api.dart';
import 'package:bogner_chess/core/api/openings_api.dart';
import 'package:bogner_chess/core/api/progress_api.dart';
import 'package:bogner_chess/core/api/stage_api.dart';
import 'package:bogner_chess/core/api/tactics_api.dart';
import 'package:bogner_chess/core/api/teaching_api.dart';
import 'package:bogner_chess/core/api/training_plan_api.dart';
import 'package:bogner_chess/core/api/usage_api.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/app_info.dart';
import 'package:bogner_chess/core/auth/auth_providers.dart';
import 'package:bogner_chess/core/l10n/app_language.dart';
import 'package:bogner_chess/core/monotonic_clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gql_link/gql_link.dart';

/// The language for server-side texts, read for every request: the language
/// picked in the settings, otherwise the system language as a BCP 47 tag
/// ("de-CH"). Tests override it.
final apiLanguageTagProvider = Provider<String Function()>(
  (ref) =>
      () => switch (ref.read(appLanguageProvider).locale) {
        final picked? => picked.toLanguageTag(),
        null => PlatformDispatcher.instance.locale.toLanguageTag(),
      },
);

/// The whole link chain, down to HTTP. Widget tests override this one
/// provider with a `FixtureLink` (test/helpers/fixture_link.dart); then no
/// token is asked for and nothing touches the network.
final apiLinkProvider = Provider<Link>((ref) {
  final link = buildApiLink(
    env: ref.watch(envProvider),
    auth: ref.watch(authRepositoryProvider),
    languageTag: ref.watch(apiLanguageTagProvider),
    // Read per request: the version is known once the platform has answered.
    userAgent: () => switch (ref.read(appInfoProvider).value) {
      final info? => 'BognerChess-iOS/${info.version}+${info.buildNumber}',
      null => 'BognerChess-iOS',
    },
  );
  ref.onDispose(link.dispose);
  return link;
});

final apiExecutorProvider = Provider<ApiExecutor>(
  (ref) => ApiExecutor(createGraphQLClient(ref.watch(apiLinkProvider))),
);

// The repositories: the only API surface the features use.

final gamesApiProvider = Provider<GamesApi>(
  (ref) => GamesApi(ref.watch(apiExecutorProvider)),
);

final analysisApiProvider = Provider<AnalysisApi>(
  (ref) => AnalysisApi(ref.watch(apiExecutorProvider)),
);

final coachChatApiProvider = Provider<CoachChatApi>(
  (ref) => CoachChatApi(ref.watch(apiExecutorProvider)),
);

final gamePrepApiProvider = Provider<GamePrepApi>(
  (ref) => GamePrepApi(ref.watch(apiExecutorProvider)),
);

final botsApiProvider = Provider<BotsApi>(
  (ref) => BotsApi(ref.watch(apiExecutorProvider)),
);

final teachingApiProvider = Provider<TeachingApi>(
  (ref) => TeachingApi(ref.watch(apiExecutorProvider)),
);

final contactGamesApiProvider = Provider<ContactGamesApi>(
  (ref) => ContactGamesApi(
    ref.watch(apiExecutorProvider),
    live: ref.watch(liveSocketProvider),
    monotonic: ref.watch(monotonicClockProvider),
  ),
);

/// The WebSocket of the subscriptions (live games): the HTTP endpoint with
/// ws/wss, the same token and tenant as the HTTP link. It opens only while
/// something is subscribed and the app is in the foreground. Tests override
/// it (`backendOverrides` puts in a fake), so that no socket is ever opened.
final liveSocketProvider = Provider<LiveSubscriptions>((ref) {
  final env = ref.watch(envProvider);
  final auth = ref.watch(authRepositoryProvider);
  final socket = LiveSocket(
    url: liveUrlOf(env.apiUrl),
    token: auth.accessToken,
    tenantSlug: env.tenantSlug,
  )..setForeground(foreground: AppForeground.isForeground);
  final foreground = AppForeground(
    onChanged: (visible) => socket.setForeground(foreground: visible),
  );
  ref.onDispose(() {
    foreground.dispose();
    unawaited(socket.dispose());
  });
  return socket;
});

final coachUsageApiProvider = Provider<CoachUsageApi>(
  (ref) => CoachUsageApi(ref.watch(apiExecutorProvider)),
);

final gameAccountsApiProvider = Provider<GameAccountsApi>(
  (ref) => GameAccountsApi(ref.watch(apiExecutorProvider)),
);

final mistakesApiProvider = Provider<MistakesApi>(
  (ref) => MistakesApi(ref.watch(apiExecutorProvider)),
);

final openingsApiProvider = Provider<OpeningsApi>(
  (ref) => OpeningsApi(ref.watch(apiExecutorProvider)),
);

final endgamesApiProvider = Provider<EndgamesApi>(
  (ref) => EndgamesApi(ref.watch(apiExecutorProvider)),
);

final endgameDrillsApiProvider = Provider<EndgameDrillsApi>(
  (ref) => EndgameDrillsApi(ref.watch(apiExecutorProvider)),
);

/// The student's own mistakes as positions to solve.
final exercisesApiProvider = Provider<ExercisesApi>(
  (ref) => ExercisesApi(ref.watch(apiExecutorProvider)),
);

/// The opening lines learned with spaced repetition.
final openingTrainerApiProvider = Provider<OpeningTrainerApi>(
  (ref) => OpeningTrainerApi(ref.watch(apiExecutorProvider)),
);

/// Tactics from games of the student's openings.
final openingPuzzlesApiProvider = Provider<OpeningPuzzlesApi>(
  (ref) => OpeningPuzzlesApi(ref.watch(apiExecutorProvider)),
);

final tacticsApiProvider = Provider<TacticsApi>(
  (ref) => TacticsApi(ref.watch(apiExecutorProvider)),
);

/// Courses: lessons with videos, questions and moves to play.
final coursesApiProvider = Provider<CoursesApi>(
  (ref) => CoursesApi(ref.watch(apiExecutorProvider)),
);

/// Pattern status and badges.
final progressApiProvider = Provider<ProgressApi>(
  (ref) => ProgressApi(ref.watch(apiExecutorProvider)),
);

/// The coach's training plans.
final trainingPlanApiProvider = Provider<TrainingPlanApi>(
  (ref) => TrainingPlanApi(ref.watch(apiExecutorProvider)),
);

final stageApiProvider = Provider<StageApi>(
  (ref) => StageApi(ref.watch(apiExecutorProvider)),
);

final usageApiProvider = Provider<UsageApi>(
  (ref) => UsageApi(ref.watch(apiExecutorProvider)),
);

final devicesApiProvider = Provider<DevicesApi>(
  (ref) => DevicesApi(ref.watch(apiExecutorProvider)),
);

final eventsApiProvider = Provider<EventsApi>(
  (ref) => EventsApi(ref.watch(apiExecutorProvider)),
);

final legalApiProvider = Provider<LegalApi>(
  (ref) => LegalApi(ref.watch(apiExecutorProvider)),
);

final accountApiProvider = Provider<AccountApi>(
  (ref) => AccountApi(ref.watch(apiExecutorProvider)),
);

final emailAccountApiProvider = Provider<EmailAccountApi>(
  (ref) => EmailAccountApi(ref.watch(apiExecutorProvider)),
);

final configApiProvider = Provider<ConfigApi>(
  (ref) => ConfigApi(ref.watch(apiExecutorProvider)),
);
