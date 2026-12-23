// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/game_models.dart';
import 'package:bogner_chess/core/api/models/progress_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:flutter/foundation.dart';

/// Where the user stands with another person. Contacts are mutual: one asks,
/// the other accepts.
enum ContactStatus { none, requestSent, requestReceived, contact }

/// Who brought the user to the app.
@immutable
class Invite {
  const Invite({required this.canClaim, this.code, this.invitedBy});

  /// The user's own invite code, for their invite link; null without a
  /// profile.
  final String? code;

  /// True while the user can still enter someone's code: none entered yet,
  /// and the account is at most 30 days old.
  final bool canClaim;

  /// The person whose code the user entered; null when none.
  final Player? invitedBy;
}

/// A person's public profile in Unterricht: what anyone who knows the handle
/// sees.
@immutable
class Player {
  const Player({
    required this.playerRef,
    required this.handle,
    required this.displayName,
    required this.isContact,
    ContactStatus? contactStatus,
    this.blockedByMe = false,
    this.lanes,
    this.avatar,
    this.photoId,
    this.coachSlug,
  }) : contactStatus =
           contactStatus ??
           (isContact ? ContactStatus.contact : ContactStatus.none);

  /// Opaque; stays the same when the handle changes.
  final String playerRef;

  /// Lower case, unique.
  final String handle;
  final String displayName;

  /// A contact of the caller (an accepted request); false on the caller's
  /// own profile.
  final bool isContact;

  /// The person's profile in the coach directory; null when they are not a
  /// listed coach. Only listed coaches take teacher requests.
  final String? coachSlug;

  /// [ContactStatus.none] on the caller's own profile.
  final ContactStatus contactStatus;

  /// The user blocked this person; [contactStatus] is then
  /// [ContactStatus.none]. Someone who blocked the user is not found at all.
  final bool blockedByMe;

  /// The seven lanes for the emblems; null where the call did not ask for
  /// them (lists).
  final List<PlayerLane>? lanes;

  /// The picture bundled with the app the person chose (`assets/avatars`),
  /// seen by everyone; null, or an id this version does not know, shows the
  /// initial.
  final String? avatar;

  /// The person's photo (`TeachingApi.photo`); only on the user's own profile
  /// and their contacts', null otherwise. A new photo has a new id.
  final String? photoId;

  Player copyWith({bool? isContact}) => Player(
    playerRef: playerRef,
    handle: handle,
    displayName: displayName,
    isContact: isContact ?? this.isContact,
    contactStatus: isContact == null ? contactStatus : null,
    blockedByMe: blockedByMe,
    lanes: lanes,
    avatar: avatar,
    photoId: photoId,
  );

  @override
  bool operator ==(Object other) =>
      other is Player &&
      other.playerRef == playerRef &&
      other.handle == handle &&
      other.displayName == displayName &&
      other.isContact == isContact &&
      other.contactStatus == contactStatus &&
      other.blockedByMe == blockedByMe &&
      other.avatar == avatar &&
      other.photoId == photoId &&
      listEquals(other.lanes, lanes);

  @override
  int get hashCode => Object.hash(
    playerRef,
    handle,
    displayName,
    isContact,
    contactStatus,
    blockedByMe,
    avatar,
    photoId,
    lanes == null ? null : Object.hashAll(lanes!),
  );
}

/// An open request to become contacts: someone asks the user ([incoming]),
/// or the user asked someone.
@immutable
class ContactRequest {
  const ContactRequest({
    required this.id,
    required this.incoming,
    required this.other,
    required this.requestedAt,
  });

  final String id;
  final bool incoming;

  /// Who asks, or who was asked.
  final Player other;
  final DateTime requestedAt;

  @override
  bool operator ==(Object other) =>
      other is ContactRequest &&
      other.id == id &&
      other.incoming == incoming &&
      other.other == this.other &&
      other.requestedAt == requestedAt;

  @override
  int get hashCode => Object.hash(id, incoming, other, requestedAt);
}

/// One lane of a public profile: its level and the emblem's tier.
@immutable
class PlayerLane {
  const PlayerLane({
    required this.lane,
    required this.level,
    required this.tier,
  });

  final RewardLane lane;
  final int level;

  /// The first level of the emblem's tier: 1, 10, 20 ... 80, 99.
  final int tier;

  /// For `LaneEmblem`: the level and tier, without points (a public
  /// profile has none), so the ring stays empty except for Discipline,
  /// whose ring is its days.
  LaneLevel toLaneLevel() => LaneLevel(
    lane: lane,
    label: '',
    level: level,
    points: 0,
    exactPoints: 0,
    thisLevelAt: 0,
    nextLevelAt: 1,
    tier: tier,
  );

  @override
  bool operator ==(Object other) =>
      other is PlayerLane &&
      other.lane == lane &&
      other.level == level &&
      other.tier == tier;

  @override
  int get hashCode => Object.hash(lane, level, tier);
}

