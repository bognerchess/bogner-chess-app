// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

/// The custom part of a push payload, next to `aps`:
/// `{"type": "analysis_ready", "gameId": "…", "jobId": "…"}`.
///
/// A payload is input from outside. The native side forwards only `type`,
/// `gameId`, `jobId`, `id` and `prepId`, and only strings; [PushMessage.parse] accepts a game id only
/// in the form a link may carry, and the location it leads to is checked
/// once more by the mapping table of `link_target.dart`.
@immutable
sealed class PushMessage {
  const PushMessage();

  static const String analysisReadyType = 'analysis_ready';
  static const String trainingPlanReadyType = 'training_plan_ready';
  static const String prepReadyType = 'prep_ready';
  static const String prepSharedType = 'prep_shared';
  static const String teacherRequestType = 'teacher_request';
  static const String teacherAcceptedType = 'teacher_accepted';
  static const String contactRequestType = 'contact_request';
  static const String contactAcceptedType = 'contact_accepted';
  static const String inviteJoinedType = 'invite_joined';
  static const String gameSharedType = 'game_shared';
  static const String gameAnnotatedType = 'game_annotated';
  static const String gameMessageType = 'game_message';
  static const String contactChallengeType = 'contact_challenge';
  static const String contactChallengeAcceptedType =
      'contact_challenge_accepted';
  static const String contactGameMoveType = 'contact_game_move';
  static const String contactGameEndedType = 'contact_game_ended';
  static const String contactDrawOfferType = 'contact_draw_offer';
  static const String contactLiveChallengeType = 'contact_live_challenge';

  /// Never throws. A type this version does not know, or a known type
  /// without what it needs, is an [UnknownPushMessage].
  static PushMessage parse(Object? payload) {
    if (payload is! Map) {
      return const UnknownPushMessage(null);
    }
    final type = payload['type'];
    if (type is! String) {
      return const UnknownPushMessage(null);
    }
    if (type == analysisReadyType) {
      final gameId = payload['gameId'];
      final jobId = payload['jobId'];
      if (gameId is String && _idPattern.hasMatch(gameId)) {
        return AnalysisReadyMessage(
          gameId: gameId,
          jobId: jobId is String && _idPattern.hasMatch(jobId) ? jobId : null,
        );
      }
    }
    if (type == trainingPlanReadyType) {
      return const TrainingPlanReadyMessage();
    }
    if (type == prepReadyType) {
      return const PrepReadyMessage();
    }
    if (type == prepSharedType) {
      final prepId = payload['prepId'];
      return PrepSharedMessage(
        prepId: prepId is String && _idPattern.hasMatch(prepId) ? prepId : null,
      );
    }
    if (type == teacherRequestType || type == teacherAcceptedType) {
      final id = payload['id'];
      final linkId = id is String && _idPattern.hasMatch(id) ? id : null;
      return type == teacherRequestType
          ? TeacherRequestMessage(linkId: linkId)
          : TeacherAcceptedMessage(linkId: linkId);
    }
    if (type == contactRequestType) {
      return const ContactRequestMessage();
    }
    // Someone the user invited joined and named them: a new contact too.
    if (type == contactAcceptedType || type == inviteJoinedType) {
      return const ContactAcceptedMessage();
    }
    if (type == gameSharedType ||
        type == gameAnnotatedType ||
        type == gameMessageType) {
      final id = payload['id'];
      final gameId = payload['gameId'];
      if (id is String &&
          _idPattern.hasMatch(id) &&
          gameId is String &&
          _idPattern.hasMatch(gameId)) {
        return switch (type) {
          gameSharedType => GameSharedMessage(linkId: id, gameId: gameId),
          gameAnnotatedType => GameAnnotatedMessage(linkId: id, gameId: gameId),
          _ => GameThreadMessage(linkId: id, gameId: gameId),
        };
      }
    }
    if (_contactGameKinds[type] case final kind?) {
      // The server sends the game id as `contactGameId` and as `id`; the
      // native side forwards `id`.
      final id = payload['contactGameId'] ?? payload['id'];
      if (id is String && _idPattern.hasMatch(id)) {
        return ContactGameMessage(kind: kind, gameId: id);
      }
    }
    return UnknownPushMessage(type);
  }

  static const Map<String, ContactGamePushKind> _contactGameKinds = {
    contactChallengeType: ContactGamePushKind.challenge,
    contactChallengeAcceptedType: ContactGamePushKind.challengeAccepted,
    contactGameMoveType: ContactGamePushKind.move,
    contactGameEndedType: ContactGamePushKind.ended,
    contactDrawOfferType: ContactGamePushKind.drawOffer,
    contactLiveChallengeType: ContactGamePushKind.liveChallenge,
  };

  // The same alphabet as ids in links (link_target.dart).
  static final RegExp _idPattern = RegExp(r'^[A-Za-z0-9_.~=+:-]{1,128}$');
}

final class AnalysisReadyMessage extends PushMessage {
  const AnalysisReadyMessage({required this.gameId, this.jobId});

  final String gameId;
  final String? jobId;

  @override
  bool operator ==(Object other) =>
      other is AnalysisReadyMessage &&
      other.gameId == gameId &&
      other.jobId == jobId;

  @override
  int get hashCode => Object.hash(AnalysisReadyMessage, gameId, jobId);

  // Ids stay out of logs.
  @override
  String toString() => 'AnalysisReadyMessage';
}

/// The coach wrote the first training plan; tapping it opens the plan.
final class TrainingPlanReadyMessage extends PushMessage {
  const TrainingPlanReadyMessage();

  @override
  bool operator ==(Object other) => other is TrainingPlanReadyMessage;

