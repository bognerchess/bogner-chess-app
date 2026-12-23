// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:flutter/foundation.dart';

/// A coach in the directory list. The texts come in one of the coach's
/// languages: the user's, else English, else the coach's first.
@immutable
class CoachCard {
  const CoachCard({
    required this.slug,
    required this.name,
    required this.headline,
    required this.languages,
    required this.formats,
    required this.coachingSince,
    required this.portraitUrl,
    this.title,
    this.city,
    this.currentElo,
    this.hasVideo = false,
  });

  final String slug;
  final String name;

  /// FIDE title such as GM; null without one.
  final String? title;
  final String headline;

  /// The languages the coach teaches in: de, en, fr.
  final List<String> languages;

  /// online, inPerson.
  final List<String> formats;
  final String? city;
  final int? currentElo;
  final int coachingSince;
  final String portraitUrl;
  final bool hasVideo;
}

/// A page of the directory; [nextOffset] is null on the last page.
@immutable
class CoachDirectoryPage {
  const CoachDirectoryPage({required this.items, this.nextOffset});

  final List<CoachCard> items;
  final int? nextOffset;
}

/// What the directory is narrowed to; null fields do not filter.
@immutable
class CoachFilter {
  const CoachFilter({this.teachingLanguage, this.format, this.level});

  final String? teachingLanguage;
  final String? format;
  final String? level;

  bool get isEmpty =>
      teachingLanguage == null && format == null && level == null;

  @override
  bool operator ==(Object other) =>
      other is CoachFilter &&
      other.teachingLanguage == teachingLanguage &&
      other.format == format &&
      other.level == level;

  @override
  int get hashCode => Object.hash(teachingLanguage, format, level);
}

@immutable
class CoachLicence {
  const CoachLicence({required this.code, this.issuer, this.year});

  /// FST, ST, FT, FI, DI, NI or national.
  final String code;

  /// For a national licence: who issued it.
  final String? issuer;
  final int? year;
}

@immutable
class CoachVideo {
  const CoachVideo({
    required this.url,
    required this.posterUrl,
    this.durationSeconds,
    this.captionsUrl,
  });

  final String url;
  final String posterUrl;
  final int? durationSeconds;

  /// WebVTT in the profile's language, if there are any.
  final String? captionsUrl;
}

@immutable
class CoachGalleryImage {
  const CoachGalleryImage({required this.url, this.caption});

  final String url;
  final String? caption;
}

@immutable
class CoachCareerEntry {
  const CoachCareerEntry({
    required this.from,
    required this.role,
    this.to,
    this.org,
  });

  final int from;

  /// Null while it goes on.
  final int? to;
  final String role;
  final String? org;
}

@immutable
class CoachAchievement {
  const CoachAchievement({required this.year, required this.text});

  final int year;
  final String text;
}

/// How to reach the coach outside the app. Only the coach's accepted
/// students get it.
@immutable
class CoachContact {
  const CoachContact({this.email, this.phone, this.website});

  final String? email;
  final String? phone;
  final String? website;

  bool get isEmpty => email == null && phone == null && website == null;
}

/// A coach's full profile, in [language].
@immutable
class CoachProfile {
  const CoachProfile({
    required this.slug,
    required this.language,
    required this.languages,
    required this.name,
    required this.coachingSince,
    required this.formats,
    required this.levels,
    required this.ageGroups,
    required this.specializations,
    required this.portraitUrl,
    required this.headline,
    required this.about,
    this.title,
    this.trainerLicences = const [],
    this.fideId,
    this.federation,
    this.peakElo,
    this.peakEloYear,
    this.currentElo,
    this.city,
    this.bannerUrl,
    this.welcomeVideo,
    this.gallery = const [],
    this.approach,
    this.career = const [],
    this.achievements = const [],
    this.player,
    this.teacherLinkStatus,
    this.contact,
  });

  final String slug;
  final String language;
  final List<String> languages;
  final String name;
  final String? title;
  final List<CoachLicence> trainerLicences;
  final int? fideId;
  final String? federation;
  final int? peakElo;
  final int? peakEloYear;
  final int? currentElo;
  final int coachingSince;
  final List<String> formats;
  final String? city;
  final List<String> levels;
  final List<String> ageGroups;
  final List<String> specializations;
  final String portraitUrl;
  final String? bannerUrl;
  final CoachVideo? welcomeVideo;
  final List<CoachGalleryImage> gallery;
  final String headline;
  final String about;
  final String? approach;
  final List<CoachCareerEntry> career;
  final List<CoachAchievement> achievements;

  /// The coach's app account, to send the request to; null when the coach
  /// blocked the user.
  final Player? player;

  /// The user's link with this coach as their student: requested or active;
  /// null when there is none.
  final TeacherLinkStatus? teacherLinkStatus;

  /// Only once the coach accepted the user as a student.
  final CoachContact? contact;
}
