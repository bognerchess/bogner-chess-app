// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:flutter/foundation.dart';

/// Where a mistake pattern stands. A value this build does not know reads
/// as [unknown].
enum PatternStatus { detected, inTraining, trained, fixed, relapse, unknown }

/// Mistakes in a run of games.
@immutable
class GameWindow {
  const GameWindow({required this.games, required this.mistakes});

  final int games;
  final int mistakes;

  /// Mistakes per game; 0 without games.
  double get perGame => games == 0 ? 0 : mistakes / games;
}

/// One mistake pattern: its status, now and before and since training.
@immutable
class PatternProgress {
  const PatternProgress({
    required this.pattern,
    required this.status,
    required this.recentMistakes,
    required this.exercises,
    required this.practised,
    required this.solvedFirstTry,
    required this.trainingStartedAt,
    required this.before,
    required this.after,
  });

  final MistakePattern pattern;
  final PatternStatus status;

  /// In the recent games ([PatternProgressDashboard.recent]).
  final int recentMistakes;
  final int exercises;
  final int practised;
  final int solvedFirstTry;
  final DateTime? trainingStartedAt;

  /// The games before training started, and the ones since.
  final GameWindow before;
  final GameWindow after;
}

/// Now against the games before, and every pattern's status.
@immutable
class PatternProgressDashboard {
  const PatternProgressDashboard({
    required this.recent,
    required this.previous,
    required this.allTime,
    required this.patterns,
  });

  /// The last 20 analysed games (fewer when there are fewer).
  final GameWindow recent;

  /// The 20 before them; null with fewer than 40 games.
  final GameWindow? previous;
  final GameWindow allTime;
  final List<PatternProgress> patterns;

  PatternProgress? of(MistakePattern pattern) =>
      patterns.where((p) => p.pattern == pattern).firstOrNull;
}

/// The seven lanes, in the order the app shows them. A lane this build does
/// not know reads as [unknown] and is left out.
enum RewardLane {
  strength,
  vision,
  knowledge,
  precision,
  wisdom,
  battle,
  discipline,
  unknown;

  /// The emblem file stem in `assets/lanes/`.
  String get asset => name;
}

/// One lane: its level, the points behind it and the emblem tier.
@immutable
class LaneLevel {
  const LaneLevel({
    required this.lane,
    required this.label,
    required this.level,
    required this.points,
    required this.exactPoints,
    required this.thisLevelAt,
    required this.nextLevelAt,
    required this.tier,
  });

  final RewardLane lane;

  /// The lane's name, in the language the app asked for.
  final String label;

  /// 1 to 99, 0 before the first. Discipline: practised days of the last 99.
  final int level;

  /// Rounded down; [exactPoints] with the fraction the tactics trainer
  /// gives and takes.
  final int points;
  final double exactPoints;
  final int thisLevelAt;
  final int nextLevelAt;

  /// The first level of the emblem's tier: 1, 10, 20 ... 80, 99.
  final int tier;

  /// How far towards the next level, 0 to 1. Discipline has no points: it
  /// shows its days out of the 99. Full at the top level, empty when a rule
  /// change left the points below the level shown.
  double get progress {
    if (lane == RewardLane.discipline) return (level / 99).clamp(0, 1);
    final span = nextLevelAt - thisLevelAt;
    if (span <= 0) return level > 0 ? 1 : 0;
    return ((exactPoints - thisLevelAt) / span).clamp(0, 1).toDouble();
  }
}

/// One milestone: earned with its date, or open with progress. The words
/// come from the server, so a kind this build does not know still shows.
@immutable
class BadgeProgress {
  const BadgeProgress({
    required this.kind,
    required this.track,
    required this.subject,
    required this.subjectLabel,
    required this.label,
    required this.hint,
    required this.isNew,
    required this.stage,
    required this.target,
    required this.progress,
    required this.earnedAt,
  });

  final String kind;
  final RewardLane track;

  /// What it is about, as a key; empty when general.
  final String subject;

  /// The subject in words; null when general.
  final String? subjectLabel;
  final String label;

  /// What it takes, as a sentence.
  final String? hint;

  /// Earned and shown for the first time in this response.
  final bool isNew;

