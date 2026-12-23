// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/features/play/domain/live_clock.dart';
import 'package:intl/intl.dart';

/// Semantics identifiers for tests and the simulator.
abstract final class PlayIds {
  static const String card = 'play-card';
  static const String hint = 'play-hint';
  static const String empty = 'play-empty';
  static String row(String gameId) => 'play-row-$gameId';
  static String accept(String gameId) => 'play-accept-$gameId';
  static String decline(String gameId) => 'play-decline-$gameId';
  static String withdraw(String gameId) => 'play-withdraw-$gameId';
  static const String challenge = 'play-challenge';
  static const String showGame = 'play-show-game';
  static const String showChallenge = 'play-show-challenge';
  static const String newChallenge = 'play-new-challenge';
  static const String findContacts = 'play-find-contacts';
  static String pickContact(String handle) => 'play-pick-$handle';
  static String days(int days) => 'play-days-$days';
  static String color(String color) => 'play-color-$color';
  static const String sendChallenge = 'play-send-challenge';
  static const String status = 'play-status';
  static const String deadline = 'play-deadline';
  static const String result = 'play-result';
  static const String drawBanner = 'play-draw-banner';
  static const String acceptDraw = 'play-accept-draw';
  static const String declineDraw = 'play-decline-draw';
  static const String offerDraw = 'play-offer-draw';
  static const String confirmDraw = 'play-confirm-draw';
  static const String resign = 'play-resign';
  static const String confirmResign = 'play-confirm-resign';
  static const String abort = 'play-abort';
  static const String confirmAbort = 'play-confirm-abort';
  static const String flip = 'play-flip';
  static const String openInLibrary = 'play-open-in-library';
  static String move(int ply) => 'play-move-$ply';
  static const String kindDaily = 'play-kind-daily';
  static const String kindLive = 'play-kind-live';
  static String timeControl(ContactTimeControl control) =>
      'play-time-${control.name}';
  static const String waiting = 'play-waiting';
  static const String waitingCountdown = 'play-waiting-countdown';
  static const String backToList = 'play-back-to-list';
  static const String clockTop = 'play-clock-top';
  static const String clockBottom = 'play-clock-bottom';
  static const String firstMove = 'play-first-move';
  static const String reconnecting = 'play-reconnecting';
  static const String liveChip = 'play-live-chip';
  static const String liveBanner = 'play-live-banner';
  static String bannerAccept(String gameId) => 'play-banner-accept-$gameId';
  static String bannerDecline(String gameId) => 'play-banner-decline-$gameId';
}

/// "Blitz", "Schnellschach", "Klassisch".
String timeCategoryText(AppLocalizations l10n, ContactTimeCategory category) =>
    switch (category) {
      ContactTimeCategory.blitz => l10n.playCategoryBlitz,
      ContactTimeCategory.rapid => l10n.playCategoryRapid,
      ContactTimeCategory.classical => l10n.playCategoryClassical,
    };

/// "Blitz 3 + 2".
String timeControlText(AppLocalizations l10n, ContactTimeControl control) =>
    '${timeCategoryText(l10n, control.category)} ${timeControlLabel(control)}';

/// How long until [deadline], seen at [now]: "noch 2 Tage 4 Std.", or the
/// date when it is more than three days away.
String deadlineText(AppLocalizations l10n, DateTime deadline, DateTime now) {
  final left = deadline.difference(now);
  if (left <= Duration.zero) return l10n.playDeadlinePassed;
  if (left >= const Duration(days: 3)) {
    final local = deadline.toLocal();
    return l10n.playDeadlineDate(
      '${DateFormat.MMMEd(l10n.localeName).format(local)}, '
      '${DateFormat.Hm(l10n.localeName).format(local)}',
    );
  }
  final days = left.inDays;
  final hours = left.inHours % 24;
  final minutes = left.inMinutes % 60;
  if (days > 0) return l10n.playLeftDays(days, hours);
  if (left.inHours > 0) return l10n.playLeftHours(hours, minutes);
  return l10n.playLeftMinutes(minutes < 1 ? 1 : minutes);
}