/// Why the server refused a handle.
enum HandleInvalidReason { tooShort, tooLong, characters, start, reserved }

/// `setPlayerProfile`: someone else has the handle.
class HandleTaken implements Exception {
  const HandleTaken();

  @override
  String toString() => 'HandleTaken';
}

/// `setPlayerProfile`: the handle changed less than 30 days ago.
class HandleChangeTooSoon implements Exception {
  const HandleChangeTooSoon(this.nextChangeAt);

  /// When it can change again; null if the server did not say.
  final DateTime? nextChangeAt;

  @override
  String toString() => 'HandleChangeTooSoon($nextChangeAt)';
}

/// `setPlayerProfile`: the handle breaks a rule.
class HandleInvalid implements Exception {
  const HandleInvalid(this.reason);

  /// Null for a reason this build does not know.
  final HandleInvalidReason? reason;

  @override
  String toString() => 'HandleInvalid($reason)';
}

/// `playerByHandle` or `addContact`: too many lookups; try again later.
class PlayerSearchRateLimited implements Exception {
  const PlayerSearchRateLimited();

  @override
  String toString() => 'PlayerSearchRateLimited';
}

/// The caller's side of a teacher link.
enum TeacherLinkRole { teacher, student }

enum TeacherLinkStatus { requested, active, declined, ended }

/// A student's teacher, seen from the caller: [role] is the caller's side,
/// [other] the other person.
@immutable
class TeacherLink {
  const TeacherLink({
    required this.id,
    required this.role,
    required this.other,
    required this.status,
    required this.shareProfile,
    required this.sharePreps,
    required this.requestedAt,
    this.respondedAt,
    this.endedAt,
  });

  final String id;
  final TeacherLinkRole role;

  /// Null only when their profile is gone.
  final Player? other;
  final TeacherLinkStatus status;

  /// The student shares levels, milestones, streak and tactics rating.
  final bool shareProfile;

  /// The student shares their own preps and drill progress.
  final bool sharePreps;
  final DateTime requestedAt;

  /// When the teacher accepted or declined.
  final DateTime? respondedAt;
  final DateTime? endedAt;

  bool get isOpen =>
      status == TeacherLinkStatus.requested ||
      status == TeacherLinkStatus.active;

  @override
  bool operator ==(Object other) =>
      other is TeacherLink &&
      other.id == id &&
      other.role == role &&
      other.other == this.other &&
      other.status == status &&
      other.shareProfile == shareProfile &&
      other.sharePreps == sharePreps &&
      other.requestedAt == requestedAt &&
      other.respondedAt == respondedAt &&
      other.endedAt == endedAt;

  @override
  int get hashCode => Object.hash(
    id,
    role,
    other,
    status,
    shareProfile,
    sharePreps,
    requestedAt,
    respondedAt,
    endedAt,
  );
}

/// `requestTeacher`: this person declined less than 7 days ago.
class TeacherRequestTooSoon implements Exception {
  const TeacherRequestTooSoon(this.allowedAt);

  /// UTC; null if the server sent none.
  final DateTime? allowedAt;

  @override
  String toString() => 'TeacherRequestTooSoon';
}

/// Why a person is reported; the server keeps a copy of a reported message.
enum ReportReason { harassment, spam, inappropriate, other }

/// `reportPlayer`: more than 10 reports today.
class ReportRateLimited implements Exception {
  const ReportRateLimited();

  @override
  String toString() => 'ReportRateLimited';
}

/// `requestTeacher`: more than 20 requests today.
class TeacherRequestRateLimited implements Exception {
  const TeacherRequestRateLimited();

  @override
  String toString() => 'TeacherRequestRateLimited';
}

/// What a teacher sees of one student (`studentOverview`): the link, and,
/// when the student shares their profile, levels, streak and tactics rating.
@immutable
class StudentOverview {
  const StudentOverview({
    required this.link,
    this.streakDays,
    this.longestStreakDays,
    this.levels,
    this.tacticsRating,
  });

  final TeacherLink link;
  final int? streakDays;
  final int? longestStreakDays;

  /// The seven lanes; null when the student does not share their profile.
  final List<LaneLevel>? levels;
  final int? tacticsRating;

  bool get sharesProfile => levels != null;
}

/// A teacher's comments and lines on a shared game: one PGN whose main line
/// is the game's moves. A draft until [publishedAt]; [version] grows with
/// every save after that.
@immutable
class GameAnnotation {
  const GameAnnotation({
    required this.id,
    required this.gameId,
    required this.linkId,
    required this.teacher,
    required this.pgn,
    required this.nodes,
    required this.version,
    required this.publishedAt,
    required this.updatedAt,
    this.seenAt,
  });

  final String id;
  final String gameId;
  final String linkId;

  /// Null only when the teacher's profile is gone.
  final Player? teacher;
  final String pgn;
  final int nodes;
  final int version;
  final DateTime? publishedAt;
  final DateTime updatedAt;

