// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:convert';
import 'dart:typed_data';

import 'package:bogner_chess/core/api/analysis_api.dart';
import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/game_prep_api.dart';
import 'package:bogner_chess/core/api/generated/operations/coach_directory.graphql.dart';
import 'package:bogner_chess/core/api/generated/operations/fragments.graphql.dart';
import 'package:bogner_chess/core/api/generated/operations/game_prep.graphql.dart';
import 'package:bogner_chess/core/api/generated/operations/teaching.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/mappers/game_mapper.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/coach_directory_models.dart';
import 'package:bogner_chess/core/api/models/game_models.dart';
import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/api/models/progress_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';

/// Unterricht: the caller's public profile, finding people by handle, the
/// contact list and the teacher links.
class TeachingApi {
  TeachingApi(this._executor);

  final ApiExecutor _executor;

  static const String _rateLimitedKey = 'web_api_errors.rate_limited';

  /// The caller's own profile; null until they chose a handle.
  Future<Player?> myProfile() async {
    final data = await _executor.query(
      document: documentNodeQueryMyPlayerProfile,
      operationName: 'MyPlayerProfile',
      variables: const {},
      parse: Query$MyPlayerProfile.fromJson,
    );
    return switch (data.myPlayerProfile) {
      final player? => _playerOf(player),
      null => null,
    };
  }

  /// The person with exactly [handle], with their lanes; null when there is
  /// none. Throws [PlayerSearchRateLimited] or an `ApiError`.
  Future<Player?> playerByHandle(String handle) async {
    try {
      final data = await _executor.query(
        document: documentNodeQueryPlayerByHandle,
        operationName: 'PlayerByHandle',
        variables: Variables$Query$PlayerByHandle(handle: handle).toJson(),
        parse: Query$PlayerByHandle.fromJson,
      );
      return switch (data.playerByHandle) {
        final player? => _playerOf(
          player,
          lanes: [
            for (final lane in player.lanes)
              if (rewardLaneOf(lane.lane) case final known
                  when known != RewardLane.unknown)
                PlayerLane(lane: known, level: lane.level, tier: lane.tier),
          ],
        ),
        null => null,
      };
    } on ApiGraphQLError catch (error) {
      // Queries have no typed errors: the server sends the key as message.
      if (error.messages.contains(_rateLimitedKey)) {
        throw const PlayerSearchRateLimited();
      }
      rethrow;
    }
  }

  /// A page of the coach directory, narrowed by [filter]. The texts come in
  /// [language] if the coach teaches in it, else English, else the coach's
  /// first language.
  Future<CoachDirectoryPage> coachDirectory({
    required String language,
    CoachFilter filter = const CoachFilter(),
    int limit = 20,
    int? offset,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryCoachDirectory,
      operationName: 'CoachDirectory',
      variables: Variables$Query$CoachDirectory(
        language: language,
        limit: limit,
        offset: offset,
        teachingLanguage: filter.teachingLanguage,
        format: filter.format,
        level: filter.level,
      ).toJson(),
      parse: Query$CoachDirectory.fromJson,
    );
    final page = data.coachDirectory;
    return CoachDirectoryPage(
      items: [
        for (final card in page.items)
          CoachCard(
            slug: card.slug,
            name: card.name,
            title: card.title,
            headline: card.headline,
            languages: card.languages,
            formats: card.formats,
            city: card.city,
            currentElo: card.currentElo,
            coachingSince: card.coachingSince,
            portraitUrl: card.portraitUrl,
            hasVideo: card.hasVideo,
          ),
      ],
      nextOffset: page.nextOffset,
    );
  }

  /// A coach's profile; null when there is none or it was taken out.
  Future<CoachProfile?> coachProfile(
    String slug, {
    required String language,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryCoachProfile,
      operationName: 'CoachProfile',
      variables: Variables$Query$CoachProfile(
        slug: slug,
        language: language,
      ).toJson(),
      parse: Query$CoachProfile.fromJson,
    );
    final coach = data.coachProfile;
    if (coach == null) return null;
    final video = coach.welcomeVideo;
    final contact = coach.contact;
    return CoachProfile(
      slug: coach.slug,
      language: coach.language,
      languages: coach.languages,
      name: coach.name,
      title: coach.title,
      trainerLicences: [
        for (final licence in coach.trainerLicences)
          CoachLicence(
            code: licence.code,
            issuer: licence.issuer,
            year: licence.year,
          ),
      ],
      fideId: coach.fideId,
      federation: coach.federation,
      peakElo: coach.peakElo,
      peakEloYear: coach.peakEloYear,
      currentElo: coach.currentElo,
      coachingSince: coach.coachingSince,
      formats: coach.formats,
      city: coach.city,
      levels: coach.levels,
      ageGroups: coach.ageGroups,
      specializations: coach.specializations,
      portraitUrl: coach.portraitUrl,
      bannerUrl: coach.bannerUrl,
      welcomeVideo: video == null
          ? null
          : CoachVideo(
              url: video.url,
              posterUrl: video.posterUrl,
              durationSeconds: video.durationSeconds,
              captionsUrl: video.captionsUrl,
            ),
      gallery: [
        for (final image in coach.gallery)
          CoachGalleryImage(url: image.url, caption: image.caption),
      ],
      headline: coach.headline,
      about: coach.about,
      approach: coach.approach,
      career: [
        for (final entry in coach.career)
          CoachCareerEntry(
            from: entry.from,
            to: entry.to,
            role: entry.role,
            org: entry.org,
          ),
      ],
      achievements: [
        for (final achievement in coach.achievements)
          CoachAchievement(year: achievement.year, text: achievement.text),
      ],
      player: switch (coach.player) {
        final player? => _playerOf(player),
        null => null,
      },
      teacherLinkStatus: switch (coach.teacherLinkStatus) {
        Enum$TeacherLinkStatus.REQUESTED => TeacherLinkStatus.requested,
        Enum$TeacherLinkStatus.ACTIVE => TeacherLinkStatus.active,
        _ => null,
      },
      contact: contact == null
          ? null
          : CoachContact(
              email: contact.email,
              phone: contact.phone,
              website: contact.website,
            ),
    );
  }

