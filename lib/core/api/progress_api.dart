// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/progress.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/api/models/progress_models.dart';
import 'package:bogner_chess/core/game/game_scope.dart';

export 'package:bogner_chess/core/api/api_error.dart';
export 'package:bogner_chess/core/api/models/progress_models.dart';

/// Pattern status and badges: what the training has achieved.
class ProgressApi {
  ProgressApi(this._executor);

  final ApiExecutor _executor;

  /// Every mistake pattern of [scope] with its status; null when the scope
  /// has no analysed games. Throws an `ApiError`.
  Future<PatternProgressDashboard?> patternProgress(GameScope scope) async {
    final data = await _executor.query(
      document: documentNodeQueryMyPatternProgress,
      operationName: 'MyPatternProgress',
      variables: Variables$Query$MyPatternProgress(
        source: mistakeGameSourceOf(scope),
        account: scope.account,
      ).toJson(),
      parse: Query$MyPatternProgress.fromJson,
    );
    final d = data.myPatternProgress;
    if (d == null) return null;
    GameWindow window(int games, int mistakes) =>
        GameWindow(games: games, mistakes: mistakes);
    return PatternProgressDashboard(
      recent: window(d.recent.games, d.recent.mistakes),
      previous: switch (d.previous) {
        null => null,
        final p => window(p.games, p.mistakes),
      },
      allTime: window(d.allTime.games, d.allTime.mistakes),
      patterns: [
        for (final p in d.patterns)
          PatternProgress(
            pattern: MistakePattern.of(p.pattern),
            status: switch (p.status) {
              Enum$PatternStatus.DETECTED => PatternStatus.detected,
              Enum$PatternStatus.IN_TRAINING => PatternStatus.inTraining,
              Enum$PatternStatus.TRAINED => PatternStatus.trained,
              Enum$PatternStatus.FIXED => PatternStatus.fixed,
              Enum$PatternStatus.RELAPSE => PatternStatus.relapse,
              Enum$PatternStatus.$unknown => PatternStatus.unknown,
            },
            recentMistakes: p.recentMistakes,
            exercises: p.exercises,
            practised: p.practised,
            solvedFirstTry: p.solvedFirstTry,
            trainingStartedAt: p.trainingStartedAt,
            before: window(p.before.games, p.before.mistakes),
            after: window(p.after.games, p.after.mistakes),
          ),
      ],
    );
  }

  /// The seven lanes and every milestone with progress, in [language] (de or
  /// en). [utcOffsetMinutes] sets today for the streak and Discipline.
  /// Throws an `ApiError`.
  Future<RewardsOverview> rewards({
    required int utcOffsetMinutes,
    required String language,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyRewards,
      operationName: 'MyRewards',
      variables: Variables$Query$MyRewards(
        utcOffsetMinutes: utcOffsetMinutes,
        language: language,
      ).toJson(),
      parse: Query$MyRewards.fromJson,
    );
    final r = data.myRewards;
    return RewardsOverview(
      streakDays: r.streakDays,
      longestStreakDays: r.longestStreakDays,
      steps: r.steps,
      levels: [
        for (final l in r.levels)
          if (_lane(l.lane) case final lane when lane != RewardLane.unknown)
            LaneLevel(
              lane: lane,
              label: l.label,
              level: l.level,
              points: l.points,
              exactPoints: l.exactPoints,
              thisLevelAt: l.thisLevelAt,
              nextLevelAt: l.nextLevelAt,
              tier: l.tier,
            ),
      ],
      badges: [
        for (final b in r.badges)
          BadgeProgress(
            kind: b.kind,
            track: _lane(b.track),
            subject: b.subject,
            subjectLabel: b.subjectLabel,
            label: b.label,
            hint: b.hint,
            isNew: b.isNew,
            stage: b.stage,
            target: b.target,
            progress: b.progress,
            earnedAt: b.earnedAt,
          ),
      ],
      achievements: [
        for (final a in r.achievements)
          Achievement(
            id: a.id,
            category: achievementCategoryOf(a.category),
            rarity: achievementRarityOf(a.rarity),
            hidden: a.hidden,
            track: switch (a.track) {
              null => RewardLane.unknown,
              final lane => _lane(lane),
            },
            name: a.name,
            description: a.description,
            target: a.target,
            progress: a.progress,
            earnedAt: a.earnedAt,
            isNew: a.isNew,
          ),
      ],
    );
  }

  /// Today's three quests with their progress, in [language] (de or en).
  /// [utcOffsetMinutes] sets the day. Throws an `ApiError`.
  Future<DailyQuests> dailyQuests({
    required int utcOffsetMinutes,
    required String language,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMyDailyQuests,
      operationName: 'MyDailyQuests',
      variables: Variables$Query$MyDailyQuests(
        utcOffsetMinutes: utcOffsetMinutes,
        language: language,
      ).toJson(),
      parse: Query$MyDailyQuests.fromJson,
    );
    final d = data.myDailyQuests;
    return DailyQuests(
      date: d.date,
      allDone: d.allDone,
      bonusPoints: d.bonusPoints,
      bonusLanes: [for (final lane in d.bonusLanes) _lane(lane)],
      quests: [
        for (final q in d.quests)
          DailyQuest(
            kind: switch (q.kind) {
              Enum$DailyQuestKind.EXERCISES => DailyQuestKind.exercises,
              Enum$DailyQuestKind.PATTERN_EXERCISES =>
                DailyQuestKind.patternExercises,
              Enum$DailyQuestKind.OPENINGS => DailyQuestKind.openings,
              Enum$DailyQuestKind.ENDGAME_DRILL => DailyQuestKind.endgameDrill,
              Enum$DailyQuestKind.TACTICS => DailyQuestKind.tactics,
              Enum$DailyQuestKind.TACTICS_RATED => DailyQuestKind.tacticsRated,
              Enum$DailyQuestKind.GAME_REVIEW => DailyQuestKind.gameReview,
              Enum$DailyQuestKind.BOT_GAME => DailyQuestKind.botGame,
              Enum$DailyQuestKind.$unknown => DailyQuestKind.unknown,
            },
            size: switch (q.size) {
              Enum$DailyQuestSize.EASY => DailyQuestSize.easy,
              Enum$DailyQuestSize.MEDIUM => DailyQuestSize.medium,
              Enum$DailyQuestSize.STRETCH => DailyQuestSize.stretch,
              Enum$DailyQuestSize.$unknown => DailyQuestSize.unknown,
            },
            subject: q.subject,
            target: q.target,
            progress: q.progress,
            done: q.done,
            goal: q.goal,
            reason: q.reason,
          ),
      ],
    );
  }

  static RewardLane _lane(Enum$RewardLane lane) => rewardLaneOf(lane);
}
