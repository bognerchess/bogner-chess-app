// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/progress_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:bogner_chess/core/api/progress_api.dart'
    show
        Achievement,
        AchievementCategory,
        AchievementRarity,
        BadgeProgress,
        DailyQuest,
        DailyQuestKind,
        DailyQuestSize,
        DailyQuests,
        LaneLevel,
        RewardLane,
        RewardsOverview;

/// The lanes and milestones with the student's progress, worded in
/// [language] (the app's language code). Computed by the server from the
/// recorded training, so it is reloaded after each result.
final rewardsProvider = FutureProvider.autoDispose
    .family<RewardsOverview, String>(
      (ref, language) => ref
          .watch(progressApiProvider)
          .rewards(
            utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
            language: language,
          ),
      retry: (_, _) => null,
    );

/// Today's three quests, worded in [language]. The server makes them on the
/// first request of the day; the progress is counted from the training, so
/// it is reloaded when the student comes back from a trainer.
final dailyQuestsProvider = FutureProvider.autoDispose
    .family<DailyQuests, String>(
      (ref, language) => ref
          .watch(progressApiProvider)
          .dailyQuests(
            utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
            language: language,
          ),
      retry: (_, _) => null,
    );
