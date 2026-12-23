// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:typed_data';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/coach_directory_models.dart';
import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/api/teaching_api.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/push/push_hooks.dart';
import 'package:bogner_chess/features/analysis_status/domain/mobile_config_provider.dart';
import 'package:bogner_chess/features/library/domain/games_repository.dart';
import 'package:bogner_chess/features/library/domain/owner.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The user's own public profile; null until they chose a username.
final myPlayerProfileProvider = FutureProvider.autoDispose<Player?>((ref) {
  ref.watch(authStateProvider);
  return ref.read(teachingApiProvider).myProfile();
});

/// A coach of the directory in [language] (the app's language code); null
/// when there is none or it was taken out. Loads again on a teaching push: an
/// accepted request brings the contact.
final coachProfileProvider = FutureProvider.autoDispose
    .family<CoachProfile?, ({String slug, String language})>((ref, key) {
      ref
        ..watch(authStateProvider)
        ..watch(teachingPushTickProvider);
      return ref
          .read(teachingApiProvider)
          .coachProfile(key.slug, language: key.language);
    });

/// The server flag that shows "Invite friends" and "Who invited you?". Off
/// until the app is in the App Store: an invite needs somewhere to lead.
const String kInviteFriendsFlag = 'invite_friends';

final inviteFriendsEnabledProvider = Provider<bool>(
  (ref) =>
      ref.watch(mobileConfigProvider).value?.isEnabled(kInviteFriendsFlag) ??
      false,
);

/// The user's invite code, who invited them, and whether they can still
/// enter a code.
final myInviteProvider = FutureProvider.autoDispose<Invite>((ref) {
  ref.watch(authStateProvider);
  return ref.read(teachingApiProvider).invite();
});

/// The user's contacts by display name. Loads again on a teaching push (an
/// accepted request).
final contactsProvider = FutureProvider.autoDispose<List<Player>>((ref) {
  ref
    ..watch(authStateProvider)
    ..watch(teachingPushTickProvider);
  return ref.read(teachingApiProvider).contacts();
});

/// The open contact requests in both directions, newest first. Loads again
/// on a teaching push and when the app comes back to the foreground.
final contactRequestsProvider =
    FutureProvider.autoDispose<List<ContactRequest>>((ref) {
      ref
        ..watch(authStateProvider)
        ..watch(teachingPushTickProvider);
      final foreground = AppForeground(onResume: ref.invalidateSelf);
      ref.onDispose(foreground.dispose);
      return ref.read(teachingApiProvider).contactRequests();
    });

/// How many people ask the user something: to be their contact, or to be
/// their teacher. 0 while loading.
final incomingContactRequestCountProvider = Provider.autoDispose<int>(
  (ref) =>
      (ref
              .watch(contactRequestsProvider)
              .value
              ?.where((request) => request.incoming)
              .length ??
          0) +
      (ref
              .watch(teacherLinksProvider)
              .value
              ?.where(
                (link) =>
                    link.role == TeacherLinkRole.teacher &&
                    link.status == TeacherLinkStatus.requested,
              )
              .length ??
          0),
);

/// The person with exactly this (normalized) username, with their lanes;
/// null when no one has it.
final playerByHandleProvider = FutureProvider.autoDispose
    .family<Player?, String>((ref, handle) {
      ref.watch(authStateProvider);
      return ref.read(teachingApiProvider).playerByHandle(handle);
    });

/// The JPEG of a profile photo ([Player.photoId]); null when the user may
/// not see it. Kept once loaded (the bytes behind an id never change) until
/// the account changes or a contact ends, which is when a photo stops being
/// the user's to see; a failed load is tried again the next time it is shown.
final playerPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>((ref, photoId) async {
      // Signed out, or another account: nothing of the last one stays.
      ref.watch(authStateProvider);
      final bytes = await ref.read(teachingApiProvider).photo(photoId);
      ref.keepAlive();
      return bytes;
    });

/// The photos this device uploaded in this session, by the id the server
/// gave them: shown at once, without loading back what was just sent. The
/// bytes are what was picked, so not yet cropped to the square.
final uploadedPhotosProvider = Provider<Map<String, Uint8List>>((ref) {
  // Another account starts empty.
  ref.watch(authStateProvider);
  return {};
});

/// The people the user blocked, by display name.
final blockedPlayersProvider = FutureProvider.autoDispose<List<Player>>((ref) {
  ref.watch(authStateProvider);
  return ref.read(teachingApiProvider).blockedPlayers();
});