  /// When the student opened this version; null while it is new to them and
  /// for a draft.
  final DateTime? seenAt;

  bool get published => publishedAt != null;

  /// Changed after it was first shown to the student.
  bool get updated => version > 1;
}

/// A shared game as the teacher annotates it: the game, its moves, and the
/// teacher's comments so far.
@immutable
class AnnotationDraft {
  const AnnotationDraft({
    required this.game,
    required this.rawPgn,
    required this.startingFen,
    required this.annotation,
  });

  final GameSummary game;
  final String rawPgn;
  final String? startingFen;
  final GameAnnotation? annotation;
}

/// The published comments of the user's teachers on one of their games.
@immutable
class GameAnnotations {
  const GameAnnotations({
    required this.annotations,
    required this.startingFen,
    required this.playerColor,
  });

  final List<GameAnnotation> annotations;
  final String? startingFen;
  final PlayerColor? playerColor;
}

/// One message of the thread about a shared game.
@immutable
class GameMessage {
  const GameMessage({
    required this.id,
    required this.gameId,
    required this.linkId,
    required this.author,
    required this.mine,
    required this.body,
    required this.ply,
    required this.createdAt,
  });

  final String id;
  final String gameId;
  final String linkId;
  final Player? author;
  final bool mine;
  final String body;
  final int? ply;
  final DateTime createdAt;
}

/// The thread about one game on one link, as the caller sees it.
class GameMessageThread {
  const GameMessageThread({
    required this.linkId,
    required this.gameId,
    required this.messageCount,
    required this.unreadCount,
    required this.latest,
    this.whiteName,
    this.blackName,
  });

  final String linkId;
  final String gameId;
  final int messageCount;

  /// The other side's messages the caller has not read.
  final int unreadCount;
  final GameMessage latest;
  final String? whiteName;
  final String? blackName;
}

/// `saveGameAnnotation`: a move of the comments does not replay.
class AnnotationPgnInvalid implements Exception {
  const AnnotationPgnInvalid({this.moveNumber, this.san});

  final int? moveNumber;
  final String? san;

  @override
  String toString() => 'AnnotationPgnInvalid(move $moveNumber, $san)';
}

/// `saveGameAnnotation`: the comments' main line is not the game.
class AnnotationNotTheGame implements Exception {
  const AnnotationNotTheGame();
}

/// The game is not shared on an active link (any more).
class GameNotShared implements Exception {
  const GameNotShared();
}

/// The server's content filter refused a message, a name or a comment
/// (insults, harassment, sexual content).
class ContentNotAllowed implements Exception {
  const ContentNotAllowed();

  static const String messageKey = 'web_api_errors.content_not_allowed';
}

/// Something a teacher sent the user (TEACH-21): their comments on one of the
/// user's games ([annotationId], [gameId]), or a prep ([prepId]). [isNew]
/// until the user opened this version.
@immutable
class CoachInboxItem {
  const CoachInboxItem({
    required this.isPrep,
    required this.teacher,
    required this.at,
    required this.isNew,
    required this.updated,
    this.annotationId,
    this.gameId,
    this.whiteName,
    this.blackName,
    this.playerColor,
    this.commentCount,
    this.firstComment,
    this.firstCommentMove,
    this.prepId,
    this.prepTitle,
    this.opponentName,
    this.gameDate,
  });

  final bool isPrep;

  /// Null only when the teacher's profile is gone.
  final Player? teacher;

  /// Comments: published or last changed. Prep: shared.
  final DateTime at;
  final bool isNew;

  /// Comments changed after they were first published.
  final bool updated;

  final String? annotationId;
  final String? gameId;
  final String? whiteName;
  final String? blackName;
  final PlayerColor? playerColor;
  final int? commentCount;
  final String? firstComment;

  /// The move the first comment follows, as "14. Dd2"; null for a comment on
  /// the whole game.
  final String? firstCommentMove;

  final String? prepId;
  final String? prepTitle;
  final String? opponentName;

  /// The prep's game day, `yyyy-MM-dd`.
  final String? gameDate;
}

/// How many of the user's coach items are new; [total] counts all of them.
@immutable
class CoachInboxSummary {
  const CoachInboxSummary({
    required this.newComments,
    required this.newPreps,
    required this.total,
  });

  static const CoachInboxSummary empty = CoachInboxSummary(
    newComments: 0,
    newPreps: 0,
    total: 0,
  );

  final int newComments;
  final int newPreps;
  final int total;

  int get newCount => newComments + newPreps;
}

/// Which items of the coach inbox.
enum CoachInboxFilter { all, comments, preps }

/// One page of coach items, newest first, and the counts.
@immutable
class CoachInbox {
  const CoachInbox({
    required this.items,
    required this.summary,
    this.nextBefore,
  });

  final List<CoachInboxItem> items;
  final CoachInboxSummary summary;

  /// Where the next, older page starts; null on the last page.
  final DateTime? nextBefore;
}