  @override
  int get hashCode => (TrainingPlanReadyMessage).hashCode;

  @override
  String toString() => 'TrainingPlanReadyMessage';
}

/// The AI coach finished a game prep; tapping it opens the preps, where it is
/// on top. The prep's id is not forwarded by the native side.
final class PrepReadyMessage extends PushMessage {
  const PrepReadyMessage();

  @override
  bool operator ==(Object other) => other is PrepReadyMessage;

  @override
  int get hashCode => (PrepReadyMessage).hashCode;

  @override
  String toString() => 'PrepReadyMessage';
}

/// The teacher shared a game prep; tapping it opens that prep, or the preps
/// when the payload has no id (an older server).
final class PrepSharedMessage extends PushMessage {
  const PrepSharedMessage({this.prepId});

  final String? prepId;

  @override
  bool operator ==(Object other) =>
      other is PrepSharedMessage && other.prepId == prepId;

  @override
  int get hashCode => Object.hash(PrepSharedMessage, prepId);

  @override
  String toString() => 'PrepSharedMessage';
}

/// Someone asks the user to be their teacher; tapping it opens Unterricht,
/// where the request is on top.
final class TeacherRequestMessage extends PushMessage {
  const TeacherRequestMessage({this.linkId});

  final String? linkId;

  @override
  bool operator ==(Object other) =>
      other is TeacherRequestMessage && other.linkId == linkId;

  @override
  int get hashCode => Object.hash(TeacherRequestMessage, linkId);

  @override
  String toString() => 'TeacherRequestMessage';
}

/// The user's teacher accepted; tapping it opens Unterricht.
/// A student shared a game with the user, their teacher (`game_shared`).
final class GameSharedMessage extends PushMessage {
  const GameSharedMessage({required this.linkId, required this.gameId});

  final String linkId;
  final String gameId;

  @override
  bool operator ==(Object other) =>
      other is GameSharedMessage &&
      other.linkId == linkId &&
      other.gameId == gameId;

  @override
  int get hashCode => Object.hash(GameSharedMessage, linkId, gameId);

  @override
  String toString() => 'GameSharedMessage';
}

/// The teacher published comments on one of the user's games
/// (`game_annotated`).
final class GameAnnotatedMessage extends PushMessage {
  const GameAnnotatedMessage({required this.linkId, required this.gameId});

  final String linkId;
  final String gameId;

  @override
  bool operator ==(Object other) =>
      other is GameAnnotatedMessage &&
      other.linkId == linkId &&
      other.gameId == gameId;

  @override
  int get hashCode => Object.hash(GameAnnotatedMessage, linkId, gameId);

  @override
  String toString() => 'GameAnnotatedMessage';
}

/// A new message in the thread about a shared game (`game_message`), to
/// either side.
final class GameThreadMessage extends PushMessage {
  const GameThreadMessage({required this.linkId, required this.gameId});

  final String linkId;
  final String gameId;

  @override
  bool operator ==(Object other) =>
      other is GameThreadMessage &&
      other.linkId == linkId &&
      other.gameId == gameId;

  @override
  int get hashCode => Object.hash(GameThreadMessage, linkId, gameId);

  @override
  String toString() => 'GameThreadMessage';
}

final class TeacherAcceptedMessage extends PushMessage {
  const TeacherAcceptedMessage({this.linkId});

  final String? linkId;

  @override
  bool operator ==(Object other) =>
      other is TeacherAcceptedMessage && other.linkId == linkId;

  @override
  int get hashCode => Object.hash(TeacherAcceptedMessage, linkId);

  @override
  String toString() => 'TeacherAcceptedMessage';
}

/// Someone asks the user to be their contact; tapping it opens the contacts,
/// where the request is on top. The request id is not needed for that.
final class ContactRequestMessage extends PushMessage {
  const ContactRequestMessage();

  @override
  bool operator ==(Object other) => other is ContactRequestMessage;

  @override
  int get hashCode => (ContactRequestMessage).hashCode;

  @override
  String toString() => 'ContactRequestMessage';
}

/// Someone accepted the user's contact request; tapping it opens the
/// contacts.
final class ContactAcceptedMessage extends PushMessage {
  const ContactAcceptedMessage();

  @override
  bool operator ==(Object other) => other is ContactAcceptedMessage;

  @override
  int get hashCode => (ContactAcceptedMessage).hashCode;

  @override
  String toString() => 'ContactAcceptedMessage';
}

/// What happened in a game between contacts.
enum ContactGamePushKind {
  challenge,
  challengeAccepted,
  move,
  ended,
  drawOffer,

  /// A contact challenges the user to a live game (60 seconds to answer).
  liveChallenge,
}

/// A daily game between contacts changed (a challenge, an accepted
/// challenge, a move, the end, a draw offer); tapping it opens the game.
final class ContactGameMessage extends PushMessage {
  const ContactGameMessage({required this.kind, required this.gameId});

  final ContactGamePushKind kind;
  final String gameId;

  @override
  bool operator ==(Object other) =>
      other is ContactGameMessage &&
      other.kind == kind &&
      other.gameId == gameId;

  @override
  int get hashCode => Object.hash(ContactGameMessage, kind, gameId);

  @override
  String toString() => 'ContactGameMessage(${kind.name})';
}

/// A notification this version cannot act on. Tapping it opens the app where
/// it was, nothing else.
final class UnknownPushMessage extends PushMessage {
  const UnknownPushMessage(this.type);

  final String? type;

  @override
  bool operator ==(Object other) =>
      other is UnknownPushMessage && other.type == type;

  @override
  int get hashCode => Object.hash(UnknownPushMessage, type);

  @override
  String toString() => 'UnknownPushMessage';
}