/// The open teacher links in both roles, newest request first. Loads again
/// on a teaching push and when the app comes back to the foreground.
final teacherLinksProvider = FutureProvider.autoDispose<List<TeacherLink>>((
  ref,
) {
  ref
    ..watch(authStateProvider)
    ..watch(teachingPushTickProvider);
  final foreground = AppForeground(onResume: ref.invalidateSelf);
  ref.onDispose(foreground.dispose);
  return ref.read(teachingApiProvider).teacherLinks();
});

/// All of the caller's links, the declined and ended ones too: a teacher keeps
/// reading what was shared on an ended link.
final allTeacherLinksProvider = FutureProvider.autoDispose<List<TeacherLink>>((
  ref,
) {
  ref
    ..watch(authStateProvider)
    ..watch(teachingPushTickProvider);
  return ref.read(teachingApiProvider).teacherLinks(includeClosed: true);
});

/// One of the caller's links by id, in any state; null while loading or
/// unknown.
final teacherLinkByIdProvider = Provider.autoDispose
    .family<TeacherLink?, String>(
      (ref, linkId) => ref
          .watch(allTeacherLinksProvider)
          .value
          ?.where((link) => link.id == linkId)
          .firstOrNull,
    );

/// True when the lessons on [linkId] ended: both sides only read, the
/// teacher what was shared, the student what the teacher wrote.
final teacherLinkEndedProvider = Provider.autoDispose.family<bool, String>(
  (ref, linkId) =>
      ref.watch(teacherLinkByIdProvider(linkId))?.status ==
      TeacherLinkStatus.ended,
);

/// The caller's former students: the newest ended link per student, unless
/// the student has an open link with the caller again.
final formerStudentsProvider = Provider.autoDispose<List<TeacherLink>>((ref) {
  final all = ref.watch(allTeacherLinksProvider).value ?? <TeacherLink>[];
  final current = {
    for (final link in all)
      if (link.role == TeacherLinkRole.teacher &&
          link.status != TeacherLinkStatus.ended &&
          link.status != TeacherLinkStatus.declined)
        link.other?.playerRef,
  };
  final seen = <String?>{};
  return [
    for (final link
        in [...all]..sort(
          (a, b) => (b.endedAt ?? b.requestedAt).compareTo(
            a.endedAt ?? a.requestedAt,
          ),
        ))
      if (link.role == TeacherLinkRole.teacher &&
          link.status == TeacherLinkStatus.ended &&
          !current.contains(link.other?.playerRef) &&
          seen.add(link.other?.playerRef))
        link,
  ];
});

/// The caller's active teachers: the links on which they are the student.
final myTeachersProvider = Provider.autoDispose<List<TeacherLink>>(
  (ref) => [
    for (final link in ref.watch(teacherLinksProvider).value ?? <TeacherLink>[])
      if (link.role == TeacherLinkRole.student &&
          link.status == TeacherLinkStatus.active)
        link,
  ],
);

/// The teacher links one of the caller's games is shared on.
final gameSharesProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, gameId) {
      ref.watch(authStateProvider);
      return ref.read(teachingApiProvider).gameShares(gameId);
    });

/// One student of the caller, for the student page, worded in [language]
/// (the app's language code), like `rewardsProvider`.
final studentOverviewProvider = FutureProvider.autoDispose
    .family<StudentOverview?, ({String linkId, String language})>((ref, key) {
      ref.watch(authStateProvider);
      return ref
          .read(teachingApiProvider)
          .studentOverview(
            key.linkId,
            utcOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
            language: key.language,
          );
    });

/// The student's preps the teacher sees: their own for the student always,
/// the others when the student shares their preps.
final studentPrepsProvider = FutureProvider.autoDispose
    .family<List<GamePrep>, String>((ref, linkId) {
      ref.watch(authStateProvider);
      return ref.read(teachingApiProvider).studentPreps(linkId);
    });

/// One of the student's preps with its drill progress.
final studentPrepProvider = FutureProvider.autoDispose
    .family<GamePrep?, ({String linkId, String prepId})>((ref, key) {
      ref.watch(authStateProvider);
      return ref.read(teachingApiProvider).studentPrep(key.linkId, key.prepId);
    });

typedef SharedGameKey = ({String linkId, String gameId});

/// A shared game with its moves and the teacher's comments so far, for the
/// teacher's editor.
final annotationDraftProvider = FutureProvider.autoDispose
    .family<AnnotationDraft?, SharedGameKey>((ref, key) {
      ref.watch(authStateProvider);
      return ref
          .read(teachingApiProvider)
          .annotationDraft(key.linkId, key.gameId);
    });

