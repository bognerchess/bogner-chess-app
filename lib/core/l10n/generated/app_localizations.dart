// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('fr'),
  ];

  /// Name of the app, shown by the system in the app switcher.
  ///
  /// In en, this message translates to:
  /// **'Bogner Chess'**
  String get appTitle;

  /// Label of the first tab: the library of the player's games.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get tabGames;

  /// Label of the second tab: start entering or importing a game.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get tabNewGame;

  /// Label of the third tab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tabSettings;

  /// Button that repeats a failed action.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// Generic headline of the error view.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get commonErrorTitle;

  /// Generic body text of the error view.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again.'**
  String get commonErrorMessage;

  /// Body of a placeholder screen during development. Never visible in a release.
  ///
  /// In en, this message translates to:
  /// **'This screen is not built yet.'**
  String get commonPlaceholderMessage;

  /// Headline when a link points to a screen that does not exist.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// Body text when a link points to a screen that does not exist.
  ///
  /// In en, this message translates to:
  /// **'This link does not lead anywhere in the app.'**
  String get notFoundMessage;

  /// Button on the not-found screen that opens the games tab.
  ///
  /// In en, this message translates to:
  /// **'Go to my games'**
  String get notFoundAction;

  /// Title of the games library screen.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get libraryTitle;

  /// Headline of the empty games library.
  ///
  /// In en, this message translates to:
  /// **'No games yet'**
  String get libraryEmptyTitle;

  /// Body text of the empty games library.
  ///
  /// In en, this message translates to:
  /// **'Enter a game or import a PGN to have it analysed.'**
  String get libraryEmptyMessage;

  /// Button in the empty games library that opens the new-game tab.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get libraryEmptyAction;

  /// Title of the screen that shows one game.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get libraryGameTitle;

  /// Title of the screen where the player chooses how to add a game.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGameTitle;

  /// Choice: enter the game move by move on the board.
  ///
  /// In en, this message translates to:
  /// **'Enter moves'**
  String get newGameEnterMoves;

  /// Explanation under the enter-moves choice.
  ///
  /// In en, this message translates to:
  /// **'Play through the game on the board, move by move.'**
  String get newGameEnterMovesHint;

  /// Choice: import a game from PGN text or a PGN file.
  ///
  /// In en, this message translates to:
  /// **'Import PGN'**
  String get newGameImportPgn;

  /// Explanation under the import-PGN choice.
  ///
  /// In en, this message translates to:
  /// **'Paste the text or open a PGN file.'**
  String get newGameImportPgnHint;

  /// Title of the move-entry screen.
  ///
  /// In en, this message translates to:
  /// **'Enter moves'**
  String get entryTitle;

  /// Title of the PGN import screen.
  ///
  /// In en, this message translates to:
  /// **'Import PGN'**
  String get importTitle;

  /// Title of the screen that shows the analysed game.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// Title of the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings entry that opens the account screen.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Settings entry that opens the legal documents.
  ///
  /// In en, this message translates to:
  /// **'Privacy and terms'**
  String get settingsLegal;

  /// Settings entry that opens the about screen.
  ///
  /// In en, this message translates to:
  /// **'About and licences'**
  String get settingsAbout;

  /// App version and build number at the bottom of the settings.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String settingsVersion(String version, String build);

  /// Title of the account screen.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// Title of the legal documents screen.
  ///
  /// In en, this message translates to:
  /// **'Privacy and terms'**
  String get legalTitle;

  /// Title of the about screen.
  ///
  /// In en, this message translates to:
  /// **'About and licences'**
  String get aboutTitle;

  /// Title of the one-time consent screen shown before the first analysis.
  ///
  /// In en, this message translates to:
  /// **'AI coach'**
  String get consentAiTitle;

  /// Title of the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// Title of the game metadata screen.
  ///
  /// In en, this message translates to:
  /// **'Game details'**
  String get metadataTitle;

  /// Primary button of the game metadata screen.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get metadataSave;

  /// Shown above the disabled Save button while the colour played is not chosen.
  ///
  /// In en, this message translates to:
  /// **'Choose the colour you played.'**
  String get metadataSaveNeedsColor;

  /// Shown above the disabled Save button while a field is invalid.
  ///
  /// In en, this message translates to:
  /// **'Check the marked fields.'**
  String get metadataSaveNeedsFix;

  /// Heading above the White/Black choice: which colour the user played. Read together with the choice: 'I played White'.
  ///
  /// In en, this message translates to:
  /// **'I played'**
  String get metadataColorLabel;

  /// The white side: a choice in the colour control and a label for White's name.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get metadataColorWhite;

  /// The black side: a choice in the colour control and a label for Black's name.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get metadataColorBlack;

  /// Heading above the result chips.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get metadataResultLabel;

  /// Result chip for a game whose result is not known or that was not finished.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get metadataResultUnknown;

  /// Screen-reader label of the 1-0 result chip.
  ///
  /// In en, this message translates to:
  /// **'White won, 1-0'**
  String get metadataResultWhiteWinsA11y;

  /// Screen-reader label of the 0-1 result chip.
  ///
  /// In en, this message translates to:
  /// **'Black won, 0-1'**
  String get metadataResultBlackWinsA11y;

  /// Screen-reader label of the draw result chip.
  ///
  /// In en, this message translates to:
  /// **'Draw, one half each'**
  String get metadataResultDrawA11y;

  /// Shown under the result chips when the chosen result is a win for the user's colour.
  ///
  /// In en, this message translates to:
  /// **'You won.'**
  String get metadataOutcomeWin;

  /// Shown under the result chips when the chosen result is a loss for the user's colour.
  ///
  /// In en, this message translates to:
  /// **'You lost.'**
  String get metadataOutcomeLoss;

  /// Shown under the result chips when the chosen result is a draw.
  ///
  /// In en, this message translates to:
  /// **'A draw.'**
  String get metadataOutcomeDraw;

  /// Heading above the name and rating fields.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get metadataPlayersLabel;

  /// Label of the opponent's name field.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get metadataOpponentName;

  /// Label of the user's own name field.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get metadataPlayerName;

  /// Short label of a rating field next to a name. German players say Elo for any rating number.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get metadataRatingLabel;

  /// Screen-reader label of the user's own rating field.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get metadataPlayerRatingA11y;

  /// Screen-reader label of the opponent's rating field.
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s rating'**
  String get metadataOpponentRatingA11y;

  /// Screen-reader label of White's rating field, used while the colour played is not known.
  ///
  /// In en, this message translates to:
  /// **'White\'s rating'**
  String get metadataWhiteRatingA11y;

  /// Screen-reader label of Black's rating field, used while the colour played is not known.
  ///
  /// In en, this message translates to:
  /// **'Black\'s rating'**
  String get metadataBlackRatingA11y;

  /// Gentle encouragement shown while the user's own rating is empty.
  ///
  /// In en, this message translates to:
  /// **'With your rating the coach explains at your level. An online rating or a rough guess is fine.'**
  String get metadataRatingHint;

  /// Label of the date field: the day the game was played.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get metadataDateLabel;

  /// Text of the date field when no date is set.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get metadataDateUnknown;

  /// Tooltip of the button that removes the date.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get metadataDateClear;

  /// Error under the date field.
  ///
  /// In en, this message translates to:
  /// **'This date is in the future.'**
  String get metadataDateFuture;

  /// Label of the event field: the tournament, league or occasion.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get metadataEventLabel;

  /// Placeholder inside the empty event field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Club championship'**
  String get metadataEventHint;

  /// Heading above the time-control chips.
  ///
  /// In en, this message translates to:
  /// **'Time control'**
  String get metadataTimeControlLabel;

  /// Time-control chip: long games, an hour or more each.
  ///
  /// In en, this message translates to:
  /// **'Classical'**
  String get metadataTimeControlClassical;

  /// Time-control chip: more than 10 and less than 60 minutes each.
  ///
  /// In en, this message translates to:
  /// **'Rapid'**
  String get metadataTimeControlRapid;

  /// Time-control chip: 3 to 10 minutes each.
  ///
  /// In en, this message translates to:
  /// **'Blitz'**
  String get metadataTimeControlBlitz;

  /// Time-control chip: less than 3 minutes each.
  ///
  /// In en, this message translates to:
  /// **'Bullet'**
  String get metadataTimeControlBullet;

  /// Time-control chip: anything else, such as correspondence or no clock.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get metadataTimeControlOther;

  /// Label of the optional free-text field for the exact time control.
  ///
  /// In en, this message translates to:
  /// **'Minutes + increment'**
  String get metadataTimeControlDetail;

  /// Placeholder inside the empty time-control detail field: 90 minutes plus 30 seconds per move.
  ///
  /// In en, this message translates to:
  /// **'e.g. 90+30'**
  String get metadataTimeControlDetailHint;

  /// Error under a rating field: the accepted range, kept short because the field is narrow.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max}'**
  String metadataRatingError(int min, int max);

  /// One-paragraph description of the app at the top of the about screen.
  ///
  /// In en, this message translates to:
  /// **'Bogner Chess helps you learn from your own games. Enter a game on the board or import a PGN, have it analysed on bognerchess.com, and review it with the comments of the AI coach.'**
  String get aboutDescription;

  /// Statement on the about screen. Must stay; do not soften it.
  ///
  /// In en, this message translates to:
  /// **'Bogner Chess is not affiliated with or endorsed by Lichess. It uses free software that the Lichess project publishes.'**
  String get aboutNotAffiliated;

  /// The legal notice the GPL asks an interactive program to show: copyright, no warranty, licence.
  ///
  /// In en, this message translates to:
  /// **'Copyright © 2026 the Bogner Chess authors. This app is free software: you may redistribute and modify it under the GNU General Public License, version 3 or any later version. It comes with no warranty.'**
  String get aboutFreeSoftwareNotice;

  /// About screen row that opens the public source repository at the tag of the running build. The address is shown below it.
  ///
  /// In en, this message translates to:
  /// **'Source code for this build'**
  String get aboutSourceForBuild;

  /// About screen row that opens the full GPL text. The licence name stays in English.
  ///
  /// In en, this message translates to:
  /// **'GNU General Public License v3'**
  String get aboutGplLicence;

  /// Explanation under the GPL row.
  ///
  /// In en, this message translates to:
  /// **'Full licence text, in English'**
  String get aboutGplLicenceHint;

  /// About screen row and screen title: the additional permission under GPL section 7 for distribution through app stores.
  ///
  /// In en, this message translates to:
  /// **'Additional permission for app stores'**
  String get aboutAppStorePermission;

  /// Explanation under the additional-permission row while the text has no legal sign-off.
  ///
  /// In en, this message translates to:
  /// **'Draft, not in force yet'**
  String get aboutAppStorePermissionDraft;

  /// Warning above the additional-permission text while it is a draft.
  ///
  /// In en, this message translates to:
  /// **'This text is a draft. It grants nothing until the copyright holder publishes the final wording. Until then only the GNU General Public License applies.'**
  String get aboutAppStorePermissionDraftBanner;

  /// About screen row and screen title: the NOTICE file with artwork and source code from other projects.
  ///
  /// In en, this message translates to:
  /// **'Third-party notices'**
  String get aboutThirdPartyNotices;

  /// Explanation under the third-party notices row.
  ///
  /// In en, this message translates to:
  /// **'Chess pieces and source code from other projects'**
  String get aboutThirdPartyNoticesHint;

  /// About screen row that opens the list of packages with their licence texts.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutOpenSourceLicences;

  /// Explanation under the open-source licences row.
  ///
  /// In en, this message translates to:
  /// **'The packages this app is built with'**
  String get aboutOpenSourceLicencesHint;

  /// Message when the browser could not be opened for a link on the about screen.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened.'**
  String get aboutLinkFailed;

  /// Body of the error view when a bundled licence text cannot be read.
  ///
  /// In en, this message translates to:
  /// **'This text could not be loaded. It is also part of the source code of this app.'**
  String get aboutDocumentLoadFailed;

  /// Button that puts the clipboard text into the PGN field.
  ///
  /// In en, this message translates to:
  /// **'Paste from clipboard'**
  String get importPasteButton;

  /// Button that opens the system file picker for a PGN or text file.
  ///
  /// In en, this message translates to:
  /// **'Open file…'**
  String get importOpenFileButton;

  /// Label of the large text field on the import screen.
  ///
  /// In en, this message translates to:
  /// **'PGN or moves'**
  String get importFieldLabel;

  /// Example shown inside the empty PGN field. The German example is only an illustration; the field itself needs English piece letters.
  ///
  /// In en, this message translates to:
  /// **'1. e4 e5 2. Nf3 Nc6 3. Bb5…'**
  String get importFieldHint;

  /// Tooltip of the button that empties the PGN field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get importClear;

  /// Help text under the empty PGN field.
  ///
  /// In en, this message translates to:
  /// **'Paste a game from another chess app, open a PGN file, or type the moves. Tags such as [White \"…\"] are optional.'**
  String get importEmptyHint;

  /// Shown while a large PGN text is being validated.
  ///
  /// In en, this message translates to:
  /// **'Checking the moves…'**
  String get importChecking;

  /// Snackbar after tapping paste with an empty clipboard.
  ///
  /// In en, this message translates to:
  /// **'There is no text on the clipboard.'**
  String get importClipboardEmpty;

  /// Snackbar when the picked file cannot be read.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read.'**
  String get importFileUnreadable;

  /// Headline of the error panel when one game is invalid.
  ///
  /// In en, this message translates to:
  /// **'This game can\'t be imported'**
  String get importErrorTitleGame;

  /// Headline of the error panel when the whole text is refused.
  ///
  /// In en, this message translates to:
  /// **'This text can\'t be imported'**
  String get importErrorTitleText;

  /// Error: the pasted text or the file exceeds the size limit.
  ///
  /// In en, this message translates to:
  /// **'The text is too large. At most 2 MB can be imported at once.'**
  String get importErrorTooLarge;

  /// Error: more games than the limit.
  ///
  /// In en, this message translates to:
  /// **'There are more than {max} games in this text. Please import a smaller file.'**
  String importErrorTooManyGames(int max);

  /// Error: the text contains neither tags nor moves.
  ///
  /// In en, this message translates to:
  /// **'No chess game was found in this text. A game looks like this: 1. e4 e5 2. Nf3 Nc6'**
  String get importErrorNoGames;

  /// Error: a game with tags but without moves.
  ///
  /// In en, this message translates to:
  /// **'This game has no moves.'**
  String get importErrorNoMoves;

  /// Error: the PGN has a FEN or SetUp tag.
  ///
  /// In en, this message translates to:
  /// **'This game starts from a set-up position (FEN). For now, only games that start from the normal starting position can be imported.'**
  String get importErrorCustomStart;

  /// Error: the PGN has a Variant tag other than standard chess.
  ///
  /// In en, this message translates to:
  /// **'This is a game of {variant}. Only standard chess can be imported.'**
  String importErrorVariant(String variant);

  /// Error: a move of the main line is illegal. The placeholder is the numbered move as written.
  ///
  /// In en, this message translates to:
  /// **'{move} is not a legal move in this position.'**
  String importErrorIllegalMove(String move);

  /// Error: a SAN move fits several legal moves.
  ///
  /// In en, this message translates to:
  /// **'{move} is ambiguous: more than one piece can make this move. Add the file or rank it starts from, as in Nbd7.'**
  String importErrorAmbiguousMove(String move);

  /// Error: a word in the movetext is not a move. Moves use English piece letters (K, Q, R, B, N).
  ///
  /// In en, this message translates to:
  /// **'“{token}” is not a chess move.'**
  String importErrorUnreadable(String token);

  /// Second sentence of the unreadable-move error.
  ///
  /// In en, this message translates to:
  /// **'Moves need the English piece letters K, Q, R, B and N.'**
  String get importErrorUnreadableHint;

  /// Error: unterminated brace comment.
  ///
  /// In en, this message translates to:
  /// **'A comment that opens with a curly bracket is never closed.'**
  String get importErrorUnterminatedComment;

  /// Error: unterminated variation.
  ///
  /// In en, this message translates to:
  /// **'A variation that opens with a round bracket is never closed.'**
  String get importErrorUnterminatedVariation;

  /// Where in the text the error is.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String importErrorWhereLine(int line);

  /// Where in the text the error is, with the move number.
  ///
  /// In en, this message translates to:
  /// **'Line {line}, at move {number}'**
  String importErrorWhereLineMove(int line, int number);

  /// Closing line of the error panel.
  ///
  /// In en, this message translates to:
  /// **'Correct the text above. It is checked again as you type.'**
  String get importErrorFixHint;

  /// Headline above the list of games found in the text.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game found} other{{count} games found}}'**
  String importGamesFound(int count);

  /// Instruction above the list of games.
  ///
  /// In en, this message translates to:
  /// **'Choose the game you want to import.'**
  String get importChooseGame;

  /// Marks a game in the list that failed validation.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be imported'**
  String get importGameNotImportable;

  /// Button that returns from the preview to the list of games.
  ///
  /// In en, this message translates to:
  /// **'Choose another game'**
  String get importChooseAnother;

  /// Headline of the preview card of a valid game.
  ///
  /// In en, this message translates to:
  /// **'Ready to import'**
  String get importPreviewTitle;

  /// The two players of a game, White first.
  ///
  /// In en, this message translates to:
  /// **'{white} – {black}'**
  String importPlayers(String white, String black);

  /// Stands in for a missing name of the player with the white pieces.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get importPlayerWhite;

  /// Stands in for a missing name of the player with the black pieces.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get importPlayerBlack;

  /// Length of the game in full moves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move} other{{count} moves}}'**
  String importMoves(int count);

  /// Shown when the PGN has no result or the result *.
  ///
  /// In en, this message translates to:
  /// **'No result'**
  String get importResultOpen;

  /// Accessibility label of the small board on the preview.
  ///
  /// In en, this message translates to:
  /// **'Final position'**
  String get importFinalPosition;

  /// Warning on the preview: the PGN contained variations.
  ///
  /// In en, this message translates to:
  /// **'Variations were removed. Only the main line is imported.'**
  String get importWarningVariations;

  /// Warning on the preview: the PGN contained comments, NAGs or glyphs.
  ///
  /// In en, this message translates to:
  /// **'Comments and annotation symbols were removed.'**
  String get importWarningComments;

  /// Primary button: hand the chosen game to the next step.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get importContinue;

  /// Tooltip and screen-reader label of the button that turns the board around on the move-entry screen.
  ///
  /// In en, this message translates to:
  /// **'Flip board'**
  String get entryFlipBoard;

  /// Tooltip of the overflow menu on the move-entry screen.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get entryMoreOptions;

  /// Checkable menu item: when on, a pawn reaching the last rank becomes a queen without showing the promotion picker.
  ///
  /// In en, this message translates to:
  /// **'Always promote to queen'**
  String get entryAutoQueen;

  /// Large button that takes back the move shown on the board.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get entryUndo;

  /// Tooltip and screen-reader label of the button that steps one move forward or restores a move that was just undone.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get entryRedo;

  /// Button that finishes move entry.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get entryDone;

  /// Hint shown in place of the move list while no move has been entered.
  ///
  /// In en, this message translates to:
  /// **'Play the first move on the board.'**
  String get entryMoveListEmpty;

  /// Screen-reader label of the first item of the move list, which jumps back to the starting position.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get entryMoveListStart;

  /// Screen-reader label of one move in the move list; activating it jumps to that move.
  ///
  /// In en, this message translates to:
  /// **'{number}. {side, select, white{White} other{Black}}, {san}'**
  String entryMoveSemantics(int number, String side, String san);

  /// Status line under the board while the game goes on.
  ///
  /// In en, this message translates to:
  /// **'Move {number} · {side, select, white{White to move} other{Black to move}}'**
  String entryStatusToMove(int number, String side);

  /// Status line under the board when the position shown is checkmate.
  ///
  /// In en, this message translates to:
  /// **'Checkmate · {winner, select, white{White wins} other{Black wins}}'**
  String entryStatusCheckmate(String winner);

  /// Status line under the board when the position shown is stalemate.
  ///
  /// In en, this message translates to:
  /// **'Stalemate · draw'**
  String get entryStatusStalemate;

  /// Status line under the board when neither side can checkmate any more.
  ///
  /// In en, this message translates to:
  /// **'Draw · insufficient material'**
  String get entryStatusInsufficientMaterial;

  /// Title of the confirmation shown when a different move is played in the middle of the entered game.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Replace the following move?} other{Replace the following {count} moves?}}'**
  String entryOverwriteTitle(int count);

  /// Body of the overwrite confirmation.
  ///
  /// In en, this message translates to:
  /// **'{newSan} is not the move you entered here before ({oldSan}). Everything from {oldSan} on will be removed.'**
  String entryOverwriteMessage(String newSan, String oldSan);

  /// Confirms the overwrite: the new move replaces the rest of the game.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get entryOverwriteConfirm;

  /// Dismisses the overwrite confirmation; nothing changes.
  ///
  /// In en, this message translates to:
  /// **'Keep moves'**
  String get entryOverwriteCancel;

  /// Confirmation after tapping Done while the next step of the flow is not available.
  ///
  /// In en, this message translates to:
  /// **'Saved as draft'**
  String get entrySavedAsDraft;

  /// Screen-reader label of an empty board square.
  ///
  /// In en, this message translates to:
  /// **'{square}, empty'**
  String boardSquareEmpty(String square);

  /// Screen-reader label of an occupied board square.
  ///
  /// In en, this message translates to:
  /// **'{square}, {piece, select, whiteKing{white king} whiteQueen{white queen} whiteRook{white rook} whiteBishop{white bishop} whiteKnight{white knight} whitePawn{white pawn} blackKing{black king} blackQueen{black queen} blackRook{black rook} blackBishop{black bishop} blackKnight{black knight} other{black pawn}}'**
  String boardSquarePiece(String square, String piece);

  /// Screen-reader label of a choice in the promotion picker.
  ///
  /// In en, this message translates to:
  /// **'Promote to {role, select, queen{queen} rook{rook} bishop{bishop} other{knight}}'**
  String boardPromoteTo(String role);

  /// Screen-reader label of every square outside the promotion picker while it is open.
  ///
  /// In en, this message translates to:
  /// **'Cancel promotion'**
  String get boardCancelPromotion;

  /// Sign-in screen: one sentence under the app name that says what the app is for.
  ///
  /// In en, this message translates to:
  /// **'Enter or import your games, have them analysed and review them with coach comments.'**
  String get signInTagline;

  /// Sign-in screen: button that opens the login page with e-mail and password.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get signInPrimary;

  /// Sign-in screen: button that opens the registration page.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account with email'**
  String get signInRegister;

  /// Sign-in screen: Sign in with Apple button. Use Apple's official wording for the language.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get signInApple;

  /// Sign-in screen: Sign in with Google button.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInGoogle;

  /// Sign-in screen: divider between the Apple/Google buttons and the e-mail buttons.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get signInOr;

  /// Sign-in screen: note that app and website share one account. Keep the domain as it is.
  ///
  /// In en, this message translates to:
  /// **'The same account works on bognerchess.com.'**
  String get signInSameAccount;

  /// Sign-in screen, above the links to the terms and the privacy policy.
  ///
  /// In en, this message translates to:
  /// **'By signing in you agree to the terms of use.'**
  String get signInLegal;

  /// Sign-in screen: shown (and announced by VoiceOver) while the system browser sheet is open.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the sign-in page…'**
  String get signInBusy;

  /// Sign-in screen: title of the message shown when the identity server could not be reached.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get signInErrorOfflineTitle;

  /// Sign-in screen: body of the offline message.
  ///
  /// In en, this message translates to:
  /// **'The sign-in page could not be reached. Check your internet connection and try again.'**
  String get signInErrorOfflineMessage;

  /// Sign-in screen: title of the message shown when sign-in failed for a reason other than the connection.
  ///
  /// In en, this message translates to:
  /// **'Sign-in did not work'**
  String get signInErrorTitle;

  /// Sign-in screen: body of the generic sign-in error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again in a moment.'**
  String get signInErrorMessage;

  /// Sign-in screen: title of the e-mail confirmation help.
  ///
  /// In en, this message translates to:
  /// **'Confirm your e-mail address'**
  String get signInVerifyTitle;

  /// Sign-in screen: body of the e-mail confirmation help. The link usually opens outside the app.
  ///
  /// In en, this message translates to:
  /// **'We sent you an e-mail with a confirmation link. Open the link (it may open in Safari, that is fine), then come back here and sign in.'**
  String get signInVerifyBody;

  /// Sign-in screen: button in the e-mail confirmation help; starts a normal sign-in.
  ///
  /// In en, this message translates to:
  /// **'I have confirmed it – sign in'**
  String get signInVerifyAction;

  /// Name of a colour on the review screen: fallback player name, column head of the move-quality table.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{White} other{Black}}'**
  String reviewSideName(String side);

  /// Screen-reader label of an accuracy chip in the review header.
  ///
  /// In en, this message translates to:
  /// **'Accuracy of {side, select, white{White} other{Black}}: {value} percent'**
  String reviewAccuracySemantics(String side, String value);

  /// Tooltip of the menu button in the review app bar.
  ///
  /// In en, this message translates to:
  /// **'Board options'**
  String get reviewMenu;

  /// Checkable menu item: green arrow for the best move of the engine.
  ///
  /// In en, this message translates to:
  /// **'Show best move'**
  String get reviewShowBestArrow;

  /// Checkable menu item: amber arrow on the move that was played.
  ///
  /// In en, this message translates to:
  /// **'Show played move'**
  String get reviewShowPlayedArrow;

  /// Menu item that turns the review board around.
  ///
  /// In en, this message translates to:
  /// **'Flip board'**
  String get reviewFlipBoard;

  /// Tooltip and screen-reader label of the button that jumps to the start position.
  ///
  /// In en, this message translates to:
  /// **'Go to start'**
  String get reviewGoToStart;

  /// Tooltip and screen-reader label of the step-back button.
  ///
  /// In en, this message translates to:
  /// **'Previous move'**
  String get reviewPreviousMove;

  /// Tooltip and screen-reader label of the step-forward button.
  ///
  /// In en, this message translates to:
  /// **'Next move'**
  String get reviewNextMove;

  /// Tooltip and screen-reader label of the button that jumps to the last move.
  ///
  /// In en, this message translates to:
  /// **'Go to end'**
  String get reviewGoToEnd;

  /// Tooltip and screen-reader label of the button that jumps to the previous moment the coach commented on.
  ///
  /// In en, this message translates to:
  /// **'Previous key moment'**
  String get reviewPreviousMoment;

  /// Button (and tooltip) that jumps to the next moment the coach commented on.
  ///
  /// In en, this message translates to:
  /// **'Next key moment'**
  String get reviewNextMoment;

  /// Tab below the review board: the comments of the AI coach. Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get reviewTabCoach;

  /// Tab below the review board: the move list. Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get reviewTabMoves;

  /// Tab below the review board: the lessons of the game and the move-quality table. Keep it very short.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get reviewTabSummary;

  /// The quality of a move in words. "strong" is a move the coach praised.
  ///
  /// In en, this message translates to:
  /// **'{classification, select, book{Book move} best{Best move} good{Good move} inaccuracy{Inaccuracy} mistake{Mistake} blunder{Blunder} strong{Strong move} other{Move}}'**
  String reviewClassification(String classification);

  /// The theme of a coach comment or lesson, shown as a small chip.
  ///
  /// In en, this message translates to:
  /// **'{theme, select, opening{Opening} development{Development} centralBreak{Central break} kingSafety{King safety} tactics{Tactics} hangingPiece{Hanging piece} calculation{Calculation} pieceActivity{Piece activity} pawnStructure{Pawn structure} endgame{Endgame} materialConversion{Converting an advantage} other{Chess}}'**
  String reviewTheme(String theme);

  /// Evaluation in words: nobody is better.
  ///
  /// In en, this message translates to:
  /// **'Equal position'**
  String get reviewEvalEqual;

  /// Evaluation in words: a small advantage.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{White is slightly better} other{Black is slightly better}}'**
  String reviewEvalSlight(String side);

  /// Evaluation in words: a clear advantage.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{White is clearly better} other{Black is clearly better}}'**
  String reviewEvalClear(String side);

  /// Evaluation in words: a decisive advantage.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{White is winning} other{Black is winning}}'**
  String reviewEvalWinning(String side);

  /// Evaluation in words: a forced mate.
  ///
  /// In en, this message translates to:
  /// **'Mate in {count} for {side, select, white{White} other{Black}}'**
  String reviewEvalMate(int count, String side);

  /// Evaluation in words: checkmate is on the board.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{Checkmate. White wins} black{Checkmate. Black wins} other{Checkmate}}'**
  String reviewEvalCheckmate(String side);

  /// Small line above a coach comment: which of the moments the coach picked this is.
  ///
  /// In en, this message translates to:
  /// **'Key moment {index} of {total}'**
  String reviewMomentCounter(int index, int total);

  /// Small footnote under every coach comment.
  ///
  /// In en, this message translates to:
  /// **'AI-generated. May contain mistakes.'**
  String get reviewCoachAiNote;

  /// Screen-reader label and tooltip of the thumbs-up button of a coach comment.
  ///
  /// In en, this message translates to:
  /// **'Helpful'**
  String get reviewThumbUp;

  /// Screen-reader label and tooltip of the thumbs-down button of a coach comment.
  ///
  /// In en, this message translates to:
  /// **'Not helpful'**
  String get reviewThumbDown;

  /// Snackbar after a thumbs up or down could not be stored.
  ///
  /// In en, this message translates to:
  /// **'Your rating could not be saved.'**
  String get reviewFeedbackFailed;

  /// Screen-reader label of a button under a coach comment that plays a line on the board. The label comes from the server, for example Better.
  ///
  /// In en, this message translates to:
  /// **'Show line: {label}'**
  String reviewShowLine(String label);

  /// Engine fact on a move without a coach comment: the move the engine prefers.
  ///
  /// In en, this message translates to:
  /// **'Better was {san}.'**
  String reviewFactBetterWas(String san);

  /// Headline of the coach tab on the start position.
  ///
  /// In en, this message translates to:
  /// **'The moments that mattered'**
  String get reviewStartPositionTitle;

  /// Explanation on the coach tab on the start position.
  ///
  /// In en, this message translates to:
  /// **'The coach picked the moments that decided this game. Swipe through them, or step through every move.'**
  String get reviewStartPositionHint;

  /// Button on the start position that jumps to the first moment the coach commented on.
  ///
  /// In en, this message translates to:
  /// **'First key moment'**
  String get reviewFirstMoment;

  /// Button on the coach tab after the last key moment: opens the summary tab.
  ///
  /// In en, this message translates to:
  /// **'See your lessons'**
  String get reviewOpenSummary;

  /// What kind of line the line viewer is showing.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, bestLine{Best continuation} refutation{Why the move fails} alternative{Another good option} other{Line}}'**
  String reviewLineKind(String kind);

  /// Button that leaves the line viewer.
  ///
  /// In en, this message translates to:
  /// **'Back to game'**
  String get reviewLineBack;

  /// Tooltip and screen-reader label of the step-back button of the line viewer.
  ///
  /// In en, this message translates to:
  /// **'Previous move of the line'**
  String get reviewLinePrevious;

  /// Tooltip and screen-reader label of the step-forward button of the line viewer.
  ///
  /// In en, this message translates to:
  /// **'Next move of the line'**
  String get reviewLineNext;

  /// Screen-reader suffix of a move in the move list that has a coach comment.
  ///
  /// In en, this message translates to:
  /// **'with coach comment'**
  String get reviewMoveHasComment;

  /// Headline of the lessons on the summary tab.
  ///
  /// In en, this message translates to:
  /// **'What to take away'**
  String get reviewLessonsTitle;

  /// Chip under a lesson that jumps to the move the lesson is about.
  ///
  /// In en, this message translates to:
  /// **'Move {label}'**
  String reviewLessonEvidence(String label);

  /// Shown on the summary tab when the analysis has no lessons.
  ///
  /// In en, this message translates to:
  /// **'There are no lessons for this game.'**
  String get reviewLessonsEmpty;

  /// Headline of the table that counts moves by quality for both sides.
  ///
  /// In en, this message translates to:
  /// **'Move quality'**
  String get reviewQualityTitle;

  /// Row label of the accuracy of both sides in the move-quality table.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get reviewAccuracy;

  /// Screen-reader label of the evaluation graph.
  ///
  /// In en, this message translates to:
  /// **'Evaluation graph'**
  String get reviewGraphLabel;

  /// Banner when the analysis was made in a newer format than this app version understands. Board and moves still work.
  ///
  /// In en, this message translates to:
  /// **'Update the app to see this analysis.'**
  String get reviewUpdateBanner;

  /// Error message when the analysis document is damaged.
  ///
  /// In en, this message translates to:
  /// **'This analysis could not be read.'**
  String get reviewInvalidMessage;

  /// Status line under the review board before the first move.
  ///
  /// In en, this message translates to:
  /// **'Start position'**
  String get reviewStartPosition;

  /// Screen-reader label of the loading state of the review screen.
  ///
  /// In en, this message translates to:
  /// **'Loading analysis'**
  String get reviewLoading;

  /// Name of the privacy policy, as a list row, a link and the title of its screen.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalPrivacyPolicy;

  /// Name of the terms of use, as a list row and the title of its screen.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTerms;

  /// Badge on a legal text that has had no legal review yet. Shown on test builds. Capitals.
  ///
  /// In en, this message translates to:
  /// **'DRAFT'**
  String get legalDraftLabel;

  /// Explanation next to the draft badge on a legal text.
  ///
  /// In en, this message translates to:
  /// **'This text is a placeholder and has not been legally reviewed.'**
  String get legalDraftHint;

  /// Title when the backend has no published version of a legal text.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get legalNotPublishedTitle;

  /// Message when the backend has no published version of a legal text. Keep the domain as it is.
  ///
  /// In en, this message translates to:
  /// **'This text has not been published yet. You can find it on bognerchess.com.'**
  String get legalNotPublishedMessage;

  /// Title when a legal text cannot be loaded without a connection.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get legalOfflineTitle;

  /// Message when a legal text cannot be loaded without a connection.
  ///
  /// In en, this message translates to:
  /// **'The text is loaded from the server, so that it is always the current version. Connect to the internet and try again.'**
  String get legalOfflineMessage;

  /// Screen-reader label of the loading indicator of a legal text.
  ///
  /// In en, this message translates to:
  /// **'Loading text'**
  String get legalLoading;

  /// Line under the title of a legal text: its version number and the date it was published.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {date}'**
  String legalVersionLine(int version, String date);

  /// Note when a legal text was asked for in German and the server only has English.
  ///
  /// In en, this message translates to:
  /// **'This text is only available in English at the moment.'**
  String get legalEnglishOnly;

  /// Tooltip of the close button of the AI consent screen. Closing means not agreeing.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get consentAiClose;

  /// Screen-reader label of the loading indicator of the AI consent screen.
  ///
  /// In en, this message translates to:
  /// **'Loading text'**
  String get consentAiLoading;

  /// Prominent sentence on the AI consent screen that names the third-party AI provider. The placeholder is a company or product name from the server.
  ///
  /// In en, this message translates to:
  /// **'Analysis comments are generated by {provider}.'**
  String consentAiProvider(String provider);

  /// The same sentence when the server did not name the provider.
  ///
  /// In en, this message translates to:
  /// **'Analysis comments are generated by an AI language model of an external provider.'**
  String get consentAiProviderUnnamed;

  /// Headline of the list of data that is sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'What is sent to the AI provider'**
  String get consentAiSentTitle;

  /// Item of the list of data sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'The moves of the game'**
  String get consentAiSentMoves;

  /// Item of the list of data sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'The positions on the board'**
  String get consentAiSentPositions;

  /// Item of the list of data sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'The chess engine\'s evaluations and best lines'**
  String get consentAiSentEvaluations;

  /// Item of the list of data sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'Which colour you played'**
  String get consentAiSentColour;

  /// Item of the list of data sent to the AI provider. A rating band is a range like 1200 to 1400, not the exact rating.
  ///
  /// In en, this message translates to:
  /// **'A rough rating range, so that the explanations fit your level'**
  String get consentAiSentRatingBand;

  /// Headline of the list of data that is not sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'What is never sent'**
  String get consentAiNotSentTitle;

  /// Item of the list of data that is never sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'Your name and the name of your opponent'**
  String get consentAiNotSentName;

  /// Item of the list of data that is never sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'Your e-mail address'**
  String get consentAiNotSentEmail;

  /// Item of the list of data that is never sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'Your account or anything that identifies it'**
  String get consentAiNotSentAccount;

  /// Item of the list of data that is never sent to the AI provider.
  ///
  /// In en, this message translates to:
  /// **'Event, place and date of the game'**
  String get consentAiNotSentEvent;

  /// Primary button of the AI consent screen: records the consent.
  ///
  /// In en, this message translates to:
  /// **'Agree and continue'**
  String get consentAiAgree;

  /// Secondary button of the AI consent screen: closes it without consent. No analysis is requested.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get consentAiNotNow;

  /// Error under the AI consent text when recording (or withdrawing) the consent failed.
  ///
  /// In en, this message translates to:
  /// **'Your consent could not be saved. Check your connection and try again.'**
  String get consentAiSaveFailed;

  /// Shown instead of the agree button when the AI consent screen is opened from the settings and the consent is already given.
  ///
  /// In en, this message translates to:
  /// **'You have agreed to this version.'**
  String get consentAiAlreadyAgreed;

  /// Button on the AI consent screen, when the consent is given: withdraws it. New analyses are then refused until the user agrees again.
  ///
  /// In en, this message translates to:
  /// **'Withdraw consent'**
  String get consentAiWithdraw;

  /// Title of the AI consent screen when the text cannot be loaded without a connection.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get consentAiOfflineTitle;

  /// Message of the AI consent screen when there is no connection.
  ///
  /// In en, this message translates to:
  /// **'Consent can only be given online, because the server has to know about it before a game is analysed. Your game is kept on this device.'**
  String get consentAiOfflineMessage;

  /// Message of the AI consent screen when loading failed for another reason than the connection.
  ///
  /// In en, this message translates to:
  /// **'The consent text could not be loaded. Please try again.'**
  String get consentAiErrorMessage;

  /// Title of the AI consent screen when the server has no reviewed consent text.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get consentAiUnavailableTitle;

  /// Message of the AI consent screen when the server has no reviewed consent text.
  ///
  /// In en, this message translates to:
  /// **'The consent text for the AI analysis is not available yet. Your games are saved; please try again later.'**
  String get consentAiUnavailableMessage;

  /// Title of the one-time question about usage statistics and crash reports, when the server's own text is not available.
  ///
  /// In en, this message translates to:
  /// **'Help improve the app?'**
  String get consentAnalyticsTitle;

  /// Body of the one-time question about usage statistics and crash reports, when the server's own text is not available.
  ///
  /// In en, this message translates to:
  /// **'May the app send usage statistics and crash reports? They tell us which screens are used and where the app fails. They never contain your games, your moves or your name.'**
  String get consentAnalyticsBody;

  /// Small print under the question about usage statistics: opt-in, changeable, and the same switch covers crash reports.
  ///
  /// In en, this message translates to:
  /// **'This is switched off unless you allow it, and you can change it in the settings at any time. It also covers crash reports.'**
  String get consentAnalyticsFootnote;

  /// Button that grants the consent for usage statistics and crash reports.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get consentAnalyticsAllow;

  /// Button that refuses the consent for usage statistics and crash reports.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get consentAnalyticsDecline;

  /// Title of the account row and card when the sign-in token carries neither a name nor an e-mail address.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get settingsAccountSignedIn;

  /// Settings section with the analysis quota.
  ///
  /// In en, this message translates to:
  /// **'Analyses'**
  String get settingsSectionAnalyses;

  /// Settings section with piece set and board colours.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get settingsSectionBoard;

  /// Settings section with options of the move-entry screen.
  ///
  /// In en, this message translates to:
  /// **'Entering moves'**
  String get settingsSectionEntry;

  /// Settings section with the analytics switch and the AI consent.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsSectionPrivacy;

  /// Explanation under the "always promote to queen" switch in the settings.
  ///
  /// In en, this message translates to:
  /// **'Skips the choice of piece when a pawn reaches the last rank.'**
  String get settingsAutoQueenHint;

  /// Switch in the settings: consent for product analytics and crash reports. Off by default.
  ///
  /// In en, this message translates to:
  /// **'Usage statistics and crash reports'**
  String get settingsAnalytics;

  /// Explanation under the analytics switch.
  ///
  /// In en, this message translates to:
  /// **'Helps us improve the app. Never contains your games or your name.'**
  String get settingsAnalyticsHint;

  /// Row in the settings that shows whether the AI consent is given.
  ///
  /// In en, this message translates to:
  /// **'AI analysis consent'**
  String get settingsAiConsent;

  /// State of the AI consent row: given, with the version of the text.
  ///
  /// In en, this message translates to:
  /// **'Agreed (version {version})'**
  String settingsAiConsentAgreed(int version);

  /// State of the AI consent row: an older version was accepted and a new one is published.
  ///
  /// In en, this message translates to:
  /// **'The text has changed. Please read it again.'**
  String get settingsAiConsentNewVersion;

  /// State of the AI consent row: not given.
  ///
  /// In en, this message translates to:
  /// **'Not agreed yet. You are asked before your first analysis.'**
  String get settingsAiConsentNotYet;

  /// State of the AI consent row: the server could not be asked.
  ///
  /// In en, this message translates to:
  /// **'The status could not be loaded.'**
  String get settingsAiConsentUnknown;

  /// State of the AI consent row while the server is asked.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get settingsAiConsentLoading;

  /// Button of the AI consent row: opens the consent text.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get settingsAiConsentReview;

  /// Label of the number of analyses used today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get settingsUsageToday;

  /// Label of the number of analyses used this month.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get settingsUsageMonth;

  /// Analyses used and allowed in a period, e.g. "1 of 3".
  ///
  /// In en, this message translates to:
  /// **'{used} of {limit}'**
  String settingsUsageOf(int used, int limit);

  /// Analyses used in a period that has no limit.
  ///
  /// In en, this message translates to:
  /// **'{used, plural, =1{1 analysis} other{{used} analyses}}'**
  String settingsUsageCount(int used);

  /// When the daily analysis count starts again; the placeholder is a time of day like 02:00.
  ///
  /// In en, this message translates to:
  /// **'Resets at {time}.'**
  String settingsUsageResetsAt(String time);

  /// When an analysis count starts again; the placeholder is a date like "October 1", possibly with a time.
  ///
  /// In en, this message translates to:
  /// **'Resets on {date}.'**
  String settingsUsageResetsOn(String date);

  /// In front of the reset time when all analyses of a period are used.
  ///
  /// In en, this message translates to:
  /// **'Limit reached.'**
  String get settingsUsageLimitReached;

  /// Badge for accounts without an analysis limit.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get settingsUsageUnlimited;

  /// How many analyses are queued or running, and how many may be at once.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 analysis in progress} other{{count} analyses in progress}} (at most {max} at a time)'**
  String settingsUsageQueued(int count, int max);

  /// Shown instead of the analysis quota when loading failed; a retry button is next to it.
  ///
  /// In en, this message translates to:
  /// **'The numbers could not be loaded.'**
  String get settingsUsageError;

  /// Screen-reader label of the loading indicator of the analysis quota.
  ///
  /// In en, this message translates to:
  /// **'Loading analysis quota'**
  String get settingsUsageLoading;

  /// Label above the choice of piece set.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get settingsBoardPieces;

  /// Label above the choice of board colours.
  ///
  /// In en, this message translates to:
  /// **'Board colours'**
  String get settingsBoardColors;

  /// Name of a board colour scheme.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get settingsBoardColorsBrown;

  /// Name of a board colour scheme.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get settingsBoardColorsBlue;

  /// Name of a board colour scheme.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get settingsBoardColorsGreen;

  /// Name of a board colour scheme (light grey and olive squares).
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get settingsBoardColorsOlive;

  /// Screen-reader label of the preview board in the settings. Placeholders: the name of the piece set and of the colour scheme.
  ///
  /// In en, this message translates to:
  /// **'Board preview: {pieces} pieces, {colours}'**
  String settingsBoardPreviewLabel(String pieces, String colours);

  /// Title of the blocking screen when the server no longer supports this version of the app.
  ///
  /// In en, this message translates to:
  /// **'Please update the app'**
  String get updateRequiredTitle;

  /// Message of the blocking update screen.
  ///
  /// In en, this message translates to:
  /// **'This version of Bogner Chess is no longer supported. Install the current version to continue. Your games and drafts are kept.'**
  String get updateRequiredMessage;

  /// Button of the blocking update screen.
  ///
  /// In en, this message translates to:
  /// **'Open the App Store'**
  String get updateRequiredAction;

  /// Note on the account screen. Keep the domain as it is.
  ///
  /// In en, this message translates to:
  /// **'This is your bognerchess.com account. The app and the website share it: the same sign-in, the same games.'**
  String get accountSameAccount;

  /// Hint on the account screen when the e-mail address is not verified.
  ///
  /// In en, this message translates to:
  /// **'Your e-mail address is not confirmed yet. Open the link in the e-mail we sent you.'**
  String get accountEmailNotVerified;

  /// Button on the account screen, and the confirm button of its dialog.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// Small print under the sign-out button.
  ///
  /// In en, this message translates to:
  /// **'Games you have not sent yet stay on this device.'**
  String get accountSignOutHint;

  /// Title of the dialog that confirms the sign-out.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutConfirmTitle;

  /// Message of the dialog that confirms the sign-out.
  ///
  /// In en, this message translates to:
  /// **'Your games stay in your account. Drafts you have not sent yet stay on this device and are there when you sign in again.'**
  String get accountSignOutConfirmMessage;

  /// Cancel button of dialogs on the account screen.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get accountCancel;

  /// Button that leaves the "cannot be deleted" screen.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get accountBack;

  /// Headline of the account-deletion part of the account screen.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteSection;

  /// One sentence above the link to the account deletion. Keep the domain as it is.
  ///
  /// In en, this message translates to:
  /// **'Deletes your bognerchess.com account with all games and analyses, in the app and on the website.'**
  String get accountDeleteTeaser;

  /// Link on the account screen that opens the account deletion. The ellipsis says that more steps follow.
  ///
  /// In en, this message translates to:
  /// **'Delete account…'**
  String get accountDelete;

  /// Title of the account-deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteTitle;

  /// Headline of the warning box on the account-deletion screen. Keep the domain as it is.
  ///
  /// In en, this message translates to:
  /// **'This deletes your bognerchess.com account'**
  String get accountDeleteSameAccountTitle;

  /// Body of the warning box on the account-deletion screen. Keep the domain as it is.
  ///
  /// In en, this message translates to:
  /// **'The app has no account of its own. You sign in with your bognerchess.com account, and that account is deleted: you lose access to the website as well, not only to this app.'**
  String get accountDeleteSameAccountBody;

  /// Headline on the account-deletion screen.
  ///
  /// In en, this message translates to:
  /// **'What is deleted'**
  String get accountDeleteWhatGoesTitle;

  /// Item of "what is deleted".
  ///
  /// In en, this message translates to:
  /// **'All your games, analyses and coach comments'**
  String get accountDeleteGoesGames;

  /// Item of "what is deleted".
  ///
  /// In en, this message translates to:
  /// **'Your profile and your sign-in; your personal data is anonymised'**
  String get accountDeleteGoesProfile;

  /// Item of "what is deleted".
  ///
  /// In en, this message translates to:
  /// **'Everything the app has stored on this device, including drafts'**
  String get accountDeleteGoesDevice;

  /// Headline on the account-deletion screen.
  ///
  /// In en, this message translates to:
  /// **'What we have to keep'**
  String get accountDeleteWhatStaysTitle;

  /// Item of "what we have to keep".
  ///
  /// In en, this message translates to:
  /// **'Paid invoices, for as long as the law requires us to keep them'**
  String get accountDeleteStaysInvoices;

  /// Headline on the account-deletion screen.
  ///
  /// In en, this message translates to:
  /// **'Before you go on'**
  String get accountDeleteGoodToKnowTitle;

  /// Item of "before you go on".
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Nobody can restore a deleted account, not even our support.'**
  String get accountDeleteIrreversible;

  /// Item of "before you go on".
  ///
  /// In en, this message translates to:
  /// **'Accounts with an active membership, open invoices or linked child accounts cannot be deleted here. If that applies to you, we tell you what to do.'**
  String get accountDeleteMayBeBlocked;

  /// Instruction above the confirmation field. The word is always the English word DELETE, in capitals; do not translate it.
  ///
  /// In en, this message translates to:
  /// **'To confirm, type {word} into the field.'**
  String accountDeleteTypeInstruction(String word);

  /// Label of the confirmation field. The word is always DELETE.
  ///
  /// In en, this message translates to:
  /// **'Type {word}'**
  String accountDeleteFieldLabel(String word);

  /// The button that deletes the account. Enabled once the word was typed.
  ///
  /// In en, this message translates to:
  /// **'Delete my account for good'**
  String get accountDeleteConfirm;

  /// The delete button after a failed attempt.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get accountDeleteRetry;

  /// Screen-reader label of the progress indicator while the deletion request runs.
  ///
  /// In en, this message translates to:
  /// **'Deleting account'**
  String get accountDeleteInProgress;

  /// Error on the account-deletion screen.
  ///
  /// In en, this message translates to:
  /// **'The account could not be deleted. Nothing was changed. Please try again.'**
  String get accountDeleteFailed;

  /// Error on the account-deletion screen without a connection.
  ///
  /// In en, this message translates to:
  /// **'You are offline. The account can only be deleted with a connection. Nothing was changed.'**
  String get accountDeleteFailedOffline;

  /// Title when the server refuses the account deletion.
  ///
  /// In en, this message translates to:
  /// **'This account cannot be deleted here'**
  String get accountDeleteBlockedTitle;

  /// Why the deletion was refused: a child account.
  ///
  /// In en, this message translates to:
  /// **'This is a child account. It belongs to a parent\'s account, and only they can have it deleted. Ask them, or write to us.'**
  String get accountDeleteBlockedKid;

  /// Why the deletion was refused: the account has dependent child accounts.
  ///
  /// In en, this message translates to:
  /// **'Child accounts are linked to your account and would lose their access. Write to us and we sort that out with you first.'**
  String get accountDeleteBlockedDependents;

  /// Why the deletion was refused: an active membership. Keep the domain as it is.
  ///
  /// In en, this message translates to:
  /// **'You have an active membership. End it first on bognerchess.com or write to us; after that the account can be deleted.'**
  String get accountDeleteBlockedMembership;

  /// Why the deletion was refused: unpaid invoices.
  ///
  /// In en, this message translates to:
  /// **'There are open invoices on your account. Once they are settled, the account can be deleted. Write to us if you have questions.'**
  String get accountDeleteBlockedInvoices;

  /// Why the deletion was refused: a reason this version of the app does not know.
  ///
  /// In en, this message translates to:
  /// **'Something on your account has to be sorted out before it can be deleted. Write to us and we take care of it.'**
  String get accountDeleteBlockedOther;

  /// Reassurance under the reason for a refused deletion.
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted.'**
  String get accountDeleteBlockedNothingDeleted;

  /// Button that opens an e-mail to the support address.
  ///
  /// In en, this message translates to:
  /// **'Write to support'**
  String get accountDeleteContactSupport;

  /// Subject of the e-mail to support about a refused account deletion.
  ///
  /// In en, this message translates to:
  /// **'Delete my Bogner Chess account'**
  String get accountDeleteSupportSubject;

  /// Title of the final confirmation after an account deletion.
  ///
  /// In en, this message translates to:
  /// **'Your account has been deleted'**
  String get accountDeletedTitle;

  /// Message of the final confirmation after an account deletion.
  ///
  /// In en, this message translates to:
  /// **'Your games, analyses and personal data are being removed, and everything the app stored on this device is gone. Thank you for playing with us.'**
  String get accountDeletedMessage;

  /// Button of the final confirmation after an account deletion; leads to the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get accountDeletedDone;

  /// Headline of the sheet that explains notifications, shown after the first analysis request and before the iOS permission prompt.
  ///
  /// In en, this message translates to:
  /// **'Know when your analysis is ready'**
  String get pushExplainerTitle;

  /// Body of the notification explainer sheet. Says what notifications are used for and what they are not used for.
  ///
  /// In en, this message translates to:
  /// **'An analysis takes a few minutes. We\'ll let you know when your analysis is ready, so you don\'t have to wait here. No advertising, no reminders.'**
  String get pushExplainerBody;

  /// Primary button of the notification explainer sheet. Leads to the iOS permission prompt.
  ///
  /// In en, this message translates to:
  /// **'Notify me'**
  String get pushExplainerAllow;

  /// Secondary button of the notification explainer sheet. Closes it without showing the iOS permission prompt.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushExplainerNotNow;

  /// Hint in the settings when the user has denied notifications in iOS.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Bogner Chess. You can turn them on in the Settings app.'**
  String get pushSettingsDeniedHint;

  /// Button that opens the page of this app in the iOS Settings app.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get pushSettingsOpenSettings;

  /// Primary button at the end of the new-game flow: stores the game and requests the coach analysis.
  ///
  /// In en, this message translates to:
  /// **'Save & analyse'**
  String get newGameSaveAndAnalyse;

  /// Secondary button at the end of the new-game flow: stores the game without requesting an analysis.
  ///
  /// In en, this message translates to:
  /// **'Save only'**
  String get newGameSaveOnly;

  /// Confirmation after saving a game without analysis while online.
  ///
  /// In en, this message translates to:
  /// **'Game saved. It is being uploaded.'**
  String get newGameSavedUploading;

  /// Confirmation after 'Save & analyse' while online.
  ///
  /// In en, this message translates to:
  /// **'Game saved. It is being uploaded and analysed.'**
  String get newGameSavedAnalysing;

  /// Confirmation after saving a game while the device is offline.
  ///
  /// In en, this message translates to:
  /// **'Game saved. It will be uploaded as soon as you are online.'**
  String get newGameSavedOffline;

  /// Confirmation after 'Save & analyse' when the user did not give the AI consent.
  ///
  /// In en, this message translates to:
  /// **'Game saved without analysis. You can start the analysis from the game later.'**
  String get newGameSavedWithoutConsent;

  /// Message when the user tries to save a draft that was already handed to the upload queue.
  ///
  /// In en, this message translates to:
  /// **'This game has already been saved.'**
  String get newGameAlreadySaved;

  /// Message when storing the game on the device failed.
  ///
  /// In en, this message translates to:
  /// **'The game could not be saved. Please try again.'**
  String get newGameSaveFailed;

  /// Queue banner while games are being uploaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Uploading 1 game…} other{Uploading {count} games…}}'**
  String submitQueueUploading(int count);

  /// Queue banner: games that are saved on the device and not uploaded yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game waiting to upload} other{{count} games waiting to upload}}'**
  String submitQueueWaiting(int count);

  /// Queue banner while the device has no network.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game waiting to upload · offline} other{{count} games waiting to upload · offline}}'**
  String submitQueueWaitingOffline(int count);

  /// Queue banner after a failed upload attempt, while the queue waits before it tries again.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game waiting to upload · will retry automatically} other{{count} games waiting to upload · will retry automatically}}'**
  String submitQueueWaitingRetry(int count);

  /// Queue banner for games the queue has given up on.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game could not be uploaded} other{{count} games could not be uploaded}}'**
  String submitQueueFailed(int count);

  /// Button that makes the upload queue try again now.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get submitQueueRetry;

  /// Snack bar action that opens the list of waiting and failed uploads.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get submitQueueDetails;

  /// Title of the sheet that lists games waiting for upload.
  ///
  /// In en, this message translates to:
  /// **'Uploads'**
  String get submitQueueSheetTitle;

  /// Shown in the uploads sheet when nothing is waiting any more.
  ///
  /// In en, this message translates to:
  /// **'All games are uploaded.'**
  String get submitQueueSheetEmpty;

  /// Title of a waiting game whose players are not known.
  ///
  /// In en, this message translates to:
  /// **'Game without names'**
  String get submitQueueDraftUntitled;

  /// Title of a waiting game: the two players.
  ///
  /// In en, this message translates to:
  /// **'{white} – {black}'**
  String submitQueueDraftPlayers(String white, String black);

  /// Stands for a player whose name is not known in the title of a waiting game.
  ///
  /// In en, this message translates to:
  /// **'?'**
  String get submitQueueDraftUnknownPlayer;

  /// State of a game in the uploads sheet.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get submitQueueStateWaiting;

  /// State of a game in the uploads sheet.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get submitQueueStateUploading;

  /// State of a game in the uploads sheet after a failed attempt. {reason} is a full sentence.
  ///
  /// In en, this message translates to:
  /// **'Last attempt failed: {reason} Will retry automatically.'**
  String submitQueueStateRetrying(String reason);

  /// State of a game the queue has given up on. {reason} is a full sentence.
  ///
  /// In en, this message translates to:
  /// **'Not uploaded: {reason}'**
  String submitQueueStateFailed(String reason);

  /// Button that deletes a game that was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get submitQueueDelete;

  /// Title of the confirmation before deleting a game that was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'Delete this game?'**
  String get submitQueueDeleteTitle;

  /// Body of the confirmation before deleting a game that was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'It only exists on this device. Deleting it cannot be undone.'**
  String get submitQueueDeleteMessage;

  /// Dismisses the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get submitQueueCancel;

  /// Reason a game was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server.'**
  String get submitQueueErrorNetwork;

  /// Reason a game was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem.'**
  String get submitQueueErrorServer;

  /// Reason a game was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'Too many requests in a short time.'**
  String get submitQueueErrorRateLimited;

  /// Reason a game was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get submitQueueErrorUnauthenticated;

  /// Reason a game was not uploaded: the server rejected the notation.
  ///
  /// In en, this message translates to:
  /// **'The server could not read the moves.'**
  String get submitQueueErrorPgnInvalid;

  /// Reason a game was not uploaded, with the move the server stumbled over.
  ///
  /// In en, this message translates to:
  /// **'The server could not read the moves (move {moveNumber}: {san}).'**
  String submitQueueErrorPgnInvalidAt(int moveNumber, String san);

  /// Reason a game was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this game.'**
  String get submitQueueErrorRejected;

  /// Reason a game was not uploaded.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong in the app.'**
  String get submitQueueErrorInternal;

  /// Snack bar when a saved game reached the server (no analysis was requested).
  ///
  /// In en, this message translates to:
  /// **'Game uploaded.'**
  String get submitQueueUploaded;

  /// Snack bar when a saved game reached the server and its analysis was queued.
  ///
  /// In en, this message translates to:
  /// **'Game uploaded. The analysis has started.'**
  String get submitQueueUploadedAnalysing;

  /// Snack bar when the game was uploaded but the analysis could not be requested. {reason} is a full sentence.
  ///
  /// In en, this message translates to:
  /// **'Game saved. Analysis not started: {reason}'**
  String submitQueueUploadedHeld(String reason);

  /// Snack bar action that opens the uploaded game.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get submitQueueOpenGame;

  /// Reason an analysis was not started.
  ///
  /// In en, this message translates to:
  /// **'Your analysis limit is used up.'**
  String get submitQueueHoldLimitReached;

  /// Reason an analysis was not started.
  ///
  /// In en, this message translates to:
  /// **'Too many of your analyses are still waiting.'**
  String get submitQueueHoldQueueFull;

  /// Reason an analysis was not started.
  ///
  /// In en, this message translates to:
  /// **'Too many requests in a short time.'**
  String get submitQueueHoldRateLimited;

  /// Reason an analysis was not started.
  ///
  /// In en, this message translates to:
  /// **'Your e-mail address is not confirmed yet.'**
  String get submitQueueHoldEmailNotVerified;

  /// Reason an analysis was not started.
  ///
  /// In en, this message translates to:
  /// **'Your consent to the AI analysis is missing.'**
  String get submitQueueHoldAiConsentRequired;

  /// Reason an analysis was not started.
  ///
  /// In en, this message translates to:
  /// **'The request did not get through.'**
  String get submitQueueHoldRequestFailed;

  /// Hint in the search field of the game library.
  ///
  /// In en, this message translates to:
  /// **'Search player or event'**
  String get librarySearchHint;

  /// Tooltip of the button that empties the search field.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get librarySearchClear;

  /// Chip that opens the date-range filter of the library while no range is set.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get libraryFilterDates;

  /// Chip label while a date range is set.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String libraryFilterDatesRange(String from, String to);

  /// Tooltip of the chip's delete button.
  ///
  /// In en, this message translates to:
  /// **'Clear date filter'**
  String get libraryFilterDatesClear;

  /// Heading of the date-range picker.
  ///
  /// In en, this message translates to:
  /// **'Games played between'**
  String get libraryDatePickerHelp;

  /// Headline when search or date filter match nothing.
  ///
  /// In en, this message translates to:
  /// **'No games found'**
  String get libraryNoMatchesTitle;

  /// Explanation under libraryNoMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Try another name or a wider date range.'**
  String get libraryNoMatchesMessage;

  /// Button that removes search text and date range.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get libraryClearFilters;

  /// Banner above the library list when the server cannot be reached.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. These are the games saved on this device.'**
  String get libraryOfflineBanner;

  /// Message of the error state of an empty library without a connection.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline, and no games are saved on this device yet.'**
  String get libraryOfflineEmpty;

  /// Banner above the library list when the refresh failed for another reason than being offline.
  ///
  /// In en, this message translates to:
  /// **'The list could not be updated.'**
  String get libraryRefreshFailedBanner;

  /// Title of a library row: the two players.
  ///
  /// In en, this message translates to:
  /// **'{white} – {black}'**
  String libraryPlayersVs(String white, String black);

  /// Stands in for a missing name of the player with the white pieces.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get libraryWhite;

  /// Stands in for a missing name of the player with the black pieces.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get libraryBlack;

  /// Shown in a library row when the game has no date.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get libraryDateUnknown;

  /// Badge of a game that is still being entered on this device.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get libraryStatusDraft;

  /// Badge of a finished game that was not sent to the server yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting to upload'**
  String get libraryStatusWaiting;

  /// Badge of a game the app gave up sending.
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get libraryStatusUploadFailed;

  /// Badge of a game whose analysis job is queued or running.
  ///
  /// In en, this message translates to:
  /// **'Analysing…'**
  String get libraryStatusAnalysing;

  /// Read aloud for the icon on a game in the list whose key moments the AI coach has commented.
  ///
  /// In en, this message translates to:
  /// **'With coach comments'**
  String get libraryCoachComments;

  /// Badge of a game with a finished analysis.
  ///
  /// In en, this message translates to:
  /// **'Analysis ready'**
  String get libraryStatusReady;

  /// Badge of a game whose last analysis job failed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed'**
  String get libraryStatusFailed;

  /// Badge of a game without an analysis.
  ///
  /// In en, this message translates to:
  /// **'Not analysed'**
  String get libraryStatusNotAnalysed;

  /// Title of the confirmation before a game is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this game?'**
  String get libraryDeleteTitle;

  /// Body of the delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'The game and its analysis are removed from your account, on the website too. This cannot be undone.'**
  String get libraryDeleteMessage;

  /// Title of the confirmation before a draft is deleted.
  ///
  /// In en, this message translates to:
  /// **'Delete this draft?'**
  String get libraryDeleteDraftTitle;

  /// Body of the draft delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'The moves you entered will be lost.'**
  String get libraryDeleteDraftMessage;

  /// Destructive button of the delete confirmation; also the name of the VoiceOver action on a row.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get libraryDeleteConfirm;

  /// Button that closes the delete confirmation without deleting.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get libraryDeleteCancel;

  /// Snack bar after a game was deleted.
  ///
  /// In en, this message translates to:
  /// **'Game deleted'**
  String get libraryDeleted;

  /// Snack bar after a draft was deleted.
  ///
  /// In en, this message translates to:
  /// **'Draft deleted'**
  String get libraryDraftDeleted;

  /// Snack bar when deleting failed.
  ///
  /// In en, this message translates to:
  /// **'That could not be deleted. Try again.'**
  String get libraryDeleteFailed;

  /// Snack bar after a tap on a draft that waits for upload.
  ///
  /// In en, this message translates to:
  /// **'This game is sent as soon as you\'re online.'**
  String get libraryDraftWaitingInfo;

  /// Snack bar after a tap on a draft whose upload failed.
  ///
  /// In en, this message translates to:
  /// **'This game could not be uploaded.'**
  String get libraryDraftFailedInfo;

  /// Screen-reader label of the spinner at the end of the library list.
  ///
  /// In en, this message translates to:
  /// **'Loading more games'**
  String get libraryLoadingMore;

  /// Headline when the opened game does not exist on the server.
  ///
  /// In en, this message translates to:
  /// **'Game not found'**
  String get gameDetailNotFoundTitle;

  /// Explanation under gameDetailNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted on another device.'**
  String get gameDetailNotFoundMessage;

  /// Result of the game from the user's side, after the score.
  ///
  /// In en, this message translates to:
  /// **'You won'**
  String get gameDetailOutcomeWin;

  /// Result of the game from the user's side, after the score.
  ///
  /// In en, this message translates to:
  /// **'You lost'**
  String get gameDetailOutcomeLoss;

  /// Result of the game, after the score.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get gameDetailOutcomeDraw;

  /// Length of the game in full moves, on the game screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move} other{{count} moves}}'**
  String gameDetailMoves(int count);

  /// Heading above the board with the last position of the game.
  ///
  /// In en, this message translates to:
  /// **'Final position'**
  String get gameDetailFinalPosition;

  /// Tooltip of the delete button on the game screen.
  ///
  /// In en, this message translates to:
  /// **'Delete game'**
  String get gameDetailDelete;

  /// Primary button that requests the analysis of the game.
  ///
  /// In en, this message translates to:
  /// **'Analyse this game'**
  String get gameDetailAnalyse;

  /// Text above the analyse button.
  ///
  /// In en, this message translates to:
  /// **'The coach goes through your game and explains the key moments. It takes a few minutes.'**
  String get gameDetailAnalyseHint;

  /// Primary button that opens the review of an analysed game.
  ///
  /// In en, this message translates to:
  /// **'Open analysis'**
  String get gameDetailOpenAnalysis;

  /// Title of the card on the game screen once the analysis is done.
  ///
  /// In en, this message translates to:
  /// **'Your analysis is ready.'**
  String get gameDetailReadyMessage;

  /// Title of the progress card while the analysis job is queued.
  ///
  /// In en, this message translates to:
  /// **'Waiting in the queue'**
  String get gameDetailQueuedTitle;

  /// Progress text for a queued job with nothing ahead of it.
  ///
  /// In en, this message translates to:
  /// **'Your game is next.'**
  String get gameDetailQueuedNext;

  /// Progress text for a queued job: how many of the user's jobs come first.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game is ahead of yours.} other{{count} games are ahead of yours.}}'**
  String gameDetailQueuedPosition(int count);

  /// Title of the progress card while the analysis job runs.
  ///
  /// In en, this message translates to:
  /// **'Analysing your game'**
  String get gameDetailRunningTitle;

  /// Progress text for the engine stage of the analysis.
  ///
  /// In en, this message translates to:
  /// **'The engine is checking every move.'**
  String get gameDetailStageEngine;

  /// Progress text for the coach stage of the analysis.
  ///
  /// In en, this message translates to:
  /// **'The coach is writing the comments.'**
  String get gameDetailStageCoach;

  /// Progress text when the stage is not known.
  ///
  /// In en, this message translates to:
  /// **'This takes a few minutes.'**
  String get gameDetailStageOther;

  /// Reassurance at the bottom of the progress card.
  ///
  /// In en, this message translates to:
  /// **'You can leave the app. We\'ll notify you when the analysis is ready.'**
  String get gameDetailLeaveHint;

  /// Title of the card on the game screen after a failed job.
  ///
  /// In en, this message translates to:
  /// **'The analysis failed'**
  String get gameDetailFailedTitle;

  /// Body of the failed card. A failed job is refunded.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. This attempt does not count towards your limit.'**
  String get gameDetailFailedMessage;

  /// Button that closes an information sheet on the game screen.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get gameDetailSheetClose;

  /// Title of the sheet shown when the daily analysis limit is used up.
  ///
  /// In en, this message translates to:
  /// **'Daily limit reached'**
  String get gameDetailLimitTitleDay;

  /// Title of the sheet shown when the monthly analysis limit is used up.
  ///
  /// In en, this message translates to:
  /// **'Monthly limit reached'**
  String get gameDetailLimitTitleMonth;

  /// Title of the limit sheet when the kind of limit is not known.
  ///
  /// In en, this message translates to:
  /// **'Analysis limit reached'**
  String get gameDetailLimitTitleOther;

  /// First paragraph of the daily limit sheet.
  ///
  /// In en, this message translates to:
  /// **'{limit, plural, =1{You can have 1 game analysed per day, and you\'ve used it today.} other{You can have {limit} games analysed per day, and you\'ve used them all today.}}'**
  String gameDetailLimitBodyDay(int limit);

  /// First paragraph of the monthly limit sheet.
  ///
  /// In en, this message translates to:
  /// **'{limit, plural, =1{You can have 1 game analysed per month, and you\'ve used it this month.} other{You can have {limit} games analysed per month, and you\'ve used them all this month.}}'**
  String gameDetailLimitBodyMonth(int limit);

  /// First paragraph of the limit sheet when the kind of limit is not known.
  ///
  /// In en, this message translates to:
  /// **'{limit, plural, =1{You have used your 1 analysis.} other{You have used all {limit} analyses.}}'**
  String gameDetailLimitBodyOther(int limit);

  /// Second paragraph of the limit sheet. 'when' is a local time, or a date and a time.
  ///
  /// In en, this message translates to:
  /// **'You can request analyses again from {when}.'**
  String gameDetailLimitReset(String when);

  /// Third paragraph of the limit sheet.
  ///
  /// In en, this message translates to:
  /// **'Your game is saved. You can have it analysed later.'**
  String get gameDetailLimitSaved;

  /// Footer of the limit sheet.
  ///
  /// In en, this message translates to:
  /// **'Entering, importing and reviewing games is never limited.'**
  String get gameDetailLimitFree;

  /// Title of the sheet shown when the user has too many jobs waiting.
  ///
  /// In en, this message translates to:
  /// **'Too many analyses at once'**
  String get gameDetailQueueFullTitle;

  /// Body of the queue-full sheet.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, =1{Only 1 of your games can be analysed at a time. Wait until it is finished, then try again.} other{Only {max} of your games can be analysed at a time. Wait until one is finished, then try again.}}'**
  String gameDetailQueueFullBody(int max);

  /// Snack bar when the server rate-limits the analysis request.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Too many requests. Try again in 1 second.} other{Too many requests. Try again in {seconds} seconds.}}'**
  String gameDetailRateLimited(int seconds);

  /// Title of the sheet shown when analyses need a verified e-mail address.
  ///
  /// In en, this message translates to:
  /// **'Confirm your e-mail address'**
  String get gameDetailEmailTitle;

  /// Body of the e-mail verification sheet.
  ///
  /// In en, this message translates to:
  /// **'To have games analysed, open the link in the e-mail we sent you when you registered. Then come back and tap the button below.'**
  String get gameDetailEmailBody;

  /// Button of the e-mail verification sheet: checks again and requests the analysis.
  ///
  /// In en, this message translates to:
  /// **'I\'ve confirmed it'**
  String get gameDetailEmailAction;

  /// Shown in the e-mail verification sheet when the check still fails.
  ///
  /// In en, this message translates to:
  /// **'Your address is not confirmed yet.'**
  String get gameDetailEmailStill;

  /// Snack bar after the user closed the AI consent screen without agreeing.
  ///
  /// In en, this message translates to:
  /// **'The analysis needs your consent to AI processing.'**
  String get gameDetailConsentNeeded;

  /// Snack bar when the analysis request failed.
  ///
  /// In en, this message translates to:
  /// **'The analysis could not be requested. Try again.'**
  String get gameDetailRequestFailed;

  /// Snack bar when the analysis request failed without a connection.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Connect to the internet and try again.'**
  String get gameDetailRequestOffline;

  /// Heading of the usage block (settings).
  ///
  /// In en, this message translates to:
  /// **'Analyses'**
  String get usageTitle;

  /// Usage line: what is left of the daily limit and the local time of the reset.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} analyses left today · resets at {time}'**
  String usageDailyLeft(int remaining, int limit, String time);

  /// Usage line when the daily limit is used up.
  ///
  /// In en, this message translates to:
  /// **'No analyses left today · resets at {time}'**
  String usageDailyNone(String time);

  /// Usage line: what is left of the monthly limit and the date of the reset.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {limit} analyses left this month · resets on {date}'**
  String usageMonthlyLeft(int remaining, int limit, String date);

  /// Usage line when the monthly limit is used up.
  ///
  /// In en, this message translates to:
  /// **'No analyses left this month · resets on {date}'**
  String usageMonthlyNone(String date);

  /// Usage block for an account without limits.
  ///
  /// In en, this message translates to:
  /// **'Unlimited analyses'**
  String get usageUnlimited;

  /// Usage block when the quota could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'The numbers are not available right now.'**
  String get usageUnavailable;

  /// Snack bar shown anywhere in the app when an analysis job finished.
  ///
  /// In en, this message translates to:
  /// **'Your analysis is ready.'**
  String get analysisNoticeReady;

  /// Snack bar shown anywhere in the app when an analysis job finished and the opponent is known.
  ///
  /// In en, this message translates to:
  /// **'Your game against {name} has been analysed.'**
  String analysisNoticeReadyOpponent(String name);

  /// Action of the analysis-ready snack bar: opens the review.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get analysisNoticeOpen;

  /// Snack bar shown anywhere in the app when an analysis job failed.
  ///
  /// In en, this message translates to:
  /// **'An analysis failed. It doesn\'t count towards your limit.'**
  String get analysisNoticeFailed;

  /// Action of the analysis-failed snack bar: opens the game.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get analysisNoticeView;

  /// Hint on the game screen before any stage has run; the free engine stages.
  ///
  /// In en, this message translates to:
  /// **'The engine goes through every move and marks the positions worth a closer look. It takes a few minutes and is free.'**
  String get gameDetailStagedHint;

  /// Accessibility label of the four-row list of pipeline stages.
  ///
  /// In en, this message translates to:
  /// **'Analysis steps'**
  String get gameDetailStageStripLabel;

  /// Name of the base evaluation stage in the stage strip.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get gameDetailStageNameEngine;

  /// Name of the base classification stage in the stage strip.
  ///
  /// In en, this message translates to:
  /// **'Key positions'**
  String get gameDetailStageNameKeyPositions;

  /// Name of the deep evaluation stage in the stage strip.
  ///
  /// In en, this message translates to:
  /// **'Deep analysis'**
  String get gameDetailStageNameDeep;

  /// Name of the coaching stage in the stage strip.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get gameDetailStageNameCoach;

  /// State of a stage that has not run yet.
  ///
  /// In en, this message translates to:
  /// **'Not started'**
  String get gameDetailStageStateNotRun;

  /// State of a stage that is queued.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get gameDetailStageStateWaiting;

  /// State of a stage that is running and reports no progress.
  ///
  /// In en, this message translates to:
  /// **'Running…'**
  String get gameDetailStageStateRunning;

  /// Progress of a running stage.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String gameDetailStageStateProgress(int done, int total);

  /// State of a stage whose result is stored.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get gameDetailStageStateReady;

  /// State of a stage whose last attempt failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get gameDetailStageStateFailed;

  /// State of a stage computed for moves that have since changed.
  ///
  /// In en, this message translates to:
  /// **'Out of date'**
  String get gameDetailStageStateStale;

  /// One row of the stage strip, read as one label.
  ///
  /// In en, this message translates to:
  /// **'{stage}: {state}'**
  String gameDetailStageRowSemantics(String stage, String state);

  /// Button on the game screen: ask the AI coach about a game the engine has analysed.
  ///
  /// In en, this message translates to:
  /// **'Get coach comments'**
  String get gameDetailAskCoach;

  /// Explains what the coach button costs, above the usage line.
  ///
  /// In en, this message translates to:
  /// **'The coach writes about your key moments. This is the only step that counts against your quota.'**
  String get gameDetailAskCoachHint;

  /// Title of the card when one stage of the pipeline failed.
  ///
  /// In en, this message translates to:
  /// **'This step failed'**
  String get gameDetailStepFailedTitle;

  /// Button that runs the failed stage again.
  ///
  /// In en, this message translates to:
  /// **'Try this step again'**
  String get gameDetailRetryStage;

  /// Failure text for stage_input_missing.
  ///
  /// In en, this message translates to:
  /// **'An earlier step has to run again.'**
  String get gameDetailFailureInputMissing;

  /// Failure text for invalid_pgn.
  ///
  /// In en, this message translates to:
  /// **'We could not read the moves of this game.'**
  String get gameDetailFailureInvalidPgn;

  /// Failure text for expired, chess_ai_job_lost, worker_lost and timeout.
  ///
  /// In en, this message translates to:
  /// **'It took too long. Try again.'**
  String get gameDetailFailureTimeout;

  /// Failure text for too_many_attempts.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get gameDetailFailureTooManyAttempts;

  /// Title of the card when the analysis was made for earlier moves.
  ///
  /// In en, this message translates to:
  /// **'Your moves changed'**
  String get gameDetailStaleTitle;

  /// Body of the stale card.
  ///
  /// In en, this message translates to:
  /// **'The analysis was made for the earlier moves.'**
  String get gameDetailStaleMessage;

  /// Button that starts the pipeline again after the moves changed.
  ///
  /// In en, this message translates to:
  /// **'Analyse again'**
  String get gameDetailReanalyse;

  /// Snack bar when the deep evaluation stage has finished.
  ///
  /// In en, this message translates to:
  /// **'The engine analysis of your game is ready.'**
  String get analysisNoticeEngineReady;

  /// Snack bar when the deep evaluation stage of a named opponent's game has finished.
  ///
  /// In en, this message translates to:
  /// **'Your game against {name} has been analysed by the engine.'**
  String analysisNoticeEngineReadyOpponent(String name);

  /// Snack bar when an engine stage failed; the card offers the retry.
  ///
  /// In en, this message translates to:
  /// **'A step of the analysis failed.'**
  String get analysisNoticeStageFailed;

  /// Snack bar when the pipeline was computed for moves that have since changed.
  ///
  /// In en, this message translates to:
  /// **'Your moves changed, so the analysis stopped.'**
  String get analysisNoticeStale;

  /// Review banner while the first engine stage is still running.
  ///
  /// In en, this message translates to:
  /// **'The analysis is running…'**
  String get reviewStageRunning;

  /// Review banner while the classification stage runs.
  ///
  /// In en, this message translates to:
  /// **'Engine analysis ready. Looking for key positions…'**
  String get reviewStageLookingForKeyPositions;

  /// Review banner while the deep evaluation runs.
  ///
  /// In en, this message translates to:
  /// **'Key positions marked. Deep analysis running…'**
  String get reviewStageDeepRunning;

  /// Review banner when the engine is done and the coach has not been asked.
  ///
  /// In en, this message translates to:
  /// **'Deep analysis ready.'**
  String get reviewStageDeepReady;

  /// Review banner while the coaching stage runs.
  ///
  /// In en, this message translates to:
  /// **'Your coach is writing…'**
  String get reviewStageCoachWriting;

  /// Review banner when a stage of the pipeline failed.
  ///
  /// In en, this message translates to:
  /// **'This step failed.'**
  String get reviewStageFailed;

  /// Review banner when the analysis was made for earlier moves.
  ///
  /// In en, this message translates to:
  /// **'Your moves changed since this analysis.'**
  String get reviewStageStale;

  /// Action of the review banner and of the coach tab: starts the metered coaching stage.
  ///
  /// In en, this message translates to:
  /// **'Ask the coach'**
  String get reviewAskCoach;

  /// Action of the review banner when a stage failed.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get reviewStageRetry;

  /// Summary tab of an engine-only analysis, where there are no lessons yet.
  ///
  /// In en, this message translates to:
  /// **'The coach has not written yet.'**
  String get reviewSummaryNoCoach;

  /// Library badge: the engine stages are stored, the coach has not written.
  ///
  /// In en, this message translates to:
  /// **'Engine analysis'**
  String get libraryStatusEngineReady;

  /// Button on a finished analysis that writes the coach document again. Only accounts without a limit see it.
  ///
  /// In en, this message translates to:
  /// **'Run the coach again'**
  String get gameDetailRerunCoach;

  /// Hint under the Analyse button on a game that was never analysed. The numbers come from UsageSummary below it.
  ///
  /// In en, this message translates to:
  /// **'The analysis takes a few minutes and is free. The coach\'s comments are limited.'**
  String get gameDetailAnalyseIntro;

  /// What the app says while the first part of the analysis runs. Deliberately says nothing about engines or steps.
  ///
  /// In en, this message translates to:
  /// **'Reading your game…'**
  String get gameDetailPhaseReading;

  /// What the app says while the deeper part of the analysis runs.
  ///
  /// In en, this message translates to:
  /// **'Looking at the critical moments…'**
  String get gameDetailPhaseCritical;

  /// What the app says while the coach writes the comments.
  ///
  /// In en, this message translates to:
  /// **'Your coach is writing…'**
  String get gameDetailPhaseCoach;

  /// Button on a failed analysis. Analysing again resumes where it stopped.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gameDetailTryAgain;

  /// Quiet line on a finished analysis without coach comments. {reason} is one of the gameDetailReason* sentences.
  ///
  /// In en, this message translates to:
  /// **'The coach was not asked: {reason}'**
  String gameDetailNoCoach(String reason);

  /// Why the coach was not asked: the quota.
  ///
  /// In en, this message translates to:
  /// **'your limit for coach comments is used up.'**
  String get gameDetailReasonLimit;

  /// Why the coach was not asked: the queue cap.
  ///
  /// In en, this message translates to:
  /// **'too many of your games are being analysed at once.'**
  String get gameDetailReasonQueue;

  /// Why the coach was not asked: the fair-use limit.
  ///
  /// In en, this message translates to:
  /// **'you asked for a lot in a short time.'**
  String get gameDetailReasonRateLimited;

  /// Why the coach was not asked: the address is unconfirmed.
  ///
  /// In en, this message translates to:
  /// **'your e-mail address is not confirmed yet.'**
  String get gameDetailReasonEmail;

  /// Why the coach was not asked: the AI consent is missing.
  ///
  /// In en, this message translates to:
  /// **'you have not agreed to AI processing yet.'**
  String get gameDetailReasonConsent;

  /// Why the coach was not asked, for a reason this version of the app does not know.
  ///
  /// In en, this message translates to:
  /// **'the coach is not available right now.'**
  String get gameDetailReasonOther;

  /// Said together with the reason the coach was not asked, so that nobody thinks the analysis was refused.
  ///
  /// In en, this message translates to:
  /// **'Your analysis is running. Only the coach\'s comments are missing.'**
  String get gameDetailAnalysisRunsAnyway;

  /// Notice on another screen when the coach's text has arrived.
  ///
  /// In en, this message translates to:
  /// **'Your coach has written about your game.'**
  String get analysisNoticeCoachReady;

  /// Notice on another screen when the coach's text has arrived; {name} is the opponent.
  ///
  /// In en, this message translates to:
  /// **'Your coach has written about your game against {name}.'**
  String analysisNoticeCoachReadyOpponent(String name);

  /// Review banner when the analysis stopped. Says nothing about which step.
  ///
  /// In en, this message translates to:
  /// **'The analysis failed.'**
  String get reviewAnalysisFailed;

  /// Title of the Chess.com screen and of its entry on the games page.
  ///
  /// In en, this message translates to:
  /// **'Chess.com'**
  String get chessComTitle;

  /// Heading when no Chess.com account is connected.
  ///
  /// In en, this message translates to:
  /// **'Connect your {site} account'**
  String chessComConnectTitle(String site);

  /// Explains what connecting does.
  ///
  /// In en, this message translates to:
  /// **'Enter your {site} username. Your games there are public, so no password is needed. The server fetches them and analyses your newest games.'**
  String chessComConnectHint(String site);

  /// Label of the username field.
  ///
  /// In en, this message translates to:
  /// **'{site} username'**
  String chessComUsernameLabel(String site);

  /// Button that checks the username and connects it.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get chessComConnect;

  /// Error under the username field.
  ///
  /// In en, this message translates to:
  /// **'There is no {site} player with this name.'**
  String chessComNotFound(String site);

  /// Error when Chess.com does not answer.
  ///
  /// In en, this message translates to:
  /// **'{site} cannot be reached right now. Try again.'**
  String chessComUnavailable(String site);

  /// Menu item that removes the connected account from this device.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get chessComDisconnect;

  /// Header above the game list; {username} is the Chess.com name.
  ///
  /// In en, this message translates to:
  /// **'Connected as {username}'**
  String chessComConnectedAs(String username);

  /// Shown when the account has no standard chess games.
  ///
  /// In en, this message translates to:
  /// **'No games on this account yet.'**
  String get chessComNoGames;

  /// Button at the end of the list that loads the previous month.
  ///
  /// In en, this message translates to:
  /// **'Load older games'**
  String get chessComLoadOlder;

  /// Result of a game for the user.
  ///
  /// In en, this message translates to:
  /// **'{outcome, select, win{Won} loss{Lost} other{Draw}}'**
  String chessComOutcome(String outcome);

  /// Chess.com's speed category of a game.
  ///
  /// In en, this message translates to:
  /// **'{timeClass, select, bullet{Bullet} blitz{Blitz} rapid{Rapid} classical{Classical} daily{Daily} other{Game}}'**
  String chessComTimeClass(String timeClass);

  /// Opponent in a game row; {name} is their Chess.com name, with rating.
  ///
  /// In en, this message translates to:
  /// **'vs {name}'**
  String chessComOpponent(String name);

  /// Title of the confirmation before a Chess.com game is analysed.
  ///
  /// In en, this message translates to:
  /// **'Analyse this game?'**
  String get chessComAnalyseTitle;

  /// Body of the confirmation; {name} is the opponent.
  ///
  /// In en, this message translates to:
  /// **'Your game against {name} is added to your games and the coach analyses it.'**
  String chessComAnalyseBody(String name);

  /// Confirms the analysis of a Chess.com game.
  ///
  /// In en, this message translates to:
  /// **'Analyse'**
  String get chessComAnalyse;

  /// Marker on a game that was already sent for analysis from this device.
  ///
  /// In en, this message translates to:
  /// **'In your games'**
  String get chessComImported;

  /// Snackbar when the PGN of a Chess.com game cannot be replayed.
  ///
  /// In en, this message translates to:
  /// **'This game could not be read.'**
  String get chessComUnreadable;

  /// Button on a move without a coach comment: asks the coach the standard question about the move.
  ///
  /// In en, this message translates to:
  /// **'Explain this move'**
  String get reviewExplainMove;

  /// The question the explain button sends to the coach; shown in the chat as the student's question.
  ///
  /// In en, this message translates to:
  /// **'Explain this move: was it good or bad, why, and what would have been better?'**
  String get coachChatExplainQuestion;

  /// Button under the coach comment that opens the chat about this move.
  ///
  /// In en, this message translates to:
  /// **'Ask about this move'**
  String get coachChatAsk;

  /// Title of the chat sheet; move is the move in SAN, e.g. 12. Nf3.
  ///
  /// In en, this message translates to:
  /// **'Ask about move {move}'**
  String coachChatTitle(String move);

  /// Shown in an empty chat.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about this move: why it was good or bad, what else was possible, or what the plan is.'**
  String get coachChatEmpty;

  /// Placeholder of the question field.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get coachChatHint;

  /// Tooltip of the send button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get coachChatSend;

  /// Shown while the answer is being written.
  ///
  /// In en, this message translates to:
  /// **'The coach is thinking…'**
  String get coachChatThinking;

  /// Error when the thread cannot be fetched.
  ///
  /// In en, this message translates to:
  /// **'The chat could not be loaded.'**
  String get coachChatLoadFailed;

  /// Error when asking failed.
  ///
  /// In en, this message translates to:
  /// **'The question could not be sent. Try again.'**
  String get coachChatSendFailed;

  /// Error when the chat rate limit is reached.
  ///
  /// In en, this message translates to:
  /// **'You have asked a lot of questions. Try again later.'**
  String get coachChatRateLimited;

  /// Error when AI consent is missing.
  ///
  /// In en, this message translates to:
  /// **'The AI coach needs your consent. Request an analysis once to give it.'**
  String get coachChatNeedsConsent;

  /// Error when the email is not verified.
  ///
  /// In en, this message translates to:
  /// **'Please verify your email address to use the AI coach.'**
  String get coachChatNeedsEmail;

  /// Button that leaves a position shown from the chat.
  ///
  /// In en, this message translates to:
  /// **'Back to the game'**
  String get coachChatBackToGame;

  /// Menu item that removes the Chess.com account on screen and its stored games.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String chessComRemoveAccount(String name);

  /// Subtitle of a month in the Chess.com list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game} other{{count} games}}'**
  String chessComMonthGames(int count);

  /// Subtitle of a month whose games have not been loaded.
  ///
  /// In en, this message translates to:
  /// **'Not on this device yet'**
  String get chessComMonthNotLoaded;

  /// Button that loads one month of Chess.com games and keeps it on the device.
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get chessComLoadMonth;

  /// Shown under a loaded month without games.
  ///
  /// In en, this message translates to:
  /// **'No games this month that can be analysed.'**
  String get chessComMonthEmpty;

  /// Number of games under a month header in the games list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game} other{{count} games}}'**
  String libraryMonthCount(int count);

  /// Header of the games list section for games without a date.
  ///
  /// In en, this message translates to:
  /// **'Games without a date'**
  String get libraryMonthUndated;

  /// Snackbar when a Chess.com game cannot be stored on the server.
  ///
  /// In en, this message translates to:
  /// **'The game could not be opened. Check your connection and try again.'**
  String get chessComOpenFailed;

  /// Title of the card with tokens and cost of the coach for a game.
  ///
  /// In en, this message translates to:
  /// **'Coach usage'**
  String get coachUsageTitle;

  /// Label of the analysis row on the usage card.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get coachUsageAnalysis;

  /// Label of the chat row on the usage card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Chat (1 answer)} other{Chat ({count} answers)}}'**
  String coachUsageChat(int count);

  /// Tokens in, tokens out and estimated cost of one part of the coach's work.
  ///
  /// In en, this message translates to:
  /// **'{tokensIn} in · {tokensOut} out · {cost}'**
  String coachUsageLine(String tokensIn, String tokensOut, String cost);

  /// Sum of the estimated costs on the usage card.
  ///
  /// In en, this message translates to:
  /// **'Total ≈ {cost}'**
  String coachUsageTotal(String cost);

  /// Shown instead of a cost when the model has no known price.
  ///
  /// In en, this message translates to:
  /// **'price unknown'**
  String get coachUsageCostUnknown;

  /// The language model that did the work.
  ///
  /// In en, this message translates to:
  /// **'Model: {model}'**
  String coachUsageModel(String model);

  /// Caption under the two win chances beside the board, White's first.
  ///
  /// In en, this message translates to:
  /// **'winning chances White : Black'**
  String get engineFactChances;

  /// Caption under the engine's best move beside the board.
  ///
  /// In en, this message translates to:
  /// **'best move'**
  String get engineFactBest;

  /// Caption under the best move when it is the move that was played.
  ///
  /// In en, this message translates to:
  /// **'best move, played'**
  String get engineFactPlayedBest;

  /// Caption under another good move the engine suggests.
  ///
  /// In en, this message translates to:
  /// **'alternative'**
  String get engineFactAlternative;

  /// Caption under the share of players of the mover's rating who find the best move.
  ///
  /// In en, this message translates to:
  /// **'of players at this level find the best move'**
  String get engineFactFound;

  /// Label of the first tab: the dashboard of the player's recurring mistakes.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// Line under the dashboard title: analysed games and mistakes or blunders in them.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{1 game analysed} other{{games} games analysed}} · {mistakes, plural, =1{1 mistake} other{{mistakes} mistakes}}'**
  String insightsSummary(int games, int mistakes);

  /// Hint while few games are analysed.
  ///
  /// In en, this message translates to:
  /// **'A first impression: patterns become reliable after about {count} analysed games.'**
  String insightsFewGames(int count);

  /// Empty state title of the mistakes dashboard.
  ///
  /// In en, this message translates to:
  /// **'No patterns yet'**
  String get insightsEmptyTitle;

  /// Empty state message of the mistakes dashboard.
  ///
  /// In en, this message translates to:
  /// **'Analyse a few of your games. Every analysis adds its mistakes here, sorted by what keeps costing you points.'**
  String get insightsEmptyMessage;

  /// Button of the empty mistakes dashboard: opens the games tab.
  ///
  /// In en, this message translates to:
  /// **'Go to my games'**
  String get insightsEmptyAction;

  /// How often a kind of mistake happened, and in how many games.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{once} other{{count} times}} in {games, plural, =1{1 game} other{{games} games}}'**
  String insightsPatternCount(int count, int games);

  /// How many of these mistakes most players of the same rating would not make.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of them most players at your level avoid.} other{{count} of them most players at your level avoid.}}'**
  String insightsPeersFound(int count);

  /// After a mistake in the dashboard: the better move, in chess notation.
  ///
  /// In en, this message translates to:
  /// **'better {san}'**
  String insightsBetter(String san);

  /// After a mistake in the dashboard: the opponent's name.
  ///
  /// In en, this message translates to:
  /// **'vs {name}'**
  String insightsVersus(String name);

  /// Name of a kind of mistake on the dashboard: Ignored a threat.
  ///
  /// In en, this message translates to:
  /// **'Ignored a threat'**
  String get mistakeIgnoredThreat;

  /// Tip under the 'Ignored a threat' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Your opponent already threatened something and your move did not deal with it. After every opponent move ask: what does this move want? Then check that your reply answers it.'**
  String get mistakeIgnoredThreatTip;

  /// Name of a kind of mistake on the dashboard: Left a piece hanging.
  ///
  /// In en, this message translates to:
  /// **'Left a piece hanging'**
  String get mistakeHungPiece;

  /// Tip under the 'Left a piece hanging' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Your move left something your opponent could simply take. Before you let go of a piece, check every piece you own: is it attacked, and is it defended enough?'**
  String get mistakeHungPieceTip;

  /// Name of a kind of mistake on the dashboard: Allowed a tactic.
  ///
  /// In en, this message translates to:
  /// **'Allowed a tactic'**
  String get mistakeAllowedTactic;

  /// Tip under the 'Allowed a tactic' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Your move allowed a fork, pin, skewer or mating idea. Look at your opponent\'s checks, captures and threats after your move before you play it.'**
  String get mistakeAllowedTacticTip;

  /// Name of a kind of mistake on the dashboard: Losing exchange.
  ///
  /// In en, this message translates to:
  /// **'Losing exchange'**
  String get mistakeBadTrade;

  /// Tip under the 'Losing exchange' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'You started an exchange that loses material. Count attackers and defenders on the square, and the value of each piece, before you capture.'**
  String get mistakeBadTradeTip;

  /// Name of a kind of mistake on the dashboard: Let an opponent's mistake pass.
  ///
  /// In en, this message translates to:
  /// **'Let an opponent\'s mistake pass'**
  String get mistakeMissedPunishment;

  /// Tip under the 'Let an opponent's mistake pass' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Your opponent had just made a mistake and you did not take advantage. After each opponent move, look for what has become free or loose.'**
  String get mistakeMissedPunishmentTip;

  /// Name of a kind of mistake on the dashboard: Missed a tactic.
  ///
  /// In en, this message translates to:
  /// **'Missed a tactic'**
  String get mistakeMissedTactic;

  /// Tip under the 'Missed a tactic' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'There was a tactic or a material win for you. Start each move by checking your checks, captures and threats, the forcing moves first.'**
  String get mistakeMissedTacticTip;

  /// Name of a kind of mistake on the dashboard: King safety.
  ///
  /// In en, this message translates to:
  /// **'King safety'**
  String get mistakeKingSafety;

  /// Tip under the 'King safety' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'The move weakened your king: pawns in front of it pushed, or castling given up. Keep the pawn shield intact unless you have a concrete reason.'**
  String get mistakeKingSafetyTip;

  /// Name of a kind of mistake on the dashboard: Deeper tactic.
  ///
  /// In en, this message translates to:
  /// **'Deeper tactic'**
  String get mistakeDeeperTactic;

  /// Tip under the 'Deeper tactic' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'A blunder whose punishment takes a few moves to see. Open the move and play through the engine line to find the idea.'**
  String get mistakeDeeperTacticTip;

  /// Name of a kind of mistake on the dashboard: Opening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get mistakeOpening;

  /// Tip under the 'Opening' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Mistakes in the first moves. Develop knights and bishops, castle early, and avoid moving the same piece twice or bringing the queen out early.'**
  String get mistakeOpeningTip;

  /// Name of a kind of mistake on the dashboard: Plan and position.
  ///
  /// In en, this message translates to:
  /// **'Plan and position'**
  String get mistakePositional;

  /// Tip under the 'Plan and position' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'No single tactic, but the position got worse. Ask which piece is your worst and improve it, and which pawn moves you can never take back.'**
  String get mistakePositionalTip;

  /// Name of a kind of mistake on the dashboard: Endgame technique.
  ///
  /// In en, this message translates to:
  /// **'Endgame technique'**
  String get mistakeEndgame;

  /// Tip under the 'Endgame technique' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Mistakes once most pieces are off. Activate your king, push passed pawns, and put rooks behind passed pawns.'**
  String get mistakeEndgameTip;

  /// Name of a kind of mistake on the dashboard: Other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get mistakeOther;

  /// Tip under the 'Other' kind of mistake on the dashboard.
  ///
  /// In en, this message translates to:
  /// **'Open the moves to see what went wrong.'**
  String get mistakeOtherTip;

  /// Label of a circumstance of mistakes on the dashboard: Threw away a win.
  ///
  /// In en, this message translates to:
  /// **'Threw away a win'**
  String get mistakeThrewWin;

  /// Explanation of the 'Threw away a win' circumstance, shown on tap.
  ///
  /// In en, this message translates to:
  /// **'Mistakes made while you were clearly better.'**
  String get mistakeThrewWinHint;

  /// Label of a circumstance of mistakes on the dashboard: After a mistake.
  ///
  /// In en, this message translates to:
  /// **'After a mistake'**
  String get mistakeTilt;

  /// Explanation of the 'After a mistake' circumstance, shown on tap.
  ///
  /// In en, this message translates to:
  /// **'Mistakes within three moves of another one.'**
  String get mistakeTiltHint;

  /// Label of a circumstance of mistakes on the dashboard: Time trouble.
  ///
  /// In en, this message translates to:
  /// **'Time trouble'**
  String get mistakeTimeTrouble;

  /// Explanation of the 'Time trouble' circumstance, shown on tap.
  ///
  /// In en, this message translates to:
  /// **'Mistakes with little time left on the clock.'**
  String get mistakeTimeTroubleHint;

  /// Label of a circumstance of mistakes on the dashboard: Played too fast.
  ///
  /// In en, this message translates to:
  /// **'Played too fast'**
  String get mistakeRushed;

  /// Explanation of the 'Played too fast' circumstance, shown on tap.
  ///
  /// In en, this message translates to:
  /// **'Mistakes played in seconds while there was time to think.'**
  String get mistakeRushedHint;

  /// Fourth tab: material to learn from.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// Panel of the Learn tab, and its screen title: the recurring mistakes with their moves.
  ///
  /// In en, this message translates to:
  /// **'Mistake analysis'**
  String get learnMistakesTitle;

  /// Line under the mistakes panel in the Learn tab.
  ///
  /// In en, this message translates to:
  /// **'What keeps going wrong, with the moves and how to avoid it'**
  String get learnMistakesSubtitle;

  /// Small capitals over the headline number of the overview: games without a mistake.
  ///
  /// In en, this message translates to:
  /// **'Clean games'**
  String get overviewCleanEyebrow;

  /// Next to the number of clean games.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{of 1 analysed game without a mistake} other{of {games} analysed games without a mistake}}'**
  String overviewCleanOf(int games);

  /// Under the progress bar to the next clean-game milestone.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{1 more clean game to reach {goal}} other{{left} more clean games to reach {goal}}}'**
  String overviewNextMilestone(int left, int goal);

  /// Instead of the next milestone once the last one is reached.
  ///
  /// In en, this message translates to:
  /// **'Every milestone reached.'**
  String get overviewAllMilestones;

  /// Tile of the overview: games in a row with at most one mistake.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get overviewStreak;

  /// Under the streak number.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{game in a row with at most one mistake} other{games in a row with at most one mistake}}'**
  String overviewStreakHint(int count);

  /// The longest streak so far.
  ///
  /// In en, this message translates to:
  /// **'Best: {count}'**
  String overviewBestStreak(int count);

  /// Tile of the overview: average mistakes per game recently.
  ///
  /// In en, this message translates to:
  /// **'Mistakes per game'**
  String get overviewTrend;

  /// Under the average: which games it covers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{last game} other{last {count} games}}'**
  String overviewTrendLast(int count);

  /// The average of the games before, to compare.
  ///
  /// In en, this message translates to:
  /// **'Before: {value}'**
  String overviewTrendEarlier(String value);

  /// Instead of the average while there are too few games.
  ///
  /// In en, this message translates to:
  /// **'Shown from {count} analysed games on.'**
  String overviewTrendFew(int count);

  /// Card of the overview: games by how many mistakes they had.
  ///
  /// In en, this message translates to:
  /// **'Your games'**
  String get overviewGames;

  /// Row of the games card: games without a mistake.
  ///
  /// In en, this message translates to:
  /// **'No mistake'**
  String get overviewBucketClean;

  /// Row of the games card.
  ///
  /// In en, this message translates to:
  /// **'1 mistake'**
  String get overviewBucketOne;

  /// Row of the games card.
  ///
  /// In en, this message translates to:
  /// **'2–3 mistakes'**
  String get overviewBucketFew;

  /// Row of the games card: four or more mistakes.
  ///
  /// In en, this message translates to:
  /// **'4 or more'**
  String get overviewBucketMany;

  /// Card of the overview: the last games as badges.
  ///
  /// In en, this message translates to:
  /// **'Recent games'**
  String get overviewRecent;

  /// Screen reader label of a recent-game badge.
  ///
  /// In en, this message translates to:
  /// **'{mistakes, plural, =0{Clean game} =1{1 mistake} other{{mistakes} mistakes}}'**
  String overviewRecentLabel(int mistakes);

  /// Encouragement over the button to analyse a new game.
  ///
  /// In en, this message translates to:
  /// **'Every analysed game counts. Play clean and watch these numbers improve.'**
  String get overviewPlayHint;

  /// Button of the overview that opens the New game tab.
  ///
  /// In en, this message translates to:
  /// **'Analyse a new game'**
  String get overviewPlayAction;

  /// Heading of the ranked list of mistake kinds on the overview.
  ///
  /// In en, this message translates to:
  /// **'Most common mistakes'**
  String get overviewCommon;

  /// Overview without analysed games.
  ///
  /// In en, this message translates to:
  /// **'Start your record'**
  String get overviewEmptyTitle;

  /// Overview without analysed games.
  ///
  /// In en, this message translates to:
  /// **'Add a game and have it analysed. Every game without a mistake counts here.'**
  String get overviewEmptyMessage;

  /// Button of the empty overview: opens the New game tab.
  ///
  /// In en, this message translates to:
  /// **'Add a game'**
  String get overviewEmptyAction;

  /// Mistake analysis opened for one kind of mistake that the picked games do not have.
  ///
  /// In en, this message translates to:
  /// **'No mistakes of this kind in these games.'**
  String get insightsNoneOfKind;

  /// Screen of the game accounts (own games, Chess.com and Lichess usernames), and its row in the settings.
  ///
  /// In en, this message translates to:
  /// **'Game accounts'**
  String get gameAccountsTitle;

  /// The user's own games as an account: games entered or imported in the app.
  ///
  /// In en, this message translates to:
  /// **'My games'**
  String get gameAccountsOwn;

  /// Section of the game accounts screen with the user's own games.
  ///
  /// In en, this message translates to:
  /// **'Own games'**
  String get gameAccountsOwnSection;

  /// Under My games on the game accounts screen.
  ///
  /// In en, this message translates to:
  /// **'Games you entered or imported'**
  String get gameAccountsOwnHint;

  /// Last entry of the account menu: opens the game accounts screen.
  ///
  /// In en, this message translates to:
  /// **'Manage accounts'**
  String get gameAccountsManage;

  /// Tooltip of the account button under a screen title.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get gameAccountsSwitch;

  /// Row and screen title: add a Chess.com or Lichess username.
  ///
  /// In en, this message translates to:
  /// **'Add {site} account'**
  String gameAccountsAdd(String site);

  /// Confirmation before removing a game account.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String gameAccountsRemoveTitle(String name);

  /// Confirmation before removing a game account.
  ///
  /// In en, this message translates to:
  /// **'The account\'s games no longer show in the app, and the server stops fetching new ones.'**
  String get gameAccountsRemoveMessage;

  /// Confirm button: remove the game account.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get gameAccountsRemove;

  /// Error on the add-account screen when the server refuses more accounts.
  ///
  /// In en, this message translates to:
  /// **'You have the most accounts allowed. Remove one first.'**
  String get gameAccountsLimitReached;

  /// Snack bar when removing a game account fails.
  ///
  /// In en, this message translates to:
  /// **'The account could not be removed. Check your connection and try again.'**
  String get gameAccountsRemoveFailed;

  /// Line above the games list while the server fetches the account's new games (when the app opens or the account is switched).
  ///
  /// In en, this message translates to:
  /// **'Checking {site} for new games…'**
  String libraryCheckingNew(String site);

  /// Empty games list of a Chess.com or Lichess account while the server fetches its games for the first time.
  ///
  /// In en, this message translates to:
  /// **'Fetching your games'**
  String get libraryFetchingTitle;

  /// Text under libraryFetchingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {site} games appear here as they arrive, newest first.'**
  String libraryFetchingMessage(String site);

  /// Line above the games of an account while the server is still fetching its history.
  ///
  /// In en, this message translates to:
  /// **'Older {site} games are still being fetched.'**
  String libraryFetchingBanner(String site);

  /// Badge of an analysed game: the user's mistakes and blunders together.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No mistakes} =1{1 mistake} other{{count} mistakes}}'**
  String libraryStatusMistakes(int count);

  /// Game screen: the engine's analysis is there (the server's background analysis), the coach has not written yet.
  ///
  /// In en, this message translates to:
  /// **'The engine has analysed this game. The coach can explain its key moments to you.'**
  String get gameDetailCoachOnDemand;

  /// Overview card of a Chess.com or Lichess account: progress of the background engine analysis.
  ///
  /// In en, this message translates to:
  /// **'{analysed} of {target} games analysed'**
  String overviewAnalysisProgress(int analysed, int target);

  /// Under the progress bar while the background analysis runs.
  ///
  /// In en, this message translates to:
  /// **'The engine analyses them in the background. Your statistics fill in as it goes.'**
  String get overviewAnalysisRunning;

  /// Under the progress bar when the background analysis is done.
  ///
  /// In en, this message translates to:
  /// **'All chosen games are analysed. New games are analysed as they come in.'**
  String get overviewAnalysisDone;

  /// Under the progress bar when the chosen range is larger than the free limit.
  ///
  /// In en, this message translates to:
  /// **'For free: the newest {limit} games.'**
  String overviewAnalysisLimited(int limit);

  /// Button on the analysis card: opens the choice of games to analyse.
  ///
  /// In en, this message translates to:
  /// **'Analyse more games'**
  String get overviewAnalyseMore;

  /// Overview of an account before its first games are analysed.
  ///
  /// In en, this message translates to:
  /// **'Your games are being analysed'**
  String get overviewAnalysisEmptyTitle;

  /// Text under overviewAnalysisEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your statistics appear here as soon as the first games are done.'**
  String get overviewAnalysisEmptyMessage;

  /// Title of the sheet that picks the games of an account to analyse.
  ///
  /// In en, this message translates to:
  /// **'Which games should be analysed?'**
  String get analysisRangeTitle;

  /// Option: the newest games of the account.
  ///
  /// In en, this message translates to:
  /// **'Last {count} games'**
  String analysisRangeRecent(int count);

  /// Option: the games of the last six months.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get analysisRangeSixMonths;

  /// Option: every game of the account; the count is how many there are.
  ///
  /// In en, this message translates to:
  /// **'All games ({count})'**
  String analysisRangeAll(int count);

  /// Option: every game of the account, when the count is not known.
  ///
  /// In en, this message translates to:
  /// **'All games'**
  String get analysisRangeAllUnknown;

  /// Note at the bottom of the sheet.
  ///
  /// In en, this message translates to:
  /// **'The engine analyses up to {limit} games per account for free, newest first. Bullet games are left out.'**
  String analysisRangeFreeNote(int limit);

  /// Snack bar when the choice of games could not be saved.
  ///
  /// In en, this message translates to:
  /// **'The choice could not be saved. Check your connection and try again.'**
  String get analysisRangeFailed;

  /// Title of the openings panel in the Learn tab and of its screen.
  ///
  /// In en, this message translates to:
  /// **'Openings'**
  String get learnOpeningsTitle;

  /// Subtitle of the openings panel in the Learn tab.
  ///
  /// In en, this message translates to:
  /// **'The openings you play: your games, your score and your training'**
  String get learnOpeningsSubtitle;

  /// Line under the openings title: analysed games with a known opening, and how many openings.
  ///
  /// In en, this message translates to:
  /// **'{games, plural, =1{1 game} other{{games} games}} in {openings, plural, =1{1 opening} other{{openings} openings}}'**
  String openingsSummary(int games, int openings);

  /// Segment: the openings the player played with White.
  ///
  /// In en, this message translates to:
  /// **'With White'**
  String get openingsWithWhite;

  /// Segment: the openings the player played with Black.
  ///
  /// In en, this message translates to:
  /// **'With Black'**
  String get openingsWithBlack;

  /// Openings page: label of the menu that shows one opening by name; typing narrows it.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get openingsFilterName;

  /// Openings page: the name menu entry that shows every opening.
  ///
  /// In en, this message translates to:
  /// **'All openings'**
  String get openingsFilterAll;

  /// Openings page: label of the sort menu.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get openingsSortLabel;

  /// Sort entry: by number of games.
  ///
  /// In en, this message translates to:
  /// **'Most played'**
  String get openingsSortMostPlayed;

  /// Sort entry: best score first (a win 1, a draw half).
  ///
  /// In en, this message translates to:
  /// **'Best score'**
  String get openingsSortBest;

  /// Sort entry: worst score first.
  ///
  /// In en, this message translates to:
  /// **'Worst score'**
  String get openingsSortWorst;

  /// Sort entry: highest accuracy first.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get openingsSortAccuracy;

  /// The chosen colour has no openings.
  ///
  /// In en, this message translates to:
  /// **'No analysed game with this colour yet.'**
  String get openingsNoneForColor;

  /// How many games of an opening.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game} other{{count} games}}'**
  String openingsGames(int count);

  /// Wins, draws and losses in an opening.
  ///
  /// In en, this message translates to:
  /// **'{wins} W · {draws} D · {losses} L'**
  String openingsRecord(int wins, int draws, int losses);

  /// The player's accuracy over their first 12 moves.
  ///
  /// In en, this message translates to:
  /// **'Accuracy {value}%'**
  String openingsAccuracy(int value);

  /// How long the games of an opening followed the opening book, on average.
  ///
  /// In en, this message translates to:
  /// **'In theory until move {move} on average'**
  String openingsTheoryAverage(int move);

  /// In how many games of an opening the player played the first move out of the opening book.
  ///
  /// In en, this message translates to:
  /// **'You left theory first in {count} of {games} games'**
  String openingsLeftFirst(int count, int games);

  /// The player's mistakes and blunders in the first 12 moves of an opening's games.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mistake in the opening} other{{count} mistakes in the opening}}'**
  String openingsMistakes(int count);

  /// How long one game followed the opening book.
  ///
  /// In en, this message translates to:
  /// **'In theory until move {move}'**
  String openingsTheoryUntil(int move);

  /// A game whose first move was not in the opening book.
  ///
  /// In en, this message translates to:
  /// **'Out of theory from the first move'**
  String get openingsNoTheory;

  /// After the theory line of a game: the player played the first move out of the book.
  ///
  /// In en, this message translates to:
  /// **'then you left it'**
  String get openingsYouLeft;

  /// After the theory line of a game: the opponent played the first move out of the book.
  ///
  /// In en, this message translates to:
  /// **'then your opponent left it'**
  String get openingsOpponentLeft;

  /// Accessibility label of a won game.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get openingsResultWin;

  /// Accessibility label of a drawn game.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get openingsResultDraw;

  /// Accessibility label of a lost game.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get openingsResultLoss;

  /// Accessibility label of a game without a result.
  ///
  /// In en, this message translates to:
  /// **'Not finished'**
  String get openingsResultUnfinished;

  /// Empty state title of the openings screen.
  ///
  /// In en, this message translates to:
  /// **'No openings yet'**
  String get openingsEmptyTitle;

  /// Empty state message of the openings screen.
  ///
  /// In en, this message translates to:
  /// **'Once your games are analysed, you see here which openings you play and how well.'**
  String get openingsEmptyMessage;

  /// Link under the top mistakes of the overview: opens the mistake analysis in the Learn tab.
  ///
  /// In en, this message translates to:
  /// **'All mistakes'**
  String get overviewAllMistakes;

  /// Section title on the overview: the most played openings.
  ///
  /// In en, this message translates to:
  /// **'Your openings'**
  String get overviewTopOpenings;

  /// Tag on an overview opening: the one with the most games.
  ///
  /// In en, this message translates to:
  /// **'Most played'**
  String get overviewOpeningMostPlayed;

  /// Tag on an overview opening: the best score (a win 1, a draw half) among openings with at least two games.
  ///
  /// In en, this message translates to:
  /// **'Best score'**
  String get overviewOpeningBest;

  /// Tag on an overview opening: the worst score among openings with at least two games.
  ///
  /// In en, this message translates to:
  /// **'Worst score'**
  String get overviewOpeningWorst;

  /// Link under the top openings of the overview: opens the openings in the Learn tab.
  ///
  /// In en, this message translates to:
  /// **'All openings'**
  String get overviewAllOpenings;

  /// How often the player played an opening, and with which colour.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game} other{{count} games}} with {side, select, white{White} other{Black}}'**
  String overviewOpeningGames(int count, String side);

  /// Title of the coach conversations panel in the Learn tab and of its screen.
  ///
  /// In en, this message translates to:
  /// **'Coach conversations'**
  String get learnConversationsTitle;

  /// Subtitle of the coach conversations panel in the Learn tab.
  ///
  /// In en, this message translates to:
  /// **'Every question you asked the coach, by game and move'**
  String get learnConversationsSubtitle;

  /// Which move a conversation is about.
  ///
  /// In en, this message translates to:
  /// **'Move {move}, {side, select, white{White} other{Black}}'**
  String conversationsMove(int move, String side);

  /// How many questions and answers a conversation has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String conversationsMessages(int count);

  /// A conversation whose question the coach has not answered.
  ///
  /// In en, this message translates to:
  /// **'No answer yet'**
  String get conversationsNoAnswer;

  /// Empty state title of the coach conversations screen.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get conversationsEmptyTitle;

  /// Empty state message of the coach conversations screen.
  ///
  /// In en, this message translates to:
  /// **'Ask the coach about a move in a game\'s review. Every conversation is kept here.'**
  String get conversationsEmptyMessage;

  /// Title of the coach training plan panel and screen.
  ///
  /// In en, this message translates to:
  /// **'Coach\'s training plan'**
  String get learnCoachTitle;

  /// Subtitle of the coach panel in Learn.
  ///
  /// In en, this message translates to:
  /// **'What to practise next, from your analysed games'**
  String get learnCoachSubtitle;

  /// Title before the coach has written a plan.
  ///
  /// In en, this message translates to:
  /// **'Your training plan'**
  String get coachPlanEmptyTitle;

  /// Text before the coach has written a plan.
  ///
  /// In en, this message translates to:
  /// **'The coach reads the numbers of your analysed games and suggests what to work on next.'**
  String get coachPlanEmptyMessage;

  /// Shown when the scope has no analysed games yet.
  ///
  /// In en, this message translates to:
  /// **'Analyse a few games first. The coach writes the plan from their mistakes and openings.'**
  String get coachPlanNoGames;

  /// Button: ask the coach for a first plan.
  ///
  /// In en, this message translates to:
  /// **'Write my plan'**
  String get coachPlanWrite;

  /// Button: ask the coach for a new plan.
  ///
  /// In en, this message translates to:
  /// **'Write a new plan'**
  String get coachPlanRewrite;

  /// Shown while the plan is being written.
  ///
  /// In en, this message translates to:
  /// **'The coach is writing your plan…'**
  String get coachPlanWriting;

  /// Section title above the focus points.
  ///
  /// In en, this message translates to:
  /// **'What to work on'**
  String get coachPlanFocus;

  /// Title of the next-step card.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get coachPlanNextStep;

  /// Footer under the plan. date is a formatted date.
  ///
  /// In en, this message translates to:
  /// **'Written on {date} from {count, plural, =1{1 game} other{{count} games}}'**
  String coachPlanWritten(String date, int count);

  /// How many games were analysed after the plan was written.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game analysed since} other{{count} games analysed since}}'**
  String coachPlanNewGames(int count);

  /// Error when writing the plan failed.
  ///
  /// In en, this message translates to:
  /// **'The plan could not be written. Try again in a moment.'**
  String get coachPlanFailed;

  /// Error when loading the plan failed.
  ///
  /// In en, this message translates to:
  /// **'The plan could not be loaded.'**
  String get coachPlanLoadFailed;

  /// Rate limit reached for plans.
  ///
  /// In en, this message translates to:
  /// **'You asked for many plans today. Try again tomorrow.'**
  String get coachPlanRateLimited;

  /// Link from a focus point to its mistakes.
  ///
  /// In en, this message translates to:
  /// **'See the moves'**
  String get coachPlanOpenMistakes;

  /// Link from a focus point to the openings.
  ///
  /// In en, this message translates to:
  /// **'See the openings'**
  String get coachPlanOpenOpenings;

  /// Kind of practice.
  ///
  /// In en, this message translates to:
  /// **'Tactics puzzles'**
  String get trainingTactics;

  /// Kind of practice.
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get trainingCalculation;

  /// Kind of practice: a check before every move.
  ///
  /// In en, this message translates to:
  /// **'Blunder check'**
  String get trainingBlunderCheck;

  /// Kind of practice.
  ///
  /// In en, this message translates to:
  /// **'Opening study'**
  String get trainingOpeningStudy;

  /// Kind of practice.
  ///
  /// In en, this message translates to:
  /// **'Endgame practice'**
  String get trainingEndgamePractice;

  /// Kind of practice: longer time controls.
  ///
  /// In en, this message translates to:
  /// **'Slower games'**
  String get trainingSlowGames;

  /// Kind of practice: going through own games.
  ///
  /// In en, this message translates to:
  /// **'Game review'**
  String get trainingGameReview;

  /// Kind of practice.
  ///
  /// In en, this message translates to:
  /// **'Time management'**
  String get trainingTimeManagement;

  /// Section title of the coach plan card on the overview.
  ///
  /// In en, this message translates to:
  /// **'Coach\'s plan'**
  String get overviewCoachPlan;

  /// Overview card text before a plan exists.
  ///
  /// In en, this message translates to:
  /// **'Let the coach suggest what to practise next.'**
  String get overviewCoachPlanEmpty;

  /// Link from the overview card to the plan.
  ///
  /// In en, this message translates to:
  /// **'Open the plan'**
  String get overviewCoachPlanOpen;

  /// Title of the exercises panel and screen.
  ///
  /// In en, this message translates to:
  /// **'Exercises from your games'**
  String get learnExercisesTitle;

  /// Subtitle of the exercises panel in Learn.
  ///
  /// In en, this message translates to:
  /// **'Find the better move where you went wrong'**
  String get learnExercisesSubtitle;

  /// The task of an exercise.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{White} other{Black}} to move. Find a better move than in your game.'**
  String exercisesPrompt(String side);

  /// After a wrong move.
  ///
  /// In en, this message translates to:
  /// **'Not this one. Try again.'**
  String get exercisesWrong;

  /// After the right move. move is SAN.
  ///
  /// In en, this message translates to:
  /// **'Found it: {move}.'**
  String exercisesSolved(String move);

  /// After showing the solution. move is SAN.
  ///
  /// In en, this message translates to:
  /// **'The better move: {move}.'**
  String exercisesRevealed(String move);

  /// What the student played in the game. move is SAN.
  ///
  /// In en, this message translates to:
  /// **'In the game you played {move}.'**
  String exercisesPlayed(String move);

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Show the solution'**
  String get exercisesShowSolution;

  /// Button: next exercise.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get exercisesNext;

  /// Button: the game's review at this move.
  ///
  /// In en, this message translates to:
  /// **'Open the game'**
  String get exercisesOpenGame;

  /// End of a round.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get exercisesDoneTitle;

  /// Empty state title.
  ///
  /// In en, this message translates to:
  /// **'No exercises yet'**
  String get exercisesEmptyTitle;

  /// Empty state message.
  ///
  /// In en, this message translates to:
  /// **'Exercises come from the mistakes in your analysed games.'**
  String get exercisesEmptyMessage;

  /// Opponent of the game an exercise comes from.
  ///
  /// In en, this message translates to:
  /// **'vs {name}'**
  String exercisesVs(String name);

  /// Link from a focus point to exercises of that kind.
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get coachPlanPractise;

  /// While the engine checks a move.
  ///
  /// In en, this message translates to:
  /// **'Checking your move…'**
  String get exercisesChecking;

  /// A move as good as the solution.
  ///
  /// In en, this message translates to:
  /// **'Also good: {move}. The engine plays {best}.'**
  String exercisesAlsoGood(String move, String best);

  /// A move good enough, slightly weaker than the solution.
  ///
  /// In en, this message translates to:
  /// **'That works: {move}. {best} is a little stronger.'**
  String exercisesGoodEnough(String move, String best);

  /// When the check failed.
  ///
  /// In en, this message translates to:
  /// **'The move could not be checked. Try again.'**
  String get exercisesCheckFailed;

  /// Progress over all exercises of the scope.
  ///
  /// In en, this message translates to:
  /// **'{practised} of {total} practised · {due} due'**
  String exercisesSummary(int practised, int total, int due);

  /// Tag: a position due again.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get exercisesTagRepeat;

  /// Tag: a position never tried.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get exercisesTagNew;

  /// Mistakes tab for games of every time control.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get insightsPaceAll;

  /// Shares of won, drawn and lost games in an opening, in percent.
  ///
  /// In en, this message translates to:
  /// **'{wins}% won · {draws}% drawn · {losses}% lost'**
  String openingsRates(int wins, int draws, int losses);

  /// When nothing is due or new: when the next position is due.
  ///
  /// In en, this message translates to:
  /// **'The next review is {when}.'**
  String exercisesDoneNext(String when);

  /// When every exercise is practised and none will come back.
  ///
  /// In en, this message translates to:
  /// **'New exercises come from your next analysed games.'**
  String get exercisesDoneLater;

  /// Positions practised since midnight.
  ///
  /// In en, this message translates to:
  /// **'Practised today: {count}'**
  String exercisesToday(int count);

  /// When nothing is due: when the next position is.
  ///
  /// In en, this message translates to:
  /// **'Next review {when}'**
  String exercisesNextDue(String when);

  /// After a position: when it is due again.
  ///
  /// In en, this message translates to:
  /// **'Comes back {when}.'**
  String exercisesComesBack(String when);

  /// A time a few hours away.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in an hour} other{in {count} hours}}'**
  String exercisesWhenInHours(int count);

  /// A time later today.
  ///
  /// In en, this message translates to:
  /// **'today at {time}'**
  String exercisesWhenToday(String time);

  /// A time tomorrow.
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String exercisesWhenTomorrow(String time);

  /// A later day.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String exercisesWhenOn(String date);

  /// Title of the note that explains when exercises come back.
  ///
  /// In en, this message translates to:
  /// **'How the repetition works'**
  String get exercisesInfoTitle;

  /// Explains the spaced repetition of exercises. The intervals must match the server: 1 day, 3 days, 1 week, 3 weeks; 1 hour after the solution is shown.
  ///
  /// In en, this message translates to:
  /// **'Every position you solve at the first try comes back at growing intervals: after 1 day, after 3 days, after 1 week, then every 3 weeks. If it takes you several tries, the interval does not grow. If you look at the solution, it comes back after an hour. That way the pattern sticks without repeating everything every day.'**
  String get exercisesInfoText;

  /// Closes the note on the repetition.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get exercisesInfoClose;

  /// Screen reader label of the info button next to the exercise progress.
  ///
  /// In en, this message translates to:
  /// **'How does the repetition work?'**
  String get exercisesInfoLabel;

  /// Title of the free analysis board.
  ///
  /// In en, this message translates to:
  /// **'Analysis'**
  String get analysisBoardTitle;

  /// How deep the engine on the device has searched.
  ///
  /// In en, this message translates to:
  /// **'Stockfish · depth {depth}'**
  String analysisBoardDepth(int depth);

  /// Before the first engine result.
  ///
  /// In en, this message translates to:
  /// **'The engine is thinking…'**
  String get analysisBoardThinking;

  /// When the engine on the device fails.
  ///
  /// In en, this message translates to:
  /// **'The engine could not start.'**
  String get analysisBoardFailed;

  /// Checkmate or stalemate on the analysis board.
  ///
  /// In en, this message translates to:
  /// **'The game is over here.'**
  String get analysisBoardGameOver;

  /// How the analysis board works.
  ///
  /// In en, this message translates to:
  /// **'Move freely for both sides. Tap a line to play its first move.'**
  String get analysisBoardHint;

  /// Button on the analysis board.
  ///
  /// In en, this message translates to:
  /// **'Back one move'**
  String get analysisBoardBack;

  /// Button on the analysis board.
  ///
  /// In en, this message translates to:
  /// **'Forward one move'**
  String get analysisBoardForward;

  /// Button on the analysis board.
  ///
  /// In en, this message translates to:
  /// **'Back to the start position'**
  String get analysisBoardStart;

  /// Button: opens the exercise position on the analysis board.
  ///
  /// In en, this message translates to:
  /// **'Analyse'**
  String get exercisesAnalyse;

  /// Button in the review: opens the shown position on the analysis board.
  ///
  /// In en, this message translates to:
  /// **'Analyse this position'**
  String get reviewAnalyse;

  /// Progress towards a badge.
  ///
  /// In en, this message translates to:
  /// **'{progress} of {target}'**
  String rewardsProgress(int progress, int target);

  /// Mistakes per game in the recent games.
  ///
  /// In en, this message translates to:
  /// **'Now: {perGame} mistakes per game'**
  String insightsNow(String perGame);

  /// Which games the now figure covers.
  ///
  /// In en, this message translates to:
  /// **'in the last {games} games'**
  String insightsNowWindow(int games);

  /// The now figure against the games before.
  ///
  /// In en, this message translates to:
  /// **'{delta} fewer than in the {games} games before'**
  String insightsNowBetter(String delta, int games);

  /// The now figure against the games before.
  ///
  /// In en, this message translates to:
  /// **'{delta} more than in the {games} games before'**
  String insightsNowWorse(String delta, int games);

  /// The now figure against the games before.
  ///
  /// In en, this message translates to:
  /// **'As many as in the {games} games before'**
  String insightsNowSame(int games);

  /// A pattern in the recent games.
  ///
  /// In en, this message translates to:
  /// **'Now: {count, plural, =0{none} =1{once} other{{count} times}} in the last {games} games'**
  String insightsPatternRecent(int count, int games);

  /// Training progress of a pattern.
  ///
  /// In en, this message translates to:
  /// **'Exercises: {practised} of {total} practised'**
  String insightsPatternExercises(int practised, int total);

  /// Status of a pattern.
  ///
  /// In en, this message translates to:
  /// **'In training'**
  String get insightsStatusInTraining;

  /// Status of a pattern: exercises done, proof in games pending.
  ///
  /// In en, this message translates to:
  /// **'Trained'**
  String get insightsStatusTrained;

  /// Status of a pattern that was fixed and came back.
  ///
  /// In en, this message translates to:
  /// **'Back again'**
  String get insightsStatusRelapse;

  /// Section of patterns proven fixed in games.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get insightsFixedSection;

  /// A fixed pattern: before and since training.
  ///
  /// In en, this message translates to:
  /// **'Before {before} per game, since training {after} ({games} games)'**
  String insightsFixedBeforeAfter(String before, String after, int games);

  /// The badges page title.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get rewardsTitle;

  /// Screen reader label of the badges button in the Overview's top bar.
  ///
  /// In en, this message translates to:
  /// **'{streak, plural, =1{Levels, 1 day in a row} other{Levels, {streak} days in a row}}, {earned} badges'**
  String rewardsButton(int streak, int earned);

  /// Title of the info dialog.
  ///
  /// In en, this message translates to:
  /// **'How levels work'**
  String get rewardsInfoTitle;

  /// Closes the info dialog.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get rewardsInfoClose;

  /// Screen reader label of the info button.
  ///
  /// In en, this message translates to:
  /// **'How levels work'**
  String get rewardsInfoButton;

  /// Screen reader label of the (i) on a mistake tile.
  ///
  /// In en, this message translates to:
  /// **'About {name}'**
  String insightsInfoButton(String name);

  /// Closes the mistake info dialog.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get insightsInfoClose;

  /// Title of the opening trainer.
  ///
  /// In en, this message translates to:
  /// **'Opening trainer'**
  String get openingTrainerTitle;

  /// Colour switch.
  ///
  /// In en, this message translates to:
  /// **'With White'**
  String get openingTrainerWhite;

  /// Colour switch.
  ///
  /// In en, this message translates to:
  /// **'With Black'**
  String get openingTrainerBlack;

  /// Opening trainer without lines.
  ///
  /// In en, this message translates to:
  /// **'No lines yet'**
  String get openingTrainerEmptyTitle;

  /// Opening trainer without lines.
  ///
  /// In en, this message translates to:
  /// **'Your lines come from your analysed games and the moves strong players choose. Analyse a few games with this colour first.'**
  String get openingTrainerEmptyMessage;

  /// Info dialog title.
  ///
  /// In en, this message translates to:
  /// **'How the trainer works'**
  String get openingTrainerInfoTitle;

  /// Info dialog text.
  ///
  /// In en, this message translates to:
  /// **'Your lines come from the openings you play and the moves strong players choose in them. Where you already play a good move, you keep it.\n\nLearn: go through a line with the coach\'s explanations, then play it once from memory. Its moves then go into the repetition.\n\nRepeat: a learned move comes back after an hour, a day, three days, a week and three weeks. A wrong move comes back sooner.'**
  String get openingTrainerInfoText;

  /// Closes the info dialog.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get openingTrainerInfoClose;

  /// Nothing left in the session.
  ///
  /// In en, this message translates to:
  /// **'Done for now'**
  String get openingTrainerDoneTitle;

  /// Session had nothing to do.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due right now.'**
  String get openingTrainerDoneNothing;

  /// When the next move is due; {when} is like 'tomorrow'.
  ///
  /// In en, this message translates to:
  /// **'Next repetition {when}'**
  String openingTrainerNextDue(String when);

  /// A known move, played from memory.
  ///
  /// In en, this message translates to:
  /// **'Your move?'**
  String get openingTrainerRepeatPrompt;

  /// After a wrong move.
  ///
  /// In en, this message translates to:
  /// **'Not this one. The move is {move}: play it.'**
  String openingTrainerWrong(String move);

  /// A missed move played after it was shown.
  ///
  /// In en, this message translates to:
  /// **'{move}. It comes back once more at the end.'**
  String openingTrainerAgainLater(String move);

  /// A known move played from memory.
  ///
  /// In en, this message translates to:
  /// **'Right: {move}'**
  String openingTrainerRight(String move);

  /// Shows the move; the position starts again.
  ///
  /// In en, this message translates to:
  /// **'Show move'**
  String get openingTrainerShow;

  /// A line without an opening name.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get openingTrainerUnnamed;

  /// Tag of a new move.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get openingTrainerTagNew;

  /// Tag: the move is the student's own choice in their games.
  ///
  /// In en, this message translates to:
  /// **'From your games'**
  String get openingTrainerTagOwn;

  /// Panel and screen: learn lines with the coach.
  ///
  /// In en, this message translates to:
  /// **'Learn the line'**
  String get openingTrainerLearnTitle;

  /// Panel and screen: the due moves from memory.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get openingTrainerReviewTitle;

  /// Due moves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to review} =1{1 move to review} other{{count} moves to review}}'**
  String openingTrainerReviewDue(int count);

  /// Moves left in this repetition.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move left} other{{count} moves left}}'**
  String openingTrainerReviewLeft(int count);

  /// End of a repetition.
  ///
  /// In en, this message translates to:
  /// **'{recalled} of {total} from memory'**
  String openingTrainerReviewDone(int recalled, int total);

  /// A line: the student's moves learned of all.
  ///
  /// In en, this message translates to:
  /// **'{learned} of {total} moves learned'**
  String openingTrainerLineMoves(int learned, int total);

  /// A line fully learned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get openingTrainerLineLearned;

  /// Line study, at the start.
  ///
  /// In en, this message translates to:
  /// **'Go through the line move by move. The coach explains each move.'**
  String get openingTrainerStudyStart;

  /// Line study: the student's move, like '3. Bc4'.
  ///
  /// In en, this message translates to:
  /// **'You play {move}'**
  String openingTrainerStudyYours(String move);

  /// Line study: the opponent's move.
  ///
  /// In en, this message translates to:
  /// **'White plays {move}'**
  String openingTrainerStudyReplyWhite(String move);

  /// Line study: the opponent's move.
  ///
  /// In en, this message translates to:
  /// **'Black plays {move}'**
  String openingTrainerStudyReplyBlack(String move);

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Previous move'**
  String get openingTrainerPrevious;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Next move'**
  String get openingTrainerNextMove;

  /// Button at the end of a line.
  ///
  /// In en, this message translates to:
  /// **'Now play it from memory'**
  String get openingTrainerStartCheck;

  /// Tag while playing a line from memory.
  ///
  /// In en, this message translates to:
  /// **'From memory'**
  String get openingTrainerCheckTag;

  /// End of a line.
  ///
  /// In en, this message translates to:
  /// **'Line learned'**
  String get openingTrainerLineDoneTitle;

  /// End of a line.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No mistakes. The moves now go into the repetition, the first in an hour.} =1{1 mistake. The moves now go into the repetition, the first in an hour.} other{{count} mistakes. The moves now go into the repetition, the first in an hour.}}'**
  String openingTrainerLineDoneText(int count);

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Once more'**
  String get openingTrainerLineAgain;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Next line'**
  String get openingTrainerLineNext;

  /// An opening: lines learned of all.
  ///
  /// In en, this message translates to:
  /// **'{learned} of {total} lines learned'**
  String openingTrainerFamilyLines(int learned, int total);

  /// No move is due; {when} is like 'tomorrow'.
  ///
  /// In en, this message translates to:
  /// **'Nothing to repeat · next {when}'**
  String openingTrainerNothingDue(String when);

  /// Title and button: the student's games along a line.
  ///
  /// In en, this message translates to:
  /// **'Your games'**
  String get openingTrainerLineGames;

  /// Line list: games along the line, and the latest one's moves right.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game} other{{count} games}} · last time {kept} of {total} right'**
  String openingTrainerLinePlayed(int count, int kept, int total);

  /// Line list: a line only from theory.
  ///
  /// In en, this message translates to:
  /// **'Not in your games yet'**
  String get openingTrainerLineNeverPlayed;

  /// Record: the latest game.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get openingTrainerRecordCurrent;

  /// Record: the game that kept to the line longest.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get openingTrainerRecordBest;

  /// Record: the earliest mistake.
  ///
  /// In en, this message translates to:
  /// **'Worst'**
  String get openingTrainerRecordWorst;

  /// Record: the student's moves right of all in the line.
  ///
  /// In en, this message translates to:
  /// **'{kept} of {total}'**
  String openingTrainerRecordKept(int kept, int total);

  /// Under a record number.
  ///
  /// In en, this message translates to:
  /// **'moves right'**
  String get openingTrainerRecordMovesRight;

  /// Record: no mistake in any game.
  ///
  /// In en, this message translates to:
  /// **'no mistake'**
  String get openingTrainerRecordNoMistake;

  /// Caption of the record chart.
  ///
  /// In en, this message translates to:
  /// **'Your moves right per game, oldest to newest'**
  String get openingTrainerRecordChart;

  /// Marker in the record chart.
  ///
  /// In en, this message translates to:
  /// **'Training started'**
  String get openingTrainerRecordTrainingStart;

  /// Record of a line no game went along.
  ///
  /// In en, this message translates to:
  /// **'This line comes from theory: strong players reach it. Once one of your analysed games goes along it, it shows up here.'**
  String get openingTrainerRecordEmptyMessage;

  /// A game where the student left the line.
  ///
  /// In en, this message translates to:
  /// **'Move {number}: you played {played}, right is {right}'**
  String openingTrainerGameMistake(int number, String played, String right);

  /// A game where the opponent left the line.
  ///
  /// In en, this message translates to:
  /// **'Your opponent left the line on move {number}'**
  String openingTrainerGameOpponentLeft(int number);

  /// A game that kept to the whole line.
  ///
  /// In en, this message translates to:
  /// **'Whole line played'**
  String get openingTrainerGameWhole;

  /// A game that ended while on the line.
  ///
  /// In en, this message translates to:
  /// **'Game ended on move {number}'**
  String openingTrainerGameEnded(int number);

  /// Game result.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get openingTrainerOutcomeWin;

  /// Game result.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get openingTrainerOutcomeLoss;

  /// Game result.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get openingTrainerOutcomeDraw;

  /// Game result.
  ///
  /// In en, this message translates to:
  /// **'Unfinished'**
  String get openingTrainerOutcomeOngoing;

  /// A game without the opponent's name.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get openingTrainerGameOpponent;

  /// Relative time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{in 1 hour} other{in {count} hours}}'**
  String openingTrainerInHours(int count);

  /// Relative day.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get openingTrainerTomorrow;

  /// A date, like 'on Nov 3'.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String openingTrainerOn(String date);

  /// Learn panel and openings card.
  ///
  /// In en, this message translates to:
  /// **'Opening trainer'**
  String get learnOpeningTrainerTitle;

  /// Learn panel and openings card subtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn your lines move by move, with repetition'**
  String get learnOpeningTrainerSubtitle;

  /// Training effect: the games before training started.
  ///
  /// In en, this message translates to:
  /// **'Before training'**
  String get openingTrainerEffectBefore;

  /// Training effect: the games since training started.
  ///
  /// In en, this message translates to:
  /// **'Since training'**
  String get openingTrainerEffectSince;

  /// Training effect: share of games with a move of the student's off the line.
  ///
  /// In en, this message translates to:
  /// **'{percent} % mistakes'**
  String openingTrainerEffectRate(int percent);

  /// Training effect: games counted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No games} =1{1 game} other{{count} games}}'**
  String openingTrainerEffectGames(int count);

  /// Training effect: no training yet.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get openingTrainerEffectNotStarted;

  /// Training effect: the student's moves learned of all.
  ///
  /// In en, this message translates to:
  /// **'Training: {learned} of {total} moves learned'**
  String openingTrainerEffectTrained(int learned, int total);

  /// Training effect: what counts as a mistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake: a game where you left the line yourself.'**
  String get openingTrainerEffectHint;

  /// Game page: the column of both players' accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get gameDetailAccuracy;

  /// Game page: label over the opening's name.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get gameDetailOpening;

  /// Game page: no opening known before the engine analysis.
  ///
  /// In en, this message translates to:
  /// **'The opening appears here after the analysis.'**
  String get gameDetailOpeningLater;

  /// Game page: full moves in the opening book.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Out of theory at once} =1{1 move of theory} other{{count} moves of theory}}'**
  String gameDetailBookMoves(int count);

  /// Game page: the user played the first move out of the book.
  ///
  /// In en, this message translates to:
  /// **'You left theory first'**
  String get gameDetailLeftBookYou;

  /// Game page: the opponent played the first move out of the book.
  ///
  /// In en, this message translates to:
  /// **'Your opponent left theory first'**
  String get gameDetailLeftBookOpponent;

  /// Game page: the game never left the book.
  ///
  /// In en, this message translates to:
  /// **'In theory to the end'**
  String get gameDetailStayedInBook;

  /// Game page: the user's mistakes found by the engine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No mistakes} =1{1 mistake} other{{count} mistakes}}'**
  String gameDetailMistakes(int count);

  /// Game page: the user's blunders found by the engine.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 blunder} other{{count} blunders}}'**
  String gameDetailBlunders(int count);

  /// Screen title.
  ///
  /// In en, this message translates to:
  /// **'Opening tactics'**
  String get openingPuzzlesTitle;

  /// Button on the opening trainer: puzzles from games of this opening.
  ///
  /// In en, this message translates to:
  /// **'Tactics from this opening'**
  String get openingPuzzlesEntry;

  /// Under openingPuzzlesEntry.
  ///
  /// In en, this message translates to:
  /// **'Puzzles from real games of your lines'**
  String get openingPuzzlesEntrySubtitle;

  /// The task of a puzzle.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{White} other{Black}} to move. Find the best move.'**
  String openingPuzzlesPrompt(String side);

  /// After a right move when the line goes on.
  ///
  /// In en, this message translates to:
  /// **'Good. Keep going.'**
  String get openingPuzzlesKeepGoing;

  /// After a wrong move.
  ///
  /// In en, this message translates to:
  /// **'Not this one. Try again.'**
  String get openingPuzzlesWrong;

  /// After the last move of the solution.
  ///
  /// In en, this message translates to:
  /// **'Solved.'**
  String get openingPuzzlesSolved;

  /// After the solution was shown or found. moves is SAN.
  ///
  /// In en, this message translates to:
  /// **'Solution: {moves}'**
  String openingPuzzlesSolution(String moves);

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Show the solution'**
  String get openingPuzzlesShowSolution;

  /// Button: next puzzle.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get openingPuzzlesNext;

  /// Where the puzzle's game came from: a variation or opening name.
  ///
  /// In en, this message translates to:
  /// **'From {opening}'**
  String openingPuzzlesFrom(String opening);

  /// Tag: a puzzle tried before and not solved.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get openingPuzzlesAgain;

  /// Puzzles solved on this screen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 solved} other{{count} solved}}'**
  String openingPuzzlesSolvedCount(int count);

  /// Empty state title.
  ///
  /// In en, this message translates to:
  /// **'No puzzles for this opening yet'**
  String get openingPuzzlesEmptyTitle;

  /// Empty state message.
  ///
  /// In en, this message translates to:
  /// **'The puzzle collection has no tactics from games of these lines.'**
  String get openingPuzzlesEmptyMessage;

  /// When every puzzle of the opening is solved.
  ///
  /// In en, this message translates to:
  /// **'All puzzles solved'**
  String get openingPuzzlesDoneTitle;

  /// Under openingPuzzlesDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'You solved every puzzle of this opening.'**
  String get openingPuzzlesDoneMessage;

  /// An opening with more games than its numbers count: all games, then how many of the latest ones the numbers count.
  ///
  /// In en, this message translates to:
  /// **'{count} games · last {recent}'**
  String openingsRecentGames(int count, int recent);

  /// Button at the end of the overview once an online account's games are analysed; opens the choice of how many to load.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game loaded} other{{count} games loaded}}'**
  String overviewGamesLoaded(int count);

  /// Empty chat about a move of an opening line.
  ///
  /// In en, this message translates to:
  /// **'Ask about this move: why it is played, why not another move, what the plan is. The coach checks every move you name with the engine.'**
  String get openingCoachEmpty;

  /// One-tap question about a move of an opening line; also sent as the question.
  ///
  /// In en, this message translates to:
  /// **'Why this move?'**
  String get openingCoachWhy;

  /// Button on an opening of the openings page: the trainer at this opening.
  ///
  /// In en, this message translates to:
  /// **'Train'**
  String get openingsTrain;

  /// An opening the trainer has no lines for.
  ///
  /// In en, this message translates to:
  /// **'No lines to train for this opening yet.'**
  String get openingsNotTrained;

  /// Button on an opening without trainer lines: puzzles from games of the opening.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get openingsTactics;

  /// Button on an opening of the trainer: the openings page at this opening, with its games.
  ///
  /// In en, this message translates to:
  /// **'Your games'**
  String get openingTrainerFamilyGames;

  /// Overview: heading of the training card at the top.
  ///
  /// In en, this message translates to:
  /// **'Today\'s training'**
  String get overviewTrainingTitle;

  /// Overview: days in a row with training.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No streak yet} =1{1 day in a row} other{{count} days in a row}}'**
  String overviewTrainingStreak(int count);

  /// Overview training card: the exercises row.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get overviewTrainingExercises;

  /// Overview training card: exercises due again.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to repeat} other{{count} to repeat}}'**
  String overviewTrainingDue(int count);

  /// Overview training card: exercises not yet tried.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new} other{{count} new}}'**
  String overviewTrainingNew(int count);

  /// Overview training card: no exercises due or new.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get overviewTrainingNothingDue;

  /// Overview training card: opening families learned.
  ///
  /// In en, this message translates to:
  /// **'{learned} of {total} learned'**
  String overviewTrainingLearned(int learned, int total);

  /// Overview training card: opening moves due again.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 move to repeat} other{{count} moves to repeat}}'**
  String overviewTrainingMovesDue(int count);

  /// Overview training card: the button to the next thing to train.
  ///
  /// In en, this message translates to:
  /// **'Start training'**
  String get overviewTrainingStart;

  /// Overview training card: main button when exercises from the student's games are due or new.
  ///
  /// In en, this message translates to:
  /// **'Your mistakes'**
  String get overviewTrainingStartExercises;

  /// Overview training card: main button when opening moves are due.
  ///
  /// In en, this message translates to:
  /// **'Openings'**
  String get overviewTrainingStartOpenings;

  /// Overview training card: smaller button to tactics puzzles around the student's rating.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get overviewTrainingStartTactics;

  /// Overview training card: button to the bots, to play a game against one.
  ///
  /// In en, this message translates to:
  /// **'Play a bot'**
  String get overviewTrainingStartBot;

  /// Overview training card: the line under the bot button.
  ///
  /// In en, this message translates to:
  /// **'Plays like a human'**
  String get overviewTrainingBotStatus;

  /// Overview training card: the tactics rating and the longest streak.
  ///
  /// In en, this message translates to:
  /// **'{rating} · Best {best}'**
  String overviewTrainingTactics(int rating, int best);

  /// Overview training card: nothing due and nothing new.
  ///
  /// In en, this message translates to:
  /// **'All done for today. Come back tomorrow.'**
  String get overviewTrainingAllDone;

  /// New game tab: card to the bots.
  ///
  /// In en, this message translates to:
  /// **'Play a bot'**
  String get newGamePlayBot;

  /// New game tab: hint under the bots card.
  ///
  /// In en, this message translates to:
  /// **'Bots play like a person of the rating you pick, right on your device, even offline.'**
  String get newGamePlayBotHint;

  /// Bots screen title.
  ///
  /// In en, this message translates to:
  /// **'Bots'**
  String get botsTitle;

  /// Bots screen: nothing saved for this account.
  ///
  /// In en, this message translates to:
  /// **'No bots yet. Make one with the strength and opening you want to practise.'**
  String get botsEmpty;

  /// Bots screen: button to create a bot.
  ///
  /// In en, this message translates to:
  /// **'New bot'**
  String get botsCreate;

  /// Bots screen: loading failed.
  ///
  /// In en, this message translates to:
  /// **'Your bots could not be loaded.'**
  String get botsLoadFailed;

  /// Bots screen: edit button of a bot.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get botsEdit;

  /// A bot's strength.
  ///
  /// In en, this message translates to:
  /// **'Rating {elo}'**
  String botRating(int elo);

  /// A bot: the user plays White.
  ///
  /// In en, this message translates to:
  /// **'You play White'**
  String get botSideWhite;

  /// A bot: the user plays Black.
  ///
  /// In en, this message translates to:
  /// **'You play Black'**
  String get botSideBlack;

  /// A bot: the side is drawn each game.
  ///
  /// In en, this message translates to:
  /// **'Random colour'**
  String get botSideRandom;

  /// A bot without an opening.
  ///
  /// In en, this message translates to:
  /// **'No set opening'**
  String get botAnyOpening;

  /// Bot editor title for a new bot.
  ///
  /// In en, this message translates to:
  /// **'New bot'**
  String get botEditorNew;

  /// Bot editor title for an existing bot.
  ///
  /// In en, this message translates to:
  /// **'Edit bot'**
  String get botEditorEdit;

  /// Bot editor: name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get botName;

  /// Bot editor: rating slider label.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get botStrength;

  /// Bot editor: side picker label.
  ///
  /// In en, this message translates to:
  /// **'Your colour'**
  String get botSide;

  /// Bot editor: side White.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get botWhite;

  /// Bot editor: side Black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get botBlack;

  /// Bot editor: random side.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get botRandom;

  /// Bot editor: opening row label.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get botOpening;

  /// Bot editor: no opening chosen.
  ///
  /// In en, this message translates to:
  /// **'None: the bot plays its own moves from the start'**
  String get botOpeningNone;

  /// Bot editor: line row label.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get botLines;

  /// Bot editor: the bot picks among all lines of the opening.
  ///
  /// In en, this message translates to:
  /// **'Any line of {opening}'**
  String botLinesAll(String opening);

  /// Bot editor: line picker, the bot plays exactly the chosen line.
  ///
  /// In en, this message translates to:
  /// **'This line only'**
  String get botLineOnly;

  /// Bot editor: explains pinned line vs range.
  ///
  /// In en, this message translates to:
  /// **'With one line the bot always plays it. With a whole opening it picks a different line each game.'**
  String get botLinesHint;

  /// Opening picker: search field.
  ///
  /// In en, this message translates to:
  /// **'Search openings'**
  String get botOpeningSearch;

  /// Opening picker: openings from the user's games.
  ///
  /// In en, this message translates to:
  /// **'Your openings'**
  String get botYourOpenings;

  /// Opening picker: the whole list.
  ///
  /// In en, this message translates to:
  /// **'All openings'**
  String get botAllOpenings;

  /// Bot editor: save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get botSave;

  /// Bot editor: delete.
  ///
  /// In en, this message translates to:
  /// **'Delete bot'**
  String get botDelete;

  /// Bot editor: confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String botDeleteConfirm(String name);

  /// Bot dialogs: cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get botCancel;

  /// Bot editor: saving failed.
  ///
  /// In en, this message translates to:
  /// **'The bot could not be saved.'**
  String get botSaveFailed;

  /// Bots screen: start a game against the bot.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get botPlay;

  /// Bot game: the bot is choosing a move.
  ///
  /// In en, this message translates to:
  /// **'{name} is thinking…'**
  String botThinking(String name);

  /// Bot game: the user is to move.
  ///
  /// In en, this message translates to:
  /// **'Your move'**
  String get botYourMove;

  /// Bot game: resign button.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get botResign;

  /// Bot game: resign confirmation.
  ///
  /// In en, this message translates to:
  /// **'Resign this game?'**
  String get botResignConfirm;

  /// Bot game over: the user won.
  ///
  /// In en, this message translates to:
  /// **'You won'**
  String get botWon;

  /// Bot game over: the user lost.
  ///
  /// In en, this message translates to:
  /// **'You lost'**
  String get botLost;

  /// Bot game over: draw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get botDraw;

  /// Bot game over: reason.
  ///
  /// In en, this message translates to:
  /// **'Checkmate'**
  String get botEndCheckmate;

  /// Bot game over: reason.
  ///
  /// In en, this message translates to:
  /// **'Stalemate'**
  String get botEndStalemate;

  /// Bot game over: reason.
  ///
  /// In en, this message translates to:
  /// **'Not enough material to mate'**
  String get botEndInsufficient;

  /// Bot game over: reason.
  ///
  /// In en, this message translates to:
  /// **'Threefold repetition'**
  String get botEndRepetition;

  /// Bot game over: reason.
  ///
  /// In en, this message translates to:
  /// **'Fifty moves without a capture or pawn move'**
  String get botEndFiftyMoves;

  /// Bot game over: reason.
  ///
  /// In en, this message translates to:
  /// **'Resigned'**
  String get botEndResigned;

  /// Bot game over: submit the game for analysis (counts toward the limit).
  ///
  /// In en, this message translates to:
  /// **'Save and analyse'**
  String get botAnalyse;

  /// Bot game over: store the game without analysis.
  ///
  /// In en, this message translates to:
  /// **'Save only'**
  String get botSaveOnly;

  /// Bot game over: new game against the same bot.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get botPlayAgain;

  /// Bot game: the network failed.
  ///
  /// In en, this message translates to:
  /// **'The bot could not move. Please try again later.'**
  String get botEngineFailed;

  /// Bot game: leaving an unfinished game.
  ///
  /// In en, this message translates to:
  /// **'Leave the game?'**
  String get botLeaveConfirm;

  /// Bot game: confirm leaving.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get botLeave;

  /// The event name stored with a bot game.
  ///
  /// In en, this message translates to:
  /// **'Bot game'**
  String get botEventName;

  /// Openings: button to make a bot that plays this opening.
  ///
  /// In en, this message translates to:
  /// **'Play a bot'**
  String get openingsPlayBot;

  /// Bot game: the user's row under the board.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get botYou;

  /// Bot game: the board shows an earlier position; the arrows lead back to the game.
  ///
  /// In en, this message translates to:
  /// **'Looking at an earlier move'**
  String get botViewingEarlier;

  /// Games list: tag of a game played against a bot in the app.
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get libraryBotGame;

  /// Games list: filter chip showing only games played against a bot.
  ///
  /// In en, this message translates to:
  /// **'Bot games'**
  String get libraryFilterBots;

  /// Openings overview: label under the number of games won with an opening.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get openingsWins;

  /// Openings overview: label under the number of drawn games.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get openingsDraws;

  /// Openings overview: label under the number of games lost.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get openingsLosses;

  /// Openings overview: the next milestone of games to play with an opening.
  ///
  /// In en, this message translates to:
  /// **'Goal: {goal} games'**
  String openingsGoalGames(int goal);

  /// Openings overview: games played so far toward the goal.
  ///
  /// In en, this message translates to:
  /// **'{games} of {goal}'**
  String openingsGoalProgress(int games, int goal);

  /// Openings overview: games still missing to the goal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more game to reach it} other{{count} more games to reach it}}'**
  String openingsGoalLeft(int count);

  /// Openings overview: screen-reader label of the small board showing an opening's position.
  ///
  /// In en, this message translates to:
  /// **'Position of the {name}'**
  String openingsPositionLabel(String name);

  /// Openings overview: row at the bottom of an opening's card that opens its games, accuracy and theory numbers.
  ///
  /// In en, this message translates to:
  /// **'Games and details'**
  String get openingsGamesAndDetails;

  /// Openings overview: label beside the player's accuracy in an opening's first moves, shown as a large percentage with a bar.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get openingsAccuracyLabel;

  /// Title of the endgames panel in the Learn tab and of the endgames screen.
  ///
  /// In en, this message translates to:
  /// **'Endgames'**
  String get learnEndgamesTitle;

  /// Subtitle of the endgames panel in the Learn tab.
  ///
  /// In en, this message translates to:
  /// **'How you play your endgames: rook endings, pawn endings and more'**
  String get learnEndgamesSubtitle;

  /// Endgames screen: name of the endgame topic 'endgame'.
  ///
  /// In en, this message translates to:
  /// **'All endgames'**
  String get endgameTopicEndgame;

  /// Endgames screen: one line on what to know in the endgame topic 'endgame'.
  ///
  /// In en, this message translates to:
  /// **'Every endgame of your games together: did you keep what you had?'**
  String get endgameTopicEndgameTip;

  /// Endgames screen: name of the endgame topic 'queen_mate'.
  ///
  /// In en, this message translates to:
  /// **'Mate with the queen'**
  String get endgameTopicQueenMate;

  /// Endgames screen: one line on what to know in the endgame topic 'queen_mate'.
  ///
  /// In en, this message translates to:
  /// **'Drive the king to the edge with the queen, without stalemate.'**
  String get endgameTopicQueenMateTip;

  /// Endgames screen: name of the endgame topic 'rook_mate'.
  ///
  /// In en, this message translates to:
  /// **'Mate with the rook'**
  String get endgameTopicRookMate;

  /// Endgames screen: one line on what to know in the endgame topic 'rook_mate'.
  ///
  /// In en, this message translates to:
  /// **'King and rook push the king to the edge, rank by rank.'**
  String get endgameTopicRookMateTip;

  /// Endgames screen: name of the endgame topic 'square_rule'.
  ///
  /// In en, this message translates to:
  /// **'The square rule'**
  String get endgameTopicSquareRule;

  /// Endgames screen: one line on what to know in the endgame topic 'square_rule'.
  ///
  /// In en, this message translates to:
  /// **'If the king reaches the passed pawn\'s square, it catches the pawn.'**
  String get endgameTopicSquareRuleTip;

  /// Endgames screen: name of the endgame topic 'king_pawn'.
  ///
  /// In en, this message translates to:
  /// **'King and pawn against king'**
  String get endgameTopicKingPawn;

  /// Endgames screen: one line on what to know in the endgame topic 'king_pawn'.
  ///
  /// In en, this message translates to:
  /// **'Opposition and key squares decide between win and draw.'**
  String get endgameTopicKingPawnTip;

  /// Endgames screen: name of the endgame topic 'stalemate_trap'.
  ///
  /// In en, this message translates to:
  /// **'Stalemate trap'**
  String get endgameTopicStalemateTrap;

  /// Endgames screen: one line on what to know in the endgame topic 'stalemate_trap'.
  ///
  /// In en, this message translates to:
  /// **'Before every move, check that the opponent still has a move.'**
  String get endgameTopicStalemateTrapTip;

  /// Endgames screen: name of the endgame topic 'queen_vs_pawn'.
  ///
  /// In en, this message translates to:
  /// **'Queen against pawn'**
  String get endgameTopicQueenVsPawn;

  /// Endgames screen: one line on what to know in the endgame topic 'queen_vs_pawn'.
  ///
  /// In en, this message translates to:
  /// **'The queen beats centre and knight pawns; bishop and rook pawns often draw.'**
  String get endgameTopicQueenVsPawnTip;

  /// Endgames screen: name of the endgame topic 'pawn_endgame'.
  ///
  /// In en, this message translates to:
  /// **'Pawn endgames'**
  String get endgameTopicPawnEndgame;

  /// Endgames screen: one line on what to know in the endgame topic 'pawn_endgame'.
  ///
  /// In en, this message translates to:
  /// **'Count tempi: the outside passed pawn, breakthroughs, triangulation.'**
  String get endgameTopicPawnEndgameTip;

  /// Endgames screen: name of the endgame topic 'knight_vs_pawn'.
  ///
  /// In en, this message translates to:
  /// **'Knight against pawn'**
  String get endgameTopicKnightVsPawn;

  /// Endgames screen: one line on what to know in the endgame topic 'knight_vs_pawn'.
  ///
  /// In en, this message translates to:
  /// **'The knight stops the pawn; the rook pawn is the hard case.'**
  String get endgameTopicKnightVsPawnTip;

  /// Endgames screen: name of the endgame topic 'rook_vs_pawn'.
  ///
  /// In en, this message translates to:
  /// **'Rook against pawn'**
  String get endgameTopicRookVsPawn;

  /// Endgames screen: one line on what to know in the endgame topic 'rook_vs_pawn'.
  ///
  /// In en, this message translates to:
  /// **'Count the moves and cut off the enemy king.'**
  String get endgameTopicRookVsPawnTip;

  /// Endgames screen: name of the endgame topic 'wrong_rook_pawn'.
  ///
  /// In en, this message translates to:
  /// **'Wrong rook pawn'**
  String get endgameTopicWrongRookPawn;

  /// Endgames screen: one line on what to know in the endgame topic 'wrong_rook_pawn'.
  ///
  /// In en, this message translates to:
  /// **'If the bishop does not control the promotion square, it is a draw.'**
  String get endgameTopicWrongRookPawnTip;

  /// Endgames screen: name of the endgame topic 'lucena'.
  ///
  /// In en, this message translates to:
  /// **'Lucena position'**
  String get endgameTopicLucena;

  /// Endgames screen: one line on what to know in the endgame topic 'lucena'.
  ///
  /// In en, this message translates to:
  /// **'Build a bridge: the rook shields the king from the checks.'**
  String get endgameTopicLucenaTip;

  /// Endgames screen: name of the endgame topic 'philidor'.
  ///
  /// In en, this message translates to:
  /// **'Philidor position'**
  String get endgameTopicPhilidor;

  /// Endgames screen: one line on what to know in the endgame topic 'philidor'.
  ///
  /// In en, this message translates to:
  /// **'The rook holds the third rank, then checks from behind.'**
  String get endgameTopicPhilidorTip;

  /// Endgames screen: name of the endgame topic 'rook_endgame'.
  ///
  /// In en, this message translates to:
  /// **'Rook endgames'**
  String get endgameTopicRookEndgame;

  /// Endgames screen: one line on what to know in the endgame topic 'rook_endgame'.
  ///
  /// In en, this message translates to:
  /// **'Keep the rook active; rooks belong behind passed pawns.'**
  String get endgameTopicRookEndgameTip;

  /// Endgames screen: name of the endgame topic 'opposite_bishops'.
  ///
  /// In en, this message translates to:
  /// **'Opposite-coloured bishops'**
  String get endgameTopicOppositeBishops;

  /// Endgames screen: one line on what to know in the endgame topic 'opposite_bishops'.
  ///
  /// In en, this message translates to:
  /// **'Often a draw: the defender builds a fortress.'**
  String get endgameTopicOppositeBishopsTip;

  /// Endgames screen: name of the endgame topic 'queen_endgame'.
  ///
  /// In en, this message translates to:
  /// **'Queen endgames'**
  String get endgameTopicQueenEndgame;

  /// Endgames screen: one line on what to know in the endgame topic 'queen_endgame'.
  ///
  /// In en, this message translates to:
  /// **'Perpetual check is always in the air: shelter your king.'**
  String get endgameTopicQueenEndgameTip;

  /// Endgames screen: line under the title.
  ///
  /// In en, this message translates to:
  /// **'Endgames in {endgames} of {games} analysed games'**
  String endgamesSummary(int endgames, int games);

  /// Endgames screen: how often the player's games reached this endgame topic.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reached once} other{Reached {count} times}}'**
  String endgamesReached(int count);

  /// Endgames screen: label beside the large percentage of games where the player kept the value of the position (a win stayed a win, a draw did not become a loss).
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get endgamesKeptLabel;

  /// Endgames screen: of the games that entered the topic winning, how many were still winning at its end.
  ///
  /// In en, this message translates to:
  /// **'Wins converted: {done} of {total}'**
  String endgamesConverted(int done, int total);

  /// Endgames screen: of the games that entered the topic level, how many were not lost at its end.
  ///
  /// In en, this message translates to:
  /// **'Level positions held: {done} of {total}'**
  String endgamesHeld(int done, int total);

  /// Endgames screen: of the games that entered the topic losing, how many were drawn or won at its end.
  ///
  /// In en, this message translates to:
  /// **'Lost positions saved: {done} of {total}'**
  String endgamesSaved(int done, int total);

  /// Endgames screen: games with at least one move that made the endgame worse.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Errors in 1 game} other{Errors in {count} games}}'**
  String endgamesErrors(int count);

  /// Endgames screen: games whose endgames could not be computed yet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game is still being evaluated. Pull down to refresh.} other{{count} games are still being evaluated. Pull down to refresh.}}'**
  String endgamesPending(int count);

  /// Endgames screen: title when no analysed game reached an endgame.
  ///
  /// In en, this message translates to:
  /// **'No endgames yet'**
  String get endgamesEmptyTitle;

  /// Endgames screen: message when no analysed game reached an endgame.
  ///
  /// In en, this message translates to:
  /// **'Once an analysed game reaches an endgame, you see here how you played it.'**
  String get endgamesEmptyMessage;

  /// Endgames screen: the position's value for the player, winning.
  ///
  /// In en, this message translates to:
  /// **'Win'**
  String get endgamesValueWin;

  /// Endgames screen: the position's value for the player, level.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get endgamesValueDraw;

  /// Endgames screen: the position's value for the player, losing.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get endgamesValueLoss;

  /// Endgames screen: a game's value at the start and at the end of the endgame topic, e.g. 'Win → Draw'.
  ///
  /// In en, this message translates to:
  /// **'{entry} → {exit}'**
  String endgamesChange(String entry, String exit);

  /// Endgames screen: row at the bottom of a topic's card that opens the games where it came up.
  ///
  /// In en, this message translates to:
  /// **'Your games'**
  String get endgamesShowGames;

  /// Link from a focus point of the coach plan to the endgames.
  ///
  /// In en, this message translates to:
  /// **'See the endgames'**
  String get coachPlanOpenEndgames;

  /// Endgames screen: after a game's result, when its endgame was graded exactly by the endgame tablebase (all positions with five pieces or fewer).
  ///
  /// In en, this message translates to:
  /// **'checked exactly'**
  String get endgamesExact;

  /// Title of the endgame trainer screen.
  ///
  /// In en, this message translates to:
  /// **'Endgame trainer'**
  String get endgameTrainerTitle;

  /// Button on the endgames screen that opens the trainer.
  ///
  /// In en, this message translates to:
  /// **'Train endgames'**
  String get endgameTrainerEntry;

  /// Line under the trainer button.
  ///
  /// In en, this message translates to:
  /// **'Textbook positions against a perfect opponent, and tactics'**
  String get endgameTrainerEntrySubtitle;

  /// Endgame trainer: drills due now in a topic.
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String endgameTrainerDue(int count);

  /// Endgame trainer: drills in a topic.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 position} other{{count} positions}}'**
  String endgameTrainerPositions(int count);

  /// Endgame trainer: a topic has tactics puzzles.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get endgameTrainerTactics;

  /// Endgame topic screen: heading of the short lesson.
  ///
  /// In en, this message translates to:
  /// **'The idea'**
  String get endgameTrainerIdea;

  /// Endgame topic screen: heading of the drill positions.
  ///
  /// In en, this message translates to:
  /// **'Play it out'**
  String get endgameTrainerPlayOut;

  /// Endgame topic screen: button to the topic's puzzles.
  ///
  /// In en, this message translates to:
  /// **'Tactics puzzles'**
  String get endgameTrainerPuzzles;

  /// Goal of a drill: play to checkmate.
  ///
  /// In en, this message translates to:
  /// **'Checkmate'**
  String get endgameGoalMate;

  /// Goal of a drill: win.
  ///
  /// In en, this message translates to:
  /// **'Win: promote or reach a basic mate'**
  String get endgameGoalWin;

  /// Goal of a drill: hold the draw.
  ///
  /// In en, this message translates to:
  /// **'Hold the draw for {moves} moves'**
  String endgameGoalDraw(int moves);

  /// Drill never tried.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get endgameDrillNew;

  /// Drill due now.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get endgameDrillDueNow;

  /// Drill due later; when is like 'tomorrow' or 'on Nov 3'.
  ///
  /// In en, this message translates to:
  /// **'Again {when}'**
  String endgameDrillAgain(String when);

  /// Play-out: at the start and after each reply.
  ///
  /// In en, this message translates to:
  /// **'You play {side, select, white{White} other{Black}}. Your move.'**
  String endgameDrillPrompt(String side);

  /// Play-out, draw goal: moves still to hold.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more move to hold} other{{count} more moves to hold}}'**
  String endgameDrillMovesLeft(int count);

  /// Play-out: the move turned a win into a draw or loss.
  ///
  /// In en, this message translates to:
  /// **'That throws the win.'**
  String get endgameDrillThrownWin;

  /// Play-out: the move turned a draw into a loss.
  ///
  /// In en, this message translates to:
  /// **'That loses.'**
  String get endgameDrillThrownDraw;

  /// Play-out: the moves that kept the result, in SAN.
  ///
  /// In en, this message translates to:
  /// **'Better: {moves}'**
  String endgameDrillBetter(String moves);

  /// Play-out: take the move back and try another.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get endgameDrillTryAgain;

  /// Play-out: back to the start position.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get endgameDrillRestart;

  /// Play-out: the student mated.
  ///
  /// In en, this message translates to:
  /// **'Checkmate!'**
  String get endgameDrillCheckmate;

  /// Play-out: promotion or a basic mate reached, still winning.
  ///
  /// In en, this message translates to:
  /// **'Won: the rest is a basic mate.'**
  String get endgameDrillConverted;

  /// Play-out: the draw was held.
  ///
  /// In en, this message translates to:
  /// **'Draw held.'**
  String get endgameDrillHeld;

  /// Play-out: the game ended in a draw.
  ///
  /// In en, this message translates to:
  /// **'Draw.'**
  String get endgameDrillDraw;

  /// Play-out: to the next drill of the topic.
  ///
  /// In en, this message translates to:
  /// **'Next position'**
  String get endgameDrillNext;

  /// Play-out: the server did not answer.
  ///
  /// In en, this message translates to:
  /// **'The move could not be checked. Try again.'**
  String get endgameDrillError;

  /// Endgame puzzles: empty state message.
  ///
  /// In en, this message translates to:
  /// **'No puzzles for this topic yet.'**
  String get endgamePuzzlesEmpty;

  /// Endgame topic: heading of the numbered steps.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get endgameLessonStepsTitle;

  /// Endgame topic: heading of the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Typical mistake'**
  String get endgameLessonMistakeTitle;

  /// Endgame topic: heading of the example position.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get endgameLessonExampleTitle;

  /// Endgame lesson, QueenMate: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Box the king in with the queen alone: put it a knight\'s move away from the king and follow each king move, so the box shrinks.\nOnce the king is on the edge, stop and bring your own king up.\nMate with the queen on the edge, protected by your king or with your king opposite.'**
  String get endgameLessonQueenMateSteps;

  /// Endgame lesson, QueenMate: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Stalemate. When the lone king has one or two squares left, check before every queen move that it still has a move.'**
  String get endgameLessonQueenMateMistake;

  /// Endgame lesson, QueenMate: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Qc8 is mate. Qc7 would be stalemate.'**
  String get endgameLessonQueenMateExample;

  /// Endgame lesson, RookMate: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Cut the king off with the rook along a rank or file.\nBring your king up until the kings stand opposite each other, one square between them.\nWhen they stand opposite, check from the side: the king has to step back.\nWhen the king steps aside instead, make a waiting move with the rook along its line.\nRepeat until the king is on the edge; the check there is mate.'**
  String get endgameLessonRookMateSteps;

  /// Endgame lesson, RookMate: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Checking when the kings do not stand opposite, or leaving the rook unprotected next to the enemy king.'**
  String get endgameLessonRookMateMistake;

  /// Endgame lesson, RookMate: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'The kings stand opposite: Ra8 is mate.'**
  String get endgameLessonRookMateExample;

  /// Endgame lesson, SquareRule: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Draw a square from the passed pawn to its promotion rank: each side is as long as the pawn\'s way to the promotion square.\nIf the defending king can step into the square, it catches the pawn.\nIf it cannot, the pawn queens, unless its own king blocks it.\nA pawn on its starting rank may move two squares: count its square from the next rank.'**
  String get endgameLessonSquareRuleSteps;

  /// Endgame lesson, SquareRule: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Playing any other move first. One tempo decides the race.'**
  String get endgameLessonSquareRuleMistake;

  /// Endgame lesson, SquareRule: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Black to move: only Ke5 draws, stepping into the square of the b-pawn.'**
  String get endgameLessonSquareRuleExample;

  /// Endgame lesson, KingPawn: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Put your king in front of the pawn, not behind it.\nAim for the key squares: two ranks in front of the pawn; from the fifth rank on, also one rank in front.\nWhen the kings face each other, the side that does not have to move has the opposition.\nDefending: stay in front of the pawn and step straight back, so you can take the opposition again.\nA rook pawn is a draw once the defending king reaches the corner.'**
  String get endgameLessonKingPawnSteps;

  /// Endgame lesson, KingPawn: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Pushing the pawn too early. With your king in front, the pawn can wait.'**
  String get endgameLessonKingPawnMistake;

  /// Endgame lesson, KingPawn: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Only Kd5 wins: the king goes in front of the pawn, to a key square.'**
  String get endgameLessonKingPawnExample;

  /// Endgame lesson, QueenVsPawn: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Check or attack the pawn so the king has to step in front of it.\nEach time it does, your king gets a free move closer.\nRepeat until your king helps to win the pawn or to mate.\nAgainst a centre or knight pawn this always wins.\nAgainst a rook or bishop pawn the defender uses stalemate in the corner: usually a draw, unless your king is already close.'**
  String get endgameLessonQueenVsPawnSteps;

  /// Endgame lesson, QueenVsPawn: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Checking at random. Every check should drive the king onto the pawn\'s promotion square.'**
  String get endgameLessonQueenVsPawnMistake;

  /// Endgame lesson, QueenVsPawn: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'A centre pawn loses: White starts with a check, Qg2+, Qh2+ or Qg4+.'**
  String get endgameLessonQueenVsPawnExample;

  /// Endgame lesson, PawnEndgame: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Count before you trade into a pawn ending: there is no way back.\nBring your king to the centre first; in a pawn ending it is your strongest piece.\nAn outside passed pawn wins: it pulls the enemy king away, and your king takes the pawns on the other side.\nPawns facing each other: a breakthrough can make a passed pawn. Count whether it queens first.\nWith three king moves around a square (triangulation) you hand the move to your opponent.'**
  String get endgameLessonPawnEndgameSteps;

  /// Endgame lesson, PawnEndgame: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Trading the last pieces into a lost pawn ending, or pushing pawns before your king is in place.'**
  String get endgameLessonPawnEndgameMistake;

  /// Endgame lesson, PawnEndgame: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'The breakthrough: only b6 wins. Whatever Black takes, a white pawn queens.'**
  String get endgameLessonPawnEndgameExample;

  /// Endgame lesson, KnightVsPawn: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'The knight stops a pawn best from in front, on the promotion square or the square before it.\nCount the knight moves to the pawn\'s path: if the knight gets there in time, it holds.\nA rook pawn is the hard case: near the edge the knight has few squares.\nWith your king close, the knight usually wins the pawn.'**
  String get endgameLessonKnightVsPawnSteps;

  /// Endgame lesson, KnightVsPawn: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Chasing the pawn from behind. Head for its path, ahead of it.'**
  String get endgameLessonKnightVsPawnMistake;

  /// Endgame lesson, KnightVsPawn: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Only Nd6 holds: from there the knight reaches the pawn\'s path in time.'**
  String get endgameLessonKnightVsPawnExample;

  /// Endgame lesson, RookVsPawn: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Count: how many moves does the pawn need, and how many does your king need to reach it?\nCut the enemy king off from the pawn with the rook.\nThe rook is strongest behind the pawn.\nIf your king is in time, the rook wins; if not, it is often a draw, and sometimes the pawn even wins.'**
  String get endgameLessonRookVsPawnSteps;

  /// Endgame lesson, RookVsPawn: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Checking the king from the front: it walks forward beside its pawn.'**
  String get endgameLessonRookVsPawnMistake;

  /// Endgame lesson, RookVsPawn: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Only Rf7 wins: the rook goes behind the pawn.'**
  String get endgameLessonRookVsPawnExample;

  /// Endgame lesson, WrongRookPawn: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'A rook pawn with a bishop that does not control the promotion square: if the defending king reaches the corner, it is a draw.\nDefending: run to the corner; once there, the king cannot be driven out.\nAttacking: keep the king out of the corner with your own king; the bishop cannot do it alone.'**
  String get endgameLessonWrongRookPawnSteps;

  /// Endgame lesson, WrongRookPawn: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Defending: going after the pawn instead of the corner.'**
  String get endgameLessonWrongRookPawnMistake;

  /// Endgame lesson, WrongRookPawn: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Black to move: only Kf7 draws. The king heads for h8, a square the bishop cannot control.'**
  String get endgameLessonWrongRookPawnExample;

  /// Endgame lesson, Lucena: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'The position: your king on the promotion square, the pawn on the seventh rank, the enemy king cut off by your rook, the enemy rook checking from the side.\nPut your rook on the fourth rank.\nBring the king out towards your rook.\nWhen the checks come, the rook blocks them: that is the bridge.'**
  String get endgameLessonLucenaSteps;

  /// Endgame lesson, Lucena: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Bringing the king out before the rook is ready: the checks never end.'**
  String get endgameLessonLucenaMistake;

  /// Endgame lesson, Lucena: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Rd4 prepares the bridge: the king walks out, and the rook blocks the checks on b4.'**
  String get endgameLessonLucenaExample;

  /// Endgame lesson, Philidor: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Defending rook against rook and pawn: keep your king on the promotion square or in front of the pawn.\nYour rook holds your third rank, so the enemy king cannot come forward.\nWhen the pawn steps onto that rank, the king loses its shelter: now check from behind, from your first rank.'**
  String get endgameLessonPhilidorSteps;

  /// Endgame lesson, Philidor: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Leaving the third rank too early, or waiting passively on the back rank: the enemy king comes forward and you get a lost Lucena.'**
  String get endgameLessonPhilidorMistake;

  /// Endgame lesson, Philidor: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Black holds: the rook keeps the sixth rank. Once the pawn steps to e6, the rook checks from behind.'**
  String get endgameLessonPhilidorExample;

  /// Endgame lesson, RookEndgame: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'An active rook is worth a pawn: attack pawns, cut the king off, check from far away.\nRooks belong behind passed pawns, your own and the enemy\'s.\nCut the enemy king off from your passed pawn.\nDefending, keep the rook active rather than tied to a pawn.\nMany rook endgames a pawn up are drawn: count before you trade.'**
  String get endgameLessonRookEndgameSteps;

  /// Endgame lesson, RookEndgame: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'A passive rook, in front of the pawn or tied to defence.'**
  String get endgameLessonRookEndgameMistake;

  /// Endgame lesson, RookEndgame: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Only Rh4 wins: the rook goes behind the passed pawn.'**
  String get endgameLessonRookEndgameExample;

  /// Endgame lesson, OppositeBishops: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'With opposite-coloured bishops, even two pawns up is often a draw.\nDefending: block the passed pawns on squares of your bishop\'s colour; the other bishop can never attack them.\nAttacking: you need passed pawns far apart, so the king and bishop cannot stop both.\nWith other pieces still on the board, the attacker is stronger: the bishop hits squares the other cannot defend.'**
  String get endgameLessonOppositeBishopsSteps;

  /// Endgame lesson, OppositeBishops: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Defending: putting your pawns on squares the enemy bishop attacks.'**
  String get endgameLessonOppositeBishopsMistake;

  /// Endgame lesson, OppositeBishops: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Black to move: only Ke8 holds. The king goes to block the pawn.'**
  String get endgameLessonOppositeBishopsExample;

  /// Endgame lesson, QueenEndgame: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Look for checks first: perpetual check saves many lost queen endings.\nShelter your own king from checks before you push.\nA far advanced passed pawn counts more than material.\nCentralise the queen; from the centre it reaches both wings.'**
  String get endgameLessonQueenEndgameSteps;

  /// Endgame lesson, QueenEndgame: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'A king without cover: the opponent checks forever, or wins material with a fork.'**
  String get endgameLessonQueenEndgameMistake;

  /// Endgame lesson, QueenEndgame: caption of the example position (verified with the tablebase or Stockfish).
  ///
  /// In en, this message translates to:
  /// **'Black to move: only Qg5+ holds. Black checks, and keeps checking.'**
  String get endgameLessonQueenEndgameExample;

  /// Endgame lesson, Endgame: the steps, one per line.
  ///
  /// In en, this message translates to:
  /// **'Activate your king: in the endgame it is a strong piece.\nMake a passed pawn and push it.\nAhead, trade pieces; behind, trade pawns.\nTwo weaknesses: one weakness can be defended, two usually cannot.\nThere is time: think in plans and count moves.'**
  String get endgameLessonEndgameSteps;

  /// Endgame lesson, Endgame: the typical mistake.
  ///
  /// In en, this message translates to:
  /// **'Rushing. Most endgames are lost by a quick move, not by a lack of knowledge.'**
  String get endgameLessonEndgameMistake;

  /// Info dialog of the levels page.
  ///
  /// In en, this message translates to:
  /// **'Each lane levels up from your own work: training steps, cards learned, games reviewed, mistakes proven fixed in your games. A level costs a little more than the one before, up to 99. Discipline counts the days you trained in the last 99, so it falls when you pause. Every ten levels the emblem changes.'**
  String get rewardsInfoMessage;

  /// Section above the radar of the seven lanes.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get rewardsBalanceTitle;

  /// Button on the radar card: shares the radar as an image.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get rewardsShareButton;

  /// Shown when the radar image could not be made or shared.
  ///
  /// In en, this message translates to:
  /// **'Sharing didn\'t work. Please try again.'**
  String get rewardsShareFailed;

  /// Button under the share card preview: opens the system share sheet.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get rewardsShareSend;

  /// Text sent along with the share card image.
  ///
  /// In en, this message translates to:
  /// **'Check out my chess stats! Train with me on Bogner Chess: {url}'**
  String rewardsShareText(String url);

  /// Headline on the shared image, above the radar.
  ///
  /// In en, this message translates to:
  /// **'My chess stats'**
  String get rewardsShareCardTitle;

  /// Footer of the shared image, followed by the app link.
  ///
  /// In en, this message translates to:
  /// **'Train with me. Get the app:'**
  String get rewardsShareCardCta;

  /// Section above the seven lane cards.
  ///
  /// In en, this message translates to:
  /// **'Lanes'**
  String get rewardsLanesTitle;

  /// Section of the earned milestones, newest first.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get rewardsEarnedTitle;

  /// Section of the milestones not earned yet.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get rewardsOpenTitle;

  /// Earned section while empty.
  ///
  /// In en, this message translates to:
  /// **'Your first milestone comes with your training.'**
  String get rewardsNoneEarned;

  /// Tag on a milestone shown for the first time.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get rewardsNew;

  /// Screen reader label of a lane.
  ///
  /// In en, this message translates to:
  /// **'{lane}, level {level}'**
  String rewardsLaneA11y(String lane, int level);

  /// The level of a lane.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String rewardsLevel(int level);

  /// Points of a lane towards its next level.
  ///
  /// In en, this message translates to:
  /// **'{points} of {next} points'**
  String rewardsLevelPoints(int points, int next);

  /// A lane at level 99.
  ///
  /// In en, this message translates to:
  /// **'Top level · {points} points'**
  String rewardsTopLevel(int points);

  /// Discipline lane: days trained in the last 99.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 of the last 99 days} other{{days} of the last 99 days}}'**
  String rewardsDisciplineDays(int days);

  /// Link from the overview's level strip to the levels page.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get rewardsStripAll;

  /// Lane explainer sheet: heading above what the lane measures.
  ///
  /// In en, this message translates to:
  /// **'What it shows'**
  String get rewardsMeasuresTitle;

  /// Lane explainer sheet: heading above how to earn points.
  ///
  /// In en, this message translates to:
  /// **'How to level up'**
  String get rewardsHowTitle;

  /// What the Strength lane measures.
  ///
  /// In en, this message translates to:
  /// **'How rarely you lose material or let a tactic through: hanging pieces, ignored threats, missed tactics and punishments.'**
  String get rewardsLaneStrengthMeaning;

  /// How to earn Strength points.
  ///
  /// In en, this message translates to:
  /// **'Train the exercises from your own mistakes of these kinds. Each time a position moves up a box: 1 point. A mistake proven fixed in your games: 25 points.'**
  String get rewardsLaneStrengthHow;

  /// What the Vision lane measures.
  ///
  /// In en, this message translates to:
  /// **'How well you judge the position: trades, king safety, plans.'**
  String get rewardsLaneVisionMeaning;

  /// How to earn Vision points.
  ///
  /// In en, this message translates to:
  /// **'Train the exercises from your trade, king safety and positional mistakes. Each time a position moves up a box: 1 point. A mistake proven fixed in your games: 25 points.'**
  String get rewardsLaneVisionHow;

  /// What the Knowledge lane measures.
  ///
  /// In en, this message translates to:
  /// **'How well you know your openings.'**
  String get rewardsLaneKnowledgeMeaning;

  /// How to earn Knowledge points.
  ///
  /// In en, this message translates to:
  /// **'Learn your repertoire in the opening trainer: 2 points per position learned. Exercises from your opening mistakes: 1 point per step up a box, 25 when the mistake is proven fixed.'**
  String get rewardsLaneKnowledgeHow;

  /// What the Precision lane measures.
  ///
  /// In en, this message translates to:
  /// **'How safely you handle endgames.'**
  String get rewardsLanePrecisionMeaning;

  /// How to earn Precision points.
  ///
  /// In en, this message translates to:
  /// **'Play the endgame drills and the exercises from your endgame mistakes: 1 point each time one moves up a box, 25 when an endgame mistake is proven fixed.'**
  String get rewardsLanePrecisionHow;

  /// What the Wisdom lane measures.
  ///
  /// In en, this message translates to:
  /// **'How much you learn from your own games.'**
  String get rewardsLaneWisdomMeaning;

  /// How to earn Wisdom points.
  ///
  /// In en, this message translates to:
  /// **'Open an analysed game and step through every key moment of its review: 10 points per game, once per game. An analysis you never looked at counts nothing.'**
  String get rewardsLaneWisdomHow;

  /// What the Battle lane measures.
  ///
  /// In en, this message translates to:
  /// **'How you fight in your games.'**
  String get rewardsLaneBattleMeaning;

  /// How to earn Battle points: not yet.
  ///
  /// In en, this message translates to:
  /// **'Not counted yet. It will come from your games themselves.'**
  String get rewardsLaneBattleHow;

  /// What the Discipline lane measures.
  ///
  /// In en, this message translates to:
  /// **'How regularly you train: the days you trained in the last 99.'**
  String get rewardsLaneDisciplineMeaning;

  /// How Discipline rises.
  ///
  /// In en, this message translates to:
  /// **'Solve at least one exercise, endgame drill or opening card on a day and it counts. Days older than 99 drop out, so the level falls when you pause.'**
  String get rewardsLaneDisciplineHow;

  /// Points still missing to the next level.
  ///
  /// In en, this message translates to:
  /// **'{points, plural, =1{1 more point to level {level}} other{{points} more points to level {level}}}'**
  String rewardsToNext(int points, int level);

  /// Exercise: after the solve, the engine's line goes on and the student plays the next move.
  ///
  /// In en, this message translates to:
  /// **'Keep going: what comes next?'**
  String get exercisesLinePrompt;

  /// Exercise line: the student's move was not the engine's; the arrow shows it.
  ///
  /// In en, this message translates to:
  /// **'Not that one. The engine plays {san} here.'**
  String exercisesLineMissed(String san);

  /// Exercise line played to its end.
  ///
  /// In en, this message translates to:
  /// **'That\'s the idea of the move.'**
  String get exercisesLineDone;

  /// Learn tab panel: the general tactics trainer.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get learnTacticsTitle;

  /// Learn tab panel subtitle.
  ///
  /// In en, this message translates to:
  /// **'Puzzles by theme and rating; they count for your Strength'**
  String get learnTacticsSubtitle;

  /// Tactics trainer title.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get tacticsTitle;

  /// Tactics setup: the rating range of the puzzles.
  ///
  /// In en, this message translates to:
  /// **'Puzzle rating'**
  String get tacticsRatingTitle;

  /// Tactics setup: the chosen rating range.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max}'**
  String tacticsRatingRange(int min, int max);

  /// Tactics setup: start with every theme mixed.
  ///
  /// In en, this message translates to:
  /// **'Random puzzles'**
  String get tacticsRandomTitle;

  /// Tactics setup: what random means.
  ///
  /// In en, this message translates to:
  /// **'Every theme mixed, in your rating range'**
  String get tacticsRandomSubtitle;

  /// Tactics setup: heading above the theme chips.
  ///
  /// In en, this message translates to:
  /// **'Or choose themes'**
  String get tacticsThemesTitle;

  /// Tactics theme group.
  ///
  /// In en, this message translates to:
  /// **'Motifs'**
  String get tacticsGroupMotifs;

  /// Tactics theme group.
  ///
  /// In en, this message translates to:
  /// **'Mates'**
  String get tacticsGroupMates;

  /// Tactics theme group.
  ///
  /// In en, this message translates to:
  /// **'Phase of the game'**
  String get tacticsGroupPhases;

  /// Tactics setup: start with the chosen themes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Start with 1 theme} other{Start with {count} themes}}'**
  String tacticsStart(int count);

  /// Tactics puzzle header: the puzzle's rating.
  ///
  /// In en, this message translates to:
  /// **'Rating {rating}'**
  String tacticsPuzzleRating(int rating);

  /// Tactics: nothing in the chosen range.
  ///
  /// In en, this message translates to:
  /// **'No puzzles here'**
  String get tacticsEmptyTitle;

  /// Tactics: nothing in the chosen range.
  ///
  /// In en, this message translates to:
  /// **'No unsolved puzzles for this choice. Widen the rating range or pick other themes.'**
  String get tacticsEmptyMessage;

  /// Tactics: all solved.
  ///
  /// In en, this message translates to:
  /// **'You solved every puzzle of this choice.'**
  String get tacticsDoneMessage;

  /// A Lichess puzzle theme by its key; an unknown key shows as it is.
  ///
  /// In en, this message translates to:
  /// **'{theme, select, fork{Fork} pin{Pin} skewer{Skewer} discoveredAttack{Discovered attack} doubleCheck{Double check} hangingPiece{Hanging piece} trappedPiece{Trapped piece} sacrifice{Sacrifice} deflection{Deflection} attraction{Attraction} clearance{Clearance} interference{Interference} xRayAttack{X-ray attack} intermezzo{Intermezzo} quietMove{Quiet move} defensiveMove{Defensive move} capturingDefender{Capture the defender} exposedKing{Exposed king} kingsideAttack{Kingside attack} attackingF2F7{Attacking f2/f7} promotion{Promotion} advancedPawn{Advanced pawn} mateIn1{Mate in 1} mateIn2{Mate in 2} mateIn3{Mate in 3} backRankMate{Back rank mate} smotheredMate{Smothered mate} arabianMate{Arabian mate} anastasiaMate{Anastasia\'s mate} hookMate{Hook mate} opening{Opening} middlegame{Middlegame} endgame{Endgame} other{{theme}}}'**
  String tacticsTheme(String theme);

  /// Under a finished puzzle: what it gave or cost in a lane. points has its sign and decimals ("+1.08", "−0.4"); lane is the lane's name.
  ///
  /// In en, this message translates to:
  /// **'{points} {lane}'**
  String rewardsPointEarned(String points, String lane);

  /// Under the lane bar when the point just earned reached a new level.
  ///
  /// In en, this message translates to:
  /// **'Level {level} reached'**
  String rewardsLevelReached(int level);

  /// Session tally above the puzzle board: puzzles solved at the first try.
  ///
  /// In en, this message translates to:
  /// **'{count} right'**
  String puzzleTallyRight(int count);

  /// Session tally: puzzles missed at the first try.
  ///
  /// In en, this message translates to:
  /// **'{count} wrong'**
  String puzzleTallyWrong(int count);

  /// Session tally: puzzles right in a row.
  ///
  /// In en, this message translates to:
  /// **'Streak {count}'**
  String puzzleTallyStreak(int count);

  /// Session tally: Strength points gained in this session, with sign and decimals.
  ///
  /// In en, this message translates to:
  /// **'Strength {points}'**
  String puzzleTallyStrength(String points);

  /// Session tally: the student's tactics rating.
  ///
  /// In en, this message translates to:
  /// **'Your rating {rating}'**
  String puzzleTallyRating(int rating);

  /// Session tally: the student's longest streak ever in the tactics trainer.
  ///
  /// In en, this message translates to:
  /// **'Best {count}'**
  String puzzleTallyBest(int count);

  /// Under a solved tactics puzzle: the streak raised its Strength points by this multiplier, e.g. 1.2.
  ///
  /// In en, this message translates to:
  /// **'Streak {streak}: points ×{factor}'**
  String puzzleStreakBonus(int streak, String factor);

  /// Session tally of the exercises from the student's games: reward points gained in this session over all lanes, with sign and decimals.
  ///
  /// In en, this message translates to:
  /// **'Points {points}'**
  String puzzleTallyPoints(String points);

  /// Learn tab panel: interactive courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get learnCoursesTitle;

  /// Learn tab panel subtitle for courses.
  ///
  /// In en, this message translates to:
  /// **'Learn step by step, with videos and exercises'**
  String get learnCoursesSubtitle;

  /// Title of the course list.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesTitle;

  /// Course list without courses: title.
  ///
  /// In en, this message translates to:
  /// **'No courses yet'**
  String get coursesEmptyTitle;

  /// Course list without courses: message.
  ///
  /// In en, this message translates to:
  /// **'Courses will appear here soon.'**
  String get coursesEmptyMessage;

  /// Tag of a free course.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get coursesFree;

  /// Tag of a course that is not open yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get coursesLocked;

  /// Course progress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons'**
  String coursesLessonsDone(int done, int total);

  /// Course level tag.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get coursesLevelBeginner;

  /// Course level tag.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get coursesLevelIntermediate;

  /// Course level tag.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get coursesLevelAdvanced;

  /// A locked course opened: title.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get coursesLockedTitle;

  /// A locked course opened: message.
  ///
  /// In en, this message translates to:
  /// **'This course will be open to you soon.'**
  String get coursesLockedMessage;

  /// A course or lesson that cannot be shown: title.
  ///
  /// In en, this message translates to:
  /// **'Course not found'**
  String get coursesMissingTitle;

  /// A course or lesson that cannot be shown: message.
  ///
  /// In en, this message translates to:
  /// **'It may need a newer version of the app.'**
  String get coursesMissingMessage;

  /// Button on a course not started.
  ///
  /// In en, this message translates to:
  /// **'Start the course'**
  String get coursesStart;

  /// Button on a course with every lesson done.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get coursesStartAgain;

  /// Button on a course in progress; lesson is the next lesson title.
  ///
  /// In en, this message translates to:
  /// **'Continue: {lesson}'**
  String coursesContinue(String lesson);

  /// A lesson video that failed to load.
  ///
  /// In en, this message translates to:
  /// **'The video could not be loaded.'**
  String get coursesVideoFailed;

  /// Video play button (screen reader).
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get coursesVideoPlay;

  /// Video pause button (screen reader).
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get coursesVideoPause;

  /// A lesson question or move answered right.
  ///
  /// In en, this message translates to:
  /// **'Right!'**
  String get coursesRight;

  /// A lesson question or move answered wrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Try again.'**
  String get coursesTryAgain;

  /// Every target square of an exercise reached.
  ///
  /// In en, this message translates to:
  /// **'Done: every target reached.'**
  String get coursesTargetsDone;

  /// A move in a targets exercise that would give check; it is taken back.
  ///
  /// In en, this message translates to:
  /// **'Don\'t attack the king here. Try another move.'**
  String get coursesTargetsCheck;

  /// A targets exercise over its move limit; it restarts.
  ///
  /// In en, this message translates to:
  /// **'Too many moves. Start again.'**
  String get coursesTargetsTooMany;

  /// Targets left in an exercise without a move limit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 target left} other{{count} targets left}}'**
  String coursesTargetsLeft(int count);

  /// Targets left and moves used of the limit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 target left} other{{count} targets left}} · move {moves} of {max}'**
  String coursesTargetsLeftOf(int count, int moves, int max);

  /// Button to the next step of a lesson.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get coursesNext;

  /// Button on the last step of a lesson.
  ///
  /// In en, this message translates to:
  /// **'Finish the lesson'**
  String get coursesFinishLesson;

  /// Title after the last step of a lesson.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete'**
  String get coursesLessonDone;

  /// A finished lesson that could not be saved.
  ///
  /// In en, this message translates to:
  /// **'Your progress could not be saved. Do the lesson again later.'**
  String get coursesSaveFailed;

  /// Button after a lesson to the next one.
  ///
  /// In en, this message translates to:
  /// **'Next lesson: {lesson}'**
  String coursesNextLesson(String lesson);

  /// Button after a lesson back to the course.
  ///
  /// In en, this message translates to:
  /// **'Back to the course'**
  String get coursesBackToCourse;

  /// Button after a puzzle: opens its position on the analysis board.
  ///
  /// In en, this message translates to:
  /// **'Analyse'**
  String get puzzleAnalyse;

  /// Dialog before leaving a puzzle session.
  ///
  /// In en, this message translates to:
  /// **'Leave the puzzles?'**
  String get puzzleLeaveTitle;

  /// Dialog text before leaving a puzzle session.
  ///
  /// In en, this message translates to:
  /// **'Your session ends. Solved puzzles stay saved.'**
  String get puzzleLeaveMessage;

  /// Dialog button: leave the puzzle session.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get puzzleLeaveConfirm;

  /// Dialog button: stay in the puzzle session.
  ///
  /// In en, this message translates to:
  /// **'Keep solving'**
  String get puzzleLeaveCancel;

  /// Clocks above the board: time on this puzzle and in the session, like 0:42.
  ///
  /// In en, this message translates to:
  /// **'Puzzle {puzzle} · Session {session}'**
  String puzzleClock(String puzzle, String session);

  /// Section title on the tactics start page.
  ///
  /// In en, this message translates to:
  /// **'Your standing'**
  String get tacticsStandingTitle;

  /// The student's tactics rating.
  ///
  /// In en, this message translates to:
  /// **'Tactics rating {rating}'**
  String tacticsStandingRating(int rating);

  /// Clean solves in a row now and the record.
  ///
  /// In en, this message translates to:
  /// **'Streak {streak} · Best {best}'**
  String tacticsStandingStreak(int streak, int best);

  /// Lifetime time spent on tactics puzzles.
  ///
  /// In en, this message translates to:
  /// **'Time with puzzles: {time}'**
  String tacticsStandingTime(String time);

  /// A duration in hours and minutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String tacticsDuration(int hours, int minutes);

  /// Title of the list of solved tactics puzzles.
  ///
  /// In en, this message translates to:
  /// **'Solved puzzles'**
  String get tacticsSolvedTitle;

  /// Subtitle of the entry to the solved puzzles.
  ///
  /// In en, this message translates to:
  /// **'Look at the puzzles you solved again'**
  String get tacticsSolvedSubtitle;

  /// Empty list of solved puzzles.
  ///
  /// In en, this message translates to:
  /// **'Nothing solved yet'**
  String get tacticsSolvedEmptyTitle;

  /// Empty list of solved puzzles.
  ///
  /// In en, this message translates to:
  /// **'The puzzles you solve show up here.'**
  String get tacticsSolvedEmptyMessage;

  /// A solved puzzle without a wrong move.
  ///
  /// In en, this message translates to:
  /// **'At the first try'**
  String get tacticsSolvedClean;

  /// A puzzle solved after a wrong move.
  ///
  /// In en, this message translates to:
  /// **'After a wrong move'**
  String get tacticsSolvedAfterMistake;

  /// A solved puzzle's rating and date.
  ///
  /// In en, this message translates to:
  /// **'Rating {rating} · {date}'**
  String tacticsSolvedLine(int rating, String date);

  /// Label before a solved puzzle's solution.
  ///
  /// In en, this message translates to:
  /// **'Solution'**
  String get tacticsSolvedReplay;

  /// Title of the badges page and of its section on the levels page.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get achievementsTitle;

  /// How many badges are earned, of all.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} earned'**
  String achievementsCount(int earned, int total);

  /// On the badges card before the first is earned.
  ///
  /// In en, this message translates to:
  /// **'Your first badge is waiting: play a game or solve an exercise.'**
  String get achievementsNoneEarned;

  /// Rarity of a badge, bronze frame.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get achievementsRarityCommon;

  /// Rarity of a badge, silver frame.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get achievementsRarityRare;

  /// Rarity of a badge, gold frame.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get achievementsRarityEpic;

  /// Rarity of a badge, gold frame with a crown.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get achievementsRarityLegendary;

  /// When a badge was earned.
  ///
  /// In en, this message translates to:
  /// **'Earned on {date}'**
  String achievementsEarnedOn(String date);

  /// Screen reader label of an earned badge.
  ///
  /// In en, this message translates to:
  /// **'{name}, earned'**
  String achievementsTileEarned(String name);

  /// Screen reader label of an open badge.
  ///
  /// In en, this message translates to:
  /// **'{name}, not yet earned'**
  String achievementsTileOpen(String name);

  /// Title of the sheet that shows badges earned since the last look.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{New badge} other{{count} new badges}}'**
  String achievementsNewTitle(int count);

  /// Button that opens the badges page.
  ///
  /// In en, this message translates to:
  /// **'All badges'**
  String get achievementsShowAll;

  /// Headline on a shared badge picture.
  ///
  /// In en, this message translates to:
  /// **'Badge earned'**
  String get achievementsShareCardTitle;

  /// Text sent along with a shared badge picture.
  ///
  /// In en, this message translates to:
  /// **'I earned the {name} badge on Bogner Chess! Train with me: {url}'**
  String achievementsShareText(String name, String url);

  /// Button in a badge's sheet that opens the share card.
  ///
  /// In en, this message translates to:
  /// **'Share badge'**
  String get achievementsShareButton;

  /// Learn tab: panel title of game prep.
  ///
  /// In en, this message translates to:
  /// **'Game prep'**
  String get learnPrepTitle;

  /// Learn tab: panel subtitle of game prep.
  ///
  /// In en, this message translates to:
  /// **'Lines against your next opponent, learned by heart'**
  String get learnPrepSubtitle;

  /// Title of the game prep screens.
  ///
  /// In en, this message translates to:
  /// **'Game prep'**
  String get prepTitle;

  /// Button and title: create a game prep.
  ///
  /// In en, this message translates to:
  /// **'New prep'**
  String get prepNew;

  /// Prep list: empty state.
  ///
  /// In en, this message translates to:
  /// **'No prep yet. Before your next game, collect the lines you expect against your opponent and learn them here.'**
  String get prepEmpty;

  /// Prep screens: loading failed.
  ///
  /// In en, this message translates to:
  /// **'The prep could not be loaded.'**
  String get prepLoadFailed;

  /// Prep screens: saving or another change failed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Please try again.'**
  String get prepSaveFailed;

  /// Prep list: show archived preps too.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get prepShowArchived;

  /// Prep list: hide archived preps.
  ///
  /// In en, this message translates to:
  /// **'Hide archived'**
  String get prepHideArchived;

  /// Tag on an archived prep.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get prepArchivedTag;

  /// Tag on a prep the AI coach made.
  ///
  /// In en, this message translates to:
  /// **'AI coach'**
  String get prepSourceAi;

  /// Tag on a prep a human coach shared.
  ///
  /// In en, this message translates to:
  /// **'From your coach'**
  String get prepSourceCoach;

  /// Prep subtitle: the user plays White.
  ///
  /// In en, this message translates to:
  /// **'With White'**
  String get prepWithWhite;

  /// Prep subtitle: the user plays Black.
  ///
  /// In en, this message translates to:
  /// **'With Black'**
  String get prepWithBlack;

  /// The colour White.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get prepWhite;

  /// The colour Black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get prepBlack;

  /// Prep: the details (title, side, date, opponent).
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get prepDetails;

  /// Title of a prep saved without a title or opponent.
  ///
  /// In en, this message translates to:
  /// **'Prep'**
  String get prepDefaultTitle;

  /// Prep form: title field.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get prepFieldTitle;

  /// Prep form: title example.
  ///
  /// In en, this message translates to:
  /// **'e.g. Round 5'**
  String get prepFieldTitleHint;

  /// Prep form: which colour the user plays.
  ///
  /// In en, this message translates to:
  /// **'Your side'**
  String get prepFieldSide;

  /// Prep form: game date.
  ///
  /// In en, this message translates to:
  /// **'Date of the game'**
  String get prepFieldDate;

  /// Prep form: no game date.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get prepFieldDateNone;

  /// Prep form: opponent.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get prepFieldOpponent;

  /// Prep form: no opponent record.
  ///
  /// In en, this message translates to:
  /// **'No opponent'**
  String get prepFieldOpponentNone;

  /// Prep form: opponent rating.
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s rating'**
  String get prepFieldRating;

  /// Prep form: create button.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get prepCreate;

  /// Prep screens: save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get prepSave;

  /// Prep dialogs: cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get prepCancel;

  /// Prep: edit button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get prepEdit;

  /// Opponent picker: add a new opponent.
  ///
  /// In en, this message translates to:
  /// **'New opponent'**
  String get prepOpponentNew;

  /// Opponent picker: none saved.
  ///
  /// In en, this message translates to:
  /// **'No opponents yet.'**
  String get prepOpponentsEmpty;

  /// New opponent: one field to search the FIDE rating list.
  ///
  /// In en, this message translates to:
  /// **'Name or FIDE ID'**
  String get prepOpponentFideSearch;

  /// New opponent: example in the empty search field.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mangasaryan Arsen'**
  String get prepOpponentFideSearchHint;

  /// New opponent: the FIDE search found nothing.
  ///
  /// In en, this message translates to:
  /// **'FIDE has nobody by that name or ID.'**
  String get prepOpponentFideNone;

  /// New opponent: a FIDE player's birth year.
  ///
  /// In en, this message translates to:
  /// **'born {year}'**
  String prepOpponentFideBorn(int year);

  /// New opponent: FIDE lookup failed.
  ///
  /// In en, this message translates to:
  /// **'FIDE could not be reached. Try again in a moment.'**
  String get prepOpponentFideFailed;

  /// Prep: the notes on the whole prep.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get prepNotes;

  /// Prep: no notes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet.'**
  String get prepNotesEmpty;

  /// Prep notes: hint in the field.
  ///
  /// In en, this message translates to:
  /// **'What does your opponent play? What do you aim for?'**
  String get prepNotesHint;

  /// Prep: the lines section.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get prepLines;

  /// Prep: no lines, editable.
  ///
  /// In en, this message translates to:
  /// **'No lines yet. Add them on the board or import a PGN.'**
  String get prepLinesEmpty;

  /// Prep: no lines, read-only.
  ///
  /// In en, this message translates to:
  /// **'This prep has no lines yet.'**
  String get prepLinesEmptyReadOnly;

  /// Prep: how many lines are known.
  ///
  /// In en, this message translates to:
  /// **'{known} of {total} lines sit'**
  String prepLinesKnown(int known, int total);

  /// Prep: open the lines editor.
  ///
  /// In en, this message translates to:
  /// **'Edit lines'**
  String get prepEditLines;

  /// Prep: open the lines read-only.
  ///
  /// In en, this message translates to:
  /// **'Show lines'**
  String get prepViewLines;

  /// Drill mode: go through the lines with notes.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get prepDrillLearn;

  /// Drill mode hint: learn.
  ///
  /// In en, this message translates to:
  /// **'Go through each line with its notes.'**
  String get prepDrillLearnHint;

  /// Drill mode: play the lines from memory until they sit.
  ///
  /// In en, this message translates to:
  /// **'Play from memory'**
  String get prepDrillRecall;

  /// Drill mode hint: recall.
  ///
  /// In en, this message translates to:
  /// **'Missed lines come back until every move sits twice in a row.'**
  String get prepDrillRecallHint;

  /// Drill mode: one pass before the game.
  ///
  /// In en, this message translates to:
  /// **'Last check'**
  String get prepDrillCheck;

  /// Drill mode hint: last check.
  ///
  /// In en, this message translates to:
  /// **'Every line once before the game, then the missed ones again.'**
  String get prepDrillCheckHint;

  /// Prep: the opponent games section.
  ///
  /// In en, this message translates to:
  /// **'Opponent\'s games'**
  String get prepOpponentGames;

  /// Prep: no opponent set yet.
  ///
  /// In en, this message translates to:
  /// **'Choose an opponent in the details to import their games.'**
  String get prepOpponentGamesNoOpponent;

  /// Prep: no opponent, read-only.
  ///
  /// In en, this message translates to:
  /// **'No opponent for this prep.'**
  String get prepOpponentGamesNone;

  /// Prep: imported opponent games with the side that matters.
  ///
  /// In en, this message translates to:
  /// **'{count} games with {side} ({total} in all)'**
  String prepOpponentGamesCount(int count, String side, int total);

  /// Prep: what importing opponent games does.
  ///
  /// In en, this message translates to:
  /// **'Import their games as PGN, e.g. from ChessBase Online or a tournament site. The editor then shows what they played in each position.'**
  String get prepOpponentGamesHint;

  /// Editor: no opponent games yet.
  ///
  /// In en, this message translates to:
  /// **'No games of the opponent imported yet.'**
  String get prepOpponentGamesNoneYet;

  /// Prep: import opponent games.
  ///
  /// In en, this message translates to:
  /// **'Import games (PGN)'**
  String get prepOpponentImport;

  /// Opponent import: no game of theirs in the file.
  ///
  /// In en, this message translates to:
  /// **'No game with {name} as White or Black found.'**
  String prepOpponentImportNone(String name);

  /// Opponent import result.
  ///
  /// In en, this message translates to:
  /// **'{added, plural, =0{No new games} =1{1 new game} other{{added} new games}}, {skipped} skipped'**
  String prepOpponentImported(int added, int skipped);

  /// Editor: heading of the opponent's moves in this position.
  ///
  /// In en, this message translates to:
  /// **'The opponent here ({games} games)'**
  String prepOpponentHere(int games);

  /// Editor: the position is not in the opponent's games.
  ///
  /// In en, this message translates to:
  /// **'Not reached in their games.'**
  String get prepOpponentHereNone;

  /// Editor: how often the opponent played a move.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 game} other{{count} games}}'**
  String prepOpponentMoveGames(int count);

  /// Import: paste PGN text.
  ///
  /// In en, this message translates to:
  /// **'Paste PGN'**
  String get prepPgnPaste;

  /// Import: example in the paste field.
  ///
  /// In en, this message translates to:
  /// **'1. e4 c6 2. d4 d5…'**
  String get prepPgnPasteHint;

  /// Import: pick a file.
  ///
  /// In en, this message translates to:
  /// **'Choose a PGN file'**
  String get prepPgnFile;

  /// Import: confirm the pasted text.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get prepPgnUse;

  /// Import: the PGN could not be read.
  ///
  /// In en, this message translates to:
  /// **'The PGN could not be read.'**
  String get prepPgnUnreadable;

  /// Editor: the server rejected a move.
  ///
  /// In en, this message translates to:
  /// **'Move {number} ({san}) is not legal; the lines were not saved.'**
  String prepPgnInvalid(int number, String san);

  /// Prep: the PGN is in the clipboard.
  ///
  /// In en, this message translates to:
  /// **'PGN copied'**
  String get prepPgnCopied;

  /// Prep menu: copy the lines as PGN.
  ///
  /// In en, this message translates to:
  /// **'Copy PGN'**
  String get prepCopyPgn;

  /// Prep menu: archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get prepArchive;

  /// Prep menu: unarchive.
  ///
  /// In en, this message translates to:
  /// **'Move back to the list'**
  String get prepUnarchive;

  /// Prep menu: delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get prepDelete;

  /// Prep: delete confirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String prepDeleteConfirm(String title);

  /// Editor: no moves yet.
  ///
  /// In en, this message translates to:
  /// **'Play the first move on the board.'**
  String get prepEditorEmpty;

  /// Editor: import lines from PGN.
  ///
  /// In en, this message translates to:
  /// **'Import PGN'**
  String get prepImportPgn;

  /// Editor: confirm replacing the lines.
  ///
  /// In en, this message translates to:
  /// **'Replace the lines with the imported ones?'**
  String get prepImportReplace;

  /// Editor: replace the lines.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get prepImportReplaceYes;

  /// Editor: saved.
  ///
  /// In en, this message translates to:
  /// **'Lines saved'**
  String get prepLinesSaved;

  /// Editor: leaving with unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Save the changes to the lines?'**
  String get prepUnsaved;

  /// Editor: discard changes.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get prepDiscard;

  /// Board navigation: one move back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get prepBack;

  /// Board navigation: one move forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get prepForward;

  /// Editor: comment on the move.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get prepComment;

  /// Editor: comment dialog title.
  ///
  /// In en, this message translates to:
  /// **'Comment on {move}'**
  String prepCommentOn(String move);

  /// Editor: comment field hint.
  ///
  /// In en, this message translates to:
  /// **'Why this move? What does the opponent want?'**
  String get prepCommentHint;

  /// Editor: promote the variation.
  ///
  /// In en, this message translates to:
  /// **'Make main line'**
  String get prepPromote;

  /// Editor: delete the move with its subtree.
  ///
  /// In en, this message translates to:
  /// **'Delete move and what follows'**
  String get prepDeleteMove;

  /// Drill: progress through the queue.
  ///
  /// In en, this message translates to:
  /// **'Line {current} of {total}'**
  String prepDrillLineOf(int current, int total);

  /// Drill: lines known.
  ///
  /// In en, this message translates to:
  /// **'{known}/{total} sit'**
  String prepDrillKnown(int known, int total);

  /// Drill learn: at the start.
  ///
  /// In en, this message translates to:
  /// **'The start position. Go forward through the line.'**
  String get prepDrillLearnStart;

  /// Drill learn: the line ends here.
  ///
  /// In en, this message translates to:
  /// **'End of the line.'**
  String get prepDrillLineEnd;

  /// Drill: the line was played to its end.
  ///
  /// In en, this message translates to:
  /// **'Line done.'**
  String get prepDrillLineDone;

  /// Drill: wrong move, the right one is shown.
  ///
  /// In en, this message translates to:
  /// **'Not that one: {move}. Play it on the board.'**
  String prepDrillWrong(String move);

  /// Drill: the student is to move.
  ///
  /// In en, this message translates to:
  /// **'Your move.'**
  String get prepDrillYourMove;

  /// Drill learn: step forward.
  ///
  /// In en, this message translates to:
  /// **'Next move'**
  String get prepDrillNextMove;

  /// Drill: go to the next line.
  ///
  /// In en, this message translates to:
  /// **'Next line'**
  String get prepDrillNextLine;

  /// Drill finished: title.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get prepDrillDoneTitle;

  /// Drill finished after learning.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line gone through.} other{{count} lines gone through.}}'**
  String prepDrillDoneLearn(int count);

  /// Drill finished: lines played and mistakes.
  ///
  /// In en, this message translates to:
  /// **'{lines, plural, =1{1 line} other{{lines} lines}}, {mistakes, plural, =0{no mistakes} =1{1 mistake} other{{mistakes} mistakes}}.'**
  String prepDrillDoneText(int lines, int mistakes);

  /// Drill finished: start again.
  ///
  /// In en, this message translates to:
  /// **'Once more'**
  String get prepDrillAgain;

  /// Drill finished: leave.
  ///
  /// In en, this message translates to:
  /// **'Back to the prep'**
  String get prepDrillBack;

  /// Game screen: app bar button that opens the form for colour, result, names and ratings.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get gameDetailEdit;

  /// Game screen: app bar button that copies the game as PGN, to paste it anywhere.
  ///
  /// In en, this message translates to:
  /// **'Copy PGN'**
  String get gameDetailCopyPgn;

  /// Snack bar after the PGN was copied.
  ///
  /// In en, this message translates to:
  /// **'PGN copied. Paste it wherever you like.'**
  String get gameDetailPgnCopied;

  /// Snack bar after the game's details were saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get gameDetailEditSaved;

  /// Snack bar when saving the game's details failed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get gameDetailEditFailed;

  /// Metadata form of a game being analysed: why the colour cannot change right now.
  ///
  /// In en, this message translates to:
  /// **'An analysis is running. You can change the colour once it is done.'**
  String get metadataColorLocked;

  /// Dialog title when saving a new colour on an analysed game.
  ///
  /// In en, this message translates to:
  /// **'Change your colour?'**
  String get gameDetailColorChangeTitle;

  /// Dialog text when saving a new colour on an analysed game.
  ///
  /// In en, this message translates to:
  /// **'The analysis, coach comments and exercises of this game were made for the other side and will be deleted. The first time, the analysis does not count towards your limit, so you can analyse the game again.'**
  String get gameDetailColorChangeMessage;

  /// Confirm button of the colour change dialog.
  ///
  /// In en, this message translates to:
  /// **'Change colour'**
  String get gameDetailColorChangeConfirm;

  /// Button on the new-prep screen: the AI coach makes the prep.
  ///
  /// In en, this message translates to:
  /// **'Let the coach prepare'**
  String get prepAiCreate;

  /// Hint under the AI prep button.
  ///
  /// In en, this message translates to:
  /// **'The AI coach builds the lines from your opponent\'s imported games and your repertoire, and explains your moves. Up to three a day.'**
  String get prepAiCreateHint;

  /// Snack bar when the AI prep button is tapped without an opponent.
  ///
  /// In en, this message translates to:
  /// **'Pick the opponent first: the coach prepares against their games.'**
  String get prepAiNeedsOpponent;

  /// Snack bar when the daily AI prep limit is reached.
  ///
  /// In en, this message translates to:
  /// **'The coach prepares three games a day. Try again in {hours} h.'**
  String prepAiLimit(int hours);

  /// Tag on a prep the AI coach is still making.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get prepAiPreparingTag;

  /// Title of the card while the AI coach makes a prep.
  ///
  /// In en, this message translates to:
  /// **'The coach is preparing your lines'**
  String get prepAiPreparingTitle;

  /// Body of the card while the AI coach makes a prep.
  ///
  /// In en, this message translates to:
  /// **'This takes a few minutes. You can leave this screen; you get a notification when it is ready.'**
  String get prepAiPreparingBody;

  /// Title of the card when the AI prep failed.
  ///
  /// In en, this message translates to:
  /// **'The coach could not prepare this game'**
  String get prepAiFailedTitle;

  /// Body of the card when the AI prep failed.
  ///
  /// In en, this message translates to:
  /// **'Delete it and ask again, or make the prep yourself.'**
  String get prepAiFailedBody;

  /// Tooltip of the microphone button on the entry board.
  ///
  /// In en, this message translates to:
  /// **'Say moves'**
  String get entryVoice;

  /// Tooltip of the microphone button while it listens.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get entryVoiceStop;

  /// Voice bar while speech recognition starts.
  ///
  /// In en, this message translates to:
  /// **'Getting the microphone ready…'**
  String get voiceStarting;

  /// Voice bar while listening, before anything was heard.
  ///
  /// In en, this message translates to:
  /// **'Say your move, e.g. “knight f3” or “e4”.'**
  String get voicePrompt;

  /// Voice bar after a spoken move was played.
  ///
  /// In en, this message translates to:
  /// **'{san} played'**
  String voicePlayed(String san);

  /// Second line of the voice bar after a move, while listening goes on.
  ///
  /// In en, this message translates to:
  /// **'Listening for the next move.'**
  String get voiceListeningOn;

  /// Voice bar after the spoken undo command.
  ///
  /// In en, this message translates to:
  /// **'Move taken back'**
  String get voiceUndone;

  /// What the recogniser heard.
  ///
  /// In en, this message translates to:
  /// **'Heard: “{text}”'**
  String voiceHeard(String text);

  /// Label before the alternative moves after a spoken move.
  ///
  /// In en, this message translates to:
  /// **'Meant something else?'**
  String get voiceInstead;

  /// Voice bar when several moves fit what was said.
  ///
  /// In en, this message translates to:
  /// **'Which move? Tap it or say it again.'**
  String get voiceWhich;

  /// Voice bar when the words fit no legal move.
  ///
  /// In en, this message translates to:
  /// **'No legal move in that. Try again.'**
  String get voiceNotUnderstood;

  /// Voice bar after silence ended listening.
  ///
  /// In en, this message translates to:
  /// **'Heard nothing. Tap the microphone to go on.'**
  String get voiceNoSpeech;

  /// Voice bar when permission is missing.
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone and speech recognition in Settings to say your moves.'**
  String get voicePermission;

  /// Button that opens the app's iOS settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get voiceOpenSettings;

  /// Voice bar when on-device recognition is missing.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition for this language does not work offline on this device. Turn on Dictation in Settings › General › Keyboard, with this language as a keyboard.'**
  String get voiceUnavailable;

  /// Voice bar when the microphone could not be opened.
  ///
  /// In en, this message translates to:
  /// **'The microphone is busy. Try again in a moment.'**
  String get voiceAudio;

  /// Voice bar after another recognition error.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition did not work. Try again.'**
  String get voiceFailed;

  /// How long recognition took after speaking stopped.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String voiceSeconds(String seconds);

  /// Menu switch: Apple's recogniser instead of the built-in one, to compare.
  ///
  /// In en, this message translates to:
  /// **'Use Apple speech recognition'**
  String get entryAppleSpeech;

  /// Title of the voice tactics trainer.
  ///
  /// In en, this message translates to:
  /// **'Read the line'**
  String get voiceTacticsTitle;

  /// Card on the tactics start screen.
  ///
  /// In en, this message translates to:
  /// **'Say your whole solution out loud; the board stays still. Points for every correct move.'**
  String get voiceTacticsCardSubtitle;

  /// Instruction above the voice tactics board.
  ///
  /// In en, this message translates to:
  /// **'White to move. Read your line, both sides\' moves.'**
  String get voiceTacticsWhiteToMove;

  /// Instruction above the voice tactics board.
  ///
  /// In en, this message translates to:
  /// **'Black to move. Read your line, both sides\' moves.'**
  String get voiceTacticsBlackToMove;

  /// Placeholder for the spoken line.
  ///
  /// In en, this message translates to:
  /// **'Your line appears here as you speak.'**
  String get voiceTacticsLineEmpty;

  /// Button: take the last spoken move back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get voiceTacticsUndo;

  /// Button: check the spoken line against the solution.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get voiceTacticsSubmit;

  /// Hint while listening.
  ///
  /// In en, this message translates to:
  /// **'Say “done” or tap Check when your line is complete.'**
  String get voiceTacticsDoneHint;

  /// While the line is checked.
  ///
  /// In en, this message translates to:
  /// **'Checking your line…'**
  String get voiceTacticsJudging;

  /// Result of a read line.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} moves right · {percent} %'**
  String voiceTacticsResult(int correct, int total, int percent);

  /// Result title when the whole line was right.
  ///
  /// In en, this message translates to:
  /// **'Solved!'**
  String get voiceTacticsSolved;

  /// Strength points of the result.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String voiceTacticsPoints(String points);

  /// The solution line under the result.
  ///
  /// In en, this message translates to:
  /// **'Solution: {line}'**
  String voiceTacticsSolution(String line);

  /// Button: play the solution on the board.
  ///
  /// In en, this message translates to:
  /// **'Show the solution'**
  String get voiceTacticsShowSolution;

  /// Button: the next puzzle.
  ///
  /// In en, this message translates to:
  /// **'Next puzzle'**
  String get voiceTacticsNext;

  /// No puzzles to read.
  ///
  /// In en, this message translates to:
  /// **'No puzzles in this rating range.'**
  String get voiceTacticsEmpty;

  /// Loading failed.
  ///
  /// In en, this message translates to:
  /// **'The puzzles could not be loaded.'**
  String get voiceTacticsFailed;

  /// Retry button.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get voiceTacticsRetry;

  /// Tactics setup: puzzles follow your results instead of a fixed rating range.
  ///
  /// In en, this message translates to:
  /// **'Adaptive'**
  String get tacticsModeAdaptive;

  /// Tactics setup: puzzles from a rating range you choose.
  ///
  /// In en, this message translates to:
  /// **'Fixed range'**
  String get tacticsModeRange;

  /// Tactics setup: how adaptive works.
  ///
  /// In en, this message translates to:
  /// **'Starts at your rating. Every solve raises the level, every miss lowers it a little.'**
  String get tacticsAdaptiveHint;

  /// Tactics setup: what random means in adaptive mode.
  ///
  /// In en, this message translates to:
  /// **'Every theme mixed, at your level'**
  String get tacticsRandomSubtitleAdaptive;

  /// Session tally: the puzzle level in adaptive tactics.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String puzzleTallyLevel(int level);

  /// After a puzzle in adaptive tactics: the level rose.
  ///
  /// In en, this message translates to:
  /// **'Level up to {level}'**
  String puzzleLevelUp(int level);

  /// After a puzzle in adaptive tactics: the level fell.
  ///
  /// In en, this message translates to:
  /// **'Level down to {level}'**
  String puzzleLevelDown(int level);

  /// Prep page: the AI coach can add to this prep.
  ///
  /// In en, this message translates to:
  /// **'Ask the coach'**
  String get prepAiAskTitle;

  /// Prep page: what the AI coach does to the prep.
  ///
  /// In en, this message translates to:
  /// **'The coach goes through your lines with your opponent\'s games: it adds their other replies and its own moves as variations, explains moves without a note and puts a better move next to a weak one. Your moves and notes stay. Up to three a day.'**
  String get prepAiAskBody;

  /// Prep page: asks the AI coach to add to the prep.
  ///
  /// In en, this message translates to:
  /// **'Let the coach add to it'**
  String get prepAiAskButton;

  /// Prep page: the AI coach works on an existing prep.
  ///
  /// In en, this message translates to:
  /// **'The coach is adding to your lines'**
  String get prepAiAddingTitle;

  /// Prep page: the AI coach's addition failed.
  ///
  /// In en, this message translates to:
  /// **'The coach could not add to your lines'**
  String get prepAiAddFailedTitle;

  /// Prep page: after a failed addition.
  ///
  /// In en, this message translates to:
  /// **'Your lines are unchanged. Try again later.'**
  String get prepAiAddFailedBody;

  /// Card on the tactics start screen: tactics where the move is picked out of three.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get choiceTacticsTitle;

  /// Card on the tactics start screen.
  ///
  /// In en, this message translates to:
  /// **'Pick the best of three moves. Fewer points than on the board; it moves your level, not your rating.'**
  String get choiceTacticsCardSubtitle;

  /// The task of a multiple-choice puzzle, above three move buttons.
  ///
  /// In en, this message translates to:
  /// **'{side, select, white{White} other{Black}} to move. Which move would you play?'**
  String choicePrompt(String side);

  /// After a wrong pick in multiple choice, while the opponent's answer to it is played; the solution follows.
  ///
  /// In en, this message translates to:
  /// **'That move fails. See the reply.'**
  String get choiceWrong;

  /// Overview: the card with the three quests of the day.
  ///
  /// In en, this message translates to:
  /// **'Daily quests'**
  String get questsTitle;

  /// Overview quest card: quests done today.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String questsCount(int done, int total);

  /// Overview quest card: every quest of the day is done.
  ///
  /// In en, this message translates to:
  /// **'All three done. See you tomorrow.'**
  String get questsAllDone;

  /// Learn tab: panel title of teaching.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get learnTeachingTitle;

  /// Learn tab: panel subtitle of teaching.
  ///
  /// In en, this message translates to:
  /// **'Teachers, students and contacts'**
  String get learnTeachingSubtitle;

  /// Teaching home: title.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get teachingTitle;

  /// Teaching home: loading failed.
  ///
  /// In en, this message translates to:
  /// **'Teaching could not be loaded.'**
  String get teachingLoadFailed;

  /// Teaching home before a profile exists: headline.
  ///
  /// In en, this message translates to:
  /// **'Your teaching profile'**
  String get teachingSetupTitle;

  /// Teaching home before a profile exists: what is public.
  ///
  /// In en, this message translates to:
  /// **'Teachers and students find you by your username. They see your username, your display name and your levels, nothing else.'**
  String get teachingSetupIntro;

  /// Profile form: username field label.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get teachingHandleLabel;

  /// Profile form: username rules.
  ///
  /// In en, this message translates to:
  /// **'3 to 20 characters: letters a–z, digits and _, starting with a letter'**
  String get teachingHandleHelp;

  /// Profile form: username too short.
  ///
  /// In en, this message translates to:
  /// **'At least 3 characters'**
  String get teachingHandleTooShort;

  /// Profile form: username too long.
  ///
  /// In en, this message translates to:
  /// **'At most 20 characters'**
  String get teachingHandleTooLong;

  /// Profile form: username has other characters.
  ///
  /// In en, this message translates to:
  /// **'Only letters a–z, digits and _'**
  String get teachingHandleCharacters;

  /// Profile form: username does not start with a letter.
  ///
  /// In en, this message translates to:
  /// **'Start with a letter'**
  String get teachingHandleStart;

  /// Profile form: the server reserves the username.
  ///
  /// In en, this message translates to:
  /// **'This username is reserved'**
  String get teachingHandleReserved;

  /// Profile form: the username is taken.
  ///
  /// In en, this message translates to:
  /// **'Someone already has this username'**
  String get teachingHandleTaken;

  /// Profile form: display name field label.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get teachingDisplayNameLabel;

  /// Profile form on first setup: what an empty display name becomes.
  ///
  /// In en, this message translates to:
  /// **'Empty: your first name and the initial of your last name'**
  String get teachingDisplayNameDefault;

  /// Profile form: display name too long.
  ///
  /// In en, this message translates to:
  /// **'At most 40 characters'**
  String get teachingDisplayNameTooLong;

  /// Profile form: save button.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get teachingSave;

  /// Profile form: saving failed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get teachingSaveFailed;

  /// Teaching home: menu action to edit the own profile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get teachingEditProfile;

  /// Own profile editor: title.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get teachingProfileTitle;

  /// Teaching home: section of the user's teachers.
  ///
  /// In en, this message translates to:
  /// **'My teachers'**
  String get teachingMyTeachers;

  /// Teaching home: no teachers.
  ///
  /// In en, this message translates to:
  /// **'No teacher yet.'**
  String get teachingMyTeachersEmpty;

  /// Teaching home: section of the user's students.
  ///
  /// In en, this message translates to:
  /// **'My students'**
  String get teachingMyStudents;

  /// Teaching home: no students.
  ///
  /// In en, this message translates to:
  /// **'No students yet.'**
  String get teachingMyStudentsEmpty;

  /// Teaching home: section of contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get teachingContacts;

  /// Teaching home: no contacts yet.
  ///
  /// In en, this message translates to:
  /// **'Find people by their exact username and add them as contacts.'**
  String get teachingContactsEmpty;

  /// Teaching home: search field hint.
  ///
  /// In en, this message translates to:
  /// **'Find by username'**
  String get teachingSearchHint;

  /// Player screen: no one has the searched username.
  ///
  /// In en, this message translates to:
  /// **'No one with this username'**
  String get teachingNotFound;

  /// Player screen: hint under not found.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling: only the exact username is found.'**
  String get teachingNotFoundHint;

  /// Teaching: the server limits lookups.
  ///
  /// In en, this message translates to:
  /// **'Too many searches. Please wait a minute.'**
  String get teachingSearchRateLimited;

  /// Player screen: add contact button.
  ///
  /// In en, this message translates to:
  /// **'Add to contacts'**
  String get teachingAddContact;

  /// Player screen: remove contact button.
  ///
  /// In en, this message translates to:
  /// **'Remove from contacts'**
  String get teachingRemoveContact;

  /// Player screen: confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your contacts?'**
  String teachingRemoveContactConfirm(String name);

  /// Player screen: confirmation message.
  ///
  /// In en, this message translates to:
  /// **'{name} is not told.'**
  String teachingRemoveContactMessage(String name);

  /// Player screen: confirm remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get teachingRemove;

  /// Teaching: cancel in a confirmation.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get teachingCancel;

  /// Player screen: the person is a contact.
  ///
  /// In en, this message translates to:
  /// **'In your contacts'**
  String get teachingIsContact;

  /// Player screen: the own profile.
  ///
  /// In en, this message translates to:
  /// **'This is you'**
  String get teachingThisIsYou;

  /// Player screen: heading of the lane emblems.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get teachingLevels;

  /// Player screen: adding or removing failed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Please try again.'**
  String get teachingContactFailed;

  /// Player screen: contact limit reached.
  ///
  /// In en, this message translates to:
  /// **'You have 500 contacts, the most possible.'**
  String get teachingContactLimit;

  /// Teaching home: section with open teacher requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get teachingRequests;

  /// Teaching home: a request to the user.
  ///
  /// In en, this message translates to:
  /// **'{name} would like you as their teacher'**
  String teachingRequestIncoming(String name);

  /// Teaching home: the user's own pending request.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to answer'**
  String teachingRequestOutgoing(String name);

  /// Teaching home: accept a teacher request.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get teachingAccept;

  /// Teaching home: decline a teacher request.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get teachingDecline;

  /// Teaching home: confirmation title for declining.
  ///
  /// In en, this message translates to:
  /// **'Decline the request from {name}?'**
  String teachingDeclineConfirm(String name);

  /// Teaching home: confirmation message for declining.
  ///
  /// In en, this message translates to:
  /// **'{name} can ask you again in 7 days at the earliest.'**
  String teachingDeclineMessage(String name);

  /// Teaching home: withdraw the user's own request.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get teachingWithdraw;

  /// Player screen: open the teacher request sheet.
  ///
  /// In en, this message translates to:
  /// **'Ask to be my teacher'**
  String get teachingAskTeacher;

  /// Request sheet: title.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to be your teacher'**
  String teachingAskTitle(String name);

  /// Request sheet: intro.
  ///
  /// In en, this message translates to:
  /// **'{name} sees what you share here. You can change it at any time.'**
  String teachingAskIntro(String name);

  /// Sharing switch: profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get teachingShareProfile;

  /// Sharing switch: what the profile includes.
  ///
  /// In en, this message translates to:
  /// **'Levels, milestones, streak and tactics rating'**
  String get teachingShareProfileHint;

  /// Sharing switch: preps.
  ///
  /// In en, this message translates to:
  /// **'Preps'**
  String get teachingSharePreps;

  /// Sharing switch: what the preps include.
  ///
  /// In en, this message translates to:
  /// **'Preps and drill progress'**
  String get teachingSharePrepsHint;

  /// Request sheet: send button.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get teachingSendRequest;

  /// Request sheet: declined less than 7 days ago.
  ///
  /// In en, this message translates to:
  /// **'You can ask again from {date}.'**
  String teachingRequestTooSoon(String date);

  /// Request sheet: declined recently, no date known.
  ///
  /// In en, this message translates to:
  /// **'You cannot ask again yet.'**
  String get teachingRequestTooSoonLater;

  /// Request sheet: daily limit reached.
  ///
  /// In en, this message translates to:
  /// **'Too many requests today. Try again tomorrow.'**
  String get teachingRequestRateLimited;

  /// Teaching: a change failed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Please try again.'**
  String get teachingActionFailed;

  /// Player screen: the user asked this person.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get teachingRequestSent;

  /// Player screen: this person asked the user.
  ///
  /// In en, this message translates to:
  /// **'Would like you as their teacher'**
  String get teachingAsksYou;

  /// Player screen: this person is the user's teacher.
  ///
  /// In en, this message translates to:
  /// **'Your teacher'**
  String get teachingIsYourTeacher;

  /// Player screen: this person is the user's student.
  ///
  /// In en, this message translates to:
  /// **'Your student'**
  String get teachingIsYourStudent;

  /// Link screen title, student side.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get teachingTeacherTitle;

  /// Link screen title, teacher side.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teachingStudentTitle;

  /// Link screen: when the link started.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String teachingSince(String date);

  /// Link screen, student side: sharing switches.
  ///
  /// In en, this message translates to:
  /// **'What {name} sees'**
  String teachingWhatTheySee(String name);

  /// Link screen, teacher side: what the student shares.
  ///
  /// In en, this message translates to:
  /// **'What {name} shares'**
  String teachingWhatTheyShare(String name);

  /// Link screen, teacher side: shared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get teachingShared;

  /// Link screen, teacher side: not shared.
  ///
  /// In en, this message translates to:
  /// **'Not shared'**
  String get teachingNotShared;

  /// Link screen: end the link.
  ///
  /// In en, this message translates to:
  /// **'End lessons'**
  String get teachingEnd;

  /// Link screen: confirmation title.
  ///
  /// In en, this message translates to:
  /// **'End lessons with {name}?'**
  String teachingEndConfirm(String name);

  /// Link screen: confirmation message, student side.
  ///
  /// In en, this message translates to:
  /// **'{name} keeps what you shared, read only, and sees nothing new. Comments and preps from {name} stay with you.'**
  String teachingEndMessageStudent(String name);

  /// Link screen: confirmation message, teacher side.
  ///
  /// In en, this message translates to:
  /// **'You will still see what {name} shared until then and your comments, but can change nothing. Nothing new reaches you.'**
  String teachingEndMessageTeacher(String name);

  /// Link screen: the link is gone.
  ///
  /// In en, this message translates to:
  /// **'These lessons have ended.'**
  String get teachingEnded;

  /// Teaching: the other person deleted their profile.
  ///
  /// In en, this message translates to:
  /// **'Deleted profile'**
  String get teachingProfileGone;

  /// Teaching: nearby screen title and the entry on the home.
  ///
  /// In en, this message translates to:
  /// **'Nearby'**
  String get teachingNearby;

  /// Nearby screen: what to do.
  ///
  /// In en, this message translates to:
  /// **'Hold your iPhones close together and open this page on both. You see each other here and can add each other as contacts.'**
  String get teachingNearbyIntro;

  /// Nearby screen: what others see of the user.
  ///
  /// In en, this message translates to:
  /// **'Others nearby see you as {name} (@{handle}) while this page is open.'**
  String teachingNearbyVisibleAs(String name, String handle);

  /// Nearby screen: searching indicator.
  ///
  /// In en, this message translates to:
  /// **'Looking for people nearby…'**
  String get teachingNearbySearching;

  /// Nearby screen: add the person as a contact.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get teachingNearbyAdd;

  /// Nearby screen: the person is a contact already.
  ///
  /// In en, this message translates to:
  /// **'Already in your contacts'**
  String get teachingNearbyAlreadyContact;

  /// Nearby screen: the username was not found on the server.
  ///
  /// In en, this message translates to:
  /// **'This username no longer exists.'**
  String get teachingNearbyGone;

  /// Nearby screen: searching could not start.
  ///
  /// In en, this message translates to:
  /// **'Searching nearby does not work right now. Turn on Bluetooth and Wi-Fi, and allow Bogner Chess under Settings › Privacy & Security › Local Network.'**
  String get teachingNearbyFailed;

  /// Nearby screen: platform without nearby search.
  ///
  /// In en, this message translates to:
  /// **'Searching nearby works on the iPhone only.'**
  String get teachingNearbyUnsupported;

  /// Nearby screen: the user has no username yet.
  ///
  /// In en, this message translates to:
  /// **'Choose a username first; that is what others nearby see.'**
  String get teachingNearbyNeedsHandle;

  /// Game and review: share the game with a teacher.
  ///
  /// In en, this message translates to:
  /// **'Share with coach'**
  String get teachingShareGame;

  /// Share sheet: what sharing means.
  ///
  /// In en, this message translates to:
  /// **'Your coaches see this game with its analysis until you switch sharing off.'**
  String get teachingShareGameHint;

  /// Student page: title while loading.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get teachingStudent;

  /// Student page: open the link screen.
  ///
  /// In en, this message translates to:
  /// **'About the lessons'**
  String get teachingStudentLink;

  /// Student page: the link is no longer active.
  ///
  /// In en, this message translates to:
  /// **'These lessons have ended.'**
  String get teachingStudentGone;

  /// Student page: games tab.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get teachingStudentGames;

  /// Student page: profile tab.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get teachingStudentProfile;

  /// Student page: preps tab.
  ///
  /// In en, this message translates to:
  /// **'Preps'**
  String get teachingStudentPreps;

  /// Student page: a shared game without analysis was tapped.
  ///
  /// In en, this message translates to:
  /// **'This game has not been analysed yet.'**
  String get teachingStudentGameNoAnalysis;

  /// Student page: no shared games.
  ///
  /// In en, this message translates to:
  /// **'No shared games yet'**
  String get teachingStudentGamesEmpty;

  /// Student page: how games get here.
  ///
  /// In en, this message translates to:
  /// **'Your student shares games one by one with “Share with teacher”.'**
  String get teachingStudentGamesEmptyHint;

  /// Student page: profile not shared.
  ///
  /// In en, this message translates to:
  /// **'Your student does not share their profile.'**
  String get teachingStudentProfileHidden;

  /// Student page: current streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get teachingStudentStreak;

  /// Student page: longest streak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get teachingStudentLongestStreak;

  /// Student page: tactics rating.
  ///
  /// In en, this message translates to:
  /// **'Tactics rating'**
  String get teachingStudentTactics;

  /// Student page: a number of days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String teachingStudentDays(int count);

  /// Student page: preps not shared.
  ///
  /// In en, this message translates to:
  /// **'Your student does not share their preps.'**
  String get teachingStudentPrepsHidden;

  /// Student page: no preps.
  ///
  /// In en, this message translates to:
  /// **'No preps yet'**
  String get teachingStudentPrepsEmpty;

  /// Student page: drill progress of a prep.
  ///
  /// In en, this message translates to:
  /// **'{known} of {total} moves known'**
  String teachingStudentPrepProgress(int known, int total);

  /// Teacher review menu: open the comments editor.
  ///
  /// In en, this message translates to:
  /// **'Write comments'**
  String get teachingAnnotate;

  /// Comments editor: title.
  ///
  /// In en, this message translates to:
  /// **'Your comments'**
  String get teachingAnnotateTitle;

  /// Comments editor: nothing saved yet.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get teachingAnnotationNew;

  /// Comments editor: saved, not published.
  ///
  /// In en, this message translates to:
  /// **'Draft – only you see it'**
  String get teachingAnnotationDraft;

  /// Comments editor: published.
  ///
  /// In en, this message translates to:
  /// **'Published – {name} sees your comments'**
  String teachingAnnotationPublished(String name);

  /// Comments editor: show the comments to the student.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get teachingAnnotationPublish;

  /// Comments editor: after publishing.
  ///
  /// In en, this message translates to:
  /// **'{name} can now see your comments.'**
  String teachingAnnotationPublishedToast(String name);

  /// Comments editor: delete.
  ///
  /// In en, this message translates to:
  /// **'Delete comments'**
  String get teachingAnnotationDelete;

  /// Comments editor: delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete your comments on this game?'**
  String get teachingAnnotationDeleteConfirm;

  /// Comments editor: delete confirmation message.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer see them.'**
  String teachingAnnotationDeleteMessage(String name);

  /// Comments editor: after saving.
  ///
  /// In en, this message translates to:
  /// **'Comments saved'**
  String get teachingAnnotationSaved;

  /// Comments editor: the main line was changed.
  ///
  /// In en, this message translates to:
  /// **'The game\'s moves must stay the main line. Put other moves in variations.'**
  String get teachingAnnotationNotTheGame;

  /// Comments editor: how it works.
  ///
  /// In en, this message translates to:
  /// **'Play a move to add a variation; the game\'s moves stay as they are. Tap a move to comment on it.'**
  String get teachingAnnotationHint;

  /// Teacher screens: the game was unshared or the lessons ended.
  ///
  /// In en, this message translates to:
  /// **'This game is no longer shared.'**
  String get teachingGameNotShared;

  /// Teaching: rate limit.
  ///
  /// In en, this message translates to:
  /// **'Too many at once. Try again in a minute.'**
  String get teachingTooMany;

  /// Review: a teacher's comments on the game.
  ///
  /// In en, this message translates to:
  /// **'Comments from {name}'**
  String teachingTeacherComments(String name);

  /// Teacher comments screen: title while loading.
  ///
  /// In en, this message translates to:
  /// **'Teacher\'s comments'**
  String get teachingTeacherCommentsTitle;

  /// Review and comments screen: changed after publishing.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get teachingTeacherCommentsUpdated;

  /// Teacher comments screen: deleted.
  ///
  /// In en, this message translates to:
  /// **'These comments are no longer there.'**
  String get teachingTeacherCommentsGone;

  /// Teaching: the thread about a game.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get teachingMessages;

  /// Thread screen: title.
  ///
  /// In en, this message translates to:
  /// **'Messages with {name}'**
  String teachingMessagesWith(String name);

  /// Thread screen: text field hint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get teachingMessageHint;

  /// Thread screen: empty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Ask or explain something about this game.'**
  String get teachingMessagesEmpty;

  /// Thread screen: send button.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get teachingMessageSend;

  /// Thread screen: send failed.
  ///
  /// In en, this message translates to:
  /// **'The message was not sent.'**
  String get teachingMessageFailed;

  /// Thread screen: the move a message is about.
  ///
  /// In en, this message translates to:
  /// **'Move {number}'**
  String teachingMessageAboutMove(int number);

  /// Review menu: open the thread with one teacher.
  ///
  /// In en, this message translates to:
  /// **'Messages to {name}'**
  String teachingMessagesWithTeacher(String name);

  /// Teacher screen (student side): the games shared with this teacher.
  ///
  /// In en, this message translates to:
  /// **'Shared games'**
  String get teachingSharedGames;

  /// Shared games screen: title.
  ///
  /// In en, this message translates to:
  /// **'Shared with {name}'**
  String teachingSharedWith(String name);

  /// Shared games screen: empty.
  ///
  /// In en, this message translates to:
  /// **'No games shared yet'**
  String get teachingSharedGamesEmpty;

  /// Shared games screen: how to share.
  ///
  /// In en, this message translates to:
  /// **'Open a game and choose “Share with teacher”.'**
  String get teachingSharedGamesEmptyHint;

  /// Profile form, editing: how often the username can change.
  ///
  /// In en, this message translates to:
  /// **'You can change it once in 30 days.'**
  String get teachingHandleChangeRule;

  /// Profile form: the username changed less than 30 days ago.
  ///
  /// In en, this message translates to:
  /// **'You can change your username again on {date}.'**
  String teachingHandleChangeTooSoon(String date);

  /// Profile form: the username changed recently, no date known.
  ///
  /// In en, this message translates to:
  /// **'You changed your username less than 30 days ago.'**
  String get teachingHandleChangeTooSoonLater;

  /// Thread: the move a message is about, e.g. 'Zu 12. Sf3'.
  ///
  /// In en, this message translates to:
  /// **'About {move}'**
  String teachingMessageAbout(String move);

  /// Thread: a move without the game's analysis, e.g. 'Zug 12, Weiss'.
  ///
  /// In en, this message translates to:
  /// **'move {number}, {side}'**
  String teachingMessageMoveFallback(int number, String side);

  /// Thread: removes the move from the next message.
  ///
  /// In en, this message translates to:
  /// **'About the whole game'**
  String get teachingMessageWholeGame;

  /// Game row: messages about the game.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 message} other{{count} messages}}'**
  String teachingMessageCount(int count);

  /// Game row: unread messages.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String teachingMessageUnread(int count);

  /// Overview: card with unread teaching messages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get teachingUnreadTitle;

  /// Overview: unread threads not listed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more conversation} other{{count} more conversations}}'**
  String teachingUnreadMore(int count);

  /// New badges sheet: label above what the badge was earned for.
  ///
  /// In en, this message translates to:
  /// **'Earned for'**
  String get achievementsEarnedFor;

  /// New badges sheet: to the next badge.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get achievementsNewNext;

  /// New badges sheet: closes it on the last badge.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get achievementsNewDone;

  /// New badges sheet: page dots, for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Badge {index} of {count}'**
  String achievementsNewPage(int index, int count);

  /// Tactics: button that hides everything but the board.
  ///
  /// In en, this message translates to:
  /// **'Focus mode: only the board'**
  String get puzzleFocus;

  /// Tactics focus mode: the small button that shows everything again.
  ///
  /// In en, this message translates to:
  /// **'Leave focus mode'**
  String get puzzleFocusExit;

  /// Game page: opens the game on the analysis board with the phone's engine.
  ///
  /// In en, this message translates to:
  /// **'Analyse on this phone'**
  String get gameDetailAnalyseOnDevice;

  /// Game page: under the on-device analysis button.
  ///
  /// In en, this message translates to:
  /// **'Step through the game with the engine on your phone. Free, no coach.'**
  String get gameDetailAnalyseOnDeviceHint;

  /// Analysis board with a game: before the first move.
  ///
  /// In en, this message translates to:
  /// **'Start position'**
  String get analysisBoardGameStart;

  /// Analysis board with a game: where in the game, counted in half-moves.
  ///
  /// In en, this message translates to:
  /// **'move {index} of {count}'**
  String analysisBoardGameMove(int index, int count);

  /// Analysis board: drops the tried moves for the game's.
  ///
  /// In en, this message translates to:
  /// **'Back to the game'**
  String get analysisBoardBackToGame;

  /// Tactics: the puzzle streak mode's name.
  ///
  /// In en, this message translates to:
  /// **'Puzzle streak'**
  String get streakTitle;

  /// Tactics hub: the puzzle streak card.
  ///
  /// In en, this message translates to:
  /// **'Harder with every solve. Three misses and you are out.'**
  String get streakCardSubtitle;

  /// Tactics hub: best streak on this phone.
  ///
  /// In en, this message translates to:
  /// **'Best: {points} points'**
  String streakCardBest(int points);

  /// Puzzle streak: puzzles solved in this run.
  ///
  /// In en, this message translates to:
  /// **'Streak {count}'**
  String streakSeries(int count);

  /// Puzzle streak: points of this run.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 point} other{{count} points}}'**
  String streakPoints(int count);

  /// Puzzle streak: what the puzzle on the board is worth.
  ///
  /// In en, this message translates to:
  /// **'This puzzle: +{points}'**
  String streakWorth(int points);

  /// Puzzle streak: the strikes, for screen readers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No misses left} =1{1 miss left} other{{count} misses left}}'**
  String streakStrikesLeft(int count);

  /// Puzzle streak: after the last miss.
  ///
  /// In en, this message translates to:
  /// **'See the result'**
  String get streakSeeResult;

  /// Puzzle streak result: the run beat the best.
  ///
  /// In en, this message translates to:
  /// **'New best'**
  String get streakNewBest;

  /// Puzzle streak result: solves in the run.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No puzzle solved} =1{1 puzzle solved} other{{count} puzzles solved}}'**
  String streakSolved(int count);

  /// Puzzle streak result: best run on this phone.
  ///
  /// In en, this message translates to:
  /// **'Your best: {points} points, {count} in a row'**
  String streakBest(int points, int count);

  /// Puzzle streak result: the puzzles count as usual.
  ///
  /// In en, this message translates to:
  /// **'Every puzzle counted for your tactics rating and Strength.'**
  String get streakCountsHint;

  /// Puzzle streak result: starts a new run.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get streakAgain;

  /// Puzzle streak result: leaves.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get streakDone;

  /// Quest card: the bonus for finishing all three, e.g. 'Alle drei: +10 Strength · +5 Battle'.
  ///
  /// In en, this message translates to:
  /// **'All three: {bonus}'**
  String questsBonus(String bonus);

  /// Quest card: all three done, the bonus went to the levels.
  ///
  /// In en, this message translates to:
  /// **'Bonus earned: {bonus}'**
  String questsBonusEarned(String bonus);

  /// Tactics: the timed mode's name.
  ///
  /// In en, this message translates to:
  /// **'Puzzle rush'**
  String get rushTitle;

  /// Tactics hub: the puzzle rush card.
  ///
  /// In en, this message translates to:
  /// **'As many puzzles as you can in 3, 5 or 10 minutes.'**
  String get rushCardSubtitle;

  /// Puzzle rush: above the choice of time.
  ///
  /// In en, this message translates to:
  /// **'Solve as many puzzles as you can before the time is up. They get harder with every puzzle; a miss only costs the move.'**
  String get rushIntro;

  /// Puzzle rush: a duration to pick.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes'**
  String rushMinutes(int minutes);

  /// Puzzle rush: best run of a duration, next to it.
  ///
  /// In en, this message translates to:
  /// **'Best {count}'**
  String rushBestShort(int count);

  /// Puzzle rush: starts the clock.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get rushStart;

  /// Puzzle rush: on to the next puzzle, counted as missed.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get rushSkip;

  /// Puzzle rush clock, for screen readers.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String rushTimeLeft(String time);

  /// Puzzle rush result: heading.
  ///
  /// In en, this message translates to:
  /// **'Time is up · {minutes} minutes'**
  String rushTimeIsUp(int minutes);

  /// Puzzle rush result: misses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No miss} =1{1 missed} other{{count} missed}}'**
  String rushMissed(int count);

  /// Puzzle rush result: best of the duration on this phone.
  ///
  /// In en, this message translates to:
  /// **'Your best in {minutes} minutes: {count}'**
  String rushBest(int minutes, int count);

  /// Puzzle rush result: back to the choice of duration.
  ///
  /// In en, this message translates to:
  /// **'Other time'**
  String get rushOtherTime;

  /// Opening review: the student played their move of another line in this position.
  ///
  /// In en, this message translates to:
  /// **'Also your move, in another line. Here this line\'s move is asked for.'**
  String get openingTrainerOtherLine;

  /// Opening review: as openingTrainerOtherLine, naming the line asked for.
  ///
  /// In en, this message translates to:
  /// **'Also your move, in another line. Here: {line}.'**
  String openingTrainerOtherLineOf(String line);

  /// Opening page: to the list of all openings.
  ///
  /// In en, this message translates to:
  /// **'All openings'**
  String get openingsAll;

  /// Opening card: opens the opening's page with its games, a page at a time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The game} other{All {count} games}}'**
  String openingsAllGames(int count);

  /// A list the server pages: loads the next page.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get listShowMore;

  /// Sign-in error: the address of the Apple ID belongs to an account made another way.
  ///
  /// In en, this message translates to:
  /// **'This Apple ID\'s e-mail address already has a Bogner Chess account. Sign in the way you signed up, with Google or with your e-mail address.'**
  String get signInAppleExistsMessage;

  /// Sign-in error: Sign in with Apple needs an Apple ID on the device.
  ///
  /// In en, this message translates to:
  /// **'No Apple ID is signed in on this device. Sign in to your Apple ID in Settings, or choose another way below.'**
  String get signInAppleNoAccountMessage;

  /// Small line under a sign-in error with the platform error numbers.
  ///
  /// In en, this message translates to:
  /// **'Error code: {code}'**
  String signInErrorCode(String code);

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get emailAuthSignUpTitle;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'E-mail address'**
  String get emailAuthEmailLabel;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get emailAuthPasswordLabel;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get emailAuthPasswordHint;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get emailAuthShowPassword;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get emailAuthHidePassword;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get emailAuthSignInButton;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get emailAuthSignUpButton;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get emailAuthForgotPassword;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Create one'**
  String get emailAuthToSignUp;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get emailAuthToSignIn;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address.'**
  String get emailAuthInvalidEmail;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get emailAuthPasswordMissing;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'The password needs at least 8 characters.'**
  String get emailAuthPasswordTooShort;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Wrong e-mail address or password. If you signed up with Apple or Google, sign in that way.'**
  String get emailAuthWrongCredentials;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Your account is not fully set up. Confirm your e-mail address with the link in our e-mail, or tap “Forgot password?”.'**
  String get emailAuthNotSetUp;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled.'**
  String get emailAuthDisabled;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'There is already an account for this e-mail address. Sign in, or reset your password.'**
  String get emailAuthTaken;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes.'**
  String get emailAuthRateLimited;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check your connection and try again.'**
  String get emailAuthFailed;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'If there is an account for {email}, we have sent you a link to reset the password.'**
  String emailAuthResetSent(String email);

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'Send link again'**
  String get accountResendVerification;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'We have sent you the link again.'**
  String get accountVerificationSent;

  /// Native e-mail sign-in and sign-up, or the account screen's verify link.
  ///
  /// In en, this message translates to:
  /// **'The link could not be sent. Try again later.'**
  String get accountVerificationFailed;

  /// Sign-in screen: button that signs in with a Lichess account. Lichess is a name, do not translate.
  ///
  /// In en, this message translates to:
  /// **'Continue with Lichess'**
  String get signInLichess;

  /// Short caption under the two win chances in the row under the board, White's first. Room for about 15 characters.
  ///
  /// In en, this message translates to:
  /// **'White : Black'**
  String get engineFactChancesShort;

  /// Short caption under the share of players of the mover's rating who find the best move, in the row under the board. Room for about 15 characters.
  ///
  /// In en, this message translates to:
  /// **'find this move'**
  String get engineFactFoundShort;

  /// Unterricht: subtitle of the row that opens the contacts.
  ///
  /// In en, this message translates to:
  /// **'Find people or add someone nearby'**
  String get teachingContactsFind;

  /// First visit to the contacts or Unterricht: heading above the username form.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileSetupTitle;

  /// First visit to the contacts or Unterricht: what others see of the user.
  ///
  /// In en, this message translates to:
  /// **'Others find you by your username and add you as a contact. They see your username, your display name and your levels, nothing else.'**
  String get profileSetupIntro;

  /// Player screen: button that asks the person to be a contact.
  ///
  /// In en, this message translates to:
  /// **'Send contact request'**
  String get teachingSendContactRequest;

  /// Player screen and contacts: takes back the user's open contact request.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get teachingWithdrawContactRequest;

  /// Player screen: the person sent the user a contact request.
  ///
  /// In en, this message translates to:
  /// **'Wants to be your contact'**
  String get teachingContactAsksYou;

  /// Contacts screen: section header above open contact requests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get teachingContactRequests;

  /// Contacts screen: an incoming contact request.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to be your contact'**
  String teachingContactRequestIncoming(String name);

  /// Snack bar: a new contact request within 7 days of a decline.
  ///
  /// In en, this message translates to:
  /// **'This person declined. You can ask again in a few days.'**
  String get teachingContactRequestTooSoon;

  /// Nearby: the user already sent this person a contact request.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get teachingNearbyRequested;

  /// Top bar contacts button with a badge: accessibility label.
  ///
  /// In en, this message translates to:
  /// **'Contacts, {count} new requests'**
  String teachingContactsWithRequests(int count);

  /// Remove contact dialog: contacts are mutual.
  ///
  /// In en, this message translates to:
  /// **'You will no longer be each other\'s contacts. {name} is not notified.'**
  String teachingRemoveContactMutualMessage(String name);

  /// Contacts screen: empty list.
  ///
  /// In en, this message translates to:
  /// **'Find people by their exact username and send them a contact request. Once they accept, you are connected.'**
  String get teachingContactsEmptyRequests;

  /// Profile and message menu: report the person.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get teachingReport;

  /// Profile: block the person.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get teachingBlock;

  /// Profile and blocked list: lift the block.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get teachingUnblock;

  /// Profile status: the user blocked this person.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get teachingBlocked;

  /// Block dialog title.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String teachingBlockConfirm(String name);

  /// Block dialog message.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer find you or be able to send you requests or messages. Your contact and your lessons end. {name} is not notified.'**
  String teachingBlockMessage(String name);

  /// Unblock dialog title.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String teachingUnblockConfirm(String name);

  /// Unblock dialog message.
  ///
  /// In en, this message translates to:
  /// **'You can find and ask each other again. Your contact and lessons do not come back by themselves.'**
  String get teachingUnblockMessage;

  /// Contacts screen row and screen title: the people the user blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get teachingBlockedPlayers;

  /// Blocked people: empty list.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone.'**
  String get teachingBlockedPlayersEmpty;

  /// Report sheet title for a person.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String teachingReportTitle(String name);

  /// Report sheet title for a message.
  ///
  /// In en, this message translates to:
  /// **'Report message from {name}'**
  String teachingReportMessageTitle(String name);

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Harassment or insults'**
  String get teachingReportReasonHarassment;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get teachingReportReasonSpam;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get teachingReportReasonInappropriate;

  /// Report reason.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get teachingReportReasonOther;

  /// Report sheet: free text field.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get teachingReportDetails;

  /// Report sheet: switch to block the person too.
  ///
  /// In en, this message translates to:
  /// **'Also block'**
  String get teachingReportAlsoBlock;

  /// Report sheet: send button.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get teachingReportSend;

  /// Snack bar after a report.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We review your report within 24 hours.'**
  String get teachingReportSent;

  /// Snack bar: report failed.
  ///
  /// In en, this message translates to:
  /// **'The report could not be sent. Please try again.'**
  String get teachingReportFailed;

  /// Snack bar: more than 10 reports a day.
  ///
  /// In en, this message translates to:
  /// **'You have sent many reports today. Please try again tomorrow.'**
  String get teachingReportRateLimited;

  /// Snack bar: a contact request to a person the user blocked.
  ///
  /// In en, this message translates to:
  /// **'You blocked this person. Unblock them first.'**
  String get teachingPlayerBlocked;

  /// Heading of the settings section where the app language is picked.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsSectionLanguage;

  /// Choice in the language section: the app follows the language of the device.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get settingsLanguageSystem;

  /// Title of the Play screen and the Overview card: daily games between contacts.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playTitle;

  /// Overview Play card: games where it is the user’s move.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your move in 1 game} other{Your move in {count} games}}'**
  String playCardYourMove(int count);

  /// Overview Play card: open challenges to the user.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new challenge} other{{count} new challenges}}'**
  String playCardChallenges(int count);

  /// Play list section and game status: the user is to move.
  ///
  /// In en, this message translates to:
  /// **'Your move'**
  String get playSectionYourMove;

  /// Play list section: the opponent is to move.
  ///
  /// In en, this message translates to:
  /// **'Their move'**
  String get playSectionTheirMove;

  /// Play list section: open challenges to the user.
  ///
  /// In en, this message translates to:
  /// **'Challenges to you'**
  String get playSectionIncoming;

  /// Play list section: open challenges the user sent.
  ///
  /// In en, this message translates to:
  /// **'Your challenges'**
  String get playSectionOutgoing;

  /// Play list section: games and challenges that ended in the last days.
  ///
  /// In en, this message translates to:
  /// **'Recently ended'**
  String get playSectionEnded;

  /// Time control of a daily game.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day per move} other{{days} days per move}}'**
  String playDaysPerMove(int days);

  /// The user’s colour in a daily game.
  ///
  /// In en, this message translates to:
  /// **'You play White'**
  String get playYouPlayWhite;

  /// The user’s colour in a daily game.
  ///
  /// In en, this message translates to:
  /// **'You play Black'**
  String get playYouPlayBlack;

  /// A challenge with random colours: drawn when it is accepted.
  ///
  /// In en, this message translates to:
  /// **'Colours drawn at random'**
  String get playColorDrawn;

  /// Button: accept a challenge.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get playAccept;

  /// Button: decline a challenge or a draw offer.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get playDecline;

  /// Button: withdraw the user’s own challenge.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get playWithdraw;

  /// Play list: empty state title.
  ///
  /// In en, this message translates to:
  /// **'No games yet'**
  String get playEmptyTitle;

  /// Play list: empty state text, how to challenge a contact.
  ///
  /// In en, this message translates to:
  /// **'Challenge a contact, as a daily game with days per move or live with a clock.'**
  String get playEmptyMessage;

  /// Play list: empty state button to the contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get playEmptyAction;

  /// Play: loading failed.
  ///
  /// In en, this message translates to:
  /// **'Your games could not be loaded.'**
  String get playLoadFailed;

  /// Result of a finished daily game for the user.
  ///
  /// In en, this message translates to:
  /// **'You won'**
  String get playOutcomeWon;

  /// Result of a finished daily game for the user.
  ///
  /// In en, this message translates to:
  /// **'You lost'**
  String get playOutcomeLost;

  /// Result of a finished daily game.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get playOutcomeDraw;

  /// An aborted daily game (does not count).
  ///
  /// In en, this message translates to:
  /// **'Aborted'**
  String get playOutcomeAborted;

  /// A daily game that ended in a way this app version does not know.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get playOutcomeEnded;

  /// An ended challenge: declined.
  ///
  /// In en, this message translates to:
  /// **'Challenge declined'**
  String get playChallengeDeclined;

  /// An ended challenge: withdrawn by the challenger.
  ///
  /// In en, this message translates to:
  /// **'Challenge withdrawn'**
  String get playChallengeCancelled;

  /// An ended challenge: nobody answered within 7 days.
  ///
  /// In en, this message translates to:
  /// **'Challenge expired'**
  String get playChallengeExpired;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'by checkmate'**
  String get playReasonCheckmate;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'by stalemate'**
  String get playReasonStalemate;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'by resignation'**
  String get playReasonResignation;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'on time'**
  String get playReasonTimeout;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'by agreement'**
  String get playReasonAgreement;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'by repetition'**
  String get playReasonRepetition;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'by the fifty-move rule'**
  String get playReasonFiftyMoves;

  /// Why a daily game ended, after the result.
  ///
  /// In en, this message translates to:
  /// **'by insufficient material'**
  String get playReasonInsufficient;

  /// Time left for a move, days and hours.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}} {hours} h left'**
  String playLeftDays(int days, int hours);

  /// Time left for a move, hours and minutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min left'**
  String playLeftHours(int hours, int minutes);

  /// Time left for a move, minutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min left'**
  String playLeftMinutes(int minutes);

  /// Deadline of a move far ahead; date is e.g. Fri, Nov 28.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String playDeadlineDate(String date);

  /// The deadline of a move has passed; the server ends the game shortly.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get playDeadlinePassed;

  /// Game status: the opponent is to move.
  ///
  /// In en, this message translates to:
  /// **'{name} to move'**
  String playTheirMove(String name);

  /// Button: offer a draw.
  ///
  /// In en, this message translates to:
  /// **'Offer draw'**
  String get playOfferDraw;

  /// Banner: the user’s draw offer stands.
  ///
  /// In en, this message translates to:
  /// **'You offered a draw.'**
  String get playDrawOfferedByMe;

  /// Banner: the opponent offers a draw.
  ///
  /// In en, this message translates to:
  /// **'{name} offers a draw.'**
  String playDrawOfferedToMe(String name);

  /// Button: resign the game.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get playResign;

  /// Confirm dialog title: resign.
  ///
  /// In en, this message translates to:
  /// **'Resign this game?'**
  String get playResignConfirm;

  /// Confirm dialog text: resign.
  ///
  /// In en, this message translates to:
  /// **'{name} wins the game.'**
  String playResignMessage(String name);

  /// Button: abort a game before both sides moved.
  ///
  /// In en, this message translates to:
  /// **'Abort game'**
  String get playAbort;

  /// Confirm dialog title: abort.
  ///
  /// In en, this message translates to:
  /// **'Abort this game?'**
  String get playAbortConfirm;

  /// Confirm dialog text: abort.
  ///
  /// In en, this message translates to:
  /// **'It does not count and is not saved.'**
  String get playAbortMessage;

  /// Dialog button: do nothing.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get playCancel;

  /// Button: turn the board around.
  ///
  /// In en, this message translates to:
  /// **'Flip board'**
  String get playFlip;

  /// Snack bar: a move failed (network or server).
  ///
  /// In en, this message translates to:
  /// **'The move was not sent. Please try again.'**
  String get playMoveFailed;

  /// Snack bar: the server refused a move as illegal.
  ///
  /// In en, this message translates to:
  /// **'That move is not possible here. The game was reloaded.'**
  String get playMoveIllegal;

  /// Snack bar: the game changed elsewhere (other device, the opponent).
  ///
  /// In en, this message translates to:
  /// **'The game has moved on and was reloaded.'**
  String get playMoveStale;

  /// Snack bar: an action on a game that ended (perhaps on time).
  ///
  /// In en, this message translates to:
  /// **'The game is over.'**
  String get playGameOver;

  /// Snack bar: a Play action failed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Please try again.'**
  String get playActionFailed;

  /// Game screen: the game is not the user’s or was deleted.
  ///
  /// In en, this message translates to:
  /// **'This game is no longer available.'**
  String get playGameGone;

  /// Button on an ended game: open it in the library, where it can be analysed.
  ///
  /// In en, this message translates to:
  /// **'Analyse in the library'**
  String get playAnalyseInLibrary;

  /// Game screen: the user’s open challenge.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to answer.'**
  String playChallengeWaiting(String name);

  /// Game screen: an open challenge to the user.
  ///
  /// In en, this message translates to:
  /// **'{name} challenges you.'**
  String playChallengesYou(String name);

  /// Profile button: challenge a contact to a daily game.
  ///
  /// In en, this message translates to:
  /// **'Challenge'**
  String get playChallenge;

  /// Challenge sheet title.
  ///
  /// In en, this message translates to:
  /// **'Challenge {name}'**
  String playChallengeTitle(String name);

  /// Challenge sheet: label of the time control choice.
  ///
  /// In en, this message translates to:
  /// **'Days per move'**
  String get playDaysLabel;

  /// Challenge sheet: one choice of days per move.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String playDaysOption(int days);

  /// Challenge sheet: label of the colour choice.
  ///
  /// In en, this message translates to:
  /// **'Your colour'**
  String get playColorLabel;

  /// Challenge sheet: play White.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get playColorWhite;

  /// Challenge sheet: play Black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get playColorBlack;

  /// Challenge sheet: colours drawn at random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get playColorRandom;

  /// Challenge sheet: send button.
  ///
  /// In en, this message translates to:
  /// **'Send challenge'**
  String get playSendChallenge;

  /// Snack bar after sending a challenge.
  ///
  /// In en, this message translates to:
  /// **'Challenge sent.'**
  String get playChallengeSent;

  /// Snack bar: one open challenge per pair.
  ///
  /// In en, this message translates to:
  /// **'There is already an open challenge between you two.'**
  String get playChallengeOpen;

  /// Snack bar: the user’s limit of open games.
  ///
  /// In en, this message translates to:
  /// **'You already have 30 open games and challenges. Finish one first.'**
  String get playLimitReached;

  /// Snack bar: the contact’s limit of open games.
  ///
  /// In en, this message translates to:
  /// **'This contact has too many open games right now.'**
  String get playOpponentLimit;

  /// Snack bar: challenge to someone who is not a contact.
  ///
  /// In en, this message translates to:
  /// **'You can only play your contacts.'**
  String get playNotContact;

  /// Snack bar: rate limit of challenges or moves.
  ///
  /// In en, this message translates to:
  /// **'Too much at once. Please wait a moment.'**
  String get playRateLimited;

  /// Profile button: open the running game with this contact.
  ///
  /// In en, this message translates to:
  /// **'Show game'**
  String get playShowGame;

  /// Profile button: open the open challenge with this contact.
  ///
  /// In en, this message translates to:
  /// **'Show challenge'**
  String get playShowChallenge;

  /// Challenge sheet: a daily game (days per move).
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get playKindDaily;

  /// Challenge sheet: a live game with a clock.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get playKindLive;

  /// Challenge sheet: label of the live presets.
  ///
  /// In en, this message translates to:
  /// **'Time control'**
  String get playTimeControlLabel;

  /// A live preset group: blitz (3 or 5 minutes).
  ///
  /// In en, this message translates to:
  /// **'Blitz'**
  String get playCategoryBlitz;

  /// A live preset group: rapid (10 or 15 minutes).
  ///
  /// In en, this message translates to:
  /// **'Rapid'**
  String get playCategoryRapid;

  /// A live preset group: classical (30 minutes).
  ///
  /// In en, this message translates to:
  /// **'Classical'**
  String get playCategoryClassical;

  /// Chip on a live game in the Play list.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get playLiveChip;

  /// Waiting screen of a live challenge: the challenged contact.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name}'**
  String playWaitingFor(String name);

  /// Waiting screen: how long a live challenge stands.
  ///
  /// In en, this message translates to:
  /// **'The challenge expires after one minute.'**
  String get playWaitingHint;

  /// A countdown in seconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s left'**
  String playSecondsLeft(int seconds);

  /// Button after a live challenge ended unanswered: back to the Play list.
  ///
  /// In en, this message translates to:
  /// **'Back to Play'**
  String get playBackToList;

  /// Live game banner before the clocks start: the user must make the first move in time.
  ///
  /// In en, this message translates to:
  /// **'Your first move: {seconds} s left'**
  String playFirstMoveYou(int seconds);

  /// Live game banner before the clocks start: the opponent must make the first move in time.
  ///
  /// In en, this message translates to:
  /// **'First move of {name}: {seconds} s left'**
  String playFirstMoveThem(String name, int seconds);

  /// Live game banner: what happens without a first move.
  ///
  /// In en, this message translates to:
  /// **'Otherwise the game is aborted.'**
  String get playFirstMoveHint;

  /// Live game: the connection to the server is down and being restored.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get playReconnecting;

  /// Banner while the app is open: a live challenge arrived.
  ///
  /// In en, this message translates to:
  /// **'{name} challenges you to a live game'**
  String playLiveChallengeTitle(String name);

  /// Snack bar: one live game at a time (the user).
  ///
  /// In en, this message translates to:
  /// **'You are already playing a live game or waiting for an answer.'**
  String get playLiveBusy;

  /// Snack bar: one live game at a time (the contact).
  ///
  /// In en, this message translates to:
  /// **'This contact is playing a live game right now.'**
  String get playOpponentLiveBusy;

  /// Accessibility label of White’s clock.
  ///
  /// In en, this message translates to:
  /// **'White’s clock'**
  String get playClockWhite;

  /// Accessibility label of Black’s clock.
  ///
  /// In en, this message translates to:
  /// **'Black’s clock'**
  String get playClockBlack;

  /// Button under the user’s own picture on their profile.
  ///
  /// In en, this message translates to:
  /// **'Change profile picture'**
  String get teachingPictureChange;

  /// Title of the screen where the user picks a photo or an avatar.
  ///
  /// In en, this message translates to:
  /// **'Profile picture'**
  String get teachingPictureTitle;

  /// Heading of the photo part.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get teachingPhotoSection;

  /// Opens the photo library.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get teachingPhotoChoose;

  /// Opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get teachingPhotoTake;

  /// Removes the user’s photo.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get teachingPhotoRemove;

  /// Who sees the photo.
  ///
  /// In en, this message translates to:
  /// **'Only your contacts see your photo. When you accept a contact request, that person sees it too. Everyone else sees your avatar.'**
  String get teachingPhotoHint;

  /// Heading of the grid of bundled pictures.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get teachingAvatarSection;

  /// The choice without an avatar: the initial is shown.
  ///
  /// In en, this message translates to:
  /// **'No avatar'**
  String get teachingAvatarNone;

  /// Accessibility label of one avatar in the grid.
  ///
  /// In en, this message translates to:
  /// **'Avatar {number}'**
  String teachingAvatarLabel(int number);

  /// A failed change of the picture.
  ///
  /// In en, this message translates to:
  /// **'The profile picture could not be saved.'**
  String get teachingPictureFailed;

  /// The server could not read the picked image.
  ///
  /// In en, this message translates to:
  /// **'This picture cannot be used.'**
  String get teachingPhotoInvalid;

  /// New game tab: choice to play a contact.
  ///
  /// In en, this message translates to:
  /// **'Play a contact'**
  String get newGamePlayContact;

  /// New game tab: hint under “Play a contact” when nothing waits.
  ///
  /// In en, this message translates to:
  /// **'Daily or live games against your contacts.'**
  String get newGamePlayContactHint;

  /// Play list: button to challenge a contact.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get playNewChallenge;

  /// Title of the sheet that picks the contact to challenge.
  ///
  /// In en, this message translates to:
  /// **'Who do you want to challenge?'**
  String get playPickContact;

  /// Contact picker when the user has no contacts.
  ///
  /// In en, this message translates to:
  /// **'You have no contacts yet. Add someone first.'**
  String get playNoContacts;

  /// Contact picker: an open challenge between the two blocks a new one.
  ///
  /// In en, this message translates to:
  /// **'Challenge open'**
  String get playChallengePending;

  /// Live game status: the user's move has not been confirmed by the server yet.
  ///
  /// In en, this message translates to:
  /// **'Sending your move…'**
  String get playMoveSending;

  /// Confirm dialog title: offer a draw.
  ///
  /// In en, this message translates to:
  /// **'Offer a draw?'**
  String get playOfferDrawConfirm;

  /// Confirm dialog text: offer a draw.
  ///
  /// In en, this message translates to:
  /// **'{name} can accept or decline. The offer stands until the next move.'**
  String playOfferDrawMessage(String name);

  /// Snack bar: the challenge was already answered, withdrawn or expired.
  ///
  /// In en, this message translates to:
  /// **'This challenge is no longer open.'**
  String get playChallengeNotOpen;

  /// Snack bar: the server refused a draw offer.
  ///
  /// In en, this message translates to:
  /// **'You cannot offer a draw right now.'**
  String get playDrawOfferNotAllowed;

  /// Snack bar: the draw offer was withdrawn by a move before the answer.
  ///
  /// In en, this message translates to:
  /// **'The draw offer is no longer open.'**
  String get playNoDrawOffer;

  /// Snack bar: both sides have moved, abort is over.
  ///
  /// In en, this message translates to:
  /// **'This game can no longer be aborted.'**
  String get playAbortNotAllowed;

  /// Snack bar: playing against contacts needs a player profile.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile first to play against contacts.'**
  String get playProfileRequired;

  /// Bot game: text of the dialog that asks before leaving an unfinished game.
  ///
  /// In en, this message translates to:
  /// **'It will not be saved.'**
  String get botLeaveMessage;

  /// Bot game: text of the resign dialog.
  ///
  /// In en, this message translates to:
  /// **'{name} wins the game.'**
  String botResignMessage(String name);

  /// Bot editor: text of the delete dialog.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get botDeleteMessage;

  /// Snack bar: iOS refused the camera for the app.
  ///
  /// In en, this message translates to:
  /// **'The app has no access to the camera.'**
  String get teachingPhotoCameraDenied;

  /// Snack bar: iOS refused the photo library for the app.
  ///
  /// In en, this message translates to:
  /// **'The app has no access to your photos.'**
  String get teachingPhotoLibraryDenied;

  /// Snack bar action: opens the app's iOS settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get teachingPhotoOpenSettings;

  /// Snack bar: the camera or the photo library failed.
  ///
  /// In en, this message translates to:
  /// **'The picture could not be opened.'**
  String get teachingPhotoPickFailed;

  /// Snack bar: the server limits profile picture changes.
  ///
  /// In en, this message translates to:
  /// **'Too many changes. Try again later.'**
  String get teachingPictureRateLimited;

  /// Dialog before a picked photo is uploaded: title above the round preview.
  ///
  /// In en, this message translates to:
  /// **'Use this photo?'**
  String get teachingPhotoConfirmTitle;

  /// Dialog before a picked photo is uploaded: under the round preview.
  ///
  /// In en, this message translates to:
  /// **'This is how your contacts see you.'**
  String get teachingPhotoConfirmMessage;

  /// Dialog before a picked photo is uploaded: confirms.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get teachingPhotoUse;

  /// Message thread, top bar: opens the game the thread is about.
  ///
  /// In en, this message translates to:
  /// **'Open the game'**
  String get teachingThreadOpenGame;

  /// Error under the username field when the server refuses for a reason the app does not know.
  ///
  /// In en, this message translates to:
  /// **'The account could not be added. Try again later.'**
  String get gameAccountsAddFailed;

  /// Under the progress bar when notifications are not allowed, so no notification is promised.
  ///
  /// In en, this message translates to:
  /// **'You can leave the app. The analysis keeps running, and you will find it here.'**
  String get gameDetailLeaveHintNoPush;

  /// The name of a level lane by its id, so that it is in the app's language whatever the server sends.
  ///
  /// In en, this message translates to:
  /// **'{lane, select, strength{Strength} vision{Vision} knowledge{Knowledge} precision{Precision} wisdom{Wisdom} battle{Battle} discipline{Discipline} other{}}'**
  String rewardsLaneName(String lane);

  /// Question when leaving the annotation of a student's game with unsaved comments.
  ///
  /// In en, this message translates to:
  /// **'Save the changes to the comments?'**
  String get teachingAnnotationUnsaved;

  /// Message of the dialog that confirms deleting a prep.
  ///
  /// In en, this message translates to:
  /// **'The prep and its lines are deleted. This cannot be undone.'**
  String get prepDeleteMessage;

  /// Message of the dialog that confirms replacing the lines of a prep with an imported PGN.
  ///
  /// In en, this message translates to:
  /// **'The current lines and their comments are lost.'**
  String get prepImportReplaceMessage;

  /// Message of the dialog that asks whether to save before leaving the prep editor or a teacher's comments.
  ///
  /// In en, this message translates to:
  /// **'Without saving, your changes are lost.'**
  String get prepUnsavedMessage;

  /// Title of the dialog before the move tree editor deletes a move that has moves after it. move is the move with its number, e.g. 2. Nf3.
  ///
  /// In en, this message translates to:
  /// **'Delete {move} and the moves after it?'**
  String prepDeleteMoveConfirm(String move);

  /// Message of that dialog. count is at least 2.
  ///
  /// In en, this message translates to:
  /// **'{count} moves are deleted, with their comments.'**
  String prepDeleteMoveMessage(int count);

  /// Title of the dialog before the consent to the AI analysis is withdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your consent?'**
  String get consentAiWithdrawConfirm;

  /// Message of that dialog.
  ///
  /// In en, this message translates to:
  /// **'New games are not analysed until you agree again. Your existing analyses stay.'**
  String get consentAiWithdrawMessage;

  /// Confirm button of that dialog.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get consentAiWithdrawYes;

  /// Cancel button of that dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get consentAiWithdrawCancel;

  /// Title of the notification explainer shown after sending or accepting a challenge.
  ///
  /// In en, this message translates to:
  /// **'Know when it’s your move'**
  String get pushExplainerPlayTitle;

  /// Body of that explainer.
  ///
  /// In en, this message translates to:
  /// **'We’ll let you know when someone challenges you, accepts your challenge or it’s your move in a game. No ads, no reminders.'**
  String get pushExplainerPlayBody;

  /// Settings hint while iOS has not been asked for notifications yet.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Turn them on to hear when your analysis is ready and when it’s your move.'**
  String get pushSettingsOffHint;

  /// Button under the notifications-off hints; shows the iOS prompt.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications'**
  String get pushSettingsTurnOn;

  /// Hint on the Play screen while notifications are not allowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off: you won’t hear when someone challenges you or it’s your move.'**
  String get playPushOffHint;

  /// Snackbar when the server’s content filter refuses a message or comment.
  ///
  /// In en, this message translates to:
  /// **'This message isn’t allowed. Please keep it friendly.'**
  String get contentNotAllowed;

  /// Form error when the content filter refuses a handle or display name.
  ///
  /// In en, this message translates to:
  /// **'This name isn’t allowed. Please choose another one.'**
  String get contentNotAllowedName;

  /// Puzzle rush: a duration to pick.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String rushDuration(int minutes);

  /// Puzzle rush result: heading.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Time is up · 1 minute} other{Time is up · {minutes} minutes}}'**
  String rushTimeIsUpDuration(int minutes);

  /// Puzzle rush result: best of the duration on this phone.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Your best in 1 minute: {count}} other{Your best in {minutes} minutes: {count}}}'**
  String rushBestDuration(int minutes, int count);

  /// Tactics hub: the puzzle rush card.
  ///
  /// In en, this message translates to:
  /// **'As many puzzles as you can in 1, 3, 5 or 10 minutes.'**
  String get rushCardSubtitleDurations;

  /// Blind puzzles: title and tactics hub card.
  ///
  /// In en, this message translates to:
  /// **'Blind puzzles'**
  String get blindTitle;

  /// Tactics hub: the blind puzzles card.
  ///
  /// In en, this message translates to:
  /// **'See the position for a few seconds, then say the solution move by move.'**
  String get blindCardSubtitle;

  /// Blind puzzles: the explanation above the choice of time.
  ///
  /// In en, this message translates to:
  /// **'The position is shown for the time you pick, then it disappears. Say your move: the answer appears as text, then say the next one. A wrong move is a strike, three end the run.'**
  String get blindIntro;

  /// Blind puzzles: a time to show the position, to pick.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{1 second} other{{seconds} seconds}}'**
  String blindSeconds(int seconds);

  /// Blind puzzles: while the position is shown.
  ///
  /// In en, this message translates to:
  /// **'Remember the position'**
  String get blindMemorize;

  /// Blind puzzles: in place of the hidden board.
  ///
  /// In en, this message translates to:
  /// **'Board hidden. Say your move.'**
  String get blindHidden;

  /// Blind puzzles: the opponent move that set the puzzle.
  ///
  /// In en, this message translates to:
  /// **'Last move: {move}'**
  String blindLastMove(String move);

  /// Blind puzzles: the moves played since the board was hidden.
  ///
  /// In en, this message translates to:
  /// **'Moves: {line}'**
  String blindLine(String line);

  /// Blind puzzles: the opponent reply to the last spoken move.
  ///
  /// In en, this message translates to:
  /// **'Answer: {move}'**
  String blindReply(String move);

  /// Blind puzzles: hint in the text field for a typed move.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nf3'**
  String get blindTypeHint;

  /// Blind puzzles: a typed move that is not legal.
  ///
  /// In en, this message translates to:
  /// **'That is not a legal move here.'**
  String get blindTypeInvalid;

  /// Blind puzzles: button that plays the typed move.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get blindTypeSend;

  /// Blind puzzles: a spoken move that is not the solution.
  ///
  /// In en, this message translates to:
  /// **'{move} is not it.'**
  String blindWrong(String move);

  /// Blind puzzles: the puzzle is solved.
  ///
  /// In en, this message translates to:
  /// **'Solved!'**
  String get blindSolved;

  /// Blind puzzles result: heading.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Position shown for 1 second} other{Position shown for {seconds} seconds}}'**
  String blindResultHeading(int seconds);

  /// Blind puzzles result: best points for the time on this phone.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Your best with 1 second: {count}} other{Your best with {seconds} seconds: {count}}}'**
  String blindBest(int seconds, int count);

  /// Blind puzzles: the side to move, White.
  ///
  /// In en, this message translates to:
  /// **'White to move'**
  String get blindWhiteToMove;

  /// Blind puzzles: the side to move, Black.
  ///
  /// In en, this message translates to:
  /// **'Black to move'**
  String get blindBlackToMove;

  /// Tactics hub: subtitle of the blind puzzles card, with both modes.
  ///
  /// In en, this message translates to:
  /// **'See the position for a few seconds, then solve it from memory: by voice or on a board without pieces.'**
  String get blindCardSubtitleModes;

  /// Blind puzzles: the intro above the choice of mode and time.
  ///
  /// In en, this message translates to:
  /// **'The position is shown for the time you pick, then it disappears. A wrong move is a strike, three end the run.'**
  String get blindIntroModes;

  /// Blind puzzles: the mode where the board disappears and the moves are spoken.
  ///
  /// In en, this message translates to:
  /// **'Say the moves'**
  String get blindModeSpeak;

  /// Blind puzzles: what the speaking mode does.
  ///
  /// In en, this message translates to:
  /// **'The board disappears. Say each move, the answer appears as text.'**
  String get blindModeSpeakHint;

  /// Blind puzzles: the mode where the board stays without pieces.
  ///
  /// In en, this message translates to:
  /// **'Hidden pieces'**
  String get blindModePieces;

  /// Blind puzzles: what the hidden-pieces mode does.
  ///
  /// In en, this message translates to:
  /// **'The board stays, the pieces vanish. Tap a piece’s square, then the target.'**
  String get blindModePiecesHint;

  /// Blind puzzles, hidden pieces: shown while a move is wanted.
  ///
  /// In en, this message translates to:
  /// **'Pieces hidden. Make your move on the board.'**
  String get blindPiecesHidden;

  /// Blind puzzles: the button that hides the position before its time is up.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get blindReady;

  /// Blind puzzles: why to hide the position early.
  ///
  /// In en, this message translates to:
  /// **'Got it sooner? Tap Ready: the faster you solve, the more Strength points.'**
  String get blindReadyHint;

  /// Blind puzzles: under a solve when the position was hidden before its time was up.
  ///
  /// In en, this message translates to:
  /// **'Hidden after {seconds} s: speed earns more Strength.'**
  String blindHiddenEarly(int seconds);

  /// Verify-email screen after an e-mail sign-up: title.
  ///
  /// In en, this message translates to:
  /// **'Confirm your e-mail address'**
  String get verifyEmailTitle;

  /// Verify-email screen: where the link went.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Tap it to confirm the address.'**
  String verifyEmailBody(String email);

  /// Verify-email screen: the same without a known address.
  ///
  /// In en, this message translates to:
  /// **'We sent you a link by e-mail. Tap it to confirm the address.'**
  String get verifyEmailBodyNoAddress;

  /// Verify-email screen: the app moves on by itself; spam hint.
  ///
  /// In en, this message translates to:
  /// **'The app continues by itself as soon as the address is confirmed. No mail? Look in the spam folder.'**
  String get verifyEmailAutomatic;

  /// Verify-email screen: button that checks again at once.
  ///
  /// In en, this message translates to:
  /// **'I have confirmed it'**
  String get verifyEmailCheck;

  /// Verify-email screen: snack bar when the check finds the address still unconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed yet. Tap the link in the e-mail first.'**
  String get verifyEmailNotYet;

  /// Verify-email screen: snack bar when the resend is rate-limited.
  ///
  /// In en, this message translates to:
  /// **'Please wait a moment before asking for another link.'**
  String get verifyEmailWait;

  /// Verify-email screen: sign out, e.g. to use another address.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get verifyEmailOtherAccount;

  /// Prep list and screen: made by the user's teacher.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String prepSourceTeacher(String name);

  /// Prep menu: a teacher's or coach's prep becomes an editable copy.
  ///
  /// In en, this message translates to:
  /// **'Copy as my own prep'**
  String get prepCopyAsOwn;

  /// Prep screen: after copying a prep as one's own.
  ///
  /// In en, this message translates to:
  /// **'Copy saved. You can change it.'**
  String get prepCopiedAsOwn;

  /// Student page, preps tab: the student does not share preps.
  ///
  /// In en, this message translates to:
  /// **'Your student does not share their own preps. You only see the ones you made.'**
  String get teachingStudentPrepsOnlyYours;

  /// Student page, preps tab: the teacher makes a prep for the student.
  ///
  /// In en, this message translates to:
  /// **'Create a prep'**
  String get teachingPrepCreate;

  /// Create sheet: start without lines.
  ///
  /// In en, this message translates to:
  /// **'Empty prep'**
  String get teachingPrepNew;

  /// Create sheet: heading above the teacher's own preps to copy.
  ///
  /// In en, this message translates to:
  /// **'From my preps'**
  String get teachingPrepFromMine;

  /// Create sheet: no own prep to copy.
  ///
  /// In en, this message translates to:
  /// **'You have no prep with lines of your own yet.'**
  String get teachingPrepFromMineNone;

  /// Preps tab row: the teacher's prep is not shared yet.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get teachingPrepDraftShort;

  /// Preps tab row: the teacher's prep is shared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get teachingPrepSharedShort;

  /// Teacher prep editor: title.
  ///
  /// In en, this message translates to:
  /// **'Prep for your student'**
  String get teachingPrepTitle;

  /// Teacher prep editor: not shared yet.
  ///
  /// In en, this message translates to:
  /// **'Draft – only you see it'**
  String get teachingPrepDraft;

  /// Teacher prep editor: shared.
  ///
  /// In en, this message translates to:
  /// **'Shared – {name} trains it'**
  String teachingPrepShared(String name);

  /// Teacher prep editor: give the prep to the student.
  ///
  /// In en, this message translates to:
  /// **'Share with {name}'**
  String teachingPrepShare(String name);

  /// Teacher prep editor: after sharing.
  ///
  /// In en, this message translates to:
  /// **'{name} has the prep now.'**
  String teachingPrepSharedToast(String name);

  /// Teacher prep editor: delete.
  ///
  /// In en, this message translates to:
  /// **'Delete prep'**
  String get teachingPrepDelete;

  /// Teacher prep editor: delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete this prep?'**
  String get teachingPrepDeleteConfirm;

  /// Teacher prep editor: delete confirmation, shared prep.
  ///
  /// In en, this message translates to:
  /// **'{name} loses it, with their training on it.'**
  String teachingPrepDeleteMessage(String name);

  /// Teacher prep editor: delete confirmation, draft.
  ///
  /// In en, this message translates to:
  /// **'The draft is gone then.'**
  String get teachingPrepDeleteDraftMessage;

  /// Teacher prep editor: sharing a prep without lines.
  ///
  /// In en, this message translates to:
  /// **'Add moves first.'**
  String get teachingPrepNoLines;

  /// Teacher prep editor: the student's side.
  ///
  /// In en, this message translates to:
  /// **'Your student plays'**
  String get teachingPrepSide;

  /// Teacher prep editor: notes hint.
  ///
  /// In en, this message translates to:
  /// **'What does the opponent play? What should your student aim for?'**
  String get teachingPrepNotesHint;

  /// Overview: card with what one teacher sent.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String coachCardTitle(String name);

  /// Overview: card with what teachers sent, more than one teacher.
  ///
  /// In en, this message translates to:
  /// **'From your coach'**
  String get coachCardTitleAny;

  /// Overview coach card: how many items are new.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String coachNewCount(int count);

  /// Overview coach card: tag of a new item.
  ///
  /// In en, this message translates to:
  /// **'new'**
  String get coachNew;

  /// Overview coach card: tag of comments the teacher changed after publishing.
  ///
  /// In en, this message translates to:
  /// **'updated'**
  String get coachUpdated;

  /// Overview coach card: the commented game.
  ///
  /// In en, this message translates to:
  /// **'Game against {name}'**
  String coachGameAgainst(String name);

  /// Overview coach card: comments on a game.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 comment} other{{count} comments}}'**
  String coachCommentCount(int count);

  /// Overview coach card: a prep from the teacher.
  ///
  /// In en, this message translates to:
  /// **'Prep: {title}'**
  String coachPrepTitle(String title);

  /// Overview coach card: opponent of a prep.
  ///
  /// In en, this message translates to:
  /// **'against {name}'**
  String coachPrepAgainst(String name);

  /// Overview coach card: new items not listed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more new} other{{count} more new}}'**
  String coachMore(int count);

  /// Tab bar: the coach tab, in place of Settings for players with a teacher or a student.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get tabCoach;

  /// Coach screen title.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get coachTitle;

  /// Coach screen: opens the teaching settings (profile, teachers, students, requests).
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get coachManage;

  /// Coach screen filter: everything.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get coachFilterAll;

  /// Coach screen filter: commented games.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get coachFilterComments;

  /// Coach screen filter: preps from the teacher.
  ///
  /// In en, this message translates to:
  /// **'Preps'**
  String get coachFilterPreps;

  /// Coach screen: the student got nothing yet.
  ///
  /// In en, this message translates to:
  /// **'Nothing from your coach yet. Share a game so they can comment on it.'**
  String get coachEmpty;

  /// Coach screen: nothing of the chosen kind.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get coachEmptyFiltered;

  /// Coach screen: section header of the items from teachers.
  ///
  /// In en, this message translates to:
  /// **'From your coach'**
  String get coachFromTeacher;

  /// Coach screen: loads the next, older page.
  ///
  /// In en, this message translates to:
  /// **'Load older'**
  String get coachLoadMore;

  /// Teacher comments: which comment the board shows.
  ///
  /// In en, this message translates to:
  /// **'Comment {index} of {count}'**
  String teachingCommentOf(int index, int count);

  /// Teacher comments: goes to the next comment.
  ///
  /// In en, this message translates to:
  /// **'Next comment'**
  String get teachingNextComment;

  /// Teacher comments: goes to the previous comment (tooltip).
  ///
  /// In en, this message translates to:
  /// **'Previous comment'**
  String get teachingPreviousComment;

  /// Teacher comments: goes to the first comment when the board shows none.
  ///
  /// In en, this message translates to:
  /// **'To the first comment'**
  String get teachingFirstComment;

  /// Teacher comments: header of the list of all comments.
  ///
  /// In en, this message translates to:
  /// **'All comments'**
  String get teachingAllComments;

  /// Teacher comments: tag of a comment in a side line.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get teachingVariation;

  /// Teacher comments: label of the comment on the whole game, before the first move.
  ///
  /// In en, this message translates to:
  /// **'On the game'**
  String get teachingGameComment;

  /// Review: banner with the teacher comments on the game.
  ///
  /// In en, this message translates to:
  /// **'{name} wrote {count, plural, =1{1 comment} other{{count} comments}}'**
  String teachingCommentsBanner(String name, int count);

  /// Review banner: opens the teacher comments.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get teachingCommentsRead;

  /// Game rows: the teacher commented the game.
  ///
  /// In en, this message translates to:
  /// **'Commented'**
  String get teachingCommented;

  /// Game rows: the teacher commented the game and the user has not read it yet.
  ///
  /// In en, this message translates to:
  /// **'Commented · new'**
  String get teachingCommentedNew;

  /// Teacher comments: introduces a variation the teacher suggests instead of the game move.
  ///
  /// In en, this message translates to:
  /// **'Suggested by {name}:'**
  String teachingSuggestionFrom(String name);

  /// Heading of the user’s own and the AI coach’s preps, below the teacher’s ones in the prep list.
  ///
  /// In en, this message translates to:
  /// **'Your preps'**
  String get prepOwnSection;

  /// Comments editor: published, and the student opened this version on the date.
  ///
  /// In en, this message translates to:
  /// **'Published – {name} read them on {date}'**
  String teachingAnnotationSeen(String name, String date);

  /// Comments editor: published, the student has not opened this version yet.
  ///
  /// In en, this message translates to:
  /// **'Published – {name} has not read them yet'**
  String teachingAnnotationNotSeen(String name);

  /// Teacher’s prep row for a student: the student opened the shared prep on the date.
  ///
  /// In en, this message translates to:
  /// **'read on {date}'**
  String teachingPrepSeen(String date);

  /// Teacher’s prep row for a student: the student has not opened the shared prep yet.
  ///
  /// In en, this message translates to:
  /// **'not read yet'**
  String get teachingPrepNotSeen;

  /// Coach tab without a teacher: heading of the card that explains connecting a human coach.
  ///
  /// In en, this message translates to:
  /// **'Training with a coach?'**
  String get coachPromoTitle;

  /// Coach tab without a teacher: what a connected human coach does.
  ///
  /// In en, this message translates to:
  /// **'Connect with your coach: they see the games you share, comment on them and prepare you for your opponents. You find all of it here.'**
  String get coachPromoBody;

  /// Coach tab without a teacher: button that opens the coach directory.
  ///
  /// In en, this message translates to:
  /// **'Find your coach'**
  String get coachPromoFind;

  /// Coach tab without a teacher: link for coaches to the contact form on the website, where they apply to be listed in the coach directory.
  ///
  /// In en, this message translates to:
  /// **'A coach yourself? Apply to be listed'**
  String get coachPromoTeacher;

  /// Title of the coach directory, the list of coaches we listed.
  ///
  /// In en, this message translates to:
  /// **'Find a coach'**
  String get coachDirectoryTitle;

  /// Coach directory: line under the title.
  ///
  /// In en, this message translates to:
  /// **'Coaches we have checked. Send a request: once the coach accepts, you work together here.'**
  String get coachDirectoryIntro;

  /// Coach directory: nothing matches the filters (or nobody is listed yet).
  ///
  /// In en, this message translates to:
  /// **'No coaches for this choice'**
  String get coachDirectoryEmpty;

  /// Coach directory: hint under the empty state when filters are set.
  ///
  /// In en, this message translates to:
  /// **'Remove a filter.'**
  String get coachDirectoryEmptyHint;

  /// Coach directory: the level filter's chip while no level is picked.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get coachFilterLevel;

  /// Coach directory: level menu entry that removes the level filter.
  ///
  /// In en, this message translates to:
  /// **'Any level'**
  String get coachFilterAnyLevel;

  /// A coach teaches online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get coachFormatOnline;

  /// A coach teaches in person.
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get coachFormatInPerson;

  /// Coach teaches this level: beginners.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get coachLevelBeginner;

  /// Coach teaches this level: intermediate players.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get coachLevelIntermediate;

  /// Coach teaches this level: club players.
  ///
  /// In en, this message translates to:
  /// **'Club player'**
  String get coachLevelClub;

  /// Coach teaches this level: strong tournament players.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get coachLevelAdvanced;

  /// Coach teaches this age group: children.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get coachAgeKids;

  /// Coach teaches this age group: teenagers.
  ///
  /// In en, this message translates to:
  /// **'Juniors'**
  String get coachAgeJuniors;

  /// Coach teaches this age group: adults.
  ///
  /// In en, this message translates to:
  /// **'Adults'**
  String get coachAgeAdults;

  /// A coach's focus: openings.
  ///
  /// In en, this message translates to:
  /// **'Openings'**
  String get coachFocusOpenings;

  /// A coach's focus: the middlegame.
  ///
  /// In en, this message translates to:
  /// **'Middlegame'**
  String get coachFocusMiddlegame;

  /// A coach's focus: endgames.
  ///
  /// In en, this message translates to:
  /// **'Endgames'**
  String get coachFocusEndgames;

  /// A coach's focus: tactics.
  ///
  /// In en, this message translates to:
  /// **'Tactics'**
  String get coachFocusTactics;

  /// A coach's focus: strategy.
  ///
  /// In en, this message translates to:
  /// **'Strategy'**
  String get coachFocusStrategy;

  /// A coach's focus: calculating variations.
  ///
  /// In en, this message translates to:
  /// **'Calculation'**
  String get coachFocusCalculation;

  /// A coach's focus: seeing the board in the head.
  ///
  /// In en, this message translates to:
  /// **'Visualization'**
  String get coachFocusVisualization;

  /// A coach's focus: analysing the student's games.
  ///
  /// In en, this message translates to:
  /// **'Game analysis'**
  String get coachFocusGameAnalysis;

  /// A coach's focus: preparing for tournaments.
  ///
  /// In en, this message translates to:
  /// **'Tournament prep'**
  String get coachFocusTournamentPrep;

  /// A coach's focus: blitz.
  ///
  /// In en, this message translates to:
  /// **'Blitz'**
  String get coachFocusBlitz;

  /// Coach directory: screen-reader label of the icon on a coach with a welcome video.
  ///
  /// In en, this message translates to:
  /// **'With a welcome video'**
  String get coachHasVideo;

  /// Coach profile: the coach was taken out of the directory.
  ///
  /// In en, this message translates to:
  /// **'This coach is no longer listed'**
  String get coachNotFound;

  /// Coach profile: label of the current FIDE rating.
  ///
  /// In en, this message translates to:
  /// **'Elo'**
  String get coachFactElo;

  /// Coach profile: label of the highest FIDE rating.
  ///
  /// In en, this message translates to:
  /// **'Peak Elo'**
  String get coachFactPeak;

  /// Coach profile: label of the years of coaching.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get coachFactExperience;

  /// Coach profile: section heading of the coach's own text.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get coachSectionAbout;

  /// Coach profile: section heading of how the coach teaches.
  ///
  /// In en, this message translates to:
  /// **'How I work'**
  String get coachSectionApproach;

  /// Coach profile: section heading of formats, levels and age groups.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get coachSectionLessons;

  /// Coach profile: section heading of the coach's specializations.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get coachSectionFocus;

  /// Coach profile: section heading of the trainer licences.
  ///
  /// In en, this message translates to:
  /// **'Coaching licences'**
  String get coachSectionLicences;

  /// Coach profile: section heading of the career.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get coachSectionCareer;

  /// Coach profile: section heading of the achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get coachSectionAchievements;

  /// Coach profile: label before the languages the coach teaches in.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get coachLanguages;

  /// Coach profile: end of a career entry that goes on (2014 – today).
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get coachToday;

  /// Coach profile: button that sends the coach a request to be the user's teacher.
  ///
  /// In en, this message translates to:
  /// **'Ask to be your coach'**
  String get coachRequest;

  /// Coach profile: the user's request waits for the coach.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get coachRequestSent;

  /// Coach profile: heading of the contact card once the coach accepted.
  ///
  /// In en, this message translates to:
  /// **'Your coach'**
  String get coachIsYours;

  /// Coach profile: the user has no username yet, which a request needs.
  ///
  /// In en, this message translates to:
  /// **'To send a request, choose a username first.'**
  String get coachNeedsProfile;

  /// Coach profile: button that opens the username setup.
  ///
  /// In en, this message translates to:
  /// **'Choose a username'**
  String get coachChooseHandle;

  /// Coach directory: a coach's current FIDE rating.
  ///
  /// In en, this message translates to:
  /// **'Elo {rating}'**
  String coachCardElo(int rating);

  /// A coach has coached since this year.
  ///
  /// In en, this message translates to:
  /// **'since {year}'**
  String coachSinceYear(String year);

  /// Coach profile: years of coaching experience.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String coachYears(int count);

  /// Coach profile: under the sent request.
  ///
  /// In en, this message translates to:
  /// **'Once {name} accepts, you find the contact details here.'**
  String coachRequestSentHint(String name);

  /// Coach profile: the coach accepted but gave no contact details.
  ///
  /// In en, this message translates to:
  /// **'{name} left no contact details. Write to each other on your shared games.'**
  String coachContactNone(String name);

  /// Coach tab and Unterricht page for someone who has a coach: link to the coach directory.
  ///
  /// In en, this message translates to:
  /// **'Find more coaches'**
  String get coachFindMore;

  /// Subtitle of the link to the coach directory: several coaches are allowed, sharing goes to all.
  ///
  /// In en, this message translates to:
  /// **'You can have several coaches. A shared game goes to all of them.'**
  String get coachFindMoreHint;

  /// Mark on a directory card: the user asked this coach and waits for the answer.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get coachRequested;

  /// Coach profile of the user's own coach: link to the page with the sharing switches and ending the lessons.
  ///
  /// In en, this message translates to:
  /// **'Sharing and lessons'**
  String get coachManageLessons;

  /// Switch in the share sheet of a game: on shares the game with all of the user's coaches; the names follow below.
  ///
  /// In en, this message translates to:
  /// **'Share with my coaches'**
  String get teachingShareGameSwitch;

  /// Unterricht page: section of students whose lessons ended; the teacher still reads what they shared.
  ///
  /// In en, this message translates to:
  /// **'Former students'**
  String get teachingFormerStudents;

  /// Student page of a former student: what the teacher still sees after the lessons ended. {name} is the student.
  ///
  /// In en, this message translates to:
  /// **'Your lessons with {name} have ended. You still see the shared games, your comments and preps, but can no longer change them.'**
  String teachingEndedReadOnlyTeacher(String name);

  /// Comment editor, prep editor or message thread after the lessons ended: nothing can be changed or sent any more.
  ///
  /// In en, this message translates to:
  /// **'These lessons have ended: read only.'**
  String get teachingEndedNoChanges;

  /// Review of a student's game after the lessons ended: opens the teacher's comments, read only.
  ///
  /// In en, this message translates to:
  /// **'Your comments'**
  String get teachingAnnotationsView;

  /// Row that shares an invite to the app.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriends;

  /// Subtitle of the invite row.
  ///
  /// In en, this message translates to:
  /// **'They create a free account and try it out.'**
  String get inviteFriendsHint;

  /// Title on the shared invite picture.
  ///
  /// In en, this message translates to:
  /// **'Play with me'**
  String get inviteShareCardTitle;

  /// Line under the invite code on the invite picture.
  ///
  /// In en, this message translates to:
  /// **'Open the link, or enter the code under “Did someone invite you?” in the app, and we are contacts right away.'**
  String get inviteShareCardHint;

  /// Text sent along with the invite picture.
  ///
  /// In en, this message translates to:
  /// **'Play with me on Bogner Chess! The account is free, my invite code: {code}. {url}'**
  String inviteShareText(String code, String url);

  /// Title of the Overview card for new accounts.
  ///
  /// In en, this message translates to:
  /// **'Did someone invite you?'**
  String get invitedByTitle;

  /// Text of the Overview card.
  ///
  /// In en, this message translates to:
  /// **'Paste the invite or enter the code, and you are contacts right away.'**
  String get invitedByBody;

  /// Text of the Overview card while the user has no profile.
  ///
  /// In en, this message translates to:
  /// **'Choose your username first, then you are contacts right away.'**
  String get invitedByNeedsProfile;

  /// Button on the Overview card that opens the profile setup.
  ///
  /// In en, this message translates to:
  /// **'Choose username'**
  String get invitedByCreateProfile;

  /// Button that hides the Overview card for good.
  ///
  /// In en, this message translates to:
  /// **'No one'**
  String get invitedByNoOne;

  /// Button that confirms who invited the user.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get invitedByConfirm;

  /// Snack bar after naming who invited the user.
  ///
  /// In en, this message translates to:
  /// **'You and {name} are contacts now.'**
  String invitedByDone(String name);

  /// Error: the account is older than 30 days.
  ///
  /// In en, this message translates to:
  /// **'This only works in the first 30 days after signing up.'**
  String get invitedByTooLate;

  /// Error: the user already named another person.
  ///
  /// In en, this message translates to:
  /// **'You already named someone else.'**
  String get invitedByAlreadyClaimed;

  /// Label above the invite code on the invite picture.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeLabel;

  /// Button on the Overview card: reads the invite link from the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste invite'**
  String get invitedByPaste;

  /// Hint in the invite code field; K7QX2M is an example code.
  ///
  /// In en, this message translates to:
  /// **'Code, e.g. K7QX2M'**
  String get invitedByCodeHint;

  /// Error: the clipboard holds no invite.
  ///
  /// In en, this message translates to:
  /// **'There is no invite on the clipboard. Enter the code.'**
  String get invitedByNoCode;

  /// Error: no one has this invite code.
  ///
  /// In en, this message translates to:
  /// **'This code does not exist.'**
  String get invitedByUnknownCode;

  /// Error: the user entered their own invite code.
  ///
  /// In en, this message translates to:
  /// **'That is your own code.'**
  String get invitedByOwnCode;

  /// On the Overview card: whose invite code it is.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you.'**
  String invitedByFound(String name);

  /// Button that goes back to entering another code.
  ///
  /// In en, this message translates to:
  /// **'Other code'**
  String get invitedByOtherCode;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