  /// The caller's contacts by display name, without lanes.
  Future<List<Player>> contacts() async {
    final data = await _executor.query(
      document: documentNodeQueryMyContacts,
      operationName: 'MyContacts',
      variables: const {},
      parse: Query$MyContacts.fromJson,
    );
    return [for (final player in data.myContacts) _playerOf(player)];
  }

  /// Creates or changes the caller's profile; a null or empty
  /// [displayName] keeps the current one (or the server's default). Throws
  /// [HandleTaken], [HandleInvalid], [HandleChangeTooSoon] or an `ApiError`.
  Future<Player> setProfile({
    required String handle,
    String? displayName,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSetPlayerProfile,
      operationName: 'SetPlayerProfile',
      variables: Variables$Mutation$SetPlayerProfile(
        input: Input$SetPlayerProfileInput(
          handle: handle,
          displayName: displayName,
        ),
      ).toJson(),
      parse: Mutation$SetPlayerProfile.fromJson,
    );
    final payload = data.setPlayerProfile;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      switch (error.typename) {
        case 'HandleTakenError':
          throw const HandleTaken();
        case 'HandleInvalidError':
          throw HandleInvalid(_reasonOf(error.string('reason')));
        case 'HandleChangeTooSoonError':
          throw HandleChangeTooSoon(error.instant('nextChangeAt'));
      }
      if (error.string('message') == ContentNotAllowed.messageKey) {
        throw const ContentNotAllowed();
      }
      throw error.toRejected();
    }
    final player = payload.player;
    if (player == null) throw emptyPayload('SetPlayerProfile');
    return _playerOf(player);
  }

  /// Sets the user's avatar to a bundled picture's id, or clears it (null).
  /// Throws an `ApiError`.
  Future<Player> setAvatar(String? avatar) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSetMyAvatar,
      operationName: 'SetMyAvatar',
      variables: Variables$Mutation$SetMyAvatar(
        input: Input$SetMyAvatarInput(avatar: avatar),
      ).toJson(),
      parse: Mutation$SetMyAvatar.fromJson,
    );
    final payload = data.setMyAvatar;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final player = payload.player;
    if (player == null) throw emptyPayload('SetMyAvatar');
    return _playerOf(player);
  }

  /// Uploads [image] (JPEG) as the user's photo, or removes it (null). The
  /// server crops and re-encodes it. Throws an `ApiError`
  /// (`web_api_errors.photo_invalid` for a picture it cannot read).
  Future<Player> setPhoto(Uint8List? image) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSetMyPhoto,
      operationName: 'SetMyPhoto',
      variables: Variables$Mutation$SetMyPhoto(
        input: Input$SetMyPhotoInput(
          imageBase64: image == null ? null : base64Encode(image),
        ),
      ).toJson(),
      parse: Mutation$SetMyPhoto.fromJson,
    );
    final payload = data.setMyPhoto;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final player = payload.player;
    if (player == null) throw emptyPayload('SetMyPhoto');
    return _playerOf(player);
  }

  /// The JPEG of a photo ([Player.photoId]); null when the user may not see
  /// it (any more) or it was replaced.
  Future<Uint8List?> photo(String photoId) async {
    final data = await _executor.query(
      document: documentNodeQueryPlayerPhoto,
      operationName: 'PlayerPhoto',
      variables: Variables$Query$PlayerPhoto(photoId: photoId).toJson(),
      parse: Query$PlayerPhoto.fromJson,
    );
    return switch (data.playerPhoto) {
      final photo? => base64Decode(photo.jpegBase64),
      null => null,
    };
  }

  /// Asks the person to be a contact, or accepts their request when they
  /// asked first (idempotent). Returns them with the new status. Throws
  /// [PlayerSearchRateLimited] or an `ApiError`.
  Future<Player> addContact(String playerRef) async {
    final data = await _executor.mutate(
      document: documentNodeMutationAddContact,
      operationName: 'AddContact',
      variables: Variables$Mutation$AddContact(
        input: Input$AddContactInput(playerRef: playerRef),
      ).toJson(),
      parse: Mutation$AddContact.fromJson,
    );
    final payload = data.addContact;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      if (error.typename == 'RateLimitedError') {
        throw const PlayerSearchRateLimited();
      }
      throw error.toRejected();
    }
    final player = payload.player;
    if (player == null) throw emptyPayload('AddContact');
    return _playerOf(player);
  }

  /// The user's invite code, who invited them, and whether they can still
  /// enter a code.
  Future<Invite> invite() async {
    final data = await _executor.query(
      document: documentNodeQueryMyInvite,
      operationName: 'MyInvite',
      variables: const {},
      parse: Query$MyInvite.fromJson,
    );
    final invitedBy = data.myInvite.invitedBy;
    return Invite(
      code: data.myInvite.code,
      canClaim: data.myInvite.canClaim,
      invitedBy: invitedBy == null ? null : _playerOf(invitedBy),
    );
  }

  /// The person whose invite code this is, or null. Throws
  /// [PlayerSearchRateLimited] or an `ApiError`.
  Future<Player?> playerByInviteCode(String code) async {
    try {
      final data = await _executor.query(
        document: documentNodeQueryPlayerByInviteCode,
        operationName: 'PlayerByInviteCode',
        variables: Variables$Query$PlayerByInviteCode(code: code).toJson(),
        parse: Query$PlayerByInviteCode.fromJson,
      );
      return switch (data.playerByInviteCode) {
        final player? => _playerOf(player),
        null => null,
      };
    } on ApiGraphQLError catch (error) {
      // Queries have no typed errors: the server sends the key as message.
      if (error.messages.contains(_rateLimitedKey)) {
        throw const PlayerSearchRateLimited();
      }
      rethrow;
    }
  }

  /// Enters [code] as the invite code of the person who invited the user:
  /// both become contacts at once. Returns that person. Throws
  /// [PlayerSearchRateLimited] or an `ApiError`.
  Future<Player> claimInvite(String code) async {
    final data = await _executor.mutate(
      document: documentNodeMutationClaimInvite,
      operationName: 'ClaimInvite',
      variables: Variables$Mutation$ClaimInvite(
        input: Input$ClaimInviteInput(code: code),
      ).toJson(),
      parse: Mutation$ClaimInvite.fromJson,
    );
    final payload = data.claimInvite;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      if (error.typename == 'RateLimitedError') {
        throw const PlayerSearchRateLimited();
      }
      throw error.toRejected();
    }
    final player = payload.player;
    if (player == null) throw emptyPayload('ClaimInvite');
    return _playerOf(player);
  }

  /// The open contact requests in both directions, newest first.
  Future<List<ContactRequest>> contactRequests() async {
    final data = await _executor.query(
      document: documentNodeQueryMyContactRequests,
      operationName: 'MyContactRequests',
      variables: const {},
      parse: Query$MyContactRequests.fromJson,
    );
    return [for (final request in data.myContactRequests) ?_requestOf(request)];
  }

  /// Accepts or declines an incoming contact request. Throws an `ApiError`.
  Future<void> respondContactRequest(
    String requestId, {
    required bool accept,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRespondContactRequest,
      operationName: 'RespondContactRequest',
      variables: Variables$Mutation$RespondContactRequest(
        input: Input$RespondContactRequestInput(
          requestId: requestId,
          accept: accept,
        ),
      ).toJson(),
      parse: Mutation$RespondContactRequest.fromJson,
    );
    final error = MutationError.firstOf(
      data.respondContactRequest.errors?.map((e) => e.toJson()),
    );
    if (error != null) throw error.toRejected();
  }

  /// Ends a contact on both sides, or withdraws the user's open request
  /// (idempotent). Throws an `ApiError`.
  Future<void> removeContact(String playerRef) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRemoveContact,
      operationName: 'RemoveContact',
      variables: Variables$Mutation$RemoveContact(
        input: Input$RemoveContactInput(playerRef: playerRef),
      ).toJson(),
      parse: Mutation$RemoveContact.fromJson,
    );
    final error = MutationError.firstOf(
      data.removeContact.errors?.map((e) => e.toJson()),
    );
    if (error != null) throw error.toRejected();
  }

  /// The people the user blocked, by display name.
  Future<List<Player>> blockedPlayers() async {
    final data = await _executor.query(
      document: documentNodeQueryMyBlockedPlayers,
      operationName: 'MyBlockedPlayers',
      variables: const {},
      parse: Query$MyBlockedPlayers.fromJson,
    );
    return [for (final player in data.myBlockedPlayers) _playerOf(player)];
  }

  /// Blocks the person: contact, open requests and teacher links between
  /// the two end at once (idempotent). Throws an `ApiError`.
  Future<void> blockPlayer(String playerRef) async {
    final data = await _executor.mutate(
      document: documentNodeMutationBlockPlayer,
      operationName: 'BlockPlayer',
      variables: Variables$Mutation$BlockPlayer(
        input: Input$BlockPlayerInput(playerRef: playerRef),
      ).toJson(),
      parse: Mutation$BlockPlayer.fromJson,
    );
    final error = MutationError.firstOf(
      data.blockPlayer.errors?.map((e) => e.toJson()),
    );
    if (error != null) throw error.toRejected();
  }

  /// Lifts the user's block; restores nothing (idempotent). Throws an
  /// `ApiError`.
  Future<void> unblockPlayer(String playerRef) async {
    final data = await _executor.mutate(
      document: documentNodeMutationUnblockPlayer,
      operationName: 'UnblockPlayer',
      variables: Variables$Mutation$UnblockPlayer(
        input: Input$UnblockPlayerInput(playerRef: playerRef),
      ).toJson(),
      parse: Mutation$UnblockPlayer.fromJson,
    );
    final error = MutationError.firstOf(
      data.unblockPlayer.errors?.map((e) => e.toJson()),
    );
    if (error != null) throw error.toRejected();
  }

  /// Reports the person, or one of their messages ([gameMessageId]). Throws
  /// [ReportRateLimited] or an `ApiError`.
  Future<void> reportPlayer(
    String playerRef, {
    required ReportReason reason,
    String? details,
    String? gameMessageId,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationReportPlayer,
      operationName: 'ReportPlayer',
      variables: Variables$Mutation$ReportPlayer(
        input: Input$ReportPlayerInput(
          playerRef: playerRef,
          reason: switch (reason) {
            ReportReason.harassment => Enum$PlayerReportReason.HARASSMENT,
            ReportReason.spam => Enum$PlayerReportReason.SPAM,
            ReportReason.inappropriate => Enum$PlayerReportReason.INAPPROPRIATE,
            ReportReason.other => Enum$PlayerReportReason.OTHER,
          },
          details: details,
          gameMessageId: gameMessageId,
        ),
      ).toJson(),
      parse: Mutation$ReportPlayer.fromJson,
    );
    final error = MutationError.firstOf(
      data.reportPlayer.errors?.map((e) => e.toJson()),
    );
    if (error != null) {
      if (error.typename == 'RateLimitedError') {
        throw const ReportRateLimited();
      }
      throw error.toRejected();
    }
  }

  /// The caller's open teacher links (requested and active) in both roles,
  /// newest request first; with [includeClosed] the declined and ended ones
  /// too. Links with a role or status this build does not know are left out.
  Future<List<TeacherLink>> teacherLinks({bool includeClosed = false}) async {
    final data = await _executor.query(
      document: documentNodeQueryMyTeacherLinks,
      operationName: 'MyTeacherLinks',
      variables: Variables$Query$MyTeacherLinks(includeClosed: includeClosed)
          .toJson(),
      parse: Query$MyTeacherLinks.fromJson,
    );
    return [for (final link in data.myTeacherLinks) ?_linkOf(link)];
  }

  /// The caller asks the contact [playerRef] to be their teacher. Throws
  /// [TeacherRequestTooSoon], [TeacherRequestRateLimited] or an `ApiError`.
  Future<TeacherLink> requestTeacher(
    String playerRef, {
    required bool shareProfile,
    required bool sharePreps,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRequestTeacher,
      operationName: 'RequestTeacher',
      variables: Variables$Mutation$RequestTeacher(
        input: Input$RequestTeacherInput(
          playerRef: playerRef,
          shareProfile: shareProfile,
          sharePreps: sharePreps,
        ),
      ).toJson(),
      parse: Mutation$RequestTeacher.fromJson,
    );
    final payload = data.requestTeacher;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      switch (error.typename) {
        case 'TeacherRequestTooSoonError':
          throw TeacherRequestTooSoon(error.instant('allowedAt'));
        case 'RateLimitedError':
          throw const TeacherRequestRateLimited();
      }
      throw error.toRejected();
    }
    return _requireLink(payload.mobileTeacherLink, 'RequestTeacher');
  }

  /// The teacher accepts or declines a request. Throws an `ApiError`.
  Future<TeacherLink> respondTeacherRequest(
    String linkId, {
    required bool accept,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRespondTeacherRequest,
      operationName: 'RespondTeacherRequest',
      variables: Variables$Mutation$RespondTeacherRequest(
        input: Input$RespondTeacherRequestInput(linkId: linkId, accept: accept),
      ).toJson(),
      parse: Mutation$RespondTeacherRequest.fromJson,
    );
    final payload = data.respondTeacherRequest;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    return _requireLink(payload.mobileTeacherLink, 'RespondTeacherRequest');
  }

  /// The student changes what the teacher sees; null leaves a switch as it
  /// is. Throws an `ApiError`.
  Future<TeacherLink> setTeacherLinkSharing(
    String linkId, {
    bool? shareProfile,
    bool? sharePreps,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSetTeacherLinkSharing,
      operationName: 'SetTeacherLinkSharing',
      variables: Variables$Mutation$SetTeacherLinkSharing(
        input: Input$SetTeacherLinkSharingInput(
          linkId: linkId,
          shareProfile: shareProfile,
          sharePreps: sharePreps,
        ),
      ).toJson(),
      parse: Mutation$SetTeacherLinkSharing.fromJson,
    );
    final payload = data.setTeacherLinkSharing;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    return _requireLink(payload.mobileTeacherLink, 'SetTeacherLinkSharing');
  }

  /// Ends an active link (either side) or withdraws a request (the
  /// student). Idempotent. Throws an `ApiError`.
  Future<void> endTeacherLink(String linkId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationEndTeacherLink,
      operationName: 'EndTeacherLink',
      variables: Variables$Mutation$EndTeacherLink(
        input: Input$EndTeacherLinkInput(linkId: linkId),
      ).toJson(),
      parse: Mutation$EndTeacherLink.fromJson,
    );
    final error = MutationError.firstOf(
      data.endTeacherLink.errors?.map((e) => e.toJson()),
    );
    if (error != null) throw error.toRejected();
  }

  // ---- Phase 2: games shared one by one (TEACH-8) ----

  /// The teacher links one of the caller's games is shared on; empty when the
  /// game is gone. Throws an `ApiError`.
  Future<List<String>> gameShares(String gameId) async {
    final data = await _executor.query(
      document: documentNodeQueryGameTeacherShares,
      operationName: 'GameTeacherShares',
      variables: Variables$Query$GameTeacherShares(id: gameId).toJson(),
      parse: Query$GameTeacherShares.fromJson,
    );
    return data.myChessGameById?.sharedWithLinkIds ?? const [];
  }

  /// The student shares one of their games with the teacher of [linkId];
  /// returns the links it is shared on now. Throws an `ApiError`.
  Future<List<String>> shareGame(String linkId, String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationShareGameWithTeacher,
      operationName: 'ShareGameWithTeacher',
      variables: Variables$Mutation$ShareGameWithTeacher(
        input: Input$ShareGameWithTeacherInput(
          linkId: linkId,
          chessGameId: gameId,
        ),
      ).toJson(),
      parse: Mutation$ShareGameWithTeacher.fromJson,
    );
    final payload = data.shareGameWithTeacher;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final game = payload.chessGame;
    if (game == null) throw emptyPayload('ShareGameWithTeacher');
    return game.sharedWithLinkIds;
  }

  /// The student takes a game back from the teacher of [linkId]; returns the
  /// links it is still shared on. Throws an `ApiError`.
  Future<List<String>> unshareGame(String linkId, String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationUnshareGame,
      operationName: 'UnshareGame',
      variables: Variables$Mutation$UnshareGame(
        input: Input$UnshareGameInput(linkId: linkId, chessGameId: gameId),
      ).toJson(),
      parse: Mutation$UnshareGame.fromJson,
    );
    final payload = data.unshareGame;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final game = payload.chessGame;
    if (game == null) throw emptyPayload('UnshareGame');
    return game.sharedWithLinkIds;
  }

  /// One student of the caller; null unless the caller is the teacher on
  /// this active link. Throws an `ApiError`.
  Future<StudentOverview?> studentOverview(
    String linkId, {
    required int utcOffsetMinutes,
    required String language,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryStudentOverview,
      operationName: 'StudentOverview',
      variables: Variables$Query$StudentOverview(
        linkId: linkId,
        utcOffsetMinutes: utcOffsetMinutes,
        language: language,
      ).toJson(),
      parse: Query$StudentOverview.fromJson,
    );
    final overview = data.studentOverview;
    final link = overview == null ? null : _linkOf(overview.link);
    if (overview == null || link == null) return null;
    final rewards = overview.rewards;
    return StudentOverview(
      link: link,
      streakDays: rewards?.streakDays,
      longestStreakDays: rewards?.longestStreakDays,
      levels: rewards == null
          ? null
          : [
              for (final l in rewards.levels)
                if (rewardLaneOf(l.lane) case final lane
                    when lane != RewardLane.unknown)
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
      tacticsRating: overview.tacticsRating,
    );
  }

  /// One page of the games the student of [linkId] shares with the caller,
  /// newest first. Throws an `ApiError`.
  Future<GamesPage> studentGames(
    String linkId, {
    String? search,
    int first = 20,
    String? after,
  }) async {
    final trimmed = search?.trim();
    final data = await _executor.query(
      document: documentNodeQueryStudentGames,
      operationName: 'StudentGames',
      variables: Variables$Query$StudentGames(
        linkId: linkId,
        search: trimmed == null || trimmed.isEmpty ? null : trimmed,
        first: first.clamp(1, 50),
        after: after,
      ).toJson(),
      parse: Query$StudentGames.fromJson,
    );
    final connection = data.studentGames;
    return GamesPage(
      games: List.unmodifiable([
        for (final node in connection?.nodes ?? const <Fragment$GameFields>[])
          gameSummaryOf(node),
      ]),
      totalCount: connection?.totalCount ?? 0,
      hasNextPage: connection?.pageInfo.hasNextPage ?? false,
      endCursor: connection?.pageInfo.endCursor,
    );
  }

  /// One page of the caller's own games shared on [linkId] (the caller is
  /// its student), the most recently shared first. Throws an `ApiError`.
  Future<GamesPage> mySharedGames(
    String linkId, {
    int first = 20,
    String? after,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryMySharedGames,
      operationName: 'MySharedGames',
      variables: Variables$Query$MySharedGames(
        linkId: linkId,
        first: first.clamp(1, 50),
        after: after,
      ).toJson(),
      parse: Query$MySharedGames.fromJson,
    );
    final connection = data.mySharedGames;
    return GamesPage(
      games: List.unmodifiable([
        for (final node in connection?.nodes ?? const <Fragment$GameFields>[])
          gameSummaryOf(node),
      ]),
      totalCount: connection?.totalCount ?? 0,
      hasNextPage: connection?.pageInfo.hasNextPage ?? false,
      endCursor: connection?.pageInfo.endCursor,
    );
  }

  /// One game the student of [linkId] shares with the caller; null otherwise.
  /// Throws an `ApiError`.
  Future<GameSummary?> studentGame(String linkId, String gameId) async {
    final data = await _executor.query(
      document: documentNodeQueryStudentGame,
      operationName: 'StudentGame',
      variables: Variables$Query$StudentGame(
        linkId: linkId,
        chessGameId: gameId,
      ).toJson(),
      parse: Query$StudentGame.fromJson,
    );
    final game = data.studentGame;
    return game == null ? null : gameSummaryOf(game);
  }

  /// The latest finished analysis of a shared game; null when there is none
  /// or the game is not shared (any more). Throws an `ApiError`.
  Future<FetchedAnalysis?> studentGameAnalysis(
    String linkId,
    String gameId,
  ) async {
    final data = await _executor.query(
      document: documentNodeQueryStudentGameAnalysis,
      operationName: 'StudentGameAnalysis',
      variables: Variables$Query$StudentGameAnalysis(
        linkId: linkId,
        chessGameId: gameId,
      ).toJson(),
      parse: Query$StudentGameAnalysis.fromJson,
    );
    final analysis = data.studentGameAnalysis;
    if (analysis == null) return null;
    return AnalysisApi.fetchedOf(
      id: analysis.id,
      gameId: analysis.chessGameId,
      schemaVersion: analysis.schemaVersion,
      schemaMinor: analysis.schemaMinor,
      createdAt: analysis.createdAt,
      document: analysis.document,
    );
  }

  /// The student's preps the caller sees: the ones they made for the student
  /// (drafts too), and the others when the student shares their preps.
  /// Throws an `ApiError`.
  Future<List<GamePrep>> studentPreps(String linkId) async {
    final data = await _executor.query(
      document: documentNodeQueryStudentPreps,
      operationName: 'StudentPreps',
      variables: Variables$Query$StudentPreps(linkId: linkId).toJson(),
      parse: Query$StudentPreps.fromJson,
    );
    return [for (final prep in data.studentPreps) GamePrepApi.prepOf(prep)];
  }

  /// One of the student's preps with their drill progress, as [studentPreps]
  /// lists them; null otherwise. Throws an `ApiError`.
  Future<GamePrep?> studentPrep(String linkId, String prepId) async {
    final data = await _executor.query(
      document: documentNodeQueryStudentPrep,
      operationName: 'StudentPrep',
      variables: Variables$Query$StudentPrep(
        linkId: linkId,
        prepId: prepId,
      ).toJson(),
      parse: Query$StudentPrep.fromJson,
    );
    final prep = data.studentPrep;
    if (prep == null) return null;
    return GamePrepApi.prepOf(
      prep,
      progress: [
        for (final p
            in prep.progress ?? const <Fragment$GamePrepPositionFields>[])
          GamePrepApi.progressOf(p),
      ],
    );
  }

  // ---- Phase 5: preps from the teacher (TEACH-17) ----

  /// Creates ([GamePrepDraft.id] null) or changes a prep the caller makes for
  /// the student of [linkId]; it is the caller's draft until [shareStudentPrep].
  /// Throws [PrepPgnInvalid], [ContentNotAllowed], [TeacherRequestRateLimited]
  /// or an `ApiError`.
  Future<GamePrep> saveStudentPrep(String linkId, GamePrepDraft draft) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSaveStudentPrep,
      operationName: 'SaveStudentPrep',
      variables: Variables$Mutation$SaveStudentPrep(
        input: Input$SaveStudentPrepInput(
          linkId: linkId,
          id: draft.id,
          title: draft.title,
          color: playerColorToWire(draft.color),
          gameDate: draft.gameDate?.toIso(),
          opponentName: draft.opponentName,
          opponentRating: draft.opponentRating,
          notes: draft.notes,
          pgn: draft.pgn,
        ),
      ).toJson(),
      parse: Mutation$SaveStudentPrep.fromJson,
    );
    final payload = data.saveStudentPrep;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      if (error.typename == 'PgnInvalidError') {
        throw PrepPgnInvalid(
          moveNumber: error.integer('moveNumber'),
          san: error.string('san'),
        );
      }
      _throwTeachingError(error);
    }
    final prep = payload.mobileGamePrep;
    if (prep == null) throw emptyPayload('SaveStudentPrep');
    return GamePrepApi.prepOf(prep);
  }

  /// Gives a saved prep with lines to the student, who gets a push the first
  /// time. Throws [PrepEmpty] or an `ApiError`.
  Future<GamePrep> shareStudentPrep(String linkId, String prepId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationShareStudentPrep,
      operationName: 'ShareStudentPrep',
      variables: Variables$Mutation$ShareStudentPrep(
        input: Input$ShareStudentPrepInput(linkId: linkId, id: prepId),
      ).toJson(),
      parse: Mutation$ShareStudentPrep.fromJson,
    );
    final payload = data.shareStudentPrep;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) _throwTeachingError(error);
    final prep = payload.mobileGamePrep;
    if (prep == null) throw emptyPayload('ShareStudentPrep');
    return GamePrepApi.prepOf(prep);
  }

  /// Removes a prep the caller made for the student. Idempotent. Throws an
  /// `ApiError`.
  Future<void> deleteStudentPrep(String linkId, String prepId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationDeleteStudentPrep,
      operationName: 'DeleteStudentPrep',
      variables: Variables$Mutation$DeleteStudentPrep(
        input: Input$DeleteStudentPrepInput(linkId: linkId, id: prepId),
      ).toJson(),
      parse: Mutation$DeleteStudentPrep.fromJson,
    );
    final error = MutationError.firstOf(
      data.deleteStudentPrep.errors?.map((e) => e.toJson()),
    );
    if (error != null) _throwTeachingError(error);
  }

  // ---- Phase 3: comments on games and the thread (TEACH-11, TEACH-12) ----

  /// A game the student of [linkId] shares, with its moves and the caller's
  /// comments so far; null when it is not shared (any more). Throws an
  /// `ApiError`.
  Future<AnnotationDraft?> annotationDraft(String linkId, String gameId) async {
    final data = await _executor.query(
      document: documentNodeQueryStudentGameForAnnotation,
      operationName: 'StudentGameForAnnotation',
      variables: Variables$Query$StudentGameForAnnotation(
        linkId: linkId,
        chessGameId: gameId,
      ).toJson(),
      parse: Query$StudentGameForAnnotation.fromJson,
    );
    final game = data.studentGame;
    if (game == null) return null;
    return AnnotationDraft(
      game: gameSummaryOf(game),
      rawPgn: game.rawPgn,
      startingFen: game.startingFen,
      annotation: switch (data.studentGameAnnotation) {
        final annotation? => _annotationOf(annotation),
        null => null,
      },
    );
  }

  /// The published comments of the caller's teachers on one of their games.
  /// Throws an `ApiError`.
  Future<GameAnnotations> gameAnnotations(String gameId) async {
    final data = await _executor.query(
      document: documentNodeQueryGameAnnotations,
      operationName: 'GameAnnotations',
      variables: Variables$Query$GameAnnotations(chessGameId: gameId).toJson(),
      parse: Query$GameAnnotations.fromJson,
    );
    final game = data.myChessGameById;
    return GameAnnotations(
      annotations: [for (final a in data.gameAnnotations) _annotationOf(a)],
      startingFen: game?.startingFen,
      playerColor: game == null ? null : playerColorOf(game.playerColor),
    );
  }

  /// Saves the caller's comments on a shared game. Throws
  /// [AnnotationPgnInvalid], [AnnotationNotTheGame], [GameNotShared] or an
  /// `ApiError`.
  Future<GameAnnotation> saveAnnotation(
    String linkId,
    String gameId,
    String pgn,
  ) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSaveGameAnnotation,
      operationName: 'SaveGameAnnotation',
      variables: Variables$Mutation$SaveGameAnnotation(
        input: Input$SaveGameAnnotationInput(
          linkId: linkId,
          chessGameId: gameId,
          pgn: pgn,
        ),
      ).toJson(),
      parse: Mutation$SaveGameAnnotation.fromJson,
    );
    final payload = data.saveGameAnnotation;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) {
      if (error.typename == 'PgnInvalidError') {
        throw AnnotationPgnInvalid(
          moveNumber: error.integer('moveNumber'),
          san: error.string('san'),
        );
      }
      _throwTeachingError(error);
    }
    final annotation = payload.mobileGameAnnotation;
    if (annotation == null) throw emptyPayload('SaveGameAnnotation');
    return _annotationOf(annotation);
  }

  /// Shows the caller's saved comments to the student. Throws
  /// [GameNotShared] or an `ApiError`.
  Future<GameAnnotation> publishAnnotation(String linkId, String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationPublishGameAnnotation,
      operationName: 'PublishGameAnnotation',
      variables: Variables$Mutation$PublishGameAnnotation(
        input: Input$PublishGameAnnotationInput(
          linkId: linkId,
          chessGameId: gameId,
        ),
      ).toJson(),
      parse: Mutation$PublishGameAnnotation.fromJson,
    );
    final payload = data.publishGameAnnotation;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) _throwTeachingError(error);
    final annotation = payload.mobileGameAnnotation;
    if (annotation == null) throw emptyPayload('PublishGameAnnotation');
    return _annotationOf(annotation);
  }

  /// Removes the caller's comments from a shared game. Throws
  /// [GameNotShared] or an `ApiError`.
  Future<void> deleteAnnotation(String linkId, String gameId) async {
    final data = await _executor.mutate(
      document: documentNodeMutationDeleteGameAnnotation,
      operationName: 'DeleteGameAnnotation',
      variables: Variables$Mutation$DeleteGameAnnotation(
        input: Input$DeleteGameAnnotationInput(
          linkId: linkId,
          chessGameId: gameId,
        ),
      ).toJson(),
      parse: Mutation$DeleteGameAnnotation.fromJson,
    );
    final error = MutationError.firstOf(
      data.deleteGameAnnotation.errors?.map((e) => e.toJson()),
    );
    if (error != null) _throwTeachingError(error);
  }

  /// The caller's threads with a message, the newest first: on [linkId], or
  /// on all their links. Throws an `ApiError`.
  Future<List<GameMessageThread>> gameMessageThreads({String? linkId}) async {
    final data = await _executor.query(
      document: documentNodeQueryGameMessageThreads,
      operationName: 'GameMessageThreads',
      variables: Variables$Query$GameMessageThreads(linkId: linkId).toJson(),
      parse: Query$GameMessageThreads.fromJson,
    );
    return [for (final t in data.gameMessageThreads) _threadOf(t)];
  }

  /// The caller has read the thread; returns it with no unread messages, or
  /// null when it has none. Throws [GameNotShared] or an `ApiError`.
  Future<GameMessageThread?> markGameMessagesRead(
    String linkId,
    String gameId,
  ) async {
    final data = await _executor.mutate(
      document: documentNodeMutationMarkGameMessagesRead,
      operationName: 'MarkGameMessagesRead',
      variables: Variables$Mutation$MarkGameMessagesRead(
        input: Input$MarkGameMessagesReadInput(
          linkId: linkId,
          chessGameId: gameId,
        ),
      ).toJson(),
      parse: Mutation$MarkGameMessagesRead.fromJson,
    );
    final payload = data.markGameMessagesRead;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) _throwTeachingError(error);
    return switch (payload.gameMessageThread) {
      final thread? => _threadOf(thread),
      null => null,
    };
  }

  /// The newest [limit] items teachers sent the caller, with the counts.
  /// Throws an `ApiError`.
  ///
  /// [before] is the previous page's [CoachInbox.nextBefore].
  Future<CoachInbox> coachInbox({
    int limit = 10,
    DateTime? before,
    CoachInboxFilter filter = CoachInboxFilter.all,
  }) async {
    final data = await _executor.query(
      document: documentNodeQueryCoachInbox,
      operationName: 'CoachInbox',
      variables: Variables$Query$CoachInbox(
        limit: limit,
        before: before,
        kind: switch (filter) {
          CoachInboxFilter.all => null,
          CoachInboxFilter.comments => Enum$TeachingItemKind.ANNOTATION,
          CoachInboxFilter.preps => Enum$TeachingItemKind.PREP,
        },
      ).toJson(),
      parse: Query$CoachInbox.fromJson,
    );
    return CoachInbox(
      items: [for (final i in data.coachInbox.items) _coachItemOf(i)],
      summary: _coachSummaryOf(data.coachInboxSummary),
      nextBefore: data.coachInbox.nextBefore,
    );
  }

  /// The caller opened a teacher's comments ([annotationId]) or prep
  /// ([prepId]); returns the new counts. Throws an `ApiError`.
  Future<CoachInboxSummary> markCoachItemSeen({
    String? annotationId,
    String? prepId,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationMarkCoachItemSeen,
      operationName: 'MarkCoachItemSeen',
      variables: Variables$Mutation$MarkCoachItemSeen(
        input: Input$MarkCoachItemSeenInput(
          annotationId: annotationId,
          prepId: prepId,
        ),
      ).toJson(),
      parse: Mutation$MarkCoachItemSeen.fromJson,
    );
    final payload = data.markCoachItemSeen;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) _throwTeachingError(error);
    final summary = payload.coachInboxSummary;
    if (summary == null) throw emptyPayload('MarkCoachItemSeen');
    return _coachSummaryOf(summary);
  }

  static CoachInboxItem _coachItemOf(Fragment$CoachInboxItemFields i) =>
      CoachInboxItem(
        isPrep: i.kind == Enum$TeachingItemKind.PREP,
        teacher: switch (i.teacher) {
          final teacher? => _playerOf(teacher),
          null => null,
        },
        at: i.at,
        isNew: i.isNew,
        updated: i.updated,
        annotationId: i.annotationId,
        gameId: i.chessGameId,
        whiteName: i.whiteName,
        blackName: i.blackName,
        playerColor: switch (i.playerColor) {
          final color? => playerColorOf(color),
          null => null,
        },
        commentCount: i.commentCount,
        firstComment: i.firstComment,
        firstCommentMove: i.firstCommentMove,
        prepId: i.prepId,
        prepTitle: i.prepTitle,
        opponentName: i.opponentName,
        gameDate: i.gameDate,
      );

  static CoachInboxSummary _coachSummaryOf(
    Fragment$CoachInboxSummaryFields s,
  ) => CoachInboxSummary(
    newComments: s.newComments,
    newPreps: s.newPreps,
    total: s.totalCount,
  );

  static GameMessageThread _threadOf(Fragment$GameMessageThreadFields t) =>
      GameMessageThread(
        linkId: t.linkId,
        gameId: t.chessGameId,
        messageCount: t.messageCount,
        unreadCount: t.unreadCount,
        latest: _messageOf(t.latestMessage),
        whiteName: t.whiteName,
        blackName: t.blackName,
      );

  /// The thread about a shared game, oldest first. Throws an `ApiError`.
  Future<List<GameMessage>> gameMessages(String linkId, String gameId) async {
    final data = await _executor.query(
      document: documentNodeQueryGameMessages,
      operationName: 'GameMessages',
      variables: Variables$Query$GameMessages(
        linkId: linkId,
        chessGameId: gameId,
      ).toJson(),
      parse: Query$GameMessages.fromJson,
    );
    return [for (final m in data.gameMessages) _messageOf(m)];
  }

  /// Writes in the thread. Throws [GameNotShared],
  /// [TeacherRequestRateLimited] when over the budget, or an `ApiError`.
  Future<GameMessage> sendGameMessage(
    String linkId,
    String gameId,
    String body, {
    int? ply,
  }) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSendGameMessage,
      operationName: 'SendGameMessage',
      variables: Variables$Mutation$SendGameMessage(
        input: Input$SendGameMessageInput(
          linkId: linkId,
          chessGameId: gameId,
          body: body,
          ply: ply,
        ),
      ).toJson(),
      parse: Mutation$SendGameMessage.fromJson,
    );
    final payload = data.sendGameMessage;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) _throwTeachingError(error);
    final message = payload.mobileGameMessage;
    if (message == null) throw emptyPayload('SendGameMessage');
    return _messageOf(message);
  }

  static Never _throwTeachingError(MutationError error) {
    switch (error.typename) {
      case 'RateLimitedError':
        throw const TeacherRequestRateLimited();
    }
    switch (error.string('message')) {
      case 'web_api_errors.annotation_not_the_game':
        throw const AnnotationNotTheGame();
      case 'web_api_errors.game_not_shared':
        throw const GameNotShared();
      case 'web_api_errors.game_prep_empty':
        throw const PrepEmpty();
      case ContentNotAllowed.messageKey:
        throw const ContentNotAllowed();
    }
    throw error.toRejected();
  }

  static GameAnnotation _annotationOf(Fragment$GameAnnotationFields a) =>
      GameAnnotation(
        id: a.id,
        gameId: a.chessGameId,
        linkId: a.linkId,
        teacher: switch (a.teacher) {
          final teacher? => _playerOf(teacher),
          null => null,
        },
        pgn: a.pgn,
        nodes: a.nodes,
        version: a.version,
        publishedAt: a.publishedAt,
        updatedAt: a.updatedAt,
        seenAt: a.seenAt,
      );

  static GameMessage _messageOf(Fragment$GameMessageFields m) => GameMessage(
    id: m.id,
    gameId: m.chessGameId,
    linkId: m.linkId,
    author: switch (m.author) {
      final author? => _playerOf(author),
      null => null,
    },
    mine: m.mine,
    body: m.body,
    ply: m.ply,
    createdAt: m.createdAt,
  );

  static TeacherLink _requireLink(
    Fragment$TeacherLinkFields? link,
    String operation,
  ) {
    final known = link == null ? null : _linkOf(link);
    if (known == null) throw emptyPayload(operation);
    return known;
  }

  static TeacherLink? _linkOf(Fragment$TeacherLinkFields link) {
    final role = switch (link.role) {
      Enum$TeacherLinkRole.TEACHER => TeacherLinkRole.teacher,
      Enum$TeacherLinkRole.STUDENT => TeacherLinkRole.student,
      Enum$TeacherLinkRole.$unknown => null,
    };
    final status = switch (link.status) {
      Enum$TeacherLinkStatus.REQUESTED => TeacherLinkStatus.requested,
      Enum$TeacherLinkStatus.ACTIVE => TeacherLinkStatus.active,
      Enum$TeacherLinkStatus.DECLINED => TeacherLinkStatus.declined,
      Enum$TeacherLinkStatus.ENDED => TeacherLinkStatus.ended,
      Enum$TeacherLinkStatus.$unknown => null,
    };
    if (role == null || status == null) return null;
    return TeacherLink(
      id: link.id,
      role: role,
      other: switch (link.other) {
        final other? => _playerOf(other),
        null => null,
      },
      status: status,
      shareProfile: link.shareProfile,
      sharePreps: link.sharePreps,
      requestedAt: link.requestedAt,
      respondedAt: link.respondedAt,
      endedAt: link.endedAt,
    );
  }

  /// A person as every operation selects them (`PlayerFields`), without
  /// lanes; also for the daily games' opponents.
  static Player playerOf(Fragment$PlayerFields player) => _playerOf(player);

  static Player _playerOf(
    Fragment$PlayerFields player, {
    List<PlayerLane>? lanes,
  }) => Player(
    playerRef: player.playerRef,
    handle: player.handle,
    displayName: player.displayName,
    isContact: player.isContact,
    contactStatus: switch (player.contactStatus) {
      Enum$PlayerContactStatus.NONE => ContactStatus.none,
      Enum$PlayerContactStatus.REQUEST_SENT => ContactStatus.requestSent,
      Enum$PlayerContactStatus.REQUEST_RECEIVED =>
        ContactStatus.requestReceived,
      Enum$PlayerContactStatus.CONTACT => ContactStatus.contact,
      // A newer status: fall back to what isContact says.
      Enum$PlayerContactStatus.$unknown => null,
    },
    blockedByMe: player.blockedByMe,
    lanes: lanes,
    avatar: player.avatar,
    photoId: player.photoId,
    coachSlug: player.coachSlug,
  );

  /// Null for a direction this build does not know.
  static ContactRequest? _requestOf(Fragment$ContactRequestFields request) {
    final incoming = switch (request.direction) {
      Enum$ContactRequestDirection.INCOMING => true,
      Enum$ContactRequestDirection.OUTGOING => false,
      Enum$ContactRequestDirection.$unknown => null,
    };
    if (incoming == null) return null;
    return ContactRequest(
      id: request.id,
      incoming: incoming,
      other: _playerOf(request.other),
      requestedAt: request.requestedAt,
    );
  }

  static HandleInvalidReason? _reasonOf(String? wire) => switch (wire) {
    'TOO_SHORT' => HandleInvalidReason.tooShort,
    'TOO_LONG' => HandleInvalidReason.tooLong,
    'CHARACTERS' => HandleInvalidReason.characters,
    'START' => HandleInvalidReason.start,
    'RESERVED' => HandleInvalidReason.reserved,
    _ => null,
  };
}