/// "Gewonnen · durch Aufgabe", "Herausforderung abgelehnt", …: how a game or
/// challenge ended.
String endedText(AppLocalizations l10n, ContactGame game) {
  switch (game.status) {
    case ContactGameStatus.declined:
      return l10n.playChallengeDeclined;
    case ContactGameStatus.cancelled:
      return l10n.playChallengeCancelled;
    case ContactGameStatus.expired:
      return l10n.playChallengeExpired;
    case ContactGameStatus.aborted:
      return l10n.playOutcomeAborted;
    case ContactGameStatus.finished:
      final outcome = switch (game.myOutcome) {
        ContactGameOutcome.win => l10n.playOutcomeWon,
        ContactGameOutcome.loss => l10n.playOutcomeLost,
        ContactGameOutcome.draw => l10n.playOutcomeDraw,
        null => switch (game.result) {
          GameResult.draw => l10n.playOutcomeDraw,
          _ => l10n.playOutcomeEnded,
        },
      };
      final reason = switch (game.endReason) {
        ContactGameEndReason.checkmate => l10n.playReasonCheckmate,
        ContactGameEndReason.stalemate => l10n.playReasonStalemate,
        ContactGameEndReason.resignation => l10n.playReasonResignation,
        ContactGameEndReason.timeout => l10n.playReasonTimeout,
        ContactGameEndReason.agreement => l10n.playReasonAgreement,
        ContactGameEndReason.repetition => l10n.playReasonRepetition,
        ContactGameEndReason.fiftyMoves => l10n.playReasonFiftyMoves,
        ContactGameEndReason.insufficientMaterial =>
          l10n.playReasonInsufficient,
        ContactGameEndReason.aborted ||
        ContactGameEndReason.unknown ||
        null => null,
      };
      return reason == null ? outcome : '$outcome · $reason';
    case ContactGameStatus.challenged ||
        ContactGameStatus.active ||
        ContactGameStatus.unknown:
      return l10n.playOutcomeEnded;
  }
}

/// "Du spielst Weiss · 3 Tage pro Zug".
String gameTermsText(AppLocalizations l10n, ContactGame game) => [
  switch (game.myColor) {
    PlayerColor.white => l10n.playYouPlayWhite,
    PlayerColor.black => l10n.playYouPlayBlack,
    null => l10n.playColorDrawn,
  },
  paceText(l10n, game),
].where((part) => part.isNotEmpty).join(' · ');

/// "3 Tage pro Zug", or a live game's "Blitz 3 + 2" ("Live" for a preset
/// this version does not know).
String paceText(AppLocalizations l10n, ContactGame game) {
  if (game.isLive) {
    return switch (game.timeControl) {
      final control? => timeControlText(l10n, control),
      null => l10n.playLiveChip,
    };
  }
  return switch (game.daysPerMove) {
    final days? => l10n.playDaysPerMove(days),
    null => '',
  };
}

/// The other player's name, or "deleted profile".
String opponentName(AppLocalizations l10n, ContactGame game) =>
    game.opponent?.displayName ?? l10n.teachingProfileGone;

/// The words for a failed Play action.
String playErrorText(AppLocalizations l10n, Object error) => switch (error) {
  IllegalContactMove() => l10n.playMoveIllegal,
  StaleContactMove() ||
  ApiRejected(
    messageKey: 'web_api_errors.contact_game_not_your_turn',
  ) => l10n.playMoveStale,
  ApiRejected(typename: 'RateLimitedError') => l10n.playRateLimited,
  ApiRejected(messageKey: 'web_api_errors.contact_game_over') =>
    l10n.playGameOver,
  ApiRejected(messageKey: 'web_api_errors.contact_game_challenge_open') =>
    l10n.playChallengeOpen,
  ApiRejected(messageKey: 'web_api_errors.contact_game_limit_reached') =>
    l10n.playLimitReached,
  ApiRejected(
    messageKey: 'web_api_errors.contact_game_opponent_limit_reached',
  ) =>
    l10n.playOpponentLimit,
  ApiRejected(messageKey: 'web_api_errors.contact_game_not_contact') =>
    l10n.playNotContact,
  ApiRejected(messageKey: 'web_api_errors.contact_game_live_busy') =>
    l10n.playLiveBusy,
  ApiRejected(messageKey: 'web_api_errors.contact_game_opponent_live_busy') =>
    l10n.playOpponentLiveBusy,
  ApiRejected(messageKey: 'web_api_errors.player_blocked') =>
    l10n.teachingPlayerBlocked,
  ApiRejected(messageKey: 'web_api_errors.contact_game_challenge_not_open') =>
    l10n.playChallengeNotOpen,
  ApiRejected(
    messageKey: 'web_api_errors.contact_game_draw_offer_not_allowed',
  ) =>
    l10n.playDrawOfferNotAllowed,
  ApiRejected(messageKey: 'web_api_errors.contact_game_no_draw_offer') =>
    l10n.playNoDrawOffer,
  ApiRejected(messageKey: 'web_api_errors.contact_game_abort_not_allowed') =>
    l10n.playAbortNotAllowed,
  ApiRejected(messageKey: 'web_api_errors.contact_game_not_found') =>
    l10n.playGameGone,
  ApiRejected(messageKey: 'web_api_errors.player_profile_required') =>
    l10n.playProfileRequired,
  _ => l10n.playActionFailed,
};