  /// 1-based.
  final int stage;
  final int target;
  final int progress;
  final DateTime? earnedAt;

  bool get earned => earnedAt != null;
}

/// The ten groups of the achievement catalogue, in display order. A group
/// this build does not know reads as [unknown] and shows last.
enum AchievementCategory {
  firstSteps,
  tactics,
  ownMistakes,
  openings,
  endgames,
  analysis,
  games,
  bots,
  habit,
  secret,
  unknown,
}

/// The frame of a badge: how hard it is to earn.
enum AchievementRarity { common, rare, epic, legendary, unknown }

/// One achievement: a named moment, earned once and kept for good. The words
/// come from the server in the app's language; a hidden one is "???" with a
/// hint until earned.
@immutable
class Achievement {
  const Achievement({
    required this.id,
    required this.category,
    required this.rarity,
    required this.hidden,
    required this.track,
    required this.name,
    required this.description,
    required this.target,
    required this.progress,
    required this.earnedAt,
    required this.isNew,
  });

  /// Stable, never reused; names the picture in `assets/achievements/`.
  final String id;
  final AchievementCategory category;
  final AchievementRarity rarity;
  final bool hidden;

  /// The lane it belongs to; [RewardLane.unknown] for the general ones.
  final RewardLane track;
  final String name;

  /// What it takes, as a sentence; a hint while a hidden one is open.
  final String description;

  /// 1 for a one-off, the count for a counter.
  final int target;

  /// Towards [target], capped at it.
  final int progress;
  final DateTime? earnedAt;

  /// Earned and shown for the first time in this response.
  final bool isNew;

  bool get earned => earnedAt != null;

  /// Still a secret: earned ones and open ones that are not hidden show.
  bool get secret => hidden && !earned;

  /// The picture's path, at 1x; Flutter picks the 2x and 3x files.
  String get asset => 'assets/achievements/$id.png';
}

@immutable
class RewardsOverview {
  const RewardsOverview({
    required this.streakDays,
    required this.longestStreakDays,
    required this.steps,
    required this.levels,
    required this.badges,
    this.achievements = const [],
  });

  final int streakDays;
  final int longestStreakDays;

  /// Training steps: a position moving up a repetition box.
  final int steps;

  /// The lanes this build knows, in display order.
  final List<LaneLevel> levels;

  /// Pattern milestones grouped by pattern, then openings.
  final List<BadgeProgress> badges;

  /// The achievement catalogue in the server's order, each with progress.
  final List<Achievement> achievements;
}

/// What a daily quest counts. A value this build does not know reads as
/// [unknown] and opens nothing.
enum DailyQuestKind {
  exercises,
  patternExercises,
  openings,
  endgameDrill,
  tactics,
  tacticsRated,
  gameReview,
  botGame,
  unknown,
}

enum DailyQuestSize { easy, medium, stretch, unknown }

/// One of the day's quests, worded by the server.
@immutable
class DailyQuest {
  const DailyQuest({
    required this.kind,
    required this.size,
    required this.target,
    required this.progress,
    required this.done,
    required this.goal,
    required this.reason,
    this.subject,
  });

  final DailyQuestKind kind;
  final DailyQuestSize size;

  /// What to open: a mistake pattern, "white:Italian Game", a drill key, the
  /// lowest puzzle rating or a game id, depending on [kind]; null when the
  /// trainer opens as it is.
  final String? subject;
  final int target;

  /// Capped at [target].
  final int progress;
  final bool done;
  final String goal;

  /// Why the server picked it, one sentence.
  final String reason;
}

/// Today's three quests: easy, medium, stretch.
@immutable
class DailyQuests {
  const DailyQuests({
    required this.date,
    required this.quests,
    required this.allDone,
    this.bonusPoints = 0,
    this.bonusLanes = const [],
  });

  /// The local day, `yyyy-MM-dd`.
  final String date;
  final List<DailyQuest> quests;
  final bool allDone;

  /// The goodie for all three: [bonusPoints] level points for each of
  /// [bonusLanes] (a lane twice gets them twice).
  final int bonusPoints;
  final List<RewardLane> bonusLanes;
}