/// The published comments of the user's teachers on one of their games;
/// reloads on a teaching push.
final gameAnnotationsProvider = FutureProvider.autoDispose
    .family<GameAnnotations, String>((ref, gameId) {
      ref
        ..watch(authStateProvider)
        ..watch(teachingPushTickProvider);
      return ref.read(teachingApiProvider).gameAnnotations(gameId);
    });

/// The thread about a shared game; reloads on a teaching push and when the
/// app comes back.
final gameMessagesProvider = FutureProvider.autoDispose
    .family<List<GameMessage>, SharedGameKey>((ref, key) {
      ref
        ..watch(authStateProvider)
        ..watch(teachingPushTickProvider);
      final foreground = AppForeground(onResume: ref.invalidateSelf);
      ref.onDispose(foreground.dispose);
      return ref.read(teachingApiProvider).gameMessages(key.linkId, key.gameId);
    });

/// The caller's message threads with their unread counts: on one link, or
/// on all links (null). Reloads with a teaching push and on resume.
final gameMessageThreadsProvider = FutureProvider.autoDispose
    .family<List<GameMessageThread>, String?>((ref, linkId) {
      ref
        ..watch(authStateProvider)
        ..watch(teachingPushTickProvider);
      final foreground = AppForeground(onResume: ref.invalidateSelf);
      ref.onDispose(foreground.dispose);
      return ref.read(teachingApiProvider).gameMessageThreads(linkId: linkId);
    });

/// The threads with something unread, the newest first; empty while
/// loading or without any.
final unreadMessageThreadsProvider =
    Provider.autoDispose<List<GameMessageThread>>(
      (ref) => [
        for (final thread
            in ref.watch(gameMessageThreadsProvider(null)).value ??
                const <GameMessageThread>[])
          if (thread.unreadCount > 0) thread,
      ],
    );

/// The newest items teachers sent the user, with the counts (TEACH-21).
/// Loads again on a teaching push, when the user opened one, and when the
/// app comes back to the foreground.
final coachInboxProvider = FutureProvider.autoDispose<CoachInbox>((ref) {
  ref
    ..watch(authStateProvider)
    ..watch(teachingPushTickProvider);
  final foreground = AppForeground(onResume: ref.invalidateSelf);
  ref.onDispose(foreground.dispose);
  return ref.read(teachingApiProvider).coachInbox();
  // No retry: the card stays hidden after a failure until the next push or
  // the next return to the foreground.
}, retry: (_, _) => null);

/// The Coach tab's badge: comments and preps not opened yet.
final coachBadgeProvider = Provider.autoDispose<int>(
  (ref) => ref.watch(coachInboxProvider).value?.summary.newCount ?? 0,
);

final teachingControllerProvider = Provider<TeachingController>(
  TeachingController.new,
);

/// Changes to the profile, the contacts and the teacher links; refreshes
/// what shows them.
class TeachingController {
  TeachingController(this._ref);

  final Ref _ref;

  /// Throws `HandleTaken`, `HandleInvalid` or an `ApiError`.
  Future<Player> setProfile({
    required String handle,
    String? displayName,
  }) async {
    final player = await _ref
        .read(teachingApiProvider)
        .setProfile(handle: handle, displayName: displayName);
    _ref.invalidate(myPlayerProfileProvider);
    return player;
  }

  /// Sets the user's avatar, or clears it (null). Throws an `ApiError`.
  Future<Player> setAvatar(String? avatar) async =>
      _profileChanged(await _ref.read(teachingApiProvider).setAvatar(avatar));

  /// Uploads [image] as the user's photo, or removes it (null). Throws an
  /// `ApiError`.
  Future<Player> setPhoto(Uint8List? image) async {
    final me = await _ref.read(teachingApiProvider).setPhoto(image);
    final id = me.photoId;
    if (image != null && id != null) {
      _ref.read(uploadedPhotosProvider)[id] = image;
    }
    return _profileChanged(me);
  }

  Player _profileChanged(Player me) {
    _ref
      ..invalidate(myPlayerProfileProvider)
      ..invalidate(playerByHandleProvider(me.handle));
    return me;
  }

  /// Asks [player] to be a contact, or accepts their request when they
  /// asked first. Throws `PlayerSearchRateLimited` or an `ApiError`.
  Future<void> addContact(Player player) =>
      _changeContact(player, (api) => api.addContact(player.playerRef));

