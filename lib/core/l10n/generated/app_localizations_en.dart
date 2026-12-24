// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bogner Chess';

  @override
  String get tabGames => 'Games';

  @override
  String get tabNewGame => 'New game';

  @override
  String get tabSettings => 'Settings';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonErrorMessage =>
      'Please check your connection and try again.';

  @override
  String get commonPlaceholderMessage => 'This screen is not built yet.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundMessage => 'This link does not lead anywhere in the app.';

  @override
  String get notFoundAction => 'Go to my games';

  @override
  String get libraryTitle => 'Games';

  @override
  String get libraryEmptyTitle => 'No games yet';

  @override
  String get libraryEmptyMessage =>
      'Enter a game or import a PGN to have it analysed.';

  @override
  String get libraryEmptyAction => 'New game';

  @override
  String get libraryGameTitle => 'Game';

  @override
  String get newGameTitle => 'New game';

  @override
  String get newGameEnterMoves => 'Enter moves';

  @override
  String get newGameEnterMovesHint =>
      'Play through the game on the board, move by move.';

  @override
  String get newGameImportPgn => 'Import PGN';

  @override
  String get newGameImportPgnHint => 'Paste the text or open a PGN file.';

  @override
  String get entryTitle => 'Enter moves';

  @override
  String get importTitle => 'Import PGN';

  @override
  String get reviewTitle => 'Review';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsLegal => 'Privacy and terms';

  @override
  String get settingsAbout => 'About and licences';

  @override
  String settingsVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get legalTitle => 'Privacy and terms';

  @override
  String get aboutTitle => 'About and licences';

  @override
  String get consentAiTitle => 'AI coach';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get metadataTitle => 'Game details';

  @override
  String get metadataSave => 'Save';

  @override
  String get metadataSaveNeedsColor => 'Choose the colour you played.';

  @override
  String get metadataSaveNeedsFix => 'Check the marked fields.';

  @override
  String get metadataColorLabel => 'I played';

  @override
  String get metadataColorWhite => 'White';

  @override
  String get metadataColorBlack => 'Black';

  @override
  String get metadataResultLabel => 'Result';

  @override
  String get metadataResultUnknown => 'Unknown';

  @override
  String get metadataResultWhiteWinsA11y => 'White won, 1-0';

  @override
  String get metadataResultBlackWinsA11y => 'Black won, 0-1';

  @override
  String get metadataResultDrawA11y => 'Draw, one half each';

  @override
  String get metadataOutcomeWin => 'You won.';

  @override
  String get metadataOutcomeLoss => 'You lost.';

  @override
  String get metadataOutcomeDraw => 'A draw.';

  @override
  String get metadataPlayersLabel => 'Players';

  @override
  String get metadataOpponentName => 'Opponent';

  @override
  String get metadataPlayerName => 'Your name';

  @override
  String get metadataRatingLabel => 'Rating';

  @override
  String get metadataPlayerRatingA11y => 'Your rating';

  @override
  String get metadataOpponentRatingA11y => 'Opponent\'s rating';

  @override
  String get metadataWhiteRatingA11y => 'White\'s rating';

  @override
  String get metadataBlackRatingA11y => 'Black\'s rating';

  @override
  String get metadataRatingHint =>
      'With your rating the coach explains at your level. An online rating or a rough guess is fine.';

  @override
  String get metadataDateLabel => 'Date';

  @override
  String get metadataDateUnknown => 'Unknown';

  @override
  String get metadataDateClear => 'Clear date';

  @override
  String get metadataDateFuture => 'This date is in the future.';

  @override
  String get metadataEventLabel => 'Event';

  @override
  String get metadataEventHint => 'e.g. Club championship';

  @override
  String get metadataTimeControlLabel => 'Time control';

  @override
  String get metadataTimeControlClassical => 'Classical';

  @override
  String get metadataTimeControlRapid => 'Rapid';

  @override
  String get metadataTimeControlBlitz => 'Blitz';

  @override
  String get metadataTimeControlBullet => 'Bullet';

  @override
  String get metadataTimeControlOther => 'Other';

  @override
  String get metadataTimeControlDetail => 'Minutes + increment';

  @override
  String get metadataTimeControlDetailHint => 'e.g. 90+30';

  @override
  String metadataRatingError(int min, int max) {
    return '$min–$max';
  }

  @override
  String get aboutDescription =>
      'Bogner Chess helps you learn from your own games. Enter a game on the board or import a PGN, have it analysed on bognerchess.com, and review it with the comments of the AI coach.';

  @override
  String get aboutNotAffiliated =>
      'Bogner Chess is not affiliated with or endorsed by Lichess. It uses free software that the Lichess project publishes.';

  @override
  String get aboutFreeSoftwareNotice =>
      'Copyright © 2026 the Bogner Chess authors. This app is free software: you may redistribute and modify it under the GNU General Public License, version 3 or any later version. It comes with no warranty.';

  @override
  String get aboutSourceForBuild => 'Source code for this build';

  @override
  String get aboutGplLicence => 'GNU General Public License v3';

  @override
  String get aboutGplLicenceHint => 'Full licence text, in English';

  @override
  String get aboutAppStorePermission => 'Additional permission for app stores';

  @override
  String get aboutAppStorePermissionDraft => 'Draft, not in force yet';

  @override
  String get aboutAppStorePermissionDraftBanner =>
      'This text is a draft. It grants nothing until the copyright holder publishes the final wording. Until then only the GNU General Public License applies.';

  @override
  String get aboutThirdPartyNotices => 'Third-party notices';

  @override
  String get aboutThirdPartyNoticesHint =>
      'Chess pieces and source code from other projects';

  @override
  String get aboutOpenSourceLicences => 'Open-source licences';

  @override
  String get aboutOpenSourceLicencesHint =>
      'The packages this app is built with';

  @override
  String get aboutLinkFailed => 'The link could not be opened.';

  @override
  String get aboutDocumentLoadFailed =>
      'This text could not be loaded. It is also part of the source code of this app.';

  @override
  String get importPasteButton => 'Paste from clipboard';

  @override
  String get importOpenFileButton => 'Open file…';

  @override
  String get importFieldLabel => 'PGN or moves';

  @override
  String get importFieldHint => '1. e4 e5 2. Nf3 Nc6 3. Bb5…';

  @override
  String get importClear => 'Clear';

  @override
  String get importEmptyHint =>
      'Paste a game from another chess app, open a PGN file, or type the moves. Tags such as [White \"…\"] are optional.';

  @override
  String get importChecking => 'Checking the moves…';

  @override
  String get importClipboardEmpty => 'There is no text on the clipboard.';

  @override
  String get importFileUnreadable => 'This file could not be read.';

  @override
  String get importErrorTitleGame => 'This game can\'t be imported';

  @override
  String get importErrorTitleText => 'This text can\'t be imported';

  @override
  String get importErrorTooLarge =>
      'The text is too large. At most 2 MB can be imported at once.';

  @override
  String importErrorTooManyGames(int max) {
    return 'There are more than $max games in this text. Please import a smaller file.';
  }

  @override
  String get importErrorNoGames =>
      'No chess game was found in this text. A game looks like this: 1. e4 e5 2. Nf3 Nc6';

  @override
  String get importErrorNoMoves => 'This game has no moves.';

  @override
  String get importErrorCustomStart =>
      'This game starts from a set-up position (FEN). For now, only games that start from the normal starting position can be imported.';

  @override
  String importErrorVariant(String variant) {
    return 'This is a game of $variant. Only standard chess can be imported.';
  }

  @override
  String importErrorIllegalMove(String move) {
    return '$move is not a legal move in this position.';
  }

  @override
  String importErrorAmbiguousMove(String move) {
    return '$move is ambiguous: more than one piece can make this move. Add the file or rank it starts from, as in Nbd7.';
  }

  @override
  String importErrorUnreadable(String token) {
    return '“$token” is not a chess move.';
  }

  @override
  String get importErrorUnreadableHint =>
      'Moves need the English piece letters K, Q, R, B and N.';

  @override
  String get importErrorUnterminatedComment =>
      'A comment that opens with a curly bracket is never closed.';

  @override
  String get importErrorUnterminatedVariation =>
      'A variation that opens with a round bracket is never closed.';

  @override
  String importErrorWhereLine(int line) {
    return 'Line $line';
  }

  @override
  String importErrorWhereLineMove(int line, int number) {
    return 'Line $line, at move $number';
  }

  @override
  String get importErrorFixHint =>
      'Correct the text above. It is checked again as you type.';

  @override
  String importGamesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games found',
      one: '1 game found',
    );
    return '$_temp0';
  }

  @override
  String get importChooseGame => 'Choose the game you want to import.';

  @override
  String get importGameNotImportable => 'Can\'t be imported';

  @override
  String get importChooseAnother => 'Choose another game';

  @override
  String get importPreviewTitle => 'Ready to import';

  @override
  String importPlayers(String white, String black) {
    return '$white – $black';
  }

  @override
  String get importPlayerWhite => 'White';

  @override
  String get importPlayerBlack => 'Black';

  @override
  String importMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get importResultOpen => 'No result';

  @override
  String get importFinalPosition => 'Final position';

  @override
  String get importWarningVariations =>
      'Variations were removed. Only the main line is imported.';

  @override
  String get importWarningComments =>
      'Comments and annotation symbols were removed.';

  @override
  String get importContinue => 'Continue';

  @override
  String get entryFlipBoard => 'Flip board';

  @override
  String get entryMoreOptions => 'More options';

  @override
  String get entryAutoQueen => 'Always promote to queen';

  @override
  String get entryUndo => 'Undo';

  @override
  String get entryRedo => 'Forward';

  @override
  String get entryDone => 'Done';

  @override
  String get entryMoveListEmpty => 'Play the first move on the board.';

  @override
  String get entryMoveListStart => 'Start';

  @override
  String entryMoveSemantics(int number, String side, String san) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return '$number. $_temp0, $san';
  }

  @override
  String entryStatusToMove(int number, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White to move',
      'other': 'Black to move',
    });
    return 'Move $number · $_temp0';
  }

  @override
  String entryStatusCheckmate(String winner) {
    String _temp0 = intl.Intl.selectLogic(winner, {
      'white': 'White wins',
      'other': 'Black wins',
    });
    return 'Checkmate · $_temp0';
  }

  @override
  String get entryStatusStalemate => 'Stalemate · draw';

  @override
  String get entryStatusInsufficientMaterial => 'Draw · insufficient material';

  @override
  String entryOverwriteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Replace the following $count moves?',
      one: 'Replace the following move?',
    );
    return '$_temp0';
  }

  @override
  String entryOverwriteMessage(String newSan, String oldSan) {
    return '$newSan is not the move you entered here before ($oldSan). Everything from $oldSan on will be removed.';
  }

  @override
  String get entryOverwriteConfirm => 'Replace';

  @override
  String get entryOverwriteCancel => 'Keep moves';

  @override
  String get entrySavedAsDraft => 'Saved as draft';

  @override
  String boardSquareEmpty(String square) {
    return '$square, empty';
  }

  @override
  String boardSquarePiece(String square, String piece) {
    String _temp0 = intl.Intl.selectLogic(piece, {
      'whiteKing': 'white king',
      'whiteQueen': 'white queen',
      'whiteRook': 'white rook',
      'whiteBishop': 'white bishop',
      'whiteKnight': 'white knight',
      'whitePawn': 'white pawn',
      'blackKing': 'black king',
      'blackQueen': 'black queen',
      'blackRook': 'black rook',
      'blackBishop': 'black bishop',
      'blackKnight': 'black knight',
      'other': 'black pawn',
    });
    return '$square, $_temp0';
  }

  @override
  String boardPromoteTo(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'queen': 'queen',
      'rook': 'rook',
      'bishop': 'bishop',
      'other': 'knight',
    });
    return 'Promote to $_temp0';
  }

  @override
  String get boardCancelPromotion => 'Cancel promotion';

  @override
  String get signInTagline =>
      'Enter or import your games, have them analysed and review them with coach comments.';

  @override
  String get signInPrimary => 'Sign in with email';

  @override
  String get signInRegister => 'New here? Create an account with email';

  @override
  String get signInApple => 'Continue with Apple';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInOr => 'or';

  @override
  String get signInSameAccount => 'The same account works on bognerchess.com.';

  @override
  String get signInLegal => 'By signing in you agree to the terms of use.';

  @override
  String get signInBusy => 'Waiting for the sign-in page…';

  @override
  String get signInErrorOfflineTitle => 'No connection';

  @override
  String get signInErrorOfflineMessage =>
      'The sign-in page could not be reached. Check your internet connection and try again.';

  @override
  String get signInErrorTitle => 'Sign-in did not work';

  @override
  String get signInErrorMessage =>
      'Something went wrong on our side. Please try again in a moment.';

  @override
  String get signInVerifyTitle => 'Confirm your e-mail address';

  @override
  String get signInVerifyBody =>
      'We sent you an e-mail with a confirmation link. Open the link (it may open in Safari, that is fine), then come back here and sign in.';

  @override
  String get signInVerifyAction => 'I have confirmed it – sign in';

  @override
  String reviewSideName(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return '$_temp0';
  }

  @override
  String reviewAccuracySemantics(String side, String value) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return 'Accuracy of $_temp0: $value percent';
  }

  @override
  String get reviewMenu => 'Board options';

  @override
  String get reviewShowBestArrow => 'Show best move';

  @override
  String get reviewShowPlayedArrow => 'Show played move';

  @override
  String get reviewFlipBoard => 'Flip board';

  @override
  String get reviewGoToStart => 'Go to start';

  @override
  String get reviewPreviousMove => 'Previous move';

  @override
  String get reviewNextMove => 'Next move';

  @override
  String get reviewGoToEnd => 'Go to end';

  @override
  String get reviewPreviousMoment => 'Previous key moment';

  @override
  String get reviewNextMoment => 'Next key moment';

  @override
  String get reviewTabCoach => 'Coach';

  @override
  String get reviewTabMoves => 'Moves';

  @override
  String get reviewTabSummary => 'Summary';

  @override
  String reviewClassification(String classification) {
    String _temp0 = intl.Intl.selectLogic(classification, {
      'book': 'Book move',
      'best': 'Best move',
      'good': 'Good move',
      'inaccuracy': 'Inaccuracy',
      'mistake': 'Mistake',
      'blunder': 'Blunder',
      'strong': 'Strong move',
      'other': 'Move',
    });
    return '$_temp0';
  }

  @override
  String reviewTheme(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'opening': 'Opening',
      'development': 'Development',
      'centralBreak': 'Central break',
      'kingSafety': 'King safety',
      'tactics': 'Tactics',
      'hangingPiece': 'Hanging piece',
      'calculation': 'Calculation',
      'pieceActivity': 'Piece activity',
      'pawnStructure': 'Pawn structure',
      'endgame': 'Endgame',
      'materialConversion': 'Converting an advantage',
      'other': 'Chess',
    });
    return '$_temp0';
  }

  @override
  String get reviewEvalEqual => 'Equal position';

  @override
  String reviewEvalSlight(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White is slightly better',
      'other': 'Black is slightly better',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalClear(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White is clearly better',
      'other': 'Black is clearly better',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalWinning(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White is winning',
      'other': 'Black is winning',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalMate(int count, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return 'Mate in $count for $_temp0';
  }

  @override
  String reviewEvalCheckmate(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Checkmate. White wins',
      'black': 'Checkmate. Black wins',
      'other': 'Checkmate',
    });
    return '$_temp0';
  }

  @override
  String reviewMomentCounter(int index, int total) {
    return 'Key moment $index of $total';
  }

  @override
  String get reviewCoachAiNote => 'AI-generated. May contain mistakes.';

  @override
  String get reviewThumbUp => 'Helpful';

  @override
  String get reviewThumbDown => 'Not helpful';

  @override
  String get reviewFeedbackFailed => 'Your rating could not be saved.';

  @override
  String reviewShowLine(String label) {
    return 'Show line: $label';
  }

  @override
  String reviewFactBetterWas(String san) {
    return 'Better was $san.';
  }

  @override
  String get reviewStartPositionTitle => 'The moments that mattered';

  @override
  String get reviewStartPositionHint =>
      'The coach picked the moments that decided this game. Swipe through them, or step through every move.';

  @override
  String get reviewFirstMoment => 'First key moment';

  @override
  String get reviewOpenSummary => 'See your lessons';

  @override
  String reviewLineKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bestLine': 'Best continuation',
      'refutation': 'Why the move fails',
      'alternative': 'Another good option',
      'other': 'Line',
    });
    return '$_temp0';
  }

  @override
  String get reviewLineBack => 'Back to game';

  @override
  String get reviewLinePrevious => 'Previous move of the line';

  @override
  String get reviewLineNext => 'Next move of the line';

  @override
  String get reviewMoveHasComment => 'with coach comment';

  @override
  String get reviewLessonsTitle => 'What to take away';

  @override
  String reviewLessonEvidence(String label) {
    return 'Move $label';
  }

  @override
  String get reviewLessonsEmpty => 'There are no lessons for this game.';

  @override
  String get reviewQualityTitle => 'Move quality';

  @override
  String get reviewAccuracy => 'Accuracy';

  @override
  String get reviewGraphLabel => 'Evaluation graph';

  @override
  String get reviewUpdateBanner => 'Update the app to see this analysis.';

  @override
  String get reviewInvalidMessage => 'This analysis could not be read.';

  @override
  String get reviewStartPosition => 'Start position';

  @override
  String get reviewLoading => 'Loading analysis';

  @override
  String get legalPrivacyPolicy => 'Privacy policy';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalDraftLabel => 'DRAFT';

  @override
  String get legalDraftHint =>
      'This text is a placeholder and has not been legally reviewed.';

  @override
  String get legalNotPublishedTitle => 'Not available yet';

  @override
  String get legalNotPublishedMessage =>
      'This text has not been published yet. You can find it on bognerchess.com.';

  @override
  String get legalOfflineTitle => 'You are offline';

  @override
  String get legalOfflineMessage =>
      'The text is loaded from the server, so that it is always the current version. Connect to the internet and try again.';

  @override
  String get legalLoading => 'Loading text';

  @override
  String legalVersionLine(int version, String date) {
    return 'Version $version · $date';
  }

  @override
  String get legalEnglishOnly =>
      'This text is only available in English at the moment.';

  @override
  String get consentAiClose => 'Close';

  @override
  String get consentAiLoading => 'Loading text';

  @override
  String consentAiProvider(String provider) {
    return 'Analysis comments are generated by $provider.';
  }

  @override
  String get consentAiProviderUnnamed =>
      'Analysis comments are generated by an AI language model of an external provider.';

  @override
  String get consentAiSentTitle => 'What is sent to the AI provider';

  @override
  String get consentAiSentMoves => 'The moves of the game';

  @override
  String get consentAiSentPositions => 'The positions on the board';

  @override
  String get consentAiSentEvaluations =>
      'The chess engine\'s evaluations and best lines';

  @override
  String get consentAiSentColour => 'Which colour you played';

  @override
  String get consentAiSentRatingBand =>
      'A rough rating range, so that the explanations fit your level';

  @override
  String get consentAiNotSentTitle => 'What is never sent';

  @override
  String get consentAiNotSentName => 'Your name and the name of your opponent';

  @override
  String get consentAiNotSentEmail => 'Your e-mail address';

  @override
  String get consentAiNotSentAccount =>
      'Your account or anything that identifies it';

  @override
  String get consentAiNotSentEvent => 'Event, place and date of the game';

  @override
  String get consentAiAgree => 'Agree and continue';

  @override
  String get consentAiNotNow => 'Not now';

  @override
  String get consentAiSaveFailed =>
      'Your consent could not be saved. Check your connection and try again.';

  @override
  String get consentAiAlreadyAgreed => 'You have agreed to this version.';

  @override
  String get consentAiWithdraw => 'Withdraw consent';

  @override
  String get consentAiOfflineTitle => 'You are offline';

  @override
  String get consentAiOfflineMessage =>
      'Consent can only be given online, because the server has to know about it before a game is analysed. Your game is kept on this device.';

  @override
  String get consentAiErrorMessage =>
      'The consent text could not be loaded. Please try again.';

  @override
  String get consentAiUnavailableTitle => 'Not available yet';

  @override
  String get consentAiUnavailableMessage =>
      'The consent text for the AI analysis is not available yet. Your games are saved; please try again later.';

  @override
  String get consentAnalyticsTitle => 'Help improve the app?';

  @override
  String get consentAnalyticsBody =>
      'May the app send usage statistics and crash reports? They tell us which screens are used and where the app fails. They never contain your games, your moves or your name.';

  @override
  String get consentAnalyticsFootnote =>
      'This is switched off unless you allow it, and you can change it in the settings at any time. It also covers crash reports.';

  @override
  String get consentAnalyticsAllow => 'Allow';

  @override
  String get consentAnalyticsDecline => 'No thanks';

  @override
  String get settingsAccountSignedIn => 'Signed in';

  @override
  String get settingsSectionAnalyses => 'Analyses';

  @override
  String get settingsSectionBoard => 'Board';

  @override
  String get settingsSectionEntry => 'Entering moves';

  @override
  String get settingsSectionPrivacy => 'Your data';

  @override
  String get settingsAutoQueenHint =>
      'Skips the choice of piece when a pawn reaches the last rank.';

  @override
  String get settingsAnalytics => 'Usage statistics and crash reports';

  @override
  String get settingsAnalyticsHint =>
      'Helps us improve the app. Never contains your games or your name.';

  @override
  String get settingsAiConsent => 'AI analysis consent';

  @override
  String settingsAiConsentAgreed(int version) {
    return 'Agreed (version $version)';
  }

  @override
  String get settingsAiConsentNewVersion =>
      'The text has changed. Please read it again.';

  @override
  String get settingsAiConsentNotYet =>
      'Not agreed yet. You are asked before your first analysis.';

  @override
  String get settingsAiConsentUnknown => 'The status could not be loaded.';

  @override
  String get settingsAiConsentLoading => 'Loading…';

  @override
  String get settingsAiConsentReview => 'Review';

  @override
  String get settingsUsageToday => 'Today';

  @override
  String get settingsUsageMonth => 'This month';

  @override
  String settingsUsageOf(int used, int limit) {
    return '$used of $limit';
  }

  @override
  String settingsUsageCount(int used) {
    String _temp0 = intl.Intl.pluralLogic(
      used,
      locale: localeName,
      other: '$used analyses',
      one: '1 analysis',
    );
    return '$_temp0';
  }

  @override
  String settingsUsageResetsAt(String time) {
    return 'Resets at $time.';
  }

  @override
  String settingsUsageResetsOn(String date) {
    return 'Resets on $date.';
  }

  @override
  String get settingsUsageLimitReached => 'Limit reached.';

  @override
  String get settingsUsageUnlimited => 'Unlimited';

  @override
  String settingsUsageQueued(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count analyses in progress',
      one: '1 analysis in progress',
    );
    return '$_temp0 (at most $max at a time)';
  }

  @override
  String get settingsUsageError => 'The numbers could not be loaded.';

  @override
  String get settingsUsageLoading => 'Loading analysis quota';

  @override
  String get settingsBoardPieces => 'Pieces';

  @override
  String get settingsBoardColors => 'Board colours';

  @override
  String get settingsBoardColorsBrown => 'Brown';

  @override
  String get settingsBoardColorsBlue => 'Blue';

  @override
  String get settingsBoardColorsGreen => 'Green';

  @override
  String get settingsBoardColorsOlive => 'Olive';

  @override
  String settingsBoardPreviewLabel(String pieces, String colours) {
    return 'Board preview: $pieces pieces, $colours';
  }

  @override
  String get updateRequiredTitle => 'Please update the app';

  @override
  String get updateRequiredMessage =>
      'This version of Bogner Chess is no longer supported. Install the current version to continue. Your games and drafts are kept.';

  @override
  String get updateRequiredAction => 'Open the App Store';

  @override
  String get accountSameAccount =>
      'This is your bognerchess.com account. The app and the website share it: the same sign-in, the same games.';

  @override
  String get accountEmailNotVerified =>
      'Your e-mail address is not confirmed yet. Open the link in the e-mail we sent you.';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutHint =>
      'Games you have not sent yet stay on this device.';

  @override
  String get accountSignOutConfirmTitle => 'Sign out?';

  @override
  String get accountSignOutConfirmMessage =>
      'Your games stay in your account. Drafts you have not sent yet stay on this device and are there when you sign in again.';

  @override
  String get accountCancel => 'Cancel';

  @override
  String get accountBack => 'Back';

  @override
  String get accountDeleteSection => 'Delete account';

  @override
  String get accountDeleteTeaser =>
      'Deletes your bognerchess.com account with all games and analyses, in the app and on the website.';

  @override
  String get accountDelete => 'Delete account…';

  @override
  String get accountDeleteTitle => 'Delete account';

  @override
  String get accountDeleteSameAccountTitle =>
      'This deletes your bognerchess.com account';

  @override
  String get accountDeleteSameAccountBody =>
      'The app has no account of its own. You sign in with your bognerchess.com account, and that account is deleted: you lose access to the website as well, not only to this app.';

  @override
  String get accountDeleteWhatGoesTitle => 'What is deleted';

  @override
  String get accountDeleteGoesGames =>
      'All your games, analyses and coach comments';

  @override
  String get accountDeleteGoesProfile =>
      'Your profile and your sign-in; your personal data is anonymised';

  @override
  String get accountDeleteGoesDevice =>
      'Everything the app has stored on this device, including drafts';

  @override
  String get accountDeleteWhatStaysTitle => 'What we have to keep';

  @override
  String get accountDeleteStaysInvoices =>
      'Paid invoices, for as long as the law requires us to keep them';

  @override
  String get accountDeleteGoodToKnowTitle => 'Before you go on';

  @override
  String get accountDeleteIrreversible =>
      'This cannot be undone. Nobody can restore a deleted account, not even our support.';

  @override
  String get accountDeleteMayBeBlocked =>
      'Accounts with an active membership, open invoices or linked child accounts cannot be deleted here. If that applies to you, we tell you what to do.';

  @override
  String accountDeleteTypeInstruction(String word) {
    return 'To confirm, type $word into the field.';
  }

  @override
  String accountDeleteFieldLabel(String word) {
    return 'Type $word';
  }

  @override
  String get accountDeleteConfirm => 'Delete my account for good';

  @override
  String get accountDeleteRetry => 'Try again';

  @override
  String get accountDeleteInProgress => 'Deleting account';

  @override
  String get accountDeleteFailed =>
      'The account could not be deleted. Nothing was changed. Please try again.';

  @override
  String get accountDeleteFailedOffline =>
      'You are offline. The account can only be deleted with a connection. Nothing was changed.';

  @override
  String get accountDeleteBlockedTitle => 'This account cannot be deleted here';

  @override
  String get accountDeleteBlockedKid =>
      'This is a child account. It belongs to a parent\'s account, and only they can have it deleted. Ask them, or write to us.';

  @override
  String get accountDeleteBlockedDependents =>
      'Child accounts are linked to your account and would lose their access. Write to us and we sort that out with you first.';

  @override
  String get accountDeleteBlockedMembership =>
      'You have an active membership. End it first on bognerchess.com or write to us; after that the account can be deleted.';

  @override
  String get accountDeleteBlockedInvoices =>
      'There are open invoices on your account. Once they are settled, the account can be deleted. Write to us if you have questions.';

  @override
  String get accountDeleteBlockedOther =>
      'Something on your account has to be sorted out before it can be deleted. Write to us and we take care of it.';

  @override
  String get accountDeleteBlockedNothingDeleted => 'Nothing was deleted.';

  @override
  String get accountDeleteContactSupport => 'Write to support';

  @override
  String get accountDeleteSupportSubject => 'Delete my Bogner Chess account';

  @override
  String get accountDeletedTitle => 'Your account has been deleted';

  @override
  String get accountDeletedMessage =>
      'Your games, analyses and personal data are being removed, and everything the app stored on this device is gone. Thank you for playing with us.';

  @override
  String get accountDeletedDone => 'Done';

  @override
  String get pushExplainerTitle => 'Know when your analysis is ready';

  @override
  String get pushExplainerBody =>
      'An analysis takes a few minutes. We\'ll let you know when your analysis is ready, so you don\'t have to wait here. No advertising, no reminders.';

  @override
  String get pushExplainerAllow => 'Notify me';

  @override
  String get pushExplainerNotNow => 'Not now';

  @override
  String get pushSettingsDeniedHint =>
      'Notifications are turned off for Bogner Chess. You can turn them on in the Settings app.';

  @override
  String get pushSettingsOpenSettings => 'Open Settings';

  @override
  String get newGameSaveAndAnalyse => 'Save & analyse';

  @override
  String get newGameSaveOnly => 'Save only';

  @override
  String get newGameSavedUploading => 'Game saved. It is being uploaded.';

  @override
  String get newGameSavedAnalysing =>
      'Game saved. It is being uploaded and analysed.';

  @override
  String get newGameSavedOffline =>
      'Game saved. It will be uploaded as soon as you are online.';

  @override
  String get newGameSavedWithoutConsent =>
      'Game saved without analysis. You can start the analysis from the game later.';

  @override
  String get newGameAlreadySaved => 'This game has already been saved.';

  @override
  String get newGameSaveFailed =>
      'The game could not be saved. Please try again.';

  @override
  String submitQueueUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uploading $count games…',
      one: 'Uploading 1 game…',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games waiting to upload',
      one: '1 game waiting to upload',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaitingOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games waiting to upload · offline',
      one: '1 game waiting to upload · offline',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaitingRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games waiting to upload · will retry automatically',
      one: '1 game waiting to upload · will retry automatically',
    );
    return '$_temp0';
  }

  @override
  String submitQueueFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games could not be uploaded',
      one: '1 game could not be uploaded',
    );
    return '$_temp0';
  }

  @override
  String get submitQueueRetry => 'Retry';

  @override
  String get submitQueueDetails => 'Details';

  @override
  String get submitQueueSheetTitle => 'Uploads';

  @override
  String get submitQueueSheetEmpty => 'All games are uploaded.';

  @override
  String get submitQueueDraftUntitled => 'Game without names';

  @override
  String submitQueueDraftPlayers(String white, String black) {
    return '$white – $black';
  }

  @override
  String get submitQueueDraftUnknownPlayer => '?';

  @override
  String get submitQueueStateWaiting => 'Waiting to upload';

  @override
  String get submitQueueStateUploading => 'Uploading…';

  @override
  String submitQueueStateRetrying(String reason) {
    return 'Last attempt failed: $reason Will retry automatically.';
  }

  @override
  String submitQueueStateFailed(String reason) {
    return 'Not uploaded: $reason';
  }

  @override
  String get submitQueueDelete => 'Delete';

  @override
  String get submitQueueDeleteTitle => 'Delete this game?';

  @override
  String get submitQueueDeleteMessage =>
      'It only exists on this device. Deleting it cannot be undone.';

  @override
  String get submitQueueCancel => 'Cancel';

  @override
  String get submitQueueErrorNetwork => 'No connection to the server.';

  @override
  String get submitQueueErrorServer => 'The server had a problem.';

  @override
  String get submitQueueErrorRateLimited =>
      'Too many requests in a short time.';

  @override
  String get submitQueueErrorUnauthenticated =>
      'Your session has ended. Please sign in again.';

  @override
  String get submitQueueErrorPgnInvalid =>
      'The server could not read the moves.';

  @override
  String submitQueueErrorPgnInvalidAt(int moveNumber, String san) {
    return 'The server could not read the moves (move $moveNumber: $san).';
  }

  @override
  String get submitQueueErrorRejected => 'The server did not accept this game.';

  @override
  String get submitQueueErrorInternal => 'Something went wrong in the app.';

  @override
  String get submitQueueUploaded => 'Game uploaded.';

  @override
  String get submitQueueUploadedAnalysing =>
      'Game uploaded. The analysis has started.';

  @override
  String submitQueueUploadedHeld(String reason) {
    return 'Game saved. Analysis not started: $reason';
  }

  @override
  String get submitQueueOpenGame => 'Open';

  @override
  String get submitQueueHoldLimitReached => 'Your analysis limit is used up.';

  @override
  String get submitQueueHoldQueueFull =>
      'Too many of your analyses are still waiting.';

  @override
  String get submitQueueHoldRateLimited => 'Too many requests in a short time.';

  @override
  String get submitQueueHoldEmailNotVerified =>
      'Your e-mail address is not confirmed yet.';

  @override
  String get submitQueueHoldAiConsentRequired =>
      'Your consent to the AI analysis is missing.';

  @override
  String get submitQueueHoldRequestFailed => 'The request did not get through.';

  @override
  String get librarySearchHint => 'Search player or event';

  @override
  String get librarySearchClear => 'Clear search';

  @override
  String get libraryFilterDates => 'Date';

  @override
  String libraryFilterDatesRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get libraryFilterDatesClear => 'Clear date filter';

  @override
  String get libraryDatePickerHelp => 'Games played between';

  @override
  String get libraryNoMatchesTitle => 'No games found';

  @override
  String get libraryNoMatchesMessage =>
      'Try another name or a wider date range.';

  @override
  String get libraryClearFilters => 'Clear filters';

  @override
  String get libraryOfflineBanner =>
      'You\'re offline. These are the games saved on this device.';

  @override
  String get libraryOfflineEmpty =>
      'You\'re offline, and no games are saved on this device yet.';

  @override
  String get libraryRefreshFailedBanner => 'The list could not be updated.';

  @override
  String libraryPlayersVs(String white, String black) {
    return '$white – $black';
  }

  @override
  String get libraryWhite => 'White';

  @override
  String get libraryBlack => 'Black';

  @override
  String get libraryDateUnknown => 'No date';

  @override
  String get libraryStatusDraft => 'Draft';

  @override
  String get libraryStatusWaiting => 'Waiting to upload';

  @override
  String get libraryStatusUploadFailed => 'Upload failed';

  @override
  String get libraryStatusAnalysing => 'Analysing…';

  @override
  String get libraryCoachComments => 'With coach comments';

  @override
  String get libraryStatusReady => 'Analysis ready';

  @override
  String get libraryStatusFailed => 'Analysis failed';

  @override
  String get libraryStatusNotAnalysed => 'Not analysed';

  @override
  String get libraryDeleteTitle => 'Delete this game?';

  @override
  String get libraryDeleteMessage =>
      'The game and its analysis are removed from your account, on the website too. This cannot be undone.';

  @override
  String get libraryDeleteDraftTitle => 'Delete this draft?';

  @override
  String get libraryDeleteDraftMessage => 'The moves you entered will be lost.';

  @override
  String get libraryDeleteConfirm => 'Delete';

  @override
  String get libraryDeleteCancel => 'Cancel';

  @override
  String get libraryDeleted => 'Game deleted';

  @override
  String get libraryDraftDeleted => 'Draft deleted';

  @override
  String get libraryDeleteFailed => 'That could not be deleted. Try again.';

  @override
  String get libraryDraftWaitingInfo =>
      'This game is sent as soon as you\'re online.';

  @override
  String get libraryDraftFailedInfo => 'This game could not be uploaded.';

  @override
  String get libraryLoadingMore => 'Loading more games';

  @override
  String get gameDetailNotFoundTitle => 'Game not found';

  @override
  String get gameDetailNotFoundMessage =>
      'It may have been deleted on another device.';

  @override
  String get gameDetailOutcomeWin => 'You won';

  @override
  String get gameDetailOutcomeLoss => 'You lost';

  @override
  String get gameDetailOutcomeDraw => 'Draw';

  @override
  String gameDetailMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves',
      one: '1 move',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailFinalPosition => 'Final position';

  @override
  String get gameDetailDelete => 'Delete game';

  @override
  String get gameDetailAnalyse => 'Analyse this game';

  @override
  String get gameDetailAnalyseHint =>
      'The coach goes through your game and explains the key moments. It takes a few minutes.';

  @override
  String get gameDetailOpenAnalysis => 'Open analysis';

  @override
  String get gameDetailReadyMessage => 'Your analysis is ready.';

  @override
  String get gameDetailQueuedTitle => 'Waiting in the queue';

  @override
  String get gameDetailQueuedNext => 'Your game is next.';

  @override
  String gameDetailQueuedPosition(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games are ahead of yours.',
      one: '1 game is ahead of yours.',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailRunningTitle => 'Analysing your game';

  @override
  String get gameDetailStageEngine => 'The engine is checking every move.';

  @override
  String get gameDetailStageCoach => 'The coach is writing the comments.';

  @override
  String get gameDetailStageOther => 'This takes a few minutes.';

  @override
  String get gameDetailLeaveHint =>
      'You can leave the app. We\'ll notify you when the analysis is ready.';

  @override
  String get gameDetailFailedTitle => 'The analysis failed';

  @override
  String get gameDetailFailedMessage =>
      'Something went wrong on our side. This attempt does not count towards your limit.';

  @override
  String get gameDetailSheetClose => 'Close';

  @override
  String get gameDetailLimitTitleDay => 'Daily limit reached';

  @override
  String get gameDetailLimitTitleMonth => 'Monthly limit reached';

  @override
  String get gameDetailLimitTitleOther => 'Analysis limit reached';

  @override
  String gameDetailLimitBodyDay(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'You can have $limit games analysed per day, and you\'ve used them all today.',
      one: 'You can have 1 game analysed per day, and you\'ve used it today.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitBodyMonth(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'You can have $limit games analysed per month, and you\'ve used them all this month.',
      one: 'You can have 1 game analysed per month, and you\'ve used it this month.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitBodyOther(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'You have used all $limit analyses.',
      one: 'You have used your 1 analysis.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitReset(String when) {
    return 'You can request analyses again from $when.';
  }

  @override
  String get gameDetailLimitSaved =>
      'Your game is saved. You can have it analysed later.';

  @override
  String get gameDetailLimitFree =>
      'Entering, importing and reviewing games is never limited.';

  @override
  String get gameDetailQueueFullTitle => 'Too many analyses at once';

  @override
  String gameDetailQueueFullBody(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other:
          'Only $max of your games can be analysed at a time. Wait until one is finished, then try again.',
      one: 'Only 1 of your games can be analysed at a time. Wait until it is finished, then try again.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailRateLimited(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Too many requests. Try again in $seconds seconds.',
      one: 'Too many requests. Try again in 1 second.',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailEmailTitle => 'Confirm your e-mail address';

  @override
  String get gameDetailEmailBody =>
      'To have games analysed, open the link in the e-mail we sent you when you registered. Then come back and tap the button below.';

  @override
  String get gameDetailEmailAction => 'I\'ve confirmed it';

  @override
  String get gameDetailEmailStill => 'Your address is not confirmed yet.';

  @override
  String get gameDetailConsentNeeded =>
      'The analysis needs your consent to AI processing.';

  @override
  String get gameDetailRequestFailed =>
      'The analysis could not be requested. Try again.';

  @override
  String get gameDetailRequestOffline =>
      'You\'re offline. Connect to the internet and try again.';

  @override
  String get usageTitle => 'Analyses';

  @override
  String usageDailyLeft(int remaining, int limit, String time) {
    return '$remaining of $limit analyses left today · resets at $time';
  }

  @override
  String usageDailyNone(String time) {
    return 'No analyses left today · resets at $time';
  }

  @override
  String usageMonthlyLeft(int remaining, int limit, String date) {
    return '$remaining of $limit analyses left this month · resets on $date';
  }

  @override
  String usageMonthlyNone(String date) {
    return 'No analyses left this month · resets on $date';
  }

  @override
  String get usageUnlimited => 'Unlimited analyses';

  @override
  String get usageUnavailable => 'The numbers are not available right now.';

  @override
  String get analysisNoticeReady => 'Your analysis is ready.';

  @override
  String analysisNoticeReadyOpponent(String name) {
    return 'Your game against $name has been analysed.';
  }

  @override
  String get analysisNoticeOpen => 'Open';

  @override
  String get analysisNoticeFailed =>
      'An analysis failed. It doesn\'t count towards your limit.';

  @override
  String get analysisNoticeView => 'View';

  @override
  String get gameDetailStagedHint =>
      'The engine goes through every move and marks the positions worth a closer look. It takes a few minutes and is free.';

  @override
  String get gameDetailStageStripLabel => 'Analysis steps';

  @override
  String get gameDetailStageNameEngine => 'Engine';

  @override
  String get gameDetailStageNameKeyPositions => 'Key positions';

  @override
  String get gameDetailStageNameDeep => 'Deep analysis';

  @override
  String get gameDetailStageNameCoach => 'Coach';

  @override
  String get gameDetailStageStateNotRun => 'Not started';

  @override
  String get gameDetailStageStateWaiting => 'Waiting';

  @override
  String get gameDetailStageStateRunning => 'Running…';

  @override
  String gameDetailStageStateProgress(int done, int total) {
    return '$done of $total';
  }

  @override
  String get gameDetailStageStateReady => 'Ready';

  @override
  String get gameDetailStageStateFailed => 'Failed';

  @override
  String get gameDetailStageStateStale => 'Out of date';

  @override
  String gameDetailStageRowSemantics(String stage, String state) {
    return '$stage: $state';
  }

  @override
  String get gameDetailAskCoach => 'Get coach comments';

  @override
  String get gameDetailAskCoachHint =>
      'The coach writes about your key moments. This is the only step that counts against your quota.';

  @override
  String get gameDetailStepFailedTitle => 'This step failed';

  @override
  String get gameDetailRetryStage => 'Try this step again';

  @override
  String get gameDetailFailureInputMissing =>
      'An earlier step has to run again.';

  @override
  String get gameDetailFailureInvalidPgn =>
      'We could not read the moves of this game.';

  @override
  String get gameDetailFailureTimeout => 'It took too long. Try again.';

  @override
  String get gameDetailFailureTooManyAttempts =>
      'Too many attempts. Try again later.';

  @override
  String get gameDetailStaleTitle => 'Your moves changed';

  @override
  String get gameDetailStaleMessage =>
      'The analysis was made for the earlier moves.';

  @override
  String get gameDetailReanalyse => 'Analyse again';

  @override
  String get analysisNoticeEngineReady =>
      'The engine analysis of your game is ready.';

  @override
  String analysisNoticeEngineReadyOpponent(String name) {
    return 'Your game against $name has been analysed by the engine.';
  }

  @override
  String get analysisNoticeStageFailed => 'A step of the analysis failed.';

  @override
  String get analysisNoticeStale =>
      'Your moves changed, so the analysis stopped.';

  @override
  String get reviewStageRunning => 'The analysis is running…';

  @override
  String get reviewStageLookingForKeyPositions =>
      'Engine analysis ready. Looking for key positions…';

  @override
  String get reviewStageDeepRunning =>
      'Key positions marked. Deep analysis running…';

  @override
  String get reviewStageDeepReady => 'Deep analysis ready.';

  @override
  String get reviewStageCoachWriting => 'Your coach is writing…';

  @override
  String get reviewStageFailed => 'This step failed.';

  @override
  String get reviewStageStale => 'Your moves changed since this analysis.';

  @override
  String get reviewAskCoach => 'Ask the coach';

  @override
  String get reviewStageRetry => 'Try again';

  @override
  String get reviewSummaryNoCoach => 'The coach has not written yet.';

  @override
  String get libraryStatusEngineReady => 'Engine analysis';

  @override
  String get gameDetailRerunCoach => 'Run the coach again';

  @override
  String get gameDetailAnalyseIntro =>
      'The analysis takes a few minutes and is free. The coach\'s comments are limited.';

  @override
  String get gameDetailPhaseReading => 'Reading your game…';

  @override
  String get gameDetailPhaseCritical => 'Looking at the critical moments…';

  @override
  String get gameDetailPhaseCoach => 'Your coach is writing…';

  @override
  String get gameDetailTryAgain => 'Try again';

  @override
  String gameDetailNoCoach(String reason) {
    return 'The coach was not asked: $reason';
  }

  @override
  String get gameDetailReasonLimit =>
      'your limit for coach comments is used up.';

  @override
  String get gameDetailReasonQueue =>
      'too many of your games are being analysed at once.';

  @override
  String get gameDetailReasonRateLimited =>
      'you asked for a lot in a short time.';

  @override
  String get gameDetailReasonEmail =>
      'your e-mail address is not confirmed yet.';

  @override
  String get gameDetailReasonConsent =>
      'you have not agreed to AI processing yet.';

  @override
  String get gameDetailReasonOther => 'the coach is not available right now.';

  @override
  String get gameDetailAnalysisRunsAnyway =>
      'Your analysis is running. Only the coach\'s comments are missing.';

  @override
  String get analysisNoticeCoachReady =>
      'Your coach has written about your game.';

  @override
  String analysisNoticeCoachReadyOpponent(String name) {
    return 'Your coach has written about your game against $name.';
  }

  @override
  String get reviewAnalysisFailed => 'The analysis failed.';

  @override
  String get chessComTitle => 'Chess.com';

  @override
  String chessComConnectTitle(String site) {
    return 'Connect your $site account';
  }

  @override
  String chessComConnectHint(String site) {
    return 'Enter your $site username. Your games there are public, so no password is needed. The server fetches them and analyses your newest games.';
  }

  @override
  String chessComUsernameLabel(String site) {
    return '$site username';
  }

  @override
  String get chessComConnect => 'Connect';

  @override
  String chessComNotFound(String site) {
    return 'There is no $site player with this name.';
  }

  @override
  String chessComUnavailable(String site) {
    return '$site cannot be reached right now. Try again.';
  }

  @override
  String get chessComDisconnect => 'Disconnect';

  @override
  String chessComConnectedAs(String username) {
    return 'Connected as $username';
  }

  @override
  String get chessComNoGames => 'No games on this account yet.';

  @override
  String get chessComLoadOlder => 'Load older games';

  @override
  String chessComOutcome(String outcome) {
    String _temp0 = intl.Intl.selectLogic(outcome, {
      'win': 'Won',
      'loss': 'Lost',
      'other': 'Draw',
    });
    return '$_temp0';
  }

  @override
  String chessComTimeClass(String timeClass) {
    String _temp0 = intl.Intl.selectLogic(timeClass, {
      'bullet': 'Bullet',
      'blitz': 'Blitz',
      'rapid': 'Rapid',
      'classical': 'Classical',
      'daily': 'Daily',
      'other': 'Game',
    });
    return '$_temp0';
  }

  @override
  String chessComOpponent(String name) {
    return 'vs $name';
  }

  @override
  String get chessComAnalyseTitle => 'Analyse this game?';

  @override
  String chessComAnalyseBody(String name) {
    return 'Your game against $name is added to your games and the coach analyses it.';
  }

  @override
  String get chessComAnalyse => 'Analyse';

  @override
  String get chessComImported => 'In your games';

  @override
  String get chessComUnreadable => 'This game could not be read.';

  @override
  String get reviewExplainMove => 'Explain this move';

  @override
  String get coachChatExplainQuestion =>
      'Explain this move: was it good or bad, why, and what would have been better?';

  @override
  String get coachChatAsk => 'Ask about this move';

  @override
  String coachChatTitle(String move) {
    return 'Ask about move $move';
  }

  @override
  String get coachChatEmpty =>
      'Ask anything about this move: why it was good or bad, what else was possible, or what the plan is.';

  @override
  String get coachChatHint => 'Your question';

  @override
  String get coachChatSend => 'Send';

  @override
  String get coachChatThinking => 'The coach is thinking…';

  @override
  String get coachChatLoadFailed => 'The chat could not be loaded.';

  @override
  String get coachChatSendFailed =>
      'The question could not be sent. Try again.';

  @override
  String get coachChatRateLimited =>
      'You have asked a lot of questions. Try again later.';

  @override
  String get coachChatNeedsConsent =>
      'The AI coach needs your consent. Request an analysis once to give it.';

  @override
  String get coachChatNeedsEmail =>
      'Please verify your email address to use the AI coach.';

  @override
  String get coachChatBackToGame => 'Back to the game';

  @override
  String chessComRemoveAccount(String name) {
    return 'Remove $name';
  }

  @override
  String chessComMonthGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String get chessComMonthNotLoaded => 'Not on this device yet';

  @override
  String get chessComLoadMonth => 'Load';

  @override
  String get chessComMonthEmpty => 'No games this month that can be analysed.';

  @override
  String libraryMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String get libraryMonthUndated => 'Games without a date';

  @override
  String get chessComOpenFailed =>
      'The game could not be opened. Check your connection and try again.';

  @override
  String get coachUsageTitle => 'Coach usage';

  @override
  String get coachUsageAnalysis => 'Analysis';

  @override
  String coachUsageChat(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chat ($count answers)',
      one: 'Chat (1 answer)',
    );
    return '$_temp0';
  }

  @override
  String coachUsageLine(String tokensIn, String tokensOut, String cost) {
    return '$tokensIn in · $tokensOut out · $cost';
  }

  @override
  String coachUsageTotal(String cost) {
    return 'Total ≈ $cost';
  }

  @override
  String get coachUsageCostUnknown => 'price unknown';

  @override
  String coachUsageModel(String model) {
    return 'Model: $model';
  }

  @override
  String get engineFactChances => 'winning chances White : Black';

  @override
  String get engineFactBest => 'best move';

  @override
  String get engineFactPlayedBest => 'best move, played';

  @override
  String get engineFactAlternative => 'alternative';

  @override
  String get engineFactFound => 'of players at this level find the best move';

  @override
  String get tabOverview => 'Overview';

  @override
  String insightsSummary(int games, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games analysed',
      one: '1 game analysed',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes mistakes',
      one: '1 mistake',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String insightsFewGames(int count) {
    return 'A first impression: patterns become reliable after about $count analysed games.';
  }

  @override
  String get insightsEmptyTitle => 'No patterns yet';

  @override
  String get insightsEmptyMessage =>
      'Analyse a few of your games. Every analysis adds its mistakes here, sorted by what keeps costing you points.';

  @override
  String get insightsEmptyAction => 'Go to my games';

  @override
  String insightsPatternCount(int count, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String insightsPeersFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them most players at your level avoid.',
      one: '1 of them most players at your level avoid.',
    );
    return '$_temp0';
  }

  @override
  String insightsBetter(String san) {
    return 'better $san';
  }

  @override
  String insightsVersus(String name) {
    return 'vs $name';
  }

  @override
  String get mistakeIgnoredThreat => 'Ignored a threat';

  @override
  String get mistakeIgnoredThreatTip =>
      'Your opponent already threatened something and your move did not deal with it. After every opponent move ask: what does this move want? Then check that your reply answers it.';

  @override
  String get mistakeHungPiece => 'Left a piece hanging';

  @override
  String get mistakeHungPieceTip =>
      'Your move left something your opponent could simply take. Before you let go of a piece, check every piece you own: is it attacked, and is it defended enough?';

  @override
  String get mistakeAllowedTactic => 'Allowed a tactic';

  @override
  String get mistakeAllowedTacticTip =>
      'Your move allowed a fork, pin, skewer or mating idea. Look at your opponent\'s checks, captures and threats after your move before you play it.';

  @override
  String get mistakeBadTrade => 'Losing exchange';

  @override
  String get mistakeBadTradeTip =>
      'You started an exchange that loses material. Count attackers and defenders on the square, and the value of each piece, before you capture.';

  @override
  String get mistakeMissedPunishment => 'Let an opponent\'s mistake pass';

  @override
  String get mistakeMissedPunishmentTip =>
      'Your opponent had just made a mistake and you did not take advantage. After each opponent move, look for what has become free or loose.';

  @override
  String get mistakeMissedTactic => 'Missed a tactic';

  @override
  String get mistakeMissedTacticTip =>
      'There was a tactic or a material win for you. Start each move by checking your checks, captures and threats, the forcing moves first.';

  @override
  String get mistakeKingSafety => 'King safety';

  @override
  String get mistakeKingSafetyTip =>
      'The move weakened your king: pawns in front of it pushed, or castling given up. Keep the pawn shield intact unless you have a concrete reason.';

  @override
  String get mistakeDeeperTactic => 'Deeper tactic';

  @override
  String get mistakeDeeperTacticTip =>
      'A blunder whose punishment takes a few moves to see. Open the move and play through the engine line to find the idea.';

  @override
  String get mistakeOpening => 'Opening';

  @override
  String get mistakeOpeningTip =>
      'Mistakes in the first moves. Develop knights and bishops, castle early, and avoid moving the same piece twice or bringing the queen out early.';

  @override
  String get mistakePositional => 'Plan and position';

  @override
  String get mistakePositionalTip =>
      'No single tactic, but the position got worse. Ask which piece is your worst and improve it, and which pawn moves you can never take back.';

  @override
  String get mistakeEndgame => 'Endgame technique';

  @override
  String get mistakeEndgameTip =>
      'Mistakes once most pieces are off. Activate your king, push passed pawns, and put rooks behind passed pawns.';

  @override
  String get mistakeOther => 'Other';

  @override
  String get mistakeOtherTip => 'Open the moves to see what went wrong.';

  @override
  String get mistakeThrewWin => 'Threw away a win';

  @override
  String get mistakeThrewWinHint =>
      'Mistakes made while you were clearly better.';

  @override
  String get mistakeTilt => 'After a mistake';

  @override
  String get mistakeTiltHint => 'Mistakes within three moves of another one.';

  @override
  String get mistakeTimeTrouble => 'Time trouble';

  @override
  String get mistakeTimeTroubleHint =>
      'Mistakes with little time left on the clock.';

  @override
  String get mistakeRushed => 'Played too fast';

  @override
  String get mistakeRushedHint =>
      'Mistakes played in seconds while there was time to think.';

  @override
  String get tabLearn => 'Learn';

  @override
  String get learnMistakesTitle => 'Mistake analysis';

  @override
  String get learnMistakesSubtitle =>
      'What keeps going wrong, with the moves and how to avoid it';

  @override
  String get overviewCleanEyebrow => 'Clean games';

  @override
  String overviewCleanOf(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'of $games analysed games without a mistake',
      one: 'of 1 analysed game without a mistake',
    );
    return '$_temp0';
  }

  @override
  String overviewNextMilestone(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: '$left more clean games to reach $goal',
      one: '1 more clean game to reach $goal',
    );
    return '$_temp0';
  }

  @override
  String get overviewAllMilestones => 'Every milestone reached.';

  @override
  String get overviewStreak => 'Streak';

  @override
  String overviewStreakHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'games in a row with at most one mistake',
      one: 'game in a row with at most one mistake',
    );
    return '$_temp0';
  }

  @override
  String overviewBestStreak(int count) {
    return 'Best: $count';
  }

  @override
  String get overviewTrend => 'Mistakes per game';

  @override
  String overviewTrendLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'last $count games',
      one: 'last game',
    );
    return '$_temp0';
  }

  @override
  String overviewTrendEarlier(String value) {
    return 'Before: $value';
  }

  @override
  String overviewTrendFew(int count) {
    return 'Shown from $count analysed games on.';
  }

  @override
  String get overviewGames => 'Your games';

  @override
  String get overviewBucketClean => 'No mistake';

  @override
  String get overviewBucketOne => '1 mistake';

  @override
  String get overviewBucketFew => '2–3 mistakes';

  @override
  String get overviewBucketMany => '4 or more';

  @override
  String get overviewRecent => 'Recent games';

  @override
  String overviewRecentLabel(int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes mistakes',
      one: '1 mistake',
      zero: 'Clean game',
    );
    return '$_temp0';
  }

  @override
  String get overviewPlayHint =>
      'Every analysed game counts. Play clean and watch these numbers improve.';

  @override
  String get overviewPlayAction => 'Analyse a new game';

  @override
  String get overviewCommon => 'Most common mistakes';

  @override
  String get overviewEmptyTitle => 'Start your record';

  @override
  String get overviewEmptyMessage =>
      'Add a game and have it analysed. Every game without a mistake counts here.';

  @override
  String get overviewEmptyAction => 'Add a game';

  @override
  String get insightsNoneOfKind => 'No mistakes of this kind in these games.';

  @override
  String get gameAccountsTitle => 'Game accounts';

  @override
  String get gameAccountsOwn => 'My games';

  @override
  String get gameAccountsOwnSection => 'Own games';

  @override
  String get gameAccountsOwnHint => 'Games you entered or imported';

  @override
  String get gameAccountsManage => 'Manage accounts';

  @override
  String get gameAccountsSwitch => 'Account';

  @override
  String gameAccountsAdd(String site) {
    return 'Add $site account';
  }

  @override
  String gameAccountsRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get gameAccountsRemoveMessage =>
      'The account\'s games no longer show in the app, and the server stops fetching new ones.';

  @override
  String get gameAccountsRemove => 'Remove';

  @override
  String get gameAccountsLimitReached =>
      'You have the most accounts allowed. Remove one first.';

  @override
  String get gameAccountsRemoveFailed =>
      'The account could not be removed. Check your connection and try again.';

  @override
  String libraryCheckingNew(String site) {
    return 'Checking $site for new games…';
  }

  @override
  String get libraryFetchingTitle => 'Fetching your games';

  @override
  String libraryFetchingMessage(String site) {
    return 'Your $site games appear here as they arrive, newest first.';
  }

  @override
  String libraryFetchingBanner(String site) {
    return 'Older $site games are still being fetched.';
  }

  @override
  String libraryStatusMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
      zero: 'No mistakes',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailCoachOnDemand =>
      'The engine has analysed this game. The coach can explain its key moments to you.';

  @override
  String overviewAnalysisProgress(int analysed, int target) {
    return '$analysed of $target games analysed';
  }

  @override
  String get overviewAnalysisRunning =>
      'The engine analyses them in the background. Your statistics fill in as it goes.';

  @override
  String get overviewAnalysisDone =>
      'All chosen games are analysed. New games are analysed as they come in.';

  @override
  String overviewAnalysisLimited(int limit) {
    return 'For free: the newest $limit games.';
  }

  @override
  String get overviewAnalyseMore => 'Analyse more games';

  @override
  String get overviewAnalysisEmptyTitle => 'Your games are being analysed';

  @override
  String get overviewAnalysisEmptyMessage =>
      'Your statistics appear here as soon as the first games are done.';

  @override
  String get analysisRangeTitle => 'Which games should be analysed?';

  @override
  String analysisRangeRecent(int count) {
    return 'Last $count games';
  }

  @override
  String get analysisRangeSixMonths => 'Last 6 months';

  @override
  String analysisRangeAll(int count) {
    return 'All games ($count)';
  }

  @override
  String get analysisRangeAllUnknown => 'All games';

  @override
  String analysisRangeFreeNote(int limit) {
    return 'The engine analyses up to $limit games per account for free, newest first. Bullet games are left out.';
  }

  @override
  String get analysisRangeFailed =>
      'The choice could not be saved. Check your connection and try again.';

  @override
  String get learnOpeningsTitle => 'Openings';

  @override
  String get learnOpeningsSubtitle =>
      'The openings you play: your games, your score and your training';

  @override
  String openingsSummary(int games, int openings) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games games',
      one: '1 game',
    );
    String _temp1 = intl.Intl.pluralLogic(
      openings,
      locale: localeName,
      other: '$openings openings',
      one: '1 opening',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get openingsWithWhite => 'With White';

  @override
  String get openingsWithBlack => 'With Black';

  @override
  String get openingsFilterName => 'Opening';

  @override
  String get openingsFilterAll => 'All openings';

  @override
  String get openingsSortLabel => 'Sort';

  @override
  String get openingsSortMostPlayed => 'Most played';

  @override
  String get openingsSortBest => 'Best score';

  @override
  String get openingsSortWorst => 'Worst score';

  @override
  String get openingsSortAccuracy => 'Accuracy';

  @override
  String get openingsNoneForColor => 'No analysed game with this colour yet.';

  @override
  String openingsGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String openingsRecord(int wins, int draws, int losses) {
    return '$wins W · $draws D · $losses L';
  }

  @override
  String openingsAccuracy(int value) {
    return 'Accuracy $value%';
  }

  @override
  String openingsTheoryAverage(int move) {
    return 'In theory until move $move on average';
  }

  @override
  String openingsLeftFirst(int count, int games) {
    return 'You left theory first in $count of $games games';
  }

  @override
  String openingsMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes in the opening',
      one: '1 mistake in the opening',
    );
    return '$_temp0';
  }

  @override
  String openingsTheoryUntil(int move) {
    return 'In theory until move $move';
  }

  @override
  String get openingsNoTheory => 'Out of theory from the first move';

  @override
  String get openingsYouLeft => 'then you left it';

  @override
  String get openingsOpponentLeft => 'then your opponent left it';

  @override
  String get openingsResultWin => 'Won';

  @override
  String get openingsResultDraw => 'Draw';

  @override
  String get openingsResultLoss => 'Lost';

  @override
  String get openingsResultUnfinished => 'Not finished';

  @override
  String get openingsEmptyTitle => 'No openings yet';

  @override
  String get openingsEmptyMessage =>
      'Once your games are analysed, you see here which openings you play and how well.';

  @override
  String get overviewAllMistakes => 'All mistakes';

  @override
  String get overviewTopOpenings => 'Your openings';

  @override
  String get overviewOpeningMostPlayed => 'Most played';

  @override
  String get overviewOpeningBest => 'Best score';

  @override
  String get overviewOpeningWorst => 'Worst score';

  @override
  String get overviewAllOpenings => 'All openings';

  @override
  String overviewOpeningGames(int count, String side) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    String _temp1 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return '$_temp0 with $_temp1';
  }

  @override
  String get learnConversationsTitle => 'Coach conversations';

  @override
  String get learnConversationsSubtitle =>
      'Every question you asked the coach, by game and move';

  @override
  String conversationsMove(int move, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return 'Move $move, $_temp0';
  }

  @override
  String conversationsMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String get conversationsNoAnswer => 'No answer yet';

  @override
  String get conversationsEmptyTitle => 'No conversations yet';

  @override
  String get conversationsEmptyMessage =>
      'Ask the coach about a move in a game\'s review. Every conversation is kept here.';

  @override
  String get learnCoachTitle => 'Coach\'s training plan';

  @override
  String get learnCoachSubtitle =>
      'What to practise next, from your analysed games';

  @override
  String get coachPlanEmptyTitle => 'Your training plan';

  @override
  String get coachPlanEmptyMessage =>
      'The coach reads the numbers of your analysed games and suggests what to work on next.';

  @override
  String get coachPlanNoGames =>
      'Analyse a few games first. The coach writes the plan from their mistakes and openings.';

  @override
  String get coachPlanWrite => 'Write my plan';

  @override
  String get coachPlanRewrite => 'Write a new plan';

  @override
  String get coachPlanWriting => 'The coach is writing your plan…';

  @override
  String get coachPlanFocus => 'What to work on';

  @override
  String get coachPlanNextStep => 'This week';

  @override
  String coachPlanWritten(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return 'Written on $date from $_temp0';
  }

  @override
  String coachPlanNewGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games analysed since',
      one: '1 game analysed since',
    );
    return '$_temp0';
  }

  @override
  String get coachPlanFailed =>
      'The plan could not be written. Try again in a moment.';

  @override
  String get coachPlanLoadFailed => 'The plan could not be loaded.';

  @override
  String get coachPlanRateLimited =>
      'You asked for many plans today. Try again tomorrow.';

  @override
  String get coachPlanOpenMistakes => 'See the moves';

  @override
  String get coachPlanOpenOpenings => 'See the openings';

  @override
  String get trainingTactics => 'Tactics puzzles';

  @override
  String get trainingCalculation => 'Calculation';

  @override
  String get trainingBlunderCheck => 'Blunder check';

  @override
  String get trainingOpeningStudy => 'Opening study';

  @override
  String get trainingEndgamePractice => 'Endgame practice';

  @override
  String get trainingSlowGames => 'Slower games';

  @override
  String get trainingGameReview => 'Game review';

  @override
  String get trainingTimeManagement => 'Time management';

  @override
  String get overviewCoachPlan => 'Coach\'s plan';

  @override
  String get overviewCoachPlanEmpty =>
      'Let the coach suggest what to practise next.';

  @override
  String get overviewCoachPlanOpen => 'Open the plan';

  @override
  String get learnExercisesTitle => 'Exercises from your games';

  @override
  String get learnExercisesSubtitle =>
      'Find the better move where you went wrong';

  @override
  String exercisesPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return '$_temp0 to move. Find a better move than in your game.';
  }

  @override
  String get exercisesWrong => 'Not this one. Try again.';

  @override
  String exercisesSolved(String move) {
    return 'Found it: $move.';
  }

  @override
  String exercisesRevealed(String move) {
    return 'The better move: $move.';
  }

  @override
  String exercisesPlayed(String move) {
    return 'In the game you played $move.';
  }

  @override
  String get exercisesShowSolution => 'Show the solution';

  @override
  String get exercisesNext => 'Next';

  @override
  String get exercisesOpenGame => 'Open the game';

  @override
  String get exercisesDoneTitle => 'All caught up';

  @override
  String get exercisesEmptyTitle => 'No exercises yet';

  @override
  String get exercisesEmptyMessage =>
      'Exercises come from the mistakes in your analysed games.';

  @override
  String exercisesVs(String name) {
    return 'vs $name';
  }

  @override
  String get coachPlanPractise => 'Practise';

  @override
  String get exercisesChecking => 'Checking your move…';

  @override
  String exercisesAlsoGood(String move, String best) {
    return 'Also good: $move. The engine plays $best.';
  }

  @override
  String exercisesGoodEnough(String move, String best) {
    return 'That works: $move. $best is a little stronger.';
  }

  @override
  String get exercisesCheckFailed =>
      'The move could not be checked. Try again.';

  @override
  String exercisesSummary(int practised, int total, int due) {
    return '$practised of $total practised · $due due';
  }

  @override
  String get exercisesTagRepeat => 'Repeat';

  @override
  String get exercisesTagNew => 'New';

  @override
  String get insightsPaceAll => 'All';

  @override
  String openingsRates(int wins, int draws, int losses) {
    return '$wins% won · $draws% drawn · $losses% lost';
  }

  @override
  String exercisesDoneNext(String when) {
    return 'The next review is $when.';
  }

  @override
  String get exercisesDoneLater =>
      'New exercises come from your next analysed games.';

  @override
  String exercisesToday(int count) {
    return 'Practised today: $count';
  }

  @override
  String exercisesNextDue(String when) {
    return 'Next review $when';
  }

  @override
  String exercisesComesBack(String when) {
    return 'Comes back $when.';
  }

  @override
  String exercisesWhenInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count hours',
      one: 'in an hour',
    );
    return '$_temp0';
  }

  @override
  String exercisesWhenToday(String time) {
    return 'today at $time';
  }

  @override
  String exercisesWhenTomorrow(String time) {
    return 'tomorrow at $time';
  }

  @override
  String exercisesWhenOn(String date) {
    return 'on $date';
  }

  @override
  String get exercisesInfoTitle => 'How the repetition works';

  @override
  String get exercisesInfoText =>
      'Every position you solve at the first try comes back at growing intervals: after 1 day, after 3 days, after 1 week, then every 3 weeks. If it takes you several tries, the interval does not grow. If you look at the solution, it comes back after an hour. That way the pattern sticks without repeating everything every day.';

  @override
  String get exercisesInfoClose => 'Got it';

  @override
  String get exercisesInfoLabel => 'How does the repetition work?';

  @override
  String get analysisBoardTitle => 'Analysis';

  @override
  String analysisBoardDepth(int depth) {
    return 'Stockfish · depth $depth';
  }

  @override
  String get analysisBoardThinking => 'The engine is thinking…';

  @override
  String get analysisBoardFailed => 'The engine could not start.';

  @override
  String get analysisBoardGameOver => 'The game is over here.';

  @override
  String get analysisBoardHint =>
      'Move freely for both sides. Tap a line to play its first move.';

  @override
  String get analysisBoardBack => 'Back one move';

  @override
  String get analysisBoardForward => 'Forward one move';

  @override
  String get analysisBoardStart => 'Back to the start position';

  @override
  String get exercisesAnalyse => 'Analyse';

  @override
  String get reviewAnalyse => 'Analyse this position';

  @override
  String rewardsProgress(int progress, int target) {
    return '$progress of $target';
  }

  @override
  String insightsNow(String perGame) {
    return 'Now: $perGame mistakes per game';
  }

  @override
  String insightsNowWindow(int games) {
    return 'in the last $games games';
  }

  @override
  String insightsNowBetter(String delta, int games) {
    return '$delta fewer than in the $games games before';
  }

  @override
  String insightsNowWorse(String delta, int games) {
    return '$delta more than in the $games games before';
  }

  @override
  String insightsNowSame(int games) {
    return 'As many as in the $games games before';
  }

  @override
  String insightsPatternRecent(int count, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
      zero: 'none',
    );
    return 'Now: $_temp0 in the last $games games';
  }

  @override
  String insightsPatternExercises(int practised, int total) {
    return 'Exercises: $practised of $total practised';
  }

  @override
  String get insightsStatusInTraining => 'In training';

  @override
  String get insightsStatusTrained => 'Trained';

  @override
  String get insightsStatusRelapse => 'Back again';

  @override
  String get insightsFixedSection => 'Fixed';

  @override
  String insightsFixedBeforeAfter(String before, String after, int games) {
    return 'Before $before per game, since training $after ($games games)';
  }

  @override
  String get rewardsTitle => 'Levels';

  @override
  String rewardsButton(int streak, int earned) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Levels, $streak days in a row',
      one: 'Levels, 1 day in a row',
    );
    return '$_temp0, $earned badges';
  }

  @override
  String get rewardsInfoTitle => 'How levels work';

  @override
  String get rewardsInfoClose => 'Got it';

  @override
  String get rewardsInfoButton => 'How levels work';

  @override
  String insightsInfoButton(String name) {
    return 'About $name';
  }

  @override
  String get insightsInfoClose => 'Got it';

  @override
  String get openingTrainerTitle => 'Opening trainer';

  @override
  String get openingTrainerWhite => 'With White';

  @override
  String get openingTrainerBlack => 'With Black';

  @override
  String get openingTrainerEmptyTitle => 'No lines yet';

  @override
  String get openingTrainerEmptyMessage =>
      'Your lines come from your analysed games and the moves strong players choose. Analyse a few games with this colour first.';

  @override
  String get openingTrainerInfoTitle => 'How the trainer works';

  @override
  String get openingTrainerInfoText =>
      'Your lines come from the openings you play and the moves strong players choose in them. Where you already play a good move, you keep it.\n\nLearn: go through a line with the coach\'s explanations, then play it once from memory. Its moves then go into the repetition.\n\nRepeat: a learned move comes back after an hour, a day, three days, a week and three weeks. A wrong move comes back sooner.';

  @override
  String get openingTrainerInfoClose => 'Got it';

  @override
  String get openingTrainerDoneTitle => 'Done for now';

  @override
  String get openingTrainerDoneNothing => 'Nothing is due right now.';

  @override
  String openingTrainerNextDue(String when) {
    return 'Next repetition $when';
  }

  @override
  String get openingTrainerRepeatPrompt => 'Your move?';

  @override
  String openingTrainerWrong(String move) {
    return 'Not this one. The move is $move: play it.';
  }

  @override
  String openingTrainerAgainLater(String move) {
    return '$move. It comes back once more at the end.';
  }

  @override
  String openingTrainerRight(String move) {
    return 'Right: $move';
  }

  @override
  String get openingTrainerShow => 'Show move';

  @override
  String get openingTrainerUnnamed => 'Line';

  @override
  String get openingTrainerTagNew => 'New';

  @override
  String get openingTrainerTagOwn => 'From your games';

  @override
  String get openingTrainerLearnTitle => 'Learn the line';

  @override
  String get openingTrainerReviewTitle => 'Repeat';

  @override
  String openingTrainerReviewDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves to review',
      one: '1 move to review',
      zero: 'Nothing to review',
    );
    return '$_temp0';
  }

  @override
  String openingTrainerReviewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves left',
      one: '1 move left',
    );
    return '$_temp0';
  }

  @override
  String openingTrainerReviewDone(int recalled, int total) {
    return '$recalled of $total from memory';
  }

  @override
  String openingTrainerLineMoves(int learned, int total) {
    return '$learned of $total moves learned';
  }

  @override
  String get openingTrainerLineLearned => 'Learned';

  @override
  String get openingTrainerStudyStart =>
      'Go through the line move by move. The coach explains each move.';

  @override
  String openingTrainerStudyYours(String move) {
    return 'You play $move';
  }

  @override
  String openingTrainerStudyReplyWhite(String move) {
    return 'White plays $move';
  }

  @override
  String openingTrainerStudyReplyBlack(String move) {
    return 'Black plays $move';
  }

  @override
  String get openingTrainerPrevious => 'Previous move';

  @override
  String get openingTrainerNextMove => 'Next move';

  @override
  String get openingTrainerStartCheck => 'Now play it from memory';

  @override
  String get openingTrainerCheckTag => 'From memory';

  @override
  String get openingTrainerLineDoneTitle => 'Line learned';

  @override
  String openingTrainerLineDoneText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count mistakes. The moves now go into the repetition, the first in an hour.',
      one: '1 mistake. The moves now go into the repetition, the first in an hour.',
      zero: 'No mistakes. The moves now go into the repetition, the first in an hour.',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerLineAgain => 'Once more';

  @override
  String get openingTrainerLineNext => 'Next line';

  @override
  String openingTrainerFamilyLines(int learned, int total) {
    return '$learned of $total lines learned';
  }

  @override
  String openingTrainerNothingDue(String when) {
    return 'Nothing to repeat · next $when';
  }

  @override
  String get openingTrainerLineGames => 'Your games';

  @override
  String openingTrainerLinePlayed(int count, int kept, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0 · last time $kept of $total right';
  }

  @override
  String get openingTrainerLineNeverPlayed => 'Not in your games yet';

  @override
  String get openingTrainerRecordCurrent => 'Latest';

  @override
  String get openingTrainerRecordBest => 'Best';

  @override
  String get openingTrainerRecordWorst => 'Worst';

  @override
  String openingTrainerRecordKept(int kept, int total) {
    return '$kept of $total';
  }

  @override
  String get openingTrainerRecordMovesRight => 'moves right';

  @override
  String get openingTrainerRecordNoMistake => 'no mistake';

  @override
  String get openingTrainerRecordChart =>
      'Your moves right per game, oldest to newest';

  @override
  String get openingTrainerRecordTrainingStart => 'Training started';

  @override
  String get openingTrainerRecordEmptyMessage =>
      'This line comes from theory: strong players reach it. Once one of your analysed games goes along it, it shows up here.';

  @override
  String openingTrainerGameMistake(int number, String played, String right) {
    return 'Move $number: you played $played, right is $right';
  }

  @override
  String openingTrainerGameOpponentLeft(int number) {
    return 'Your opponent left the line on move $number';
  }

  @override
  String get openingTrainerGameWhole => 'Whole line played';

  @override
  String openingTrainerGameEnded(int number) {
    return 'Game ended on move $number';
  }

  @override
  String get openingTrainerOutcomeWin => 'Won';

  @override
  String get openingTrainerOutcomeLoss => 'Lost';

  @override
  String get openingTrainerOutcomeDraw => 'Draw';

  @override
  String get openingTrainerOutcomeOngoing => 'Unfinished';

  @override
  String get openingTrainerGameOpponent => 'Opponent';

  @override
  String openingTrainerInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count hours',
      one: 'in 1 hour',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerTomorrow => 'tomorrow';

  @override
  String openingTrainerOn(String date) {
    return 'on $date';
  }

  @override
  String get learnOpeningTrainerTitle => 'Opening trainer';

  @override
  String get learnOpeningTrainerSubtitle =>
      'Learn your lines move by move, with repetition';

  @override
  String get openingTrainerEffectBefore => 'Before training';

  @override
  String get openingTrainerEffectSince => 'Since training';

  @override
  String openingTrainerEffectRate(int percent) {
    return '$percent % mistakes';
  }

  @override
  String openingTrainerEffectGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
      zero: 'No games',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerEffectNotStarted => 'Not started yet';

  @override
  String openingTrainerEffectTrained(int learned, int total) {
    return 'Training: $learned of $total moves learned';
  }

  @override
  String get openingTrainerEffectHint =>
      'Mistake: a game where you left the line yourself.';

  @override
  String get gameDetailAccuracy => 'Accuracy';

  @override
  String get gameDetailOpening => 'Opening';

  @override
  String get gameDetailOpeningLater =>
      'The opening appears here after the analysis.';

  @override
  String gameDetailBookMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves of theory',
      one: '1 move of theory',
      zero: 'Out of theory at once',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailLeftBookYou => 'You left theory first';

  @override
  String get gameDetailLeftBookOpponent => 'Your opponent left theory first';

  @override
  String get gameDetailStayedInBook => 'In theory to the end';

  @override
  String gameDetailMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
      zero: 'No mistakes',
    );
    return '$_temp0';
  }

  @override
  String gameDetailBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count blunders',
      one: '1 blunder',
    );
    return '$_temp0';
  }

  @override
  String get openingPuzzlesTitle => 'Opening tactics';

  @override
  String get openingPuzzlesEntry => 'Tactics from this opening';

  @override
  String get openingPuzzlesEntrySubtitle =>
      'Puzzles from real games of your lines';

  @override
  String openingPuzzlesPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return '$_temp0 to move. Find the best move.';
  }

  @override
  String get openingPuzzlesKeepGoing => 'Good. Keep going.';

  @override
  String get openingPuzzlesWrong => 'Not this one. Try again.';

  @override
  String get openingPuzzlesSolved => 'Solved.';

  @override
  String openingPuzzlesSolution(String moves) {
    return 'Solution: $moves';
  }

  @override
  String get openingPuzzlesShowSolution => 'Show the solution';

  @override
  String get openingPuzzlesNext => 'Next';

  @override
  String openingPuzzlesFrom(String opening) {
    return 'From $opening';
  }

  @override
  String get openingPuzzlesAgain => 'Again';

  @override
  String openingPuzzlesSolvedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solved',
      one: '1 solved',
    );
    return '$_temp0';
  }

  @override
  String get openingPuzzlesEmptyTitle => 'No puzzles for this opening yet';

  @override
  String get openingPuzzlesEmptyMessage =>
      'The puzzle collection has no tactics from games of these lines.';

  @override
  String get openingPuzzlesDoneTitle => 'All puzzles solved';

  @override
  String get openingPuzzlesDoneMessage =>
      'You solved every puzzle of this opening.';

  @override
  String openingsRecentGames(int count, int recent) {
    return '$count games · last $recent';
  }

  @override
  String overviewGamesLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games loaded',
      one: '1 game loaded',
    );
    return '$_temp0';
  }

  @override
  String get openingCoachEmpty =>
      'Ask about this move: why it is played, why not another move, what the plan is. The coach checks every move you name with the engine.';

  @override
  String get openingCoachWhy => 'Why this move?';

  @override
  String get openingsTrain => 'Train';

  @override
  String get openingsNotTrained => 'No lines to train for this opening yet.';

  @override
  String get openingsTactics => 'Tactics';

  @override
  String get openingTrainerFamilyGames => 'Your games';

  @override
  String get overviewTrainingTitle => 'Today\'s training';

  @override
  String overviewTrainingStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingExercises => 'Exercises';

  @override
  String overviewTrainingDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to repeat',
      one: '1 to repeat',
    );
    return '$_temp0';
  }

  @override
  String overviewTrainingNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new',
      one: '1 new',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingNothingDue => 'Nothing due';

  @override
  String overviewTrainingLearned(int learned, int total) {
    return '$learned of $total learned';
  }

  @override
  String overviewTrainingMovesDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count moves to repeat',
      one: '1 move to repeat',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingStart => 'Start training';

  @override
  String get overviewTrainingStartExercises => 'Your mistakes';

  @override
  String get overviewTrainingStartOpenings => 'Openings';

  @override
  String get overviewTrainingStartTactics => 'Tactics';

  @override
  String get overviewTrainingStartBot => 'Play a bot';

  @override
  String get overviewTrainingBotStatus => 'Plays like a human';

  @override
  String overviewTrainingTactics(int rating, int best) {
    return '$rating · Best $best';
  }

  @override
  String get overviewTrainingAllDone =>
      'All done for today. Come back tomorrow.';

  @override
  String get newGamePlayBot => 'Play a bot';

  @override
  String get newGamePlayBotHint =>
      'Bots play like a person of the rating you pick, right on your device, even offline.';

  @override
  String get botsTitle => 'Bots';

  @override
  String get botsEmpty =>
      'No bots yet. Make one with the strength and opening you want to practise.';

  @override
  String get botsCreate => 'New bot';

  @override
  String get botsLoadFailed => 'Your bots could not be loaded.';

  @override
  String get botsEdit => 'Edit';

  @override
  String botRating(int elo) {
    return 'Rating $elo';
  }

  @override
  String get botSideWhite => 'You play White';

  @override
  String get botSideBlack => 'You play Black';

  @override
  String get botSideRandom => 'Random colour';

  @override
  String get botAnyOpening => 'No set opening';

  @override
  String get botEditorNew => 'New bot';

  @override
  String get botEditorEdit => 'Edit bot';

  @override
  String get botName => 'Name';

  @override
  String get botStrength => 'Strength';

  @override
  String get botSide => 'Your colour';

  @override
  String get botWhite => 'White';

  @override
  String get botBlack => 'Black';

  @override
  String get botRandom => 'Random';

  @override
  String get botOpening => 'Opening';

  @override
  String get botOpeningNone =>
      'None: the bot plays its own moves from the start';

  @override
  String get botLines => 'Lines';

  @override
  String botLinesAll(String opening) {
    return 'Any line of $opening';
  }

  @override
  String get botLineOnly => 'This line only';

  @override
  String get botLinesHint =>
      'With one line the bot always plays it. With a whole opening it picks a different line each game.';

  @override
  String get botOpeningSearch => 'Search openings';

  @override
  String get botYourOpenings => 'Your openings';

  @override
  String get botAllOpenings => 'All openings';

  @override
  String get botSave => 'Save';

  @override
  String get botDelete => 'Delete bot';

  @override
  String botDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get botCancel => 'Cancel';

  @override
  String get botSaveFailed => 'The bot could not be saved.';

  @override
  String get botPlay => 'Play';

  @override
  String botThinking(String name) {
    return '$name is thinking…';
  }

  @override
  String get botYourMove => 'Your move';

  @override
  String get botResign => 'Resign';

  @override
  String get botResignConfirm => 'Resign this game?';

  @override
  String get botWon => 'You won';

  @override
  String get botLost => 'You lost';

  @override
  String get botDraw => 'Draw';

  @override
  String get botEndCheckmate => 'Checkmate';

  @override
  String get botEndStalemate => 'Stalemate';

  @override
  String get botEndInsufficient => 'Not enough material to mate';

  @override
  String get botEndRepetition => 'Threefold repetition';

  @override
  String get botEndFiftyMoves => 'Fifty moves without a capture or pawn move';

  @override
  String get botEndResigned => 'Resigned';

  @override
  String get botAnalyse => 'Save and analyse';

  @override
  String get botSaveOnly => 'Save only';

  @override
  String get botPlayAgain => 'Play again';

  @override
  String get botEngineFailed =>
      'The bot could not move. Please try again later.';

  @override
  String get botLeaveConfirm => 'Leave the game?';

  @override
  String get botLeave => 'Leave';

  @override
  String get botEventName => 'Bot game';

  @override
  String get openingsPlayBot => 'Play a bot';

  @override
  String get botYou => 'You';

  @override
  String get botViewingEarlier => 'Looking at an earlier move';

  @override
  String get libraryBotGame => 'Bot';

  @override
  String get libraryFilterBots => 'Bot games';

  @override
  String get openingsWins => 'Wins';

  @override
  String get openingsDraws => 'Draws';

  @override
  String get openingsLosses => 'Losses';

  @override
  String openingsGoalGames(int goal) {
    return 'Goal: $goal games';
  }

  @override
  String openingsGoalProgress(int games, int goal) {
    return '$games of $goal';
  }

  @override
  String openingsGoalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more games to reach it',
      one: '1 more game to reach it',
    );
    return '$_temp0';
  }

  @override
  String openingsPositionLabel(String name) {
    return 'Position of the $name';
  }

  @override
  String get openingsGamesAndDetails => 'Games and details';

  @override
  String get openingsAccuracyLabel => 'Accuracy';

  @override
  String get learnEndgamesTitle => 'Endgames';

  @override
  String get learnEndgamesSubtitle =>
      'How you play your endgames: rook endings, pawn endings and more';

  @override
  String get endgameTopicEndgame => 'All endgames';

  @override
  String get endgameTopicEndgameTip =>
      'Every endgame of your games together: did you keep what you had?';

  @override
  String get endgameTopicQueenMate => 'Mate with the queen';

  @override
  String get endgameTopicQueenMateTip =>
      'Drive the king to the edge with the queen, without stalemate.';

  @override
  String get endgameTopicRookMate => 'Mate with the rook';

  @override
  String get endgameTopicRookMateTip =>
      'King and rook push the king to the edge, rank by rank.';

  @override
  String get endgameTopicSquareRule => 'The square rule';

  @override
  String get endgameTopicSquareRuleTip =>
      'If the king reaches the passed pawn\'s square, it catches the pawn.';

  @override
  String get endgameTopicKingPawn => 'King and pawn against king';

  @override
  String get endgameTopicKingPawnTip =>
      'Opposition and key squares decide between win and draw.';

  @override
  String get endgameTopicStalemateTrap => 'Stalemate trap';

  @override
  String get endgameTopicStalemateTrapTip =>
      'Before every move, check that the opponent still has a move.';

  @override
  String get endgameTopicQueenVsPawn => 'Queen against pawn';

  @override
  String get endgameTopicQueenVsPawnTip =>
      'The queen beats centre and knight pawns; bishop and rook pawns often draw.';

  @override
  String get endgameTopicPawnEndgame => 'Pawn endgames';

  @override
  String get endgameTopicPawnEndgameTip =>
      'Count tempi: the outside passed pawn, breakthroughs, triangulation.';

  @override
  String get endgameTopicKnightVsPawn => 'Knight against pawn';

  @override
  String get endgameTopicKnightVsPawnTip =>
      'The knight stops the pawn; the rook pawn is the hard case.';

  @override
  String get endgameTopicRookVsPawn => 'Rook against pawn';

  @override
  String get endgameTopicRookVsPawnTip =>
      'Count the moves and cut off the enemy king.';

  @override
  String get endgameTopicWrongRookPawn => 'Wrong rook pawn';

  @override
  String get endgameTopicWrongRookPawnTip =>
      'If the bishop does not control the promotion square, it is a draw.';

  @override
  String get endgameTopicLucena => 'Lucena position';

  @override
  String get endgameTopicLucenaTip =>
      'Build a bridge: the rook shields the king from the checks.';

  @override
  String get endgameTopicPhilidor => 'Philidor position';

  @override
  String get endgameTopicPhilidorTip =>
      'The rook holds the third rank, then checks from behind.';

  @override
  String get endgameTopicRookEndgame => 'Rook endgames';

  @override
  String get endgameTopicRookEndgameTip =>
      'Keep the rook active; rooks belong behind passed pawns.';

  @override
  String get endgameTopicOppositeBishops => 'Opposite-coloured bishops';

  @override
  String get endgameTopicOppositeBishopsTip =>
      'Often a draw: the defender builds a fortress.';

  @override
  String get endgameTopicQueenEndgame => 'Queen endgames';

  @override
  String get endgameTopicQueenEndgameTip =>
      'Perpetual check is always in the air: shelter your king.';

  @override
  String endgamesSummary(int endgames, int games) {
    return 'Endgames in $endgames of $games analysed games';
  }

  @override
  String endgamesReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Reached $count times',
      one: 'Reached once',
    );
    return '$_temp0';
  }

  @override
  String get endgamesKeptLabel => 'Kept';

  @override
  String endgamesConverted(int done, int total) {
    return 'Wins converted: $done of $total';
  }

  @override
  String endgamesHeld(int done, int total) {
    return 'Level positions held: $done of $total';
  }

  @override
  String endgamesSaved(int done, int total) {
    return 'Lost positions saved: $done of $total';
  }

  @override
  String endgamesErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Errors in $count games',
      one: 'Errors in 1 game',
    );
    return '$_temp0';
  }

  @override
  String endgamesPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games are still being evaluated. Pull down to refresh.',
      one: '1 game is still being evaluated. Pull down to refresh.',
    );
    return '$_temp0';
  }

  @override
  String get endgamesEmptyTitle => 'No endgames yet';

  @override
  String get endgamesEmptyMessage =>
      'Once an analysed game reaches an endgame, you see here how you played it.';

  @override
  String get endgamesValueWin => 'Win';

  @override
  String get endgamesValueDraw => 'Draw';

  @override
  String get endgamesValueLoss => 'Loss';

  @override
  String endgamesChange(String entry, String exit) {
    return '$entry → $exit';
  }

  @override
  String get endgamesShowGames => 'Your games';

  @override
  String get coachPlanOpenEndgames => 'See the endgames';

  @override
  String get endgamesExact => 'checked exactly';

  @override
  String get endgameTrainerTitle => 'Endgame trainer';

  @override
  String get endgameTrainerEntry => 'Train endgames';

  @override
  String get endgameTrainerEntrySubtitle =>
      'Textbook positions against a perfect opponent, and tactics';

  @override
  String endgameTrainerDue(int count) {
    return '$count due';
  }

  @override
  String endgameTrainerPositions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count positions',
      one: '1 position',
    );
    return '$_temp0';
  }

  @override
  String get endgameTrainerTactics => 'Tactics';

  @override
  String get endgameTrainerIdea => 'The idea';

  @override
  String get endgameTrainerPlayOut => 'Play it out';

  @override
  String get endgameTrainerPuzzles => 'Tactics puzzles';

  @override
  String get endgameGoalMate => 'Checkmate';

  @override
  String get endgameGoalWin => 'Win: promote or reach a basic mate';

  @override
  String endgameGoalDraw(int moves) {
    return 'Hold the draw for $moves moves';
  }

  @override
  String get endgameDrillNew => 'New';

  @override
  String get endgameDrillDueNow => 'Due';

  @override
  String endgameDrillAgain(String when) {
    return 'Again $when';
  }

  @override
  String endgameDrillPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return 'You play $_temp0. Your move.';
  }

  @override
  String endgameDrillMovesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more moves to hold',
      one: '1 more move to hold',
    );
    return '$_temp0';
  }

  @override
  String get endgameDrillThrownWin => 'That throws the win.';

  @override
  String get endgameDrillThrownDraw => 'That loses.';

  @override
  String endgameDrillBetter(String moves) {
    return 'Better: $moves';
  }

  @override
  String get endgameDrillTryAgain => 'Try again';

  @override
  String get endgameDrillRestart => 'Start over';

  @override
  String get endgameDrillCheckmate => 'Checkmate!';

  @override
  String get endgameDrillConverted => 'Won: the rest is a basic mate.';

  @override
  String get endgameDrillHeld => 'Draw held.';

  @override
  String get endgameDrillDraw => 'Draw.';

  @override
  String get endgameDrillNext => 'Next position';

  @override
  String get endgameDrillError => 'The move could not be checked. Try again.';

  @override
  String get endgamePuzzlesEmpty => 'No puzzles for this topic yet.';

  @override
  String get endgameLessonStepsTitle => 'How it works';

  @override
  String get endgameLessonMistakeTitle => 'Typical mistake';

  @override
  String get endgameLessonExampleTitle => 'Example';

  @override
  String get endgameLessonQueenMateSteps =>
      'Box the king in with the queen alone: put it a knight\'s move away from the king and follow each king move, so the box shrinks.\nOnce the king is on the edge, stop and bring your own king up.\nMate with the queen on the edge, protected by your king or with your king opposite.';

  @override
  String get endgameLessonQueenMateMistake =>
      'Stalemate. When the lone king has one or two squares left, check before every queen move that it still has a move.';

  @override
  String get endgameLessonQueenMateExample =>
      'Qc8 is mate. Qc7 would be stalemate.';

  @override
  String get endgameLessonRookMateSteps =>
      'Cut the king off with the rook along a rank or file.\nBring your king up until the kings stand opposite each other, one square between them.\nWhen they stand opposite, check from the side: the king has to step back.\nWhen the king steps aside instead, make a waiting move with the rook along its line.\nRepeat until the king is on the edge; the check there is mate.';

  @override
  String get endgameLessonRookMateMistake =>
      'Checking when the kings do not stand opposite, or leaving the rook unprotected next to the enemy king.';

  @override
  String get endgameLessonRookMateExample =>
      'The kings stand opposite: Ra8 is mate.';

  @override
  String get endgameLessonSquareRuleSteps =>
      'Draw a square from the passed pawn to its promotion rank: each side is as long as the pawn\'s way to the promotion square.\nIf the defending king can step into the square, it catches the pawn.\nIf it cannot, the pawn queens, unless its own king blocks it.\nA pawn on its starting rank may move two squares: count its square from the next rank.';

  @override
  String get endgameLessonSquareRuleMistake =>
      'Playing any other move first. One tempo decides the race.';

  @override
  String get endgameLessonSquareRuleExample =>
      'Black to move: only Ke5 draws, stepping into the square of the b-pawn.';

  @override
  String get endgameLessonKingPawnSteps =>
      'Put your king in front of the pawn, not behind it.\nAim for the key squares: two ranks in front of the pawn; from the fifth rank on, also one rank in front.\nWhen the kings face each other, the side that does not have to move has the opposition.\nDefending: stay in front of the pawn and step straight back, so you can take the opposition again.\nA rook pawn is a draw once the defending king reaches the corner.';

  @override
  String get endgameLessonKingPawnMistake =>
      'Pushing the pawn too early. With your king in front, the pawn can wait.';

  @override
  String get endgameLessonKingPawnExample =>
      'Only Kd5 wins: the king goes in front of the pawn, to a key square.';

  @override
  String get endgameLessonQueenVsPawnSteps =>
      'Check or attack the pawn so the king has to step in front of it.\nEach time it does, your king gets a free move closer.\nRepeat until your king helps to win the pawn or to mate.\nAgainst a centre or knight pawn this always wins.\nAgainst a rook or bishop pawn the defender uses stalemate in the corner: usually a draw, unless your king is already close.';

  @override
  String get endgameLessonQueenVsPawnMistake =>
      'Checking at random. Every check should drive the king onto the pawn\'s promotion square.';

  @override
  String get endgameLessonQueenVsPawnExample =>
      'A centre pawn loses: White starts with a check, Qg2+, Qh2+ or Qg4+.';

  @override
  String get endgameLessonPawnEndgameSteps =>
      'Count before you trade into a pawn ending: there is no way back.\nBring your king to the centre first; in a pawn ending it is your strongest piece.\nAn outside passed pawn wins: it pulls the enemy king away, and your king takes the pawns on the other side.\nPawns facing each other: a breakthrough can make a passed pawn. Count whether it queens first.\nWith three king moves around a square (triangulation) you hand the move to your opponent.';

  @override
  String get endgameLessonPawnEndgameMistake =>
      'Trading the last pieces into a lost pawn ending, or pushing pawns before your king is in place.';

  @override
  String get endgameLessonPawnEndgameExample =>
      'The breakthrough: only b6 wins. Whatever Black takes, a white pawn queens.';

  @override
  String get endgameLessonKnightVsPawnSteps =>
      'The knight stops a pawn best from in front, on the promotion square or the square before it.\nCount the knight moves to the pawn\'s path: if the knight gets there in time, it holds.\nA rook pawn is the hard case: near the edge the knight has few squares.\nWith your king close, the knight usually wins the pawn.';

  @override
  String get endgameLessonKnightVsPawnMistake =>
      'Chasing the pawn from behind. Head for its path, ahead of it.';

  @override
  String get endgameLessonKnightVsPawnExample =>
      'Only Nd6 holds: from there the knight reaches the pawn\'s path in time.';

  @override
  String get endgameLessonRookVsPawnSteps =>
      'Count: how many moves does the pawn need, and how many does your king need to reach it?\nCut the enemy king off from the pawn with the rook.\nThe rook is strongest behind the pawn.\nIf your king is in time, the rook wins; if not, it is often a draw, and sometimes the pawn even wins.';

  @override
  String get endgameLessonRookVsPawnMistake =>
      'Checking the king from the front: it walks forward beside its pawn.';

  @override
  String get endgameLessonRookVsPawnExample =>
      'Only Rf7 wins: the rook goes behind the pawn.';

  @override
  String get endgameLessonWrongRookPawnSteps =>
      'A rook pawn with a bishop that does not control the promotion square: if the defending king reaches the corner, it is a draw.\nDefending: run to the corner; once there, the king cannot be driven out.\nAttacking: keep the king out of the corner with your own king; the bishop cannot do it alone.';

  @override
  String get endgameLessonWrongRookPawnMistake =>
      'Defending: going after the pawn instead of the corner.';

  @override
  String get endgameLessonWrongRookPawnExample =>
      'Black to move: only Kf7 draws. The king heads for h8, a square the bishop cannot control.';

  @override
  String get endgameLessonLucenaSteps =>
      'The position: your king on the promotion square, the pawn on the seventh rank, the enemy king cut off by your rook, the enemy rook checking from the side.\nPut your rook on the fourth rank.\nBring the king out towards your rook.\nWhen the checks come, the rook blocks them: that is the bridge.';

  @override
  String get endgameLessonLucenaMistake =>
      'Bringing the king out before the rook is ready: the checks never end.';

  @override
  String get endgameLessonLucenaExample =>
      'Rd4 prepares the bridge: the king walks out, and the rook blocks the checks on b4.';

  @override
  String get endgameLessonPhilidorSteps =>
      'Defending rook against rook and pawn: keep your king on the promotion square or in front of the pawn.\nYour rook holds your third rank, so the enemy king cannot come forward.\nWhen the pawn steps onto that rank, the king loses its shelter: now check from behind, from your first rank.';

  @override
  String get endgameLessonPhilidorMistake =>
      'Leaving the third rank too early, or waiting passively on the back rank: the enemy king comes forward and you get a lost Lucena.';

  @override
  String get endgameLessonPhilidorExample =>
      'Black holds: the rook keeps the sixth rank. Once the pawn steps to e6, the rook checks from behind.';

  @override
  String get endgameLessonRookEndgameSteps =>
      'An active rook is worth a pawn: attack pawns, cut the king off, check from far away.\nRooks belong behind passed pawns, your own and the enemy\'s.\nCut the enemy king off from your passed pawn.\nDefending, keep the rook active rather than tied to a pawn.\nMany rook endgames a pawn up are drawn: count before you trade.';

  @override
  String get endgameLessonRookEndgameMistake =>
      'A passive rook, in front of the pawn or tied to defence.';

  @override
  String get endgameLessonRookEndgameExample =>
      'Only Rh4 wins: the rook goes behind the passed pawn.';

  @override
  String get endgameLessonOppositeBishopsSteps =>
      'With opposite-coloured bishops, even two pawns up is often a draw.\nDefending: block the passed pawns on squares of your bishop\'s colour; the other bishop can never attack them.\nAttacking: you need passed pawns far apart, so the king and bishop cannot stop both.\nWith other pieces still on the board, the attacker is stronger: the bishop hits squares the other cannot defend.';

  @override
  String get endgameLessonOppositeBishopsMistake =>
      'Defending: putting your pawns on squares the enemy bishop attacks.';

  @override
  String get endgameLessonOppositeBishopsExample =>
      'Black to move: only Ke8 holds. The king goes to block the pawn.';

  @override
  String get endgameLessonQueenEndgameSteps =>
      'Look for checks first: perpetual check saves many lost queen endings.\nShelter your own king from checks before you push.\nA far advanced passed pawn counts more than material.\nCentralise the queen; from the centre it reaches both wings.';

  @override
  String get endgameLessonQueenEndgameMistake =>
      'A king without cover: the opponent checks forever, or wins material with a fork.';

  @override
  String get endgameLessonQueenEndgameExample =>
      'Black to move: only Qg5+ holds. Black checks, and keeps checking.';

  @override
  String get endgameLessonEndgameSteps =>
      'Activate your king: in the endgame it is a strong piece.\nMake a passed pawn and push it.\nAhead, trade pieces; behind, trade pawns.\nTwo weaknesses: one weakness can be defended, two usually cannot.\nThere is time: think in plans and count moves.';

  @override
  String get endgameLessonEndgameMistake =>
      'Rushing. Most endgames are lost by a quick move, not by a lack of knowledge.';

  @override
  String get rewardsInfoMessage =>
      'Each lane levels up from your own work: training steps, cards learned, games reviewed, mistakes proven fixed in your games. A level costs a little more than the one before, up to 99. Discipline counts the days you trained in the last 99, so it falls when you pause. Every ten levels the emblem changes.';

  @override
  String get rewardsBalanceTitle => 'Balance';

  @override
  String get rewardsShareButton => 'Share profile';

  @override
  String get rewardsShareFailed => 'Sharing didn\'t work. Please try again.';

  @override
  String get rewardsShareSend => 'Share';

  @override
  String rewardsShareText(String url) {
    return 'Check out my chess stats! Train with me on Bogner Chess: $url';
  }

  @override
  String get rewardsShareCardTitle => 'My chess stats';

  @override
  String get rewardsShareCardCta => 'Train with me. Get the app:';

  @override
  String get rewardsLanesTitle => 'Lanes';

  @override
  String get rewardsEarnedTitle => 'Milestones';

  @override
  String get rewardsOpenTitle => 'In progress';

  @override
  String get rewardsNoneEarned =>
      'Your first milestone comes with your training.';

  @override
  String get rewardsNew => 'New';

  @override
  String rewardsLaneA11y(String lane, int level) {
    return '$lane, level $level';
  }

  @override
  String rewardsLevel(int level) {
    return 'Level $level';
  }

  @override
  String rewardsLevelPoints(int points, int next) {
    return '$points of $next points';
  }

  @override
  String rewardsTopLevel(int points) {
    return 'Top level · $points points';
  }

  @override
  String rewardsDisciplineDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days of the last 99 days',
      one: '1 of the last 99 days',
    );
    return '$_temp0';
  }

  @override
  String get rewardsStripAll => 'All levels';

  @override
  String get rewardsMeasuresTitle => 'What it shows';

  @override
  String get rewardsHowTitle => 'How to level up';

  @override
  String get rewardsLaneStrengthMeaning =>
      'How rarely you lose material or let a tactic through: hanging pieces, ignored threats, missed tactics and punishments.';

  @override
  String get rewardsLaneStrengthHow =>
      'Train the exercises from your own mistakes of these kinds. Each time a position moves up a box: 1 point. A mistake proven fixed in your games: 25 points.';

  @override
  String get rewardsLaneVisionMeaning =>
      'How well you judge the position: trades, king safety, plans.';

  @override
  String get rewardsLaneVisionHow =>
      'Train the exercises from your trade, king safety and positional mistakes. Each time a position moves up a box: 1 point. A mistake proven fixed in your games: 25 points.';

  @override
  String get rewardsLaneKnowledgeMeaning => 'How well you know your openings.';

  @override
  String get rewardsLaneKnowledgeHow =>
      'Learn your repertoire in the opening trainer: 2 points per position learned. Exercises from your opening mistakes: 1 point per step up a box, 25 when the mistake is proven fixed.';

  @override
  String get rewardsLanePrecisionMeaning => 'How safely you handle endgames.';

  @override
  String get rewardsLanePrecisionHow =>
      'Play the endgame drills and the exercises from your endgame mistakes: 1 point each time one moves up a box, 25 when an endgame mistake is proven fixed.';

  @override
  String get rewardsLaneWisdomMeaning =>
      'How much you learn from your own games.';

  @override
  String get rewardsLaneWisdomHow =>
      'Open an analysed game and step through every key moment of its review: 10 points per game, once per game. An analysis you never looked at counts nothing.';

  @override
  String get rewardsLaneBattleMeaning => 'How you fight in your games.';

  @override
  String get rewardsLaneBattleHow =>
      'Not counted yet. It will come from your games themselves.';

  @override
  String get rewardsLaneDisciplineMeaning =>
      'How regularly you train: the days you trained in the last 99.';

  @override
  String get rewardsLaneDisciplineHow =>
      'Solve at least one exercise, endgame drill or opening card on a day and it counts. Days older than 99 drop out, so the level falls when you pause.';

  @override
  String rewardsToNext(int points, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points more points to level $level',
      one: '1 more point to level $level',
    );
    return '$_temp0';
  }

  @override
  String get exercisesLinePrompt => 'Keep going: what comes next?';

  @override
  String exercisesLineMissed(String san) {
    return 'Not that one. The engine plays $san here.';
  }

  @override
  String get exercisesLineDone => 'That\'s the idea of the move.';

  @override
  String get learnTacticsTitle => 'Tactics';

  @override
  String get learnTacticsSubtitle =>
      'Puzzles by theme and rating; they count for your Strength';

  @override
  String get tacticsTitle => 'Tactics';

  @override
  String get tacticsRatingTitle => 'Puzzle rating';

  @override
  String tacticsRatingRange(int min, int max) {
    return '$min to $max';
  }

  @override
  String get tacticsRandomTitle => 'Random puzzles';

  @override
  String get tacticsRandomSubtitle => 'Every theme mixed, in your rating range';

  @override
  String get tacticsThemesTitle => 'Or choose themes';

  @override
  String get tacticsGroupMotifs => 'Motifs';

  @override
  String get tacticsGroupMates => 'Mates';

  @override
  String get tacticsGroupPhases => 'Phase of the game';

  @override
  String tacticsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Start with $count themes',
      one: 'Start with 1 theme',
    );
    return '$_temp0';
  }

  @override
  String tacticsPuzzleRating(int rating) {
    return 'Rating $rating';
  }

  @override
  String get tacticsEmptyTitle => 'No puzzles here';

  @override
  String get tacticsEmptyMessage =>
      'No unsolved puzzles for this choice. Widen the rating range or pick other themes.';

  @override
  String get tacticsDoneMessage => 'You solved every puzzle of this choice.';

  @override
  String tacticsTheme(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'fork': 'Fork',
      'pin': 'Pin',
      'skewer': 'Skewer',
      'discoveredAttack': 'Discovered attack',
      'doubleCheck': 'Double check',
      'hangingPiece': 'Hanging piece',
      'trappedPiece': 'Trapped piece',
      'sacrifice': 'Sacrifice',
      'deflection': 'Deflection',
      'attraction': 'Attraction',
      'clearance': 'Clearance',
      'interference': 'Interference',
      'xRayAttack': 'X-ray attack',
      'intermezzo': 'Intermezzo',
      'quietMove': 'Quiet move',
      'defensiveMove': 'Defensive move',
      'capturingDefender': 'Capture the defender',
      'exposedKing': 'Exposed king',
      'kingsideAttack': 'Kingside attack',
      'attackingF2F7': 'Attacking f2/f7',
      'promotion': 'Promotion',
      'advancedPawn': 'Advanced pawn',
      'mateIn1': 'Mate in 1',
      'mateIn2': 'Mate in 2',
      'mateIn3': 'Mate in 3',
      'backRankMate': 'Back rank mate',
      'smotheredMate': 'Smothered mate',
      'arabianMate': 'Arabian mate',
      'anastasiaMate': 'Anastasia\'s mate',
      'hookMate': 'Hook mate',
      'opening': 'Opening',
      'middlegame': 'Middlegame',
      'endgame': 'Endgame',
      'other': '$theme',
    });
    return '$_temp0';
  }

  @override
  String rewardsPointEarned(String points, String lane) {
    return '$points $lane';
  }

  @override
  String rewardsLevelReached(int level) {
    return 'Level $level reached';
  }

  @override
  String puzzleTallyRight(int count) {
    return '$count right';
  }

  @override
  String puzzleTallyWrong(int count) {
    return '$count wrong';
  }

  @override
  String puzzleTallyStreak(int count) {
    return 'Streak $count';
  }

  @override
  String puzzleTallyStrength(String points) {
    return 'Strength $points';
  }

  @override
  String puzzleTallyRating(int rating) {
    return 'Your rating $rating';
  }

  @override
  String puzzleTallyBest(int count) {
    return 'Best $count';
  }

  @override
  String puzzleStreakBonus(int streak, String factor) {
    return 'Streak $streak: points ×$factor';
  }

  @override
  String puzzleTallyPoints(String points) {
    return 'Points $points';
  }

  @override
  String get learnCoursesTitle => 'Courses';

  @override
  String get learnCoursesSubtitle =>
      'Learn step by step, with videos and exercises';

  @override
  String get coursesTitle => 'Courses';

  @override
  String get coursesEmptyTitle => 'No courses yet';

  @override
  String get coursesEmptyMessage => 'Courses will appear here soon.';

  @override
  String get coursesFree => 'Free';

  @override
  String get coursesLocked => 'Coming soon';

  @override
  String coursesLessonsDone(int done, int total) {
    return '$done of $total lessons';
  }

  @override
  String get coursesLevelBeginner => 'Beginner';

  @override
  String get coursesLevelIntermediate => 'Intermediate';

  @override
  String get coursesLevelAdvanced => 'Advanced';

  @override
  String get coursesLockedTitle => 'Not available yet';

  @override
  String get coursesLockedMessage => 'This course will be open to you soon.';

  @override
  String get coursesMissingTitle => 'Course not found';

  @override
  String get coursesMissingMessage => 'It may need a newer version of the app.';

  @override
  String get coursesStart => 'Start the course';

  @override
  String get coursesStartAgain => 'Start again';

  @override
  String coursesContinue(String lesson) {
    return 'Continue: $lesson';
  }

  @override
  String get coursesVideoFailed => 'The video could not be loaded.';

  @override
  String get coursesVideoPlay => 'Play';

  @override
  String get coursesVideoPause => 'Pause';

  @override
  String get coursesRight => 'Right!';

  @override
  String get coursesTryAgain => 'Not quite. Try again.';

  @override
  String get coursesTargetsDone => 'Done: every target reached.';

  @override
  String get coursesTargetsCheck =>
      'Don\'t attack the king here. Try another move.';

  @override
  String get coursesTargetsTooMany => 'Too many moves. Start again.';

  @override
  String coursesTargetsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count targets left',
      one: '1 target left',
    );
    return '$_temp0';
  }

  @override
  String coursesTargetsLeftOf(int count, int moves, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count targets left',
      one: '1 target left',
    );
    return '$_temp0 · move $moves of $max';
  }

  @override
  String get coursesNext => 'Continue';

  @override
  String get coursesFinishLesson => 'Finish the lesson';

  @override
  String get coursesLessonDone => 'Lesson complete';

  @override
  String get coursesSaveFailed =>
      'Your progress could not be saved. Do the lesson again later.';

  @override
  String coursesNextLesson(String lesson) {
    return 'Next lesson: $lesson';
  }

  @override
  String get coursesBackToCourse => 'Back to the course';

  @override
  String get puzzleAnalyse => 'Analyse';

  @override
  String get puzzleLeaveTitle => 'Leave the puzzles?';

  @override
  String get puzzleLeaveMessage =>
      'Your session ends. Solved puzzles stay saved.';

  @override
  String get puzzleLeaveConfirm => 'Leave';

  @override
  String get puzzleLeaveCancel => 'Keep solving';

  @override
  String puzzleClock(String puzzle, String session) {
    return 'Puzzle $puzzle · Session $session';
  }

  @override
  String get tacticsStandingTitle => 'Your standing';

  @override
  String tacticsStandingRating(int rating) {
    return 'Tactics rating $rating';
  }

  @override
  String tacticsStandingStreak(int streak, int best) {
    return 'Streak $streak · Best $best';
  }

  @override
  String tacticsStandingTime(String time) {
    return 'Time with puzzles: $time';
  }

  @override
  String tacticsDuration(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get tacticsSolvedTitle => 'Solved puzzles';

  @override
  String get tacticsSolvedSubtitle => 'Look at the puzzles you solved again';

  @override
  String get tacticsSolvedEmptyTitle => 'Nothing solved yet';

  @override
  String get tacticsSolvedEmptyMessage => 'The puzzles you solve show up here.';

  @override
  String get tacticsSolvedClean => 'At the first try';

  @override
  String get tacticsSolvedAfterMistake => 'After a wrong move';

  @override
  String tacticsSolvedLine(int rating, String date) {
    return 'Rating $rating · $date';
  }

  @override
  String get tacticsSolvedReplay => 'Solution';

  @override
  String get achievementsTitle => 'Badges';

  @override
  String achievementsCount(int earned, int total) {
    return '$earned of $total earned';
  }

  @override
  String get achievementsNoneEarned =>
      'Your first badge is waiting: play a game or solve an exercise.';

  @override
  String get achievementsRarityCommon => 'Common';

  @override
  String get achievementsRarityRare => 'Rare';

  @override
  String get achievementsRarityEpic => 'Epic';

  @override
  String get achievementsRarityLegendary => 'Legendary';

  @override
  String achievementsEarnedOn(String date) {
    return 'Earned on $date';
  }

  @override
  String achievementsTileEarned(String name) {
    return '$name, earned';
  }

  @override
  String achievementsTileOpen(String name) {
    return '$name, not yet earned';
  }

  @override
  String achievementsNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new badges',
      one: 'New badge',
    );
    return '$_temp0';
  }

  @override
  String get achievementsShowAll => 'All badges';

  @override
  String get achievementsShareCardTitle => 'Badge earned';

  @override
  String achievementsShareText(String name, String url) {
    return 'I earned the $name badge on Bogner Chess! Train with me: $url';
  }

  @override
  String get achievementsShareButton => 'Share badge';

  @override
  String get learnPrepTitle => 'Game prep';

  @override
  String get learnPrepSubtitle =>
      'Lines against your next opponent, learned by heart';

  @override
  String get prepTitle => 'Game prep';

  @override
  String get prepNew => 'New prep';

  @override
  String get prepEmpty =>
      'No prep yet. Before your next game, collect the lines you expect against your opponent and learn them here.';

  @override
  String get prepLoadFailed => 'The prep could not be loaded.';

  @override
  String get prepSaveFailed => 'That did not work. Please try again.';

  @override
  String get prepShowArchived => 'Show archived';

  @override
  String get prepHideArchived => 'Hide archived';

  @override
  String get prepArchivedTag => 'Archived';

  @override
  String get prepSourceAi => 'AI coach';

  @override
  String get prepSourceCoach => 'From your coach';

  @override
  String get prepWithWhite => 'With White';

  @override
  String get prepWithBlack => 'With Black';

  @override
  String get prepWhite => 'White';

  @override
  String get prepBlack => 'Black';

  @override
  String get prepDetails => 'Details';

  @override
  String get prepDefaultTitle => 'Prep';

  @override
  String get prepFieldTitle => 'Title';

  @override
  String get prepFieldTitleHint => 'e.g. Round 5';

  @override
  String get prepFieldSide => 'Your side';

  @override
  String get prepFieldDate => 'Date of the game';

  @override
  String get prepFieldDateNone => 'Not set';

  @override
  String get prepFieldOpponent => 'Opponent';

  @override
  String get prepFieldOpponentNone => 'No opponent';

  @override
  String get prepFieldRating => 'Opponent\'s rating';

  @override
  String get prepCreate => 'Create';

  @override
  String get prepSave => 'Save';

  @override
  String get prepCancel => 'Cancel';

  @override
  String get prepEdit => 'Edit';

  @override
  String get prepOpponentNew => 'New opponent';

  @override
  String get prepOpponentsEmpty => 'No opponents yet.';

  @override
  String get prepOpponentFideSearch => 'Name or FIDE ID';

  @override
  String get prepOpponentFideSearchHint => 'e.g. Mangasaryan Arsen';

  @override
  String get prepOpponentFideNone => 'FIDE has nobody by that name or ID.';

  @override
  String prepOpponentFideBorn(int year) {
    return 'born $year';
  }

  @override
  String get prepOpponentFideFailed =>
      'FIDE could not be reached. Try again in a moment.';

  @override
  String get prepNotes => 'Notes';

  @override
  String get prepNotesEmpty => 'No notes yet.';

  @override
  String get prepNotesHint =>
      'What does your opponent play? What do you aim for?';

  @override
  String get prepLines => 'Lines';

  @override
  String get prepLinesEmpty =>
      'No lines yet. Add them on the board or import a PGN.';

  @override
  String get prepLinesEmptyReadOnly => 'This prep has no lines yet.';

  @override
  String prepLinesKnown(int known, int total) {
    return '$known of $total lines sit';
  }

  @override
  String get prepEditLines => 'Edit lines';

  @override
  String get prepViewLines => 'Show lines';

  @override
  String get prepDrillLearn => 'Learn';

  @override
  String get prepDrillLearnHint => 'Go through each line with its notes.';

  @override
  String get prepDrillRecall => 'Play from memory';

  @override
  String get prepDrillRecallHint =>
      'Missed lines come back until every move sits twice in a row.';

  @override
  String get prepDrillCheck => 'Last check';

  @override
  String get prepDrillCheckHint =>
      'Every line once before the game, then the missed ones again.';

  @override
  String get prepOpponentGames => 'Opponent\'s games';

  @override
  String get prepOpponentGamesNoOpponent =>
      'Choose an opponent in the details to import their games.';

  @override
  String get prepOpponentGamesNone => 'No opponent for this prep.';

  @override
  String prepOpponentGamesCount(int count, String side, int total) {
    return '$count games with $side ($total in all)';
  }

  @override
  String get prepOpponentGamesHint =>
      'Import their games as PGN, e.g. from ChessBase Online or a tournament site. The editor then shows what they played in each position.';

  @override
  String get prepOpponentGamesNoneYet =>
      'No games of the opponent imported yet.';

  @override
  String get prepOpponentImport => 'Import games (PGN)';

  @override
  String prepOpponentImportNone(String name) {
    return 'No game with $name as White or Black found.';
  }

  @override
  String prepOpponentImported(int added, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added new games',
      one: '1 new game',
      zero: 'No new games',
    );
    return '$_temp0, $skipped skipped';
  }

  @override
  String prepOpponentHere(int games) {
    return 'The opponent here ($games games)';
  }

  @override
  String get prepOpponentHereNone => 'Not reached in their games.';

  @override
  String prepOpponentMoveGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      one: '1 game',
    );
    return '$_temp0';
  }

  @override
  String get prepPgnPaste => 'Paste PGN';

  @override
  String get prepPgnPasteHint => '1. e4 c6 2. d4 d5…';

  @override
  String get prepPgnFile => 'Choose a PGN file';

  @override
  String get prepPgnUse => 'Import';

  @override
  String get prepPgnUnreadable => 'The PGN could not be read.';

  @override
  String prepPgnInvalid(int number, String san) {
    return 'Move $number ($san) is not legal; the lines were not saved.';
  }

  @override
  String get prepPgnCopied => 'PGN copied';

  @override
  String get prepCopyPgn => 'Copy PGN';

  @override
  String get prepArchive => 'Archive';

  @override
  String get prepUnarchive => 'Move back to the list';

  @override
  String get prepDelete => 'Delete';

  @override
  String prepDeleteConfirm(String title) {
    return 'Delete $title?';
  }

  @override
  String get prepEditorEmpty => 'Play the first move on the board.';

  @override
  String get prepImportPgn => 'Import PGN';

  @override
  String get prepImportReplace => 'Replace the lines with the imported ones?';

  @override
  String get prepImportReplaceYes => 'Replace';

  @override
  String get prepLinesSaved => 'Lines saved';

  @override
  String get prepUnsaved => 'Save the changes to the lines?';

  @override
  String get prepDiscard => 'Discard';

  @override
  String get prepBack => 'Back';

  @override
  String get prepForward => 'Forward';

  @override
  String get prepComment => 'Comment';

  @override
  String prepCommentOn(String move) {
    return 'Comment on $move';
  }

  @override
  String get prepCommentHint => 'Why this move? What does the opponent want?';

  @override
  String get prepPromote => 'Make main line';

  @override
  String get prepDeleteMove => 'Delete move and what follows';

  @override
  String prepDrillLineOf(int current, int total) {
    return 'Line $current of $total';
  }

  @override
  String prepDrillKnown(int known, int total) {
    return '$known/$total sit';
  }

  @override
  String get prepDrillLearnStart =>
      'The start position. Go forward through the line.';

  @override
  String get prepDrillLineEnd => 'End of the line.';

  @override
  String get prepDrillLineDone => 'Line done.';

  @override
  String prepDrillWrong(String move) {
    return 'Not that one: $move. Play it on the board.';
  }

  @override
  String get prepDrillYourMove => 'Your move.';

  @override
  String get prepDrillNextMove => 'Next move';

  @override
  String get prepDrillNextLine => 'Next line';

  @override
  String get prepDrillDoneTitle => 'Done';

  @override
  String prepDrillDoneLearn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines gone through.',
      one: '1 line gone through.',
    );
    return '$_temp0';
  }

  @override
  String prepDrillDoneText(int lines, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines lines',
      one: '1 line',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes mistakes',
      one: '1 mistake',
      zero: 'no mistakes',
    );
    return '$_temp0, $_temp1.';
  }

  @override
  String get prepDrillAgain => 'Once more';

  @override
  String get prepDrillBack => 'Back to the prep';

  @override
  String get gameDetailEdit => 'Edit details';

  @override
  String get gameDetailCopyPgn => 'Copy PGN';

  @override
  String get gameDetailPgnCopied => 'PGN copied. Paste it wherever you like.';

  @override
  String get gameDetailEditSaved => 'Saved.';

  @override
  String get gameDetailEditFailed => 'Could not save. Try again.';

  @override
  String get metadataColorLocked =>
      'An analysis is running. You can change the colour once it is done.';

  @override
  String get gameDetailColorChangeTitle => 'Change your colour?';

  @override
  String get gameDetailColorChangeMessage =>
      'The analysis, coach comments and exercises of this game were made for the other side and will be deleted. The first time, the analysis does not count towards your limit, so you can analyse the game again.';

  @override
  String get gameDetailColorChangeConfirm => 'Change colour';

  @override
  String get prepAiCreate => 'Let the coach prepare';

  @override
  String get prepAiCreateHint =>
      'The AI coach builds the lines from your opponent\'s imported games and your repertoire, and explains your moves. Up to three a day.';

  @override
  String get prepAiNeedsOpponent =>
      'Pick the opponent first: the coach prepares against their games.';

  @override
  String prepAiLimit(int hours) {
    return 'The coach prepares three games a day. Try again in $hours h.';
  }

  @override
  String get prepAiPreparingTag => 'Preparing';

  @override
  String get prepAiPreparingTitle => 'The coach is preparing your lines';

  @override
  String get prepAiPreparingBody =>
      'This takes a few minutes. You can leave this screen; you get a notification when it is ready.';

  @override
  String get prepAiFailedTitle => 'The coach could not prepare this game';

  @override
  String get prepAiFailedBody =>
      'Delete it and ask again, or make the prep yourself.';

  @override
  String get entryVoice => 'Say moves';

  @override
  String get entryVoiceStop => 'Stop listening';

  @override
  String get voiceStarting => 'Getting the microphone ready…';

  @override
  String get voicePrompt => 'Say your move, e.g. “knight f3” or “e4”.';

  @override
  String voicePlayed(String san) {
    return '$san played';
  }

  @override
  String get voiceListeningOn => 'Listening for the next move.';

  @override
  String get voiceUndone => 'Move taken back';

  @override
  String voiceHeard(String text) {
    return 'Heard: “$text”';
  }

  @override
  String get voiceInstead => 'Meant something else?';

  @override
  String get voiceWhich => 'Which move? Tap it or say it again.';

  @override
  String get voiceNotUnderstood => 'No legal move in that. Try again.';

  @override
  String get voiceNoSpeech => 'Heard nothing. Tap the microphone to go on.';

  @override
  String get voicePermission =>
      'Allow the microphone and speech recognition in Settings to say your moves.';

  @override
  String get voiceOpenSettings => 'Settings';

  @override
  String get voiceUnavailable =>
      'Speech recognition for this language does not work offline on this device. Turn on Dictation in Settings › General › Keyboard, with this language as a keyboard.';

  @override
  String get voiceAudio => 'The microphone is busy. Try again in a moment.';

  @override
  String get voiceFailed => 'Speech recognition did not work. Try again.';

  @override
  String voiceSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get entryAppleSpeech => 'Use Apple speech recognition';

  @override
  String get voiceTacticsTitle => 'Read the line';

  @override
  String get voiceTacticsCardSubtitle =>
      'Say your whole solution out loud; the board stays still. Points for every correct move.';

  @override
  String get voiceTacticsWhiteToMove =>
      'White to move. Read your line, both sides\' moves.';

  @override
  String get voiceTacticsBlackToMove =>
      'Black to move. Read your line, both sides\' moves.';

  @override
  String get voiceTacticsLineEmpty => 'Your line appears here as you speak.';

  @override
  String get voiceTacticsUndo => 'Back';

  @override
  String get voiceTacticsSubmit => 'Check';

  @override
  String get voiceTacticsDoneHint =>
      'Say “done” or tap Check when your line is complete.';

  @override
  String get voiceTacticsJudging => 'Checking your line…';

  @override
  String voiceTacticsResult(int correct, int total, int percent) {
    return '$correct of $total moves right · $percent %';
  }

  @override
  String get voiceTacticsSolved => 'Solved!';

  @override
  String voiceTacticsPoints(String points) {
    return '$points points';
  }

  @override
  String voiceTacticsSolution(String line) {
    return 'Solution: $line';
  }

  @override
  String get voiceTacticsShowSolution => 'Show the solution';

  @override
  String get voiceTacticsNext => 'Next puzzle';

  @override
  String get voiceTacticsEmpty => 'No puzzles in this rating range.';

  @override
  String get voiceTacticsFailed => 'The puzzles could not be loaded.';

  @override
  String get voiceTacticsRetry => 'Try again';

  @override
  String get tacticsModeAdaptive => 'Adaptive';

  @override
  String get tacticsModeRange => 'Fixed range';

  @override
  String get tacticsAdaptiveHint =>
      'Starts at your rating. Every solve raises the level, every miss lowers it a little.';

  @override
  String get tacticsRandomSubtitleAdaptive =>
      'Every theme mixed, at your level';

  @override
  String puzzleTallyLevel(int level) {
    return 'Level $level';
  }

  @override
  String puzzleLevelUp(int level) {
    return 'Level up to $level';
  }

  @override
  String puzzleLevelDown(int level) {
    return 'Level down to $level';
  }

  @override
  String get prepAiAskTitle => 'Ask the coach';

  @override
  String get prepAiAskBody =>
      'The coach goes through your lines with your opponent\'s games: it adds their other replies and its own moves as variations, explains moves without a note and puts a better move next to a weak one. Your moves and notes stay. Up to three a day.';

  @override
  String get prepAiAskButton => 'Let the coach add to it';

  @override
  String get prepAiAddingTitle => 'The coach is adding to your lines';

  @override
  String get prepAiAddFailedTitle => 'The coach could not add to your lines';

  @override
  String get prepAiAddFailedBody =>
      'Your lines are unchanged. Try again later.';

  @override
  String get choiceTacticsTitle => 'Multiple choice';

  @override
  String get choiceTacticsCardSubtitle =>
      'Pick the best of three moves. Fewer points than on the board; it moves your level, not your rating.';

  @override
  String choicePrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'White',
      'other': 'Black',
    });
    return '$_temp0 to move. Which move would you play?';
  }

  @override
  String get choiceWrong => 'That move fails. See the reply.';

  @override
  String get questsTitle => 'Daily quests';

  @override
  String questsCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get questsAllDone => 'All three done. See you tomorrow.';

  @override
  String get learnTeachingTitle => 'Teaching';

  @override
  String get learnTeachingSubtitle => 'Teachers, students and contacts';

  @override
  String get teachingTitle => 'Teaching';

  @override
  String get teachingLoadFailed => 'Teaching could not be loaded.';

  @override
  String get teachingSetupTitle => 'Your teaching profile';

  @override
  String get teachingSetupIntro =>
      'Teachers and students find you by your username. They see your username, your display name and your levels, nothing else.';

  @override
  String get teachingHandleLabel => 'Username';

  @override
  String get teachingHandleHelp =>
      '3 to 20 characters: letters a–z, digits and _, starting with a letter';

  @override
  String get teachingHandleTooShort => 'At least 3 characters';

  @override
  String get teachingHandleTooLong => 'At most 20 characters';

  @override
  String get teachingHandleCharacters => 'Only letters a–z, digits and _';

  @override
  String get teachingHandleStart => 'Start with a letter';

  @override
  String get teachingHandleReserved => 'This username is reserved';

  @override
  String get teachingHandleTaken => 'Someone already has this username';

  @override
  String get teachingDisplayNameLabel => 'Display name';

  @override
  String get teachingDisplayNameDefault =>
      'Empty: your first name and the initial of your last name';

  @override
  String get teachingDisplayNameTooLong => 'At most 40 characters';

  @override
  String get teachingSave => 'Save';

  @override
  String get teachingSaveFailed => 'Could not save. Please try again.';

  @override
  String get teachingEditProfile => 'Edit profile';

  @override
  String get teachingProfileTitle => 'Your profile';

  @override
  String get teachingMyTeachers => 'My teachers';

  @override
  String get teachingMyTeachersEmpty => 'No teacher yet.';

  @override
  String get teachingMyStudents => 'My students';

  @override
  String get teachingMyStudentsEmpty => 'No students yet.';

  @override
  String get teachingContacts => 'Contacts';

  @override
  String get teachingContactsEmpty =>
      'Find people by their exact username and add them as contacts.';

  @override
  String get teachingSearchHint => 'Find by username';

  @override
  String get teachingNotFound => 'No one with this username';

  @override
  String get teachingNotFoundHint =>
      'Check the spelling: only the exact username is found.';

  @override
  String get teachingSearchRateLimited =>
      'Too many searches. Please wait a minute.';

  @override
  String get teachingAddContact => 'Add to contacts';

  @override
  String get teachingRemoveContact => 'Remove from contacts';

  @override
  String teachingRemoveContactConfirm(String name) {
    return 'Remove $name from your contacts?';
  }

  @override
  String teachingRemoveContactMessage(String name) {
    return '$name is not told.';
  }

  @override
  String get teachingRemove => 'Remove';

  @override
  String get teachingCancel => 'Cancel';

  @override
  String get teachingIsContact => 'In your contacts';

  @override
  String get teachingThisIsYou => 'This is you';

  @override
  String get teachingLevels => 'Levels';

  @override
  String get teachingContactFailed => 'That did not work. Please try again.';

  @override
  String get teachingContactLimit =>
      'You have 500 contacts, the most possible.';

  @override
  String get teachingRequests => 'Requests';

  @override
  String teachingRequestIncoming(String name) {
    return '$name would like you as their teacher';
  }

  @override
  String teachingRequestOutgoing(String name) {
    return 'Waiting for $name to answer';
  }

  @override
  String get teachingAccept => 'Accept';

  @override
  String get teachingDecline => 'Decline';

  @override
  String teachingDeclineConfirm(String name) {
    return 'Decline the request from $name?';
  }

  @override
  String teachingDeclineMessage(String name) {
    return '$name can ask you again in 7 days at the earliest.';
  }

  @override
  String get teachingWithdraw => 'Withdraw';

  @override
  String get teachingAskTeacher => 'Ask to be my teacher';

  @override
  String teachingAskTitle(String name) {
    return 'Ask $name to be your teacher';
  }

  @override
  String teachingAskIntro(String name) {
    return '$name sees what you share here. You can change it at any time.';
  }

  @override
  String get teachingShareProfile => 'Profile';

  @override
  String get teachingShareProfileHint =>
      'Levels, milestones, streak and tactics rating';

  @override
  String get teachingSharePreps => 'Preps';

  @override
  String get teachingSharePrepsHint => 'Preps and drill progress';

  @override
  String get teachingSendRequest => 'Send request';

  @override
  String teachingRequestTooSoon(String date) {
    return 'You can ask again from $date.';
  }

  @override
  String get teachingRequestTooSoonLater => 'You cannot ask again yet.';

  @override
  String get teachingRequestRateLimited =>
      'Too many requests today. Try again tomorrow.';

  @override
  String get teachingActionFailed => 'That did not work. Please try again.';

  @override
  String get teachingRequestSent => 'Request sent';

  @override
  String get teachingAsksYou => 'Would like you as their teacher';

  @override
  String get teachingIsYourTeacher => 'Your teacher';

  @override
  String get teachingIsYourStudent => 'Your student';

  @override
  String get teachingTeacherTitle => 'Teacher';

  @override
  String get teachingStudentTitle => 'Student';

  @override
  String teachingSince(String date) {
    return 'Since $date';
  }

  @override
  String teachingWhatTheySee(String name) {
    return 'What $name sees';
  }

  @override
  String teachingWhatTheyShare(String name) {
    return 'What $name shares';
  }

  @override
  String get teachingShared => 'Shared';

  @override
  String get teachingNotShared => 'Not shared';

  @override
  String get teachingEnd => 'End lessons';

  @override
  String teachingEndConfirm(String name) {
    return 'End lessons with $name?';
  }

  @override
  String teachingEndMessageStudent(String name) {
    return '$name keeps what you shared, read only, and sees nothing new. Comments and preps from $name stay with you.';
  }

  @override
  String teachingEndMessageTeacher(String name) {
    return 'You will still see what $name shared until then and your comments, but can change nothing. Nothing new reaches you.';
  }

  @override
  String get teachingEnded => 'These lessons have ended.';

  @override
  String get teachingProfileGone => 'Deleted profile';

  @override
  String get teachingNearby => 'Nearby';

  @override
  String get teachingNearbyIntro =>
      'Hold your iPhones close together and open this page on both. You see each other here and can add each other as contacts.';

  @override
  String teachingNearbyVisibleAs(String name, String handle) {
    return 'Others nearby see you as $name (@$handle) while this page is open.';
  }

  @override
  String get teachingNearbySearching => 'Looking for people nearby…';

  @override
  String get teachingNearbyAdd => 'Add';

  @override
  String get teachingNearbyAlreadyContact => 'Already in your contacts';

  @override
  String get teachingNearbyGone => 'This username no longer exists.';

  @override
  String get teachingNearbyFailed =>
      'Searching nearby does not work right now. Turn on Bluetooth and Wi-Fi, and allow Bogner Chess under Settings › Privacy & Security › Local Network.';

  @override
  String get teachingNearbyUnsupported =>
      'Searching nearby works on the iPhone only.';

  @override
  String get teachingNearbyNeedsHandle =>
      'Choose a username first; that is what others nearby see.';

  @override
  String get teachingShareGame => 'Share with coach';

  @override
  String get teachingShareGameHint =>
      'Your coaches see this game with its analysis until you switch sharing off.';

  @override
  String get teachingStudent => 'Student';

  @override
  String get teachingStudentLink => 'About the lessons';

  @override
  String get teachingStudentGone => 'These lessons have ended.';

  @override
  String get teachingStudentGames => 'Games';

  @override
  String get teachingStudentProfile => 'Profile';

  @override
  String get teachingStudentPreps => 'Preps';

  @override
  String get teachingStudentGameNoAnalysis =>
      'This game has not been analysed yet.';

  @override
  String get teachingStudentGamesEmpty => 'No shared games yet';

  @override
  String get teachingStudentGamesEmptyHint =>
      'Your student shares games one by one with “Share with teacher”.';

  @override
  String get teachingStudentProfileHidden =>
      'Your student does not share their profile.';

  @override
  String get teachingStudentStreak => 'Streak';

  @override
  String get teachingStudentLongestStreak => 'Longest streak';

  @override
  String get teachingStudentTactics => 'Tactics rating';

  @override
  String teachingStudentDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get teachingStudentPrepsHidden =>
      'Your student does not share their preps.';

  @override
  String get teachingStudentPrepsEmpty => 'No preps yet';

  @override
  String teachingStudentPrepProgress(int known, int total) {
    return '$known of $total moves known';
  }

  @override
  String get teachingAnnotate => 'Write comments';

  @override
  String get teachingAnnotateTitle => 'Your comments';

  @override
  String get teachingAnnotationNew => 'Not saved yet';

  @override
  String get teachingAnnotationDraft => 'Draft – only you see it';

  @override
  String teachingAnnotationPublished(String name) {
    return 'Published – $name sees your comments';
  }

  @override
  String get teachingAnnotationPublish => 'Publish';

  @override
  String teachingAnnotationPublishedToast(String name) {
    return '$name can now see your comments.';
  }

  @override
  String get teachingAnnotationDelete => 'Delete comments';

  @override
  String get teachingAnnotationDeleteConfirm =>
      'Delete your comments on this game?';

  @override
  String teachingAnnotationDeleteMessage(String name) {
    return '$name will no longer see them.';
  }

  @override
  String get teachingAnnotationSaved => 'Comments saved';

  @override
  String get teachingAnnotationNotTheGame =>
      'The game\'s moves must stay the main line. Put other moves in variations.';

  @override
  String get teachingAnnotationHint =>
      'Play a move to add a variation; the game\'s moves stay as they are. Tap a move to comment on it.';

  @override
  String get teachingGameNotShared => 'This game is no longer shared.';

  @override
  String get teachingTooMany => 'Too many at once. Try again in a minute.';

  @override
  String teachingTeacherComments(String name) {
    return 'Comments from $name';
  }

  @override
  String get teachingTeacherCommentsTitle => 'Teacher\'s comments';

  @override
  String get teachingTeacherCommentsUpdated => 'Updated';

  @override
  String get teachingTeacherCommentsGone =>
      'These comments are no longer there.';

  @override
  String get teachingMessages => 'Messages';

  @override
  String teachingMessagesWith(String name) {
    return 'Messages with $name';
  }

  @override
  String get teachingMessageHint => 'Write a message';

  @override
  String get teachingMessagesEmpty =>
      'No messages yet. Ask or explain something about this game.';

  @override
  String get teachingMessageSend => 'Send';

  @override
  String get teachingMessageFailed => 'The message was not sent.';

  @override
  String teachingMessageAboutMove(int number) {
    return 'Move $number';
  }

  @override
  String teachingMessagesWithTeacher(String name) {
    return 'Messages to $name';
  }

  @override
  String get teachingSharedGames => 'Shared games';

  @override
  String teachingSharedWith(String name) {
    return 'Shared with $name';
  }

  @override
  String get teachingSharedGamesEmpty => 'No games shared yet';

  @override
  String get teachingSharedGamesEmptyHint =>
      'Open a game and choose “Share with teacher”.';

  @override
  String get teachingHandleChangeRule => 'You can change it once in 30 days.';

  @override
  String teachingHandleChangeTooSoon(String date) {
    return 'You can change your username again on $date.';
  }

  @override
  String get teachingHandleChangeTooSoonLater =>
      'You changed your username less than 30 days ago.';

  @override
  String teachingMessageAbout(String move) {
    return 'About $move';
  }

  @override
  String teachingMessageMoveFallback(int number, String side) {
    return 'move $number, $side';
  }

  @override
  String get teachingMessageWholeGame => 'About the whole game';

  @override
  String teachingMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String teachingMessageUnread(int count) {
    return '$count new';
  }

  @override
  String get teachingUnreadTitle => 'New messages';

  @override
  String teachingUnreadMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more conversations',
      one: '1 more conversation',
    );
    return '$_temp0';
  }

  @override
  String get achievementsEarnedFor => 'Earned for';

  @override
  String get achievementsNewNext => 'Next';

  @override
  String get achievementsNewDone => 'Done';

  @override
  String achievementsNewPage(int index, int count) {
    return 'Badge $index of $count';
  }

  @override
  String get puzzleFocus => 'Focus mode: only the board';

  @override
  String get puzzleFocusExit => 'Leave focus mode';

  @override
  String get gameDetailAnalyseOnDevice => 'Analyse on this phone';

  @override
  String get gameDetailAnalyseOnDeviceHint =>
      'Step through the game with the engine on your phone. Free, no coach.';

  @override
  String get analysisBoardGameStart => 'Start position';

  @override
  String analysisBoardGameMove(int index, int count) {
    return 'move $index of $count';
  }

  @override
  String get analysisBoardBackToGame => 'Back to the game';

  @override
  String get streakTitle => 'Puzzle streak';

  @override
  String get streakCardSubtitle =>
      'Harder with every solve. Three misses and you are out.';

  @override
  String streakCardBest(int points) {
    return 'Best: $points points';
  }

  @override
  String streakSeries(int count) {
    return 'Streak $count';
  }

  @override
  String streakPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String streakWorth(int points) {
    return 'This puzzle: +$points';
  }

  @override
  String streakStrikesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count misses left',
      one: '1 miss left',
      zero: 'No misses left',
    );
    return '$_temp0';
  }

  @override
  String get streakSeeResult => 'See the result';

  @override
  String get streakNewBest => 'New best';

  @override
  String streakSolved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puzzles solved',
      one: '1 puzzle solved',
      zero: 'No puzzle solved',
    );
    return '$_temp0';
  }

  @override
  String streakBest(int points, int count) {
    return 'Your best: $points points, $count in a row';
  }

  @override
  String get streakCountsHint =>
      'Every puzzle counted for your tactics rating and Strength.';

  @override
  String get streakAgain => 'Play again';

  @override
  String get streakDone => 'Done';

  @override
  String questsBonus(String bonus) {
    return 'All three: $bonus';
  }

  @override
  String questsBonusEarned(String bonus) {
    return 'Bonus earned: $bonus';
  }

  @override
  String get rushTitle => 'Puzzle rush';

  @override
  String get rushCardSubtitle =>
      'As many puzzles as you can in 3, 5 or 10 minutes.';

  @override
  String get rushIntro =>
      'Solve as many puzzles as you can before the time is up. They get harder with every puzzle; a miss only costs the move.';

  @override
  String rushMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String rushBestShort(int count) {
    return 'Best $count';
  }

  @override
  String get rushStart => 'Start';

  @override
  String get rushSkip => 'Skip';

  @override
  String rushTimeLeft(String time) {
    return '$time left';
  }

  @override
  String rushTimeIsUp(int minutes) {
    return 'Time is up · $minutes minutes';
  }

  @override
  String rushMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed',
      one: '1 missed',
      zero: 'No miss',
    );
    return '$_temp0';
  }

  @override
  String rushBest(int minutes, int count) {
    return 'Your best in $minutes minutes: $count';
  }

  @override
  String get rushOtherTime => 'Other time';

  @override
  String get openingTrainerOtherLine =>
      'Also your move, in another line. Here this line\'s move is asked for.';

  @override
  String openingTrainerOtherLineOf(String line) {
    return 'Also your move, in another line. Here: $line.';
  }

  @override
  String get openingsAll => 'All openings';

  @override
  String openingsAllGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count games',
      one: 'The game',
    );
    return '$_temp0';
  }

  @override
  String get listShowMore => 'Show more';

  @override
  String get signInAppleExistsMessage =>
      'This Apple ID\'s e-mail address already has a Bogner Chess account. Sign in the way you signed up, with Google or with your e-mail address.';

  @override
  String get signInAppleNoAccountMessage =>
      'No Apple ID is signed in on this device. Sign in to your Apple ID in Settings, or choose another way below.';

  @override
  String signInErrorCode(String code) {
    return 'Error code: $code';
  }

  @override
  String get emailAuthSignUpTitle => 'Create account';

  @override
  String get emailAuthEmailLabel => 'E-mail address';

  @override
  String get emailAuthPasswordLabel => 'Password';

  @override
  String get emailAuthPasswordHint => 'At least 8 characters';

  @override
  String get emailAuthShowPassword => 'Show password';

  @override
  String get emailAuthHidePassword => 'Hide password';

  @override
  String get emailAuthSignInButton => 'Sign in';

  @override
  String get emailAuthSignUpButton => 'Create account';

  @override
  String get emailAuthForgotPassword => 'Forgot password?';

  @override
  String get emailAuthToSignUp => 'No account yet? Create one';

  @override
  String get emailAuthToSignIn => 'Already have an account? Sign in';

  @override
  String get emailAuthInvalidEmail => 'Enter a valid e-mail address.';

  @override
  String get emailAuthPasswordMissing => 'Enter your password.';

  @override
  String get emailAuthPasswordTooShort =>
      'The password needs at least 8 characters.';

  @override
  String get emailAuthWrongCredentials =>
      'Wrong e-mail address or password. If you signed up with Apple or Google, sign in that way.';

  @override
  String get emailAuthNotSetUp =>
      'Your account is not fully set up. Confirm your e-mail address with the link in our e-mail, or tap “Forgot password?”.';

  @override
  String get emailAuthDisabled => 'This account is disabled.';

  @override
  String get emailAuthTaken =>
      'There is already an account for this e-mail address. Sign in, or reset your password.';

  @override
  String get emailAuthRateLimited =>
      'Too many attempts. Please wait a few minutes.';

  @override
  String get emailAuthFailed =>
      'That did not work. Check your connection and try again.';

  @override
  String emailAuthResetSent(String email) {
    return 'If there is an account for $email, we have sent you a link to reset the password.';
  }

  @override
  String get accountResendVerification => 'Send link again';

  @override
  String get accountVerificationSent => 'We have sent you the link again.';

  @override
  String get accountVerificationFailed =>
      'The link could not be sent. Try again later.';

  @override
  String get signInLichess => 'Continue with Lichess';

  @override
  String get engineFactChancesShort => 'White : Black';

  @override
  String get engineFactFoundShort => 'find this move';

  @override
  String get teachingContactsFind => 'Find people or add someone nearby';

  @override
  String get profileSetupTitle => 'Your profile';

  @override
  String get profileSetupIntro =>
      'Others find you by your username and add you as a contact. They see your username, your display name and your levels, nothing else.';

  @override
  String get teachingSendContactRequest => 'Send contact request';

  @override
  String get teachingWithdrawContactRequest => 'Withdraw request';

  @override
  String get teachingContactAsksYou => 'Wants to be your contact';

  @override
  String get teachingContactRequests => 'Requests';

  @override
  String teachingContactRequestIncoming(String name) {
    return '$name wants to be your contact';
  }

  @override
  String get teachingContactRequestTooSoon =>
      'This person declined. You can ask again in a few days.';

  @override
  String get teachingNearbyRequested => 'Requested';

  @override
  String teachingContactsWithRequests(int count) {
    return 'Contacts, $count new requests';
  }

  @override
  String teachingRemoveContactMutualMessage(String name) {
    return 'You will no longer be each other\'s contacts. $name is not notified.';
  }

  @override
  String get teachingContactsEmptyRequests =>
      'Find people by their exact username and send them a contact request. Once they accept, you are connected.';

  @override
  String get teachingReport => 'Report';

  @override
  String get teachingBlock => 'Block';

  @override
  String get teachingUnblock => 'Unblock';

  @override
  String get teachingBlocked => 'Blocked';

  @override
  String teachingBlockConfirm(String name) {
    return 'Block $name?';
  }

  @override
  String teachingBlockMessage(String name) {
    return '$name will no longer find you or be able to send you requests or messages. Your contact and your lessons end. $name is not notified.';
  }

  @override
  String teachingUnblockConfirm(String name) {
    return 'Unblock $name?';
  }

  @override
  String get teachingUnblockMessage =>
      'You can find and ask each other again. Your contact and lessons do not come back by themselves.';

  @override
  String get teachingBlockedPlayers => 'Blocked people';

  @override
  String get teachingBlockedPlayersEmpty => 'You have not blocked anyone.';

  @override
  String teachingReportTitle(String name) {
    return 'Report $name';
  }

  @override
  String teachingReportMessageTitle(String name) {
    return 'Report message from $name';
  }

  @override
  String get teachingReportReasonHarassment => 'Harassment or insults';

  @override
  String get teachingReportReasonSpam => 'Spam';

  @override
  String get teachingReportReasonInappropriate => 'Inappropriate content';

  @override
  String get teachingReportReasonOther => 'Something else';

  @override
  String get teachingReportDetails => 'What happened? (optional)';

  @override
  String get teachingReportAlsoBlock => 'Also block';

  @override
  String get teachingReportSend => 'Send report';

  @override
  String get teachingReportSent =>
      'Thank you. We review your report within 24 hours.';

  @override
  String get teachingReportFailed =>
      'The report could not be sent. Please try again.';

  @override
  String get teachingReportRateLimited =>
      'You have sent many reports today. Please try again tomorrow.';

  @override
  String get teachingPlayerBlocked =>
      'You blocked this person. Unblock them first.';

  @override
  String get settingsSectionLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Device language';

  @override
  String get playTitle => 'Play';

  @override
  String playCardYourMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your move in $count games',
      one: 'Your move in 1 game',
    );
    return '$_temp0';
  }

  @override
  String playCardChallenges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new challenges',
      one: '1 new challenge',
    );
    return '$_temp0';
  }

  @override
  String get playSectionYourMove => 'Your move';

  @override
  String get playSectionTheirMove => 'Their move';

  @override
  String get playSectionIncoming => 'Challenges to you';

  @override
  String get playSectionOutgoing => 'Your challenges';

  @override
  String get playSectionEnded => 'Recently ended';

  @override
  String playDaysPerMove(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days per move',
      one: '1 day per move',
    );
    return '$_temp0';
  }

  @override
  String get playYouPlayWhite => 'You play White';

  @override
  String get playYouPlayBlack => 'You play Black';

  @override
  String get playColorDrawn => 'Colours drawn at random';

  @override
  String get playAccept => 'Accept';

  @override
  String get playDecline => 'Decline';

  @override
  String get playWithdraw => 'Withdraw';

  @override
  String get playEmptyTitle => 'No games yet';

  @override
  String get playEmptyMessage =>
      'Challenge a contact, as a daily game with days per move or live with a clock.';

  @override
  String get playEmptyAction => 'Contacts';

  @override
  String get playLoadFailed => 'Your games could not be loaded.';

  @override
  String get playOutcomeWon => 'You won';

  @override
  String get playOutcomeLost => 'You lost';

  @override
  String get playOutcomeDraw => 'Draw';

  @override
  String get playOutcomeAborted => 'Aborted';

  @override
  String get playOutcomeEnded => 'Ended';

  @override
  String get playChallengeDeclined => 'Challenge declined';

  @override
  String get playChallengeCancelled => 'Challenge withdrawn';

  @override
  String get playChallengeExpired => 'Challenge expired';

  @override
  String get playReasonCheckmate => 'by checkmate';

  @override
  String get playReasonStalemate => 'by stalemate';

  @override
  String get playReasonResignation => 'by resignation';

  @override
  String get playReasonTimeout => 'on time';

  @override
  String get playReasonAgreement => 'by agreement';

  @override
  String get playReasonRepetition => 'by repetition';

  @override
  String get playReasonFiftyMoves => 'by the fifty-move rule';

  @override
  String get playReasonInsufficient => 'by insufficient material';

  @override
  String playLeftDays(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 $hours h left';
  }

  @override
  String playLeftHours(int hours, int minutes) {
    return '$hours h $minutes min left';
  }

  @override
  String playLeftMinutes(int minutes) {
    return '$minutes min left';
  }

  @override
  String playDeadlineDate(String date) {
    return 'until $date';
  }

  @override
  String get playDeadlinePassed => 'Time is up';

  @override
  String playTheirMove(String name) {
    return '$name to move';
  }

  @override
  String get playOfferDraw => 'Offer draw';

  @override
  String get playDrawOfferedByMe => 'You offered a draw.';

  @override
  String playDrawOfferedToMe(String name) {
    return '$name offers a draw.';
  }

  @override
  String get playResign => 'Resign';

  @override
  String get playResignConfirm => 'Resign this game?';

  @override
  String playResignMessage(String name) {
    return '$name wins the game.';
  }

  @override
  String get playAbort => 'Abort game';

  @override
  String get playAbortConfirm => 'Abort this game?';

  @override
  String get playAbortMessage => 'It does not count and is not saved.';

  @override
  String get playCancel => 'Cancel';

  @override
  String get playFlip => 'Flip board';

  @override
  String get playMoveFailed => 'The move was not sent. Please try again.';

  @override
  String get playMoveIllegal =>
      'That move is not possible here. The game was reloaded.';

  @override
  String get playMoveStale => 'The game has moved on and was reloaded.';

  @override
  String get playGameOver => 'The game is over.';

  @override
  String get playActionFailed => 'That did not work. Please try again.';

  @override
  String get playGameGone => 'This game is no longer available.';

  @override
  String get playAnalyseInLibrary => 'Analyse in the library';

  @override
  String playChallengeWaiting(String name) {
    return 'Waiting for $name to answer.';
  }

  @override
  String playChallengesYou(String name) {
    return '$name challenges you.';
  }

  @override
  String get playChallenge => 'Challenge';

  @override
  String playChallengeTitle(String name) {
    return 'Challenge $name';
  }

  @override
  String get playDaysLabel => 'Days per move';

  @override
  String playDaysOption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get playColorLabel => 'Your colour';

  @override
  String get playColorWhite => 'White';

  @override
  String get playColorBlack => 'Black';

  @override
  String get playColorRandom => 'Random';

  @override
  String get playSendChallenge => 'Send challenge';

  @override
  String get playChallengeSent => 'Challenge sent.';

  @override
  String get playChallengeOpen =>
      'There is already an open challenge between you two.';

  @override
  String get playLimitReached =>
      'You already have 30 open games and challenges. Finish one first.';

  @override
  String get playOpponentLimit =>
      'This contact has too many open games right now.';

  @override
  String get playNotContact => 'You can only play your contacts.';

  @override
  String get playRateLimited => 'Too much at once. Please wait a moment.';

  @override
  String get playShowGame => 'Show game';

  @override
  String get playShowChallenge => 'Show challenge';

  @override
  String get playKindDaily => 'Daily';

  @override
  String get playKindLive => 'Live';

  @override
  String get playTimeControlLabel => 'Time control';

  @override
  String get playCategoryBlitz => 'Blitz';

  @override
  String get playCategoryRapid => 'Rapid';

  @override
  String get playCategoryClassical => 'Classical';

  @override
  String get playLiveChip => 'Live';

  @override
  String playWaitingFor(String name) {
    return 'Waiting for $name';
  }

  @override
  String get playWaitingHint => 'The challenge expires after one minute.';

  @override
  String playSecondsLeft(int seconds) {
    return '$seconds s left';
  }

  @override
  String get playBackToList => 'Back to Play';

  @override
  String playFirstMoveYou(int seconds) {
    return 'Your first move: $seconds s left';
  }

  @override
  String playFirstMoveThem(String name, int seconds) {
    return 'First move of $name: $seconds s left';
  }

  @override
  String get playFirstMoveHint => 'Otherwise the game is aborted.';

  @override
  String get playReconnecting => 'Reconnecting…';

  @override
  String playLiveChallengeTitle(String name) {
    return '$name challenges you to a live game';
  }

  @override
  String get playLiveBusy =>
      'You are already playing a live game or waiting for an answer.';

  @override
  String get playOpponentLiveBusy =>
      'This contact is playing a live game right now.';

  @override
  String get playClockWhite => 'White’s clock';

  @override
  String get playClockBlack => 'Black’s clock';

  @override
  String get teachingPictureChange => 'Change profile picture';

  @override
  String get teachingPictureTitle => 'Profile picture';

  @override
  String get teachingPhotoSection => 'Photo';

  @override
  String get teachingPhotoChoose => 'Choose a photo';

  @override
  String get teachingPhotoTake => 'Take a photo';

  @override
  String get teachingPhotoRemove => 'Remove photo';

  @override
  String get teachingPhotoHint =>
      'Only your contacts see your photo. When you accept a contact request, that person sees it too. Everyone else sees your avatar.';

  @override
  String get teachingAvatarSection => 'Avatar';

  @override
  String get teachingAvatarNone => 'No avatar';

  @override
  String teachingAvatarLabel(int number) {
    return 'Avatar $number';
  }

  @override
  String get teachingPictureFailed => 'The profile picture could not be saved.';

  @override
  String get teachingPhotoInvalid => 'This picture cannot be used.';

  @override
  String get newGamePlayContact => 'Play a contact';

  @override
  String get newGamePlayContactHint =>
      'Daily or live games against your contacts.';

  @override
  String get playNewChallenge => 'New game';

  @override
  String get playPickContact => 'Who do you want to challenge?';

  @override
  String get playNoContacts => 'You have no contacts yet. Add someone first.';

  @override
  String get playChallengePending => 'Challenge open';

  @override
  String get playMoveSending => 'Sending your move…';

  @override
  String get playOfferDrawConfirm => 'Offer a draw?';

  @override
  String playOfferDrawMessage(String name) {
    return '$name can accept or decline. The offer stands until the next move.';
  }

  @override
  String get playChallengeNotOpen => 'This challenge is no longer open.';

  @override
  String get playDrawOfferNotAllowed => 'You cannot offer a draw right now.';

  @override
  String get playNoDrawOffer => 'The draw offer is no longer open.';

  @override
  String get playAbortNotAllowed => 'This game can no longer be aborted.';

  @override
  String get playProfileRequired =>
      'Set up your profile first to play against contacts.';

  @override
  String get botLeaveMessage => 'It will not be saved.';

  @override
  String botResignMessage(String name) {
    return '$name wins the game.';
  }

  @override
  String get botDeleteMessage => 'This cannot be undone.';

  @override
  String get teachingPhotoCameraDenied =>
      'The app has no access to the camera.';

  @override
  String get teachingPhotoLibraryDenied =>
      'The app has no access to your photos.';

  @override
  String get teachingPhotoOpenSettings => 'Settings';

  @override
  String get teachingPhotoPickFailed => 'The picture could not be opened.';

  @override
  String get teachingPictureRateLimited => 'Too many changes. Try again later.';

  @override
  String get teachingPhotoConfirmTitle => 'Use this photo?';

  @override
  String get teachingPhotoConfirmMessage =>
      'This is how your contacts see you.';

  @override
  String get teachingPhotoUse => 'Use';

  @override
  String get teachingThreadOpenGame => 'Open the game';

  @override
  String get gameAccountsAddFailed =>
      'The account could not be added. Try again later.';

  @override
  String get gameDetailLeaveHintNoPush =>
      'You can leave the app. The analysis keeps running, and you will find it here.';

  @override
  String rewardsLaneName(String lane) {
    String _temp0 = intl.Intl.selectLogic(lane, {
      'strength': 'Strength',
      'vision': 'Vision',
      'knowledge': 'Knowledge',
      'precision': 'Precision',
      'wisdom': 'Wisdom',
      'battle': 'Battle',
      'discipline': 'Discipline',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get teachingAnnotationUnsaved => 'Save the changes to the comments?';

  @override
  String get prepDeleteMessage =>
      'The prep and its lines are deleted. This cannot be undone.';

  @override
  String get prepImportReplaceMessage =>
      'The current lines and their comments are lost.';

  @override
  String get prepUnsavedMessage => 'Without saving, your changes are lost.';

  @override
  String prepDeleteMoveConfirm(String move) {
    return 'Delete $move and the moves after it?';
  }

  @override
  String prepDeleteMoveMessage(int count) {
    return '$count moves are deleted, with their comments.';
  }

  @override
  String get consentAiWithdrawConfirm => 'Withdraw your consent?';

  @override
  String get consentAiWithdrawMessage =>
      'New games are not analysed until you agree again. Your existing analyses stay.';

  @override
  String get consentAiWithdrawYes => 'Withdraw';

  @override
  String get consentAiWithdrawCancel => 'Cancel';

  @override
  String get pushExplainerPlayTitle => 'Know when it’s your move';

  @override
  String get pushExplainerPlayBody =>
      'We’ll let you know when someone challenges you, accepts your challenge or it’s your move in a game. No ads, no reminders.';

  @override
  String get pushSettingsOffHint =>
      'Notifications are off. Turn them on to hear when your analysis is ready and when it’s your move.';

  @override
  String get pushSettingsTurnOn => 'Turn on notifications';

  @override
  String get playPushOffHint =>
      'Notifications are off: you won’t hear when someone challenges you or it’s your move.';

  @override
  String get contentNotAllowed =>
      'This message isn’t allowed. Please keep it friendly.';

  @override
  String get contentNotAllowedName =>
      'This name isn’t allowed. Please choose another one.';

  @override
  String rushDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String rushTimeIsUpDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Time is up · $minutes minutes',
      one: 'Time is up · 1 minute',
    );
    return '$_temp0';
  }

  @override
  String rushBestDuration(int minutes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Your best in $minutes minutes: $count',
      one: 'Your best in 1 minute: $count',
    );
    return '$_temp0';
  }

  @override
  String get rushCardSubtitleDurations =>
      'As many puzzles as you can in 1, 3, 5 or 10 minutes.';

  @override
  String get blindTitle => 'Blind puzzles';

  @override
  String get blindCardSubtitle =>
      'See the position for a few seconds, then say the solution move by move.';

  @override
  String get blindIntro =>
      'The position is shown for the time you pick, then it disappears. Say your move: the answer appears as text, then say the next one. A wrong move is a strike, three end the run.';

  @override
  String blindSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get blindMemorize => 'Remember the position';

  @override
  String get blindHidden => 'Board hidden. Say your move.';

  @override
  String blindLastMove(String move) {
    return 'Last move: $move';
  }

  @override
  String blindLine(String line) {
    return 'Moves: $line';
  }

  @override
  String blindReply(String move) {
    return 'Answer: $move';
  }

  @override
  String get blindTypeHint => 'e.g. Nf3';

  @override
  String get blindTypeInvalid => 'That is not a legal move here.';

  @override
  String get blindTypeSend => 'Play';

  @override
  String blindWrong(String move) {
    return '$move is not it.';
  }

  @override
  String get blindSolved => 'Solved!';

  @override
  String blindResultHeading(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Position shown for $seconds seconds',
      one: 'Position shown for 1 second',
    );
    return '$_temp0';
  }

  @override
  String blindBest(int seconds, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Your best with $seconds seconds: $count',
      one: 'Your best with 1 second: $count',
    );
    return '$_temp0';
  }

  @override
  String get blindWhiteToMove => 'White to move';

  @override
  String get blindBlackToMove => 'Black to move';

  @override
  String get blindCardSubtitleModes =>
      'See the position for a few seconds, then solve it from memory: by voice or on a board without pieces.';

  @override
  String get blindIntroModes =>
      'The position is shown for the time you pick, then it disappears. A wrong move is a strike, three end the run.';

  @override
  String get blindModeSpeak => 'Say the moves';

  @override
  String get blindModeSpeakHint =>
      'The board disappears. Say each move, the answer appears as text.';

  @override
  String get blindModePieces => 'Hidden pieces';

  @override
  String get blindModePiecesHint =>
      'The board stays, the pieces vanish. Tap a piece’s square, then the target.';

  @override
  String get blindPiecesHidden => 'Pieces hidden. Make your move on the board.';

  @override
  String get blindReady => 'Ready';

  @override
  String get blindReadyHint =>
      'Got it sooner? Tap Ready: the faster you solve, the more Strength points.';

  @override
  String blindHiddenEarly(int seconds) {
    return 'Hidden after $seconds s: speed earns more Strength.';
  }

  @override
  String get verifyEmailTitle => 'Confirm your e-mail address';

  @override
  String verifyEmailBody(String email) {
    return 'We sent a link to $email. Tap it to confirm the address.';
  }

  @override
  String get verifyEmailBodyNoAddress =>
      'We sent you a link by e-mail. Tap it to confirm the address.';

  @override
  String get verifyEmailAutomatic =>
      'The app continues by itself as soon as the address is confirmed. No mail? Look in the spam folder.';

  @override
  String get verifyEmailCheck => 'I have confirmed it';

  @override
  String get verifyEmailNotYet =>
      'Not confirmed yet. Tap the link in the e-mail first.';

  @override
  String get verifyEmailWait =>
      'Please wait a moment before asking for another link.';

  @override
  String get verifyEmailOtherAccount => 'Sign out';

  @override
  String prepSourceTeacher(String name) {
    return 'From $name';
  }

  @override
  String get prepCopyAsOwn => 'Copy as my own prep';

  @override
  String get prepCopiedAsOwn => 'Copy saved. You can change it.';

  @override
  String get teachingStudentPrepsOnlyYours =>
      'Your student does not share their own preps. You only see the ones you made.';

  @override
  String get teachingPrepCreate => 'Create a prep';

  @override
  String get teachingPrepNew => 'Empty prep';

  @override
  String get teachingPrepFromMine => 'From my preps';

  @override
  String get teachingPrepFromMineNone =>
      'You have no prep with lines of your own yet.';

  @override
  String get teachingPrepDraftShort => 'Draft';

  @override
  String get teachingPrepSharedShort => 'Shared';

  @override
  String get teachingPrepTitle => 'Prep for your student';

  @override
  String get teachingPrepDraft => 'Draft – only you see it';

  @override
  String teachingPrepShared(String name) {
    return 'Shared – $name trains it';
  }

  @override
  String teachingPrepShare(String name) {
    return 'Share with $name';
  }

  @override
  String teachingPrepSharedToast(String name) {
    return '$name has the prep now.';
  }

  @override
  String get teachingPrepDelete => 'Delete prep';

  @override
  String get teachingPrepDeleteConfirm => 'Delete this prep?';

  @override
  String teachingPrepDeleteMessage(String name) {
    return '$name loses it, with their training on it.';
  }

  @override
  String get teachingPrepDeleteDraftMessage => 'The draft is gone then.';

  @override
  String get teachingPrepNoLines => 'Add moves first.';

  @override
  String get teachingPrepSide => 'Your student plays';

  @override
  String get teachingPrepNotesHint =>
      'What does the opponent play? What should your student aim for?';

  @override
  String coachCardTitle(String name) {
    return 'From $name';
  }

  @override
  String get coachCardTitleAny => 'From your coach';

  @override
  String coachNewCount(int count) {
    return '$count new';
  }

  @override
  String get coachNew => 'new';

  @override
  String get coachUpdated => 'updated';

  @override
  String coachGameAgainst(String name) {
    return 'Game against $name';
  }

  @override
  String coachCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$_temp0';
  }

  @override
  String coachPrepTitle(String title) {
    return 'Prep: $title';
  }

  @override
  String coachPrepAgainst(String name) {
    return 'against $name';
  }

  @override
  String coachMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more new',
      one: '1 more new',
    );
    return '$_temp0';
  }

  @override
  String get tabCoach => 'Coach';

  @override
  String get coachTitle => 'Coach';

  @override
  String get coachManage => 'Manage';

  @override
  String get coachFilterAll => 'All';

  @override
  String get coachFilterComments => 'Comments';

  @override
  String get coachFilterPreps => 'Preps';

  @override
  String get coachEmpty =>
      'Nothing from your coach yet. Share a game so they can comment on it.';

  @override
  String get coachEmptyFiltered => 'Nothing here yet.';

  @override
  String get coachFromTeacher => 'From your coach';

  @override
  String get coachLoadMore => 'Load older';

  @override
  String teachingCommentOf(int index, int count) {
    return 'Comment $index of $count';
  }

  @override
  String get teachingNextComment => 'Next comment';

  @override
  String get teachingPreviousComment => 'Previous comment';

  @override
  String get teachingFirstComment => 'To the first comment';

  @override
  String get teachingAllComments => 'All comments';

  @override
  String get teachingVariation => 'Suggestion';

  @override
  String get teachingGameComment => 'On the game';

  @override
  String teachingCommentsBanner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comments',
      one: '1 comment',
    );
    return '$name wrote $_temp0';
  }

  @override
  String get teachingCommentsRead => 'Read';

  @override
  String get teachingCommented => 'Commented';

  @override
  String get teachingCommentedNew => 'Commented · new';

  @override
  String teachingSuggestionFrom(String name) {
    return 'Suggested by $name:';
  }

  @override
  String get prepOwnSection => 'Your preps';

  @override
  String teachingAnnotationSeen(String name, String date) {
    return 'Published – $name read them on $date';
  }

  @override
  String teachingAnnotationNotSeen(String name) {
    return 'Published – $name has not read them yet';
  }

  @override
  String teachingPrepSeen(String date) {
    return 'read on $date';
  }

  @override
  String get teachingPrepNotSeen => 'not read yet';

  @override
  String get coachPromoTitle => 'Training with a coach?';

  @override
  String get coachPromoBody =>
      'Connect with your coach: they see the games you share, comment on them and prepare you for your opponents. You find all of it here.';

  @override
  String get coachPromoFind => 'Find your coach';

  @override
  String get coachPromoTeacher => 'A coach yourself? Apply to be listed';

  @override
  String get coachDirectoryTitle => 'Find a coach';

  @override
  String get coachDirectoryIntro =>
      'Coaches we have checked. Send a request: once the coach accepts, you work together here.';

  @override
  String get coachDirectoryEmpty => 'No coaches for this choice';

  @override
  String get coachDirectoryEmptyHint => 'Remove a filter.';

  @override
  String get coachFilterLevel => 'Level';

  @override
  String get coachFilterAnyLevel => 'Any level';

  @override
  String get coachFormatOnline => 'Online';

  @override
  String get coachFormatInPerson => 'In person';

  @override
  String get coachLevelBeginner => 'Beginner';

  @override
  String get coachLevelIntermediate => 'Intermediate';

  @override
  String get coachLevelClub => 'Club player';

  @override
  String get coachLevelAdvanced => 'Advanced';

  @override
  String get coachAgeKids => 'Kids';

  @override
  String get coachAgeJuniors => 'Juniors';

  @override
  String get coachAgeAdults => 'Adults';

  @override
  String get coachFocusOpenings => 'Openings';

  @override
  String get coachFocusMiddlegame => 'Middlegame';

  @override
  String get coachFocusEndgames => 'Endgames';

  @override
  String get coachFocusTactics => 'Tactics';

  @override
  String get coachFocusStrategy => 'Strategy';

  @override
  String get coachFocusCalculation => 'Calculation';

  @override
  String get coachFocusVisualization => 'Visualization';

  @override
  String get coachFocusGameAnalysis => 'Game analysis';

  @override
  String get coachFocusTournamentPrep => 'Tournament prep';

  @override
  String get coachFocusBlitz => 'Blitz';

  @override
  String get coachHasVideo => 'With a welcome video';

  @override
  String get coachNotFound => 'This coach is no longer listed';

  @override
  String get coachFactElo => 'Elo';

  @override
  String get coachFactPeak => 'Peak Elo';

  @override
  String get coachFactExperience => 'Experience';

  @override
  String get coachSectionAbout => 'About me';

  @override
  String get coachSectionApproach => 'How I work';

  @override
  String get coachSectionLessons => 'Lessons';

  @override
  String get coachSectionFocus => 'Focus';

  @override
  String get coachSectionLicences => 'Coaching licences';

  @override
  String get coachSectionCareer => 'Career';

  @override
  String get coachSectionAchievements => 'Achievements';

  @override
  String get coachLanguages => 'Languages';

  @override
  String get coachToday => 'today';

  @override
  String get coachRequest => 'Ask to be your coach';

  @override
  String get coachRequestSent => 'Request sent';

  @override
  String get coachIsYours => 'Your coach';

  @override
  String get coachNeedsProfile => 'To send a request, choose a username first.';

  @override
  String get coachChooseHandle => 'Choose a username';

  @override
  String coachCardElo(int rating) {
    return 'Elo $rating';
  }

  @override
  String coachSinceYear(String year) {
    return 'since $year';
  }

  @override
  String coachYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String coachRequestSentHint(String name) {
    return 'Once $name accepts, you find the contact details here.';
  }

  @override
  String coachContactNone(String name) {
    return '$name left no contact details. Write to each other on your shared games.';
  }

  @override
  String get coachFindMore => 'Find more coaches';

  @override
  String get coachFindMoreHint =>
      'You can have several coaches. A shared game goes to all of them.';

  @override
  String get coachRequested => 'Requested';

  @override
  String get coachManageLessons => 'Sharing and lessons';

  @override
  String get teachingShareGameSwitch => 'Share with my coaches';

  @override
  String get teachingFormerStudents => 'Former students';

  @override
  String teachingEndedReadOnlyTeacher(String name) {
    return 'Your lessons with $name have ended. You still see the shared games, your comments and preps, but can no longer change them.';
  }

  @override
  String get teachingEndedNoChanges => 'These lessons have ended: read only.';

  @override
  String get teachingAnnotationsView => 'Your comments';

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String get inviteFriendsHint => 'They create a free account and try it out.';

  @override
  String get inviteShareCardTitle => 'Play with me';

  @override
  String get inviteShareCardHint =>
      'Open the link, or enter the code under “Did someone invite you?” in the app, and we are contacts right away.';

  @override
  String inviteShareText(String code, String url) {
    return 'Play with me on Bogner Chess! The account is free, my invite code: $code. $url';
  }

  @override
  String get invitedByTitle => 'Did someone invite you?';

  @override
  String get invitedByBody =>
      'Paste the invite or enter the code, and you are contacts right away.';

  @override
  String get invitedByNeedsProfile =>
      'Choose your username first, then you are contacts right away.';

  @override
  String get invitedByCreateProfile => 'Choose username';

  @override
  String get invitedByNoOne => 'No one';

  @override
  String get invitedByConfirm => 'Confirm';

  @override
  String invitedByDone(String name) {
    return 'You and $name are contacts now.';
  }

  @override
  String get invitedByTooLate =>
      'This only works in the first 30 days after signing up.';

  @override
  String get invitedByAlreadyClaimed => 'You already named someone else.';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get invitedByPaste => 'Paste invite';

  @override
  String get invitedByCodeHint => 'Code, e.g. K7QX2M';

  @override
  String get invitedByNoCode =>
      'There is no invite on the clipboard. Enter the code.';

  @override
  String get invitedByUnknownCode => 'This code does not exist.';

  @override
  String get invitedByOwnCode => 'That is your own code.';

  @override
  String invitedByFound(String name) {
    return '$name invited you.';
  }

  @override
  String get invitedByOtherCode => 'Other code';
}