  /// Asks whoever has [handle] now; false when no one has it. Throws like
  /// [addContact].
  Future<bool> addContactByHandle(String handle) async {
    final player = await _ref.read(teachingApiProvider).playerByHandle(handle);
    if (player == null) return false;
    if (player.contactStatus
        case ContactStatus.none || ContactStatus.requestReceived) {
      await addContact(player);
    }
    return true;
  }

  /// Enters [code], the invite code of [inviter], who invited the user: both
  /// become contacts at once. Throws `PlayerSearchRateLimited` or an
  /// `ApiError`.
  Future<void> claimInvite(Player inviter, String code) async {
    try {
      await _changeContact(inviter, (api) => api.claimInvite(code));
    } finally {
      _ref.invalidate(myInviteProvider);
    }
  }

  /// Accepts or declines an incoming request. Throws an `ApiError`.
  Future<void> respondContactRequest(
    ContactRequest request, {
    required bool accept,
  }) => _changeContact(
    request.other,
    (api) => api.respondContactRequest(request.id, accept: accept),
  );

  /// Ends a contact on both sides, or withdraws the user's request. Throws
  /// an `ApiError`.
  Future<void> removeContact(Player player) =>
      _changeContact(player, (api) => api.removeContact(player.playerRef));

  /// Blocks [player]: contact, requests and teacher links between the two
  /// end. Throws an `ApiError`.
  Future<void> blockPlayer(Player player) =>
      _changeContact(player, (api) => api.blockPlayer(player.playerRef));

  /// Lifts the block; restores nothing. Throws an `ApiError`.
  Future<void> unblockPlayer(Player player) =>
      _changeContact(player, (api) => api.unblockPlayer(player.playerRef));

  /// Reports [player], or one of their messages. Throws `ReportRateLimited`
  /// or an `ApiError`.
  Future<void> reportPlayer(
    Player player, {
    required ReportReason reason,
    String? details,
    String? gameMessageId,
  }) => _ref
      .read(teachingApiProvider)
      .reportPlayer(
        player.playerRef,
        reason: reason,
        details: details,
        gameMessageId: gameMessageId,
      );

  Future<void> _changeContact(
    Player player,
    Future<Object?> Function(TeachingApi) change,
  ) async {
    try {
      await change(_ref.read(teachingApiProvider));
    } finally {
      // Also after an error: the other side may have answered meanwhile.
      _ref
        ..invalidate(contactsProvider)
        ..invalidate(contactRequestsProvider)
        ..invalidate(blockedPlayersProvider)
        ..invalidate(teacherLinksProvider)
        // A block ends the teacher link, and with it the message threads.
        ..invalidate(gameMessageThreadsProvider)
        ..invalidate(gameMessagesProvider)
        // Their photo is for contacts only: after a removal or a block it is
        // not kept on this device either.
        ..invalidate(playerPhotoProvider)
        ..invalidate(playerByHandleProvider(player.handle));
    }
  }

  /// Throws `TeacherRequestTooSoon`, `TeacherRequestRateLimited` or an
  /// `ApiError`.
  Future<void> requestTeacher(
    Player teacher, {
    required bool shareProfile,
    required bool sharePreps,
  }) => _changeLink(
    (api) => api.requestTeacher(
      teacher.playerRef,
      shareProfile: shareProfile,
      sharePreps: sharePreps,
    ),
  );

  /// Throws an `ApiError`.
  Future<void> respond(TeacherLink link, {required bool accept}) =>
      _changeLink((api) => api.respondTeacherRequest(link.id, accept: accept));

  /// Throws an `ApiError`.
  Future<void> setSharing(
    TeacherLink link, {
    bool? shareProfile,
    bool? sharePreps,
  }) => _changeLink(
    (api) => api.setTeacherLinkSharing(
      link.id,
      shareProfile: shareProfile,
      sharePreps: sharePreps,
    ),
  );

  /// Ends an active link or withdraws a request. Throws an `ApiError`.
  Future<void> end(TeacherLink link) =>
      _changeLink((api) => api.endTeacherLink(link.id));

  /// Shares one of the caller's games with all [teachers] or takes it back
  /// from all of them; only the links that change are called. Throws an
  /// `ApiError`.
  Future<void> setGameSharedWithAll(
    List<TeacherLink> teachers,
    String gameId, {
    required bool shared,
  }) async {
    final api = _ref.read(teachingApiProvider);
    try {
      final current = await _ref.read(gameSharesProvider(gameId).future);
      await Future.wait([
        for (final link in teachers)
          if (current.contains(link.id) != shared)
            shared
                ? api.shareGame(link.id, gameId)
                : api.unshareGame(link.id, gameId),
      ]);
    } finally {
      _ref.invalidate(gameSharesProvider(gameId));
    }
  }

  /// Saves the teacher's comments. Throws like `TeachingApi.saveAnnotation`.
  /// The editor keeps what it saved: reloading the draft would reset it.
  Future<GameAnnotation> saveAnnotation(SharedGameKey key, String pgn) => _ref
      .read(teachingApiProvider)
      .saveAnnotation(key.linkId, key.gameId, pgn);

  Future<GameAnnotation> publishAnnotation(SharedGameKey key) =>
      _ref.read(teachingApiProvider).publishAnnotation(key.linkId, key.gameId);

  /// A prep the caller makes for the student of [linkId]. Throws
  /// `PrepPgnInvalid`, `ContentNotAllowed`, `TeacherRequestRateLimited` or an
  /// `ApiError`.
  Future<GamePrep> saveStudentPrep(String linkId, GamePrepDraft draft) async {
    final prep = await _ref
        .read(teachingApiProvider)
        .saveStudentPrep(linkId, draft);
    _invalidateStudentPrep(linkId, prep.id);
    return prep;
  }

  /// Throws `PrepEmpty` or an `ApiError`.
  Future<GamePrep> shareStudentPrep(String linkId, String prepId) async {
    final prep = await _ref
        .read(teachingApiProvider)
        .shareStudentPrep(linkId, prepId);
    _invalidateStudentPrep(linkId, prepId);
    return prep;
  }

  Future<void> deleteStudentPrep(String linkId, String prepId) async {
    await _ref.read(teachingApiProvider).deleteStudentPrep(linkId, prepId);
    _invalidateStudentPrep(linkId, prepId);
  }

  void _invalidateStudentPrep(String linkId, String prepId) => _ref
    ..invalidate(studentPrepsProvider(linkId))
    ..invalidate(studentPrepProvider((linkId: linkId, prepId: prepId)));

  Future<void> deleteAnnotation(SharedGameKey key) async {
    await _ref
        .read(teachingApiProvider)
        .deleteAnnotation(key.linkId, key.gameId);
    _ref.invalidate(annotationDraftProvider(key));
  }

  /// Writes in the thread, about the position after [ply] when given.
  Future<void> sendMessage(SharedGameKey key, String body, {int? ply}) async {
    try {
      await _ref
          .read(teachingApiProvider)
          .sendGameMessage(key.linkId, key.gameId, body, ply: ply);
    } finally {
      _ref
        ..invalidate(gameMessagesProvider(key))
        ..invalidate(gameMessageThreadsProvider);
    }
  }

  /// The thread was read: its unread count drops to 0 everywhere.
  Future<void> markMessagesRead(SharedGameKey key) async {
    await _ref
        .read(teachingApiProvider)
        .markGameMessagesRead(key.linkId, key.gameId);
    _ref.invalidate(gameMessageThreadsProvider);
  }

  /// The user opened a teacher's comments (on [gameId]) or prep: no longer
  /// new, also in the game list, the game's banner and the prep list. Never
  /// throws; a failure only leaves it marked new until the next open.
  Future<void> markCoachItemSeen({
    String? annotationId,
    String? prepId,
    String? gameId,
  }) async {
    try {
      await _ref
          .read(teachingApiProvider)
          .markCoachItemSeen(annotationId: annotationId, prepId: prepId);
      _ref.invalidate(coachInboxProvider);
      if (prepId != null) _ref.invalidate(gamePrepsProvider);
      if (gameId != null) {
        _ref.invalidate(gameAnnotationsProvider(gameId));
        // The cached row carries "Kommentiert · neu".
        if (_ref.read(currentOwnerProvider) case final owner?) {
          await _ref.read(gamesRepositoryProvider).fetchDetail(owner, gameId);
        }
      }
    } on Object {
      return;
    }
  }

  Future<void> _changeLink(Future<Object?> Function(TeachingApi) change) async {
    try {
      await change(_ref.read(teachingApiProvider));
    } finally {
      // Also after an error: the link may have changed on the other side.
      // The student page too: after the end it turns read only.
      _ref
        ..invalidate(teacherLinksProvider)
        ..invalidate(allTeacherLinksProvider)
        ..invalidate(studentOverviewProvider);
    }
  }
}
