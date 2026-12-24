// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Bogner Chess';

  @override
  String get tabGames => 'Partien';

  @override
  String get tabNewGame => 'Neue Partie';

  @override
  String get tabSettings => 'Einstellungen';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonErrorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get commonErrorMessage =>
      'Bitte prüfe deine Verbindung und versuch es erneut.';

  @override
  String get commonPlaceholderMessage =>
      'Dieser Bildschirm ist noch nicht gebaut.';

  @override
  String get notFoundTitle => 'Seite nicht gefunden';

  @override
  String get notFoundMessage => 'Dieser Link führt in der App nirgendwohin.';

  @override
  String get notFoundAction => 'Zu meinen Partien';

  @override
  String get libraryTitle => 'Partien';

  @override
  String get libraryEmptyTitle => 'Noch keine Partien';

  @override
  String get libraryEmptyMessage =>
      'Gib eine Partie ein oder importiere eine PGN-Datei, um sie analysieren zu lassen.';

  @override
  String get libraryEmptyAction => 'Neue Partie';

  @override
  String get libraryGameTitle => 'Partie';

  @override
  String get newGameTitle => 'Neue Partie';

  @override
  String get newGameEnterMoves => 'Züge eingeben';

  @override
  String get newGameEnterMovesHint =>
      'Spiele die Partie Zug für Zug auf dem Brett nach.';

  @override
  String get newGameImportPgn => 'PGN importieren';

  @override
  String get newGameImportPgnHint =>
      'Füge den Text ein oder öffne eine PGN-Datei.';

  @override
  String get entryTitle => 'Züge eingeben';

  @override
  String get importTitle => 'PGN importieren';

  @override
  String get reviewTitle => 'Analyse';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsLegal => 'Datenschutz und Bedingungen';

  @override
  String get settingsAbout => 'Über die App und Lizenzen';

  @override
  String settingsVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get accountTitle => 'Konto';

  @override
  String get legalTitle => 'Datenschutz und Bedingungen';

  @override
  String get aboutTitle => 'Über die App und Lizenzen';

  @override
  String get consentAiTitle => 'KI-Coach';

  @override
  String get signInTitle => 'Anmelden';

  @override
  String get metadataTitle => 'Angaben zur Partie';

  @override
  String get metadataSave => 'Speichern';

  @override
  String get metadataSaveNeedsColor => 'Wähle die Farbe, die du hattest.';

  @override
  String get metadataSaveNeedsFix => 'Prüfe die markierten Felder.';

  @override
  String get metadataColorLabel => 'Ich hatte';

  @override
  String get metadataColorWhite => 'Weiss';

  @override
  String get metadataColorBlack => 'Schwarz';

  @override
  String get metadataResultLabel => 'Ergebnis';

  @override
  String get metadataResultUnknown => 'Unbekannt';

  @override
  String get metadataResultWhiteWinsA11y => 'Weiss gewann, 1-0';

  @override
  String get metadataResultBlackWinsA11y => 'Schwarz gewann, 0-1';

  @override
  String get metadataResultDrawA11y => 'Remis, je ein halber Punkt';

  @override
  String get metadataOutcomeWin => 'Du hast gewonnen.';

  @override
  String get metadataOutcomeLoss => 'Du hast verloren.';

  @override
  String get metadataOutcomeDraw => 'Remis.';

  @override
  String get metadataPlayersLabel => 'Spieler';

  @override
  String get metadataOpponentName => 'Gegner';

  @override
  String get metadataPlayerName => 'Dein Name';

  @override
  String get metadataRatingLabel => 'Elo';

  @override
  String get metadataPlayerRatingA11y => 'Deine Wertungszahl';

  @override
  String get metadataOpponentRatingA11y => 'Wertungszahl des Gegners';

  @override
  String get metadataWhiteRatingA11y => 'Wertungszahl von Weiss';

  @override
  String get metadataBlackRatingA11y => 'Wertungszahl von Schwarz';

  @override
  String get metadataRatingHint =>
      'Mit deiner Wertungszahl erklärt der Coach auf deinem Niveau. Eine Online-Wertung oder eine grobe Schätzung genügt.';

  @override
  String get metadataDateLabel => 'Datum';

  @override
  String get metadataDateUnknown => 'Unbekannt';

  @override
  String get metadataDateClear => 'Datum löschen';

  @override
  String get metadataDateFuture => 'Dieses Datum liegt in der Zukunft.';

  @override
  String get metadataEventLabel => 'Turnier oder Anlass';

  @override
  String get metadataEventHint => 'z. B. Vereinsmeisterschaft';

  @override
  String get metadataTimeControlLabel => 'Bedenkzeit';

  @override
  String get metadataTimeControlClassical => 'Klassisch';

  @override
  String get metadataTimeControlRapid => 'Schnellschach';

  @override
  String get metadataTimeControlBlitz => 'Blitz';

  @override
  String get metadataTimeControlBullet => 'Bullet';

  @override
  String get metadataTimeControlOther => 'Andere';

  @override
  String get metadataTimeControlDetail => 'Minuten + Inkrement';

  @override
  String get metadataTimeControlDetailHint => 'z. B. 90+30';

  @override
  String metadataRatingError(int min, int max) {
    return '$min–$max';
  }

  @override
  String get aboutDescription =>
      'Bogner Chess hilft dir, aus deinen eigenen Partien zu lernen. Gib eine Partie auf dem Brett ein oder importiere eine PGN-Datei, lass sie auf bognerchess.com analysieren und geh sie mit den Kommentaren des KI-Coachs durch.';

  @override
  String get aboutNotAffiliated =>
      'Bogner Chess steht in keiner Verbindung zu Lichess und wird von Lichess nicht unterstützt. Die App verwendet freie Software, die das Lichess-Projekt veröffentlicht.';

  @override
  String get aboutFreeSoftwareNotice =>
      'Copyright © 2026 die Autoren von Bogner Chess. Diese App ist freie Software: Du darfst sie unter der GNU General Public License, Version 3 oder jeder späteren Version, weitergeben und verändern. Es besteht keinerlei Gewährleistung.';

  @override
  String get aboutSourceForBuild => 'Quellcode dieses Builds';

  @override
  String get aboutGplLicence => 'GNU General Public License v3';

  @override
  String get aboutGplLicenceHint => 'Vollständiger Lizenztext, auf Englisch';

  @override
  String get aboutAppStorePermission => 'Zusätzliche Erlaubnis für App-Stores';

  @override
  String get aboutAppStorePermissionDraft => 'Entwurf, noch nicht in Kraft';

  @override
  String get aboutAppStorePermissionDraftBanner =>
      'Dieser Text ist ein Entwurf. Er räumt keine Rechte ein, bis der Rechteinhaber die endgültige Fassung veröffentlicht. Bis dahin gilt allein die GNU General Public License.';

  @override
  String get aboutThirdPartyNotices => 'Hinweise zu Drittkomponenten';

  @override
  String get aboutThirdPartyNoticesHint =>
      'Schachfiguren und Quellcode aus anderen Projekten';

  @override
  String get aboutOpenSourceLicences => 'Open-Source-Lizenzen';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Die Pakete, mit denen diese App gebaut ist';

  @override
  String get aboutLinkFailed => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get aboutDocumentLoadFailed =>
      'Dieser Text konnte nicht geladen werden. Er ist auch Teil des Quellcodes dieser App.';

  @override
  String get importPasteButton => 'Aus Zwischenablage einfügen';

  @override
  String get importOpenFileButton => 'Datei öffnen…';

  @override
  String get importFieldLabel => 'PGN oder Züge';

  @override
  String get importFieldHint => '1. e4 e5 2. Sf3 Sc6 3. Lb5…';

  @override
  String get importClear => 'Leeren';

  @override
  String get importEmptyHint =>
      'Füge eine Partie aus einer anderen Schach-App ein, öffne eine PGN-Datei oder tippe die Züge. Angaben wie [White \"…\"] sind freiwillig.';

  @override
  String get importChecking => 'Züge werden geprüft…';

  @override
  String get importClipboardEmpty => 'In der Zwischenablage ist kein Text.';

  @override
  String get importFileUnreadable => 'Diese Datei konnte nicht gelesen werden.';

  @override
  String get importErrorTitleGame =>
      'Diese Partie kann nicht importiert werden';

  @override
  String get importErrorTitleText => 'Dieser Text kann nicht importiert werden';

  @override
  String get importErrorTooLarge =>
      'Der Text ist zu gross. Es können höchstens 2 MB auf einmal importiert werden.';

  @override
  String importErrorTooManyGames(int max) {
    return 'In diesem Text sind mehr als $max Partien. Bitte importiere eine kleinere Datei.';
  }

  @override
  String get importErrorNoGames =>
      'In diesem Text wurde keine Schachpartie gefunden. Eine Partie sieht so aus: 1. e4 e5 2. Nf3 Nc6';

  @override
  String get importErrorNoMoves => 'Diese Partie enthält keine Züge.';

  @override
  String get importErrorCustomStart =>
      'Diese Partie beginnt in einer aufgebauten Stellung (FEN). Im Moment können nur Partien importiert werden, die in der Grundstellung beginnen.';

  @override
  String importErrorVariant(String variant) {
    return 'Das ist eine Partie in der Variante $variant. Es kann nur normales Schach importiert werden.';
  }

  @override
  String importErrorIllegalMove(String move) {
    return '$move ist in dieser Stellung kein erlaubter Zug.';
  }

  @override
  String importErrorAmbiguousMove(String move) {
    return '$move ist mehrdeutig: Mehr als eine Figur kann diesen Zug machen. Ergänze die Linie oder Reihe, von der sie kommt, wie in Nbd7.';
  }

  @override
  String importErrorUnreadable(String token) {
    return '«$token» ist kein Schachzug.';
  }

  @override
  String get importErrorUnreadableHint =>
      'Züge brauchen die englischen Figurenbuchstaben K, Q, R, B und N.';

  @override
  String get importErrorUnterminatedComment =>
      'Ein Kommentar in geschweiften Klammern wird nie geschlossen.';

  @override
  String get importErrorUnterminatedVariation =>
      'Eine Variante in runden Klammern wird nie geschlossen.';

  @override
  String importErrorWhereLine(int line) {
    return 'Zeile $line';
  }

  @override
  String importErrorWhereLineMove(int line, int number) {
    return 'Zeile $line, bei Zug $number';
  }

  @override
  String get importErrorFixHint =>
      'Korrigiere den Text oben. Er wird beim Tippen neu geprüft.';

  @override
  String importGamesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien gefunden',
      one: '1 Partie gefunden',
    );
    return '$_temp0';
  }

  @override
  String get importChooseGame =>
      'Wähle die Partie, die du importieren möchtest.';

  @override
  String get importGameNotImportable => 'Kann nicht importiert werden';

  @override
  String get importChooseAnother => 'Andere Partie wählen';

  @override
  String get importPreviewTitle => 'Bereit zum Import';

  @override
  String importPlayers(String white, String black) {
    return '$white – $black';
  }

  @override
  String get importPlayerWhite => 'Weiss';

  @override
  String get importPlayerBlack => 'Schwarz';

  @override
  String importMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Züge',
      one: '1 Zug',
    );
    return '$_temp0';
  }

  @override
  String get importResultOpen => 'Ohne Ergebnis';

  @override
  String get importFinalPosition => 'Schlussstellung';

  @override
  String get importWarningVariations =>
      'Varianten wurden entfernt. Nur die Hauptvariante wird importiert.';

  @override
  String get importWarningComments =>
      'Kommentare und Bewertungszeichen wurden entfernt.';

  @override
  String get importContinue => 'Weiter';

  @override
  String get entryFlipBoard => 'Brett drehen';

  @override
  String get entryMoreOptions => 'Weitere Optionen';

  @override
  String get entryAutoQueen => 'Immer in Dame umwandeln';

  @override
  String get entryUndo => 'Rückgängig';

  @override
  String get entryRedo => 'Vorwärts';

  @override
  String get entryDone => 'Fertig';

  @override
  String get entryMoveListEmpty => 'Spiele den ersten Zug auf dem Brett.';

  @override
  String get entryMoveListStart => 'Anfang';

  @override
  String entryMoveSemantics(int number, String side, String san) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return '$number. $_temp0, $san';
  }

  @override
  String entryStatusToMove(int number, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss am Zug',
      'other': 'Schwarz am Zug',
    });
    return 'Zug $number · $_temp0';
  }

  @override
  String entryStatusCheckmate(String winner) {
    String _temp0 = intl.Intl.selectLogic(winner, {
      'white': 'Weiss gewinnt',
      'other': 'Schwarz gewinnt',
    });
    return 'Schachmatt · $_temp0';
  }

  @override
  String get entryStatusStalemate => 'Patt · Remis';

  @override
  String get entryStatusInsufficientMaterial => 'Remis · zu wenig Material';

  @override
  String entryOverwriteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die folgenden $count Züge ersetzen?',
      one: 'Den folgenden Zug ersetzen?',
    );
    return '$_temp0';
  }

  @override
  String entryOverwriteMessage(String newSan, String oldSan) {
    return '$newSan ist nicht der Zug, den du hier zuvor eingegeben hast ($oldSan). Alles ab $oldSan wird entfernt.';
  }

  @override
  String get entryOverwriteConfirm => 'Ersetzen';

  @override
  String get entryOverwriteCancel => 'Züge behalten';

  @override
  String get entrySavedAsDraft => 'Als Entwurf gespeichert';

  @override
  String boardSquareEmpty(String square) {
    return '$square, leer';
  }

  @override
  String boardSquarePiece(String square, String piece) {
    String _temp0 = intl.Intl.selectLogic(piece, {
      'whiteKing': 'weisser König',
      'whiteQueen': 'weisse Dame',
      'whiteRook': 'weisser Turm',
      'whiteBishop': 'weisser Läufer',
      'whiteKnight': 'weisser Springer',
      'whitePawn': 'weisser Bauer',
      'blackKing': 'schwarzer König',
      'blackQueen': 'schwarze Dame',
      'blackRook': 'schwarzer Turm',
      'blackBishop': 'schwarzer Läufer',
      'blackKnight': 'schwarzer Springer',
      'other': 'schwarzer Bauer',
    });
    return '$square, $_temp0';
  }

  @override
  String boardPromoteTo(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'queen': 'Dame',
      'rook': 'Turm',
      'bishop': 'Läufer',
      'other': 'Springer',
    });
    return 'Umwandeln in $_temp0';
  }

  @override
  String get boardCancelPromotion => 'Umwandlung abbrechen';

  @override
  String get signInTagline =>
      'Gib deine Partien ein oder importiere sie, lass sie analysieren und geh sie mit Coach-Kommentaren durch.';

  @override
  String get signInPrimary => 'Mit E-Mail anmelden';

  @override
  String get signInRegister => 'Neu hier? Konto mit E-Mail erstellen';

  @override
  String get signInApple => 'Mit Apple fortfahren';

  @override
  String get signInGoogle => 'Mit Google fortfahren';

  @override
  String get signInOr => 'oder';

  @override
  String get signInSameAccount =>
      'Dasselbe Konto gilt auch auf bognerchess.com.';

  @override
  String get signInLegal =>
      'Mit der Anmeldung stimmst du den Nutzungsbedingungen zu.';

  @override
  String get signInBusy => 'Warte auf die Anmeldeseite…';

  @override
  String get signInErrorOfflineTitle => 'Keine Verbindung';

  @override
  String get signInErrorOfflineMessage =>
      'Die Anmeldeseite ist nicht erreichbar. Prüfe deine Internetverbindung und versuch es noch einmal.';

  @override
  String get signInErrorTitle => 'Anmeldung hat nicht geklappt';

  @override
  String get signInErrorMessage =>
      'Da ist bei uns etwas schiefgegangen. Bitte versuch es gleich noch einmal.';

  @override
  String get signInVerifyTitle => 'Bestätige deine E-Mail-Adresse';

  @override
  String get signInVerifyBody =>
      'Wir haben dir eine E-Mail mit einem Bestätigungslink geschickt. Öffne den Link (er darf sich in Safari öffnen), komm dann hierher zurück und melde dich an.';

  @override
  String get signInVerifyAction => 'Ich habe bestätigt – anmelden';

  @override
  String reviewSideName(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return '$_temp0';
  }

  @override
  String reviewAccuracySemantics(String side, String value) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return 'Genauigkeit von $_temp0: $value Prozent';
  }

  @override
  String get reviewMenu => 'Brettoptionen';

  @override
  String get reviewShowBestArrow => 'Besten Zug zeigen';

  @override
  String get reviewShowPlayedArrow => 'Gespielten Zug zeigen';

  @override
  String get reviewFlipBoard => 'Brett drehen';

  @override
  String get reviewGoToStart => 'Zum Anfang';

  @override
  String get reviewPreviousMove => 'Vorheriger Zug';

  @override
  String get reviewNextMove => 'Nächster Zug';

  @override
  String get reviewGoToEnd => 'Zum Ende';

  @override
  String get reviewPreviousMoment => 'Vorheriger Schlüsselmoment';

  @override
  String get reviewNextMoment => 'Nächster Schlüsselmoment';

  @override
  String get reviewTabCoach => 'Coach';

  @override
  String get reviewTabMoves => 'Züge';

  @override
  String get reviewTabSummary => 'Fazit';

  @override
  String reviewClassification(String classification) {
    String _temp0 = intl.Intl.selectLogic(classification, {
      'book': 'Theoriezug',
      'best': 'Bester Zug',
      'good': 'Guter Zug',
      'inaccuracy': 'Ungenauigkeit',
      'mistake': 'Fehler',
      'blunder': 'Patzer',
      'strong': 'Starker Zug',
      'other': 'Zug',
    });
    return '$_temp0';
  }

  @override
  String reviewTheme(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'opening': 'Eröffnung',
      'development': 'Entwicklung',
      'centralBreak': 'Zentrumshebel',
      'kingSafety': 'Königssicherheit',
      'tactics': 'Taktik',
      'hangingPiece': 'Hängende Figur',
      'calculation': 'Berechnung',
      'pieceActivity': 'Figurenaktivität',
      'pawnStructure': 'Bauernstruktur',
      'endgame': 'Endspiel',
      'materialConversion': 'Vorteilsverwertung',
      'other': 'Schach',
    });
    return '$_temp0';
  }

  @override
  String get reviewEvalEqual => 'Ausgeglichene Stellung';

  @override
  String reviewEvalSlight(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss steht etwas besser',
      'other': 'Schwarz steht etwas besser',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalClear(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss steht klar besser',
      'other': 'Schwarz steht klar besser',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalWinning(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss steht auf Gewinn',
      'other': 'Schwarz steht auf Gewinn',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalMate(int count, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return 'Matt in $count für $_temp0';
  }

  @override
  String reviewEvalCheckmate(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Schachmatt. Weiss gewinnt',
      'black': 'Schachmatt. Schwarz gewinnt',
      'other': 'Schachmatt',
    });
    return '$_temp0';
  }

  @override
  String reviewMomentCounter(int index, int total) {
    return 'Schlüsselmoment $index von $total';
  }

  @override
  String get reviewCoachAiNote => 'KI-generiert. Kann Fehler enthalten.';

  @override
  String get reviewThumbUp => 'Hilfreich';

  @override
  String get reviewThumbDown => 'Nicht hilfreich';

  @override
  String get reviewFeedbackFailed =>
      'Deine Bewertung konnte nicht gespeichert werden.';

  @override
  String reviewShowLine(String label) {
    return 'Variante zeigen: $label';
  }

  @override
  String reviewFactBetterWas(String san) {
    return 'Besser war $san.';
  }

  @override
  String get reviewStartPositionTitle => 'Die Momente, auf die es ankam';

  @override
  String get reviewStartPositionHint =>
      'Der Coach hat die Momente herausgesucht, die diese Partie entschieden haben. Wische dich durch, oder geh jeden Zug einzeln durch.';

  @override
  String get reviewFirstMoment => 'Erster Schlüsselmoment';

  @override
  String get reviewOpenSummary => 'Zu deinen Lektionen';

  @override
  String reviewLineKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bestLine': 'Beste Fortsetzung',
      'refutation': 'Warum der Zug scheitert',
      'alternative': 'Eine weitere gute Möglichkeit',
      'other': 'Variante',
    });
    return '$_temp0';
  }

  @override
  String get reviewLineBack => 'Zurück zur Partie';

  @override
  String get reviewLinePrevious => 'Vorheriger Zug der Variante';

  @override
  String get reviewLineNext => 'Nächster Zug der Variante';

  @override
  String get reviewMoveHasComment => 'mit Coach-Kommentar';

  @override
  String get reviewLessonsTitle => 'Das nimmst du mit';

  @override
  String reviewLessonEvidence(String label) {
    return 'Zug $label';
  }

  @override
  String get reviewLessonsEmpty => 'Für diese Partie gibt es keine Lektionen.';

  @override
  String get reviewQualityTitle => 'Zugqualität';

  @override
  String get reviewAccuracy => 'Genauigkeit';

  @override
  String get reviewGraphLabel => 'Bewertungsverlauf';

  @override
  String get reviewUpdateBanner =>
      'Aktualisiere die App, um diese Analyse zu sehen.';

  @override
  String get reviewInvalidMessage =>
      'Diese Analyse konnte nicht gelesen werden.';

  @override
  String get reviewStartPosition => 'Ausgangsstellung';

  @override
  String get reviewLoading => 'Analyse wird geladen';

  @override
  String get legalPrivacyPolicy => 'Datenschutzerklärung';

  @override
  String get legalTerms => 'Nutzungsbedingungen';

  @override
  String get legalDraftLabel => 'ENTWURF';

  @override
  String get legalDraftHint =>
      'Dieser Text ist ein Platzhalter und wurde noch nicht rechtlich geprüft.';

  @override
  String get legalNotPublishedTitle => 'Noch nicht verfügbar';

  @override
  String get legalNotPublishedMessage =>
      'Dieser Text ist noch nicht veröffentlicht. Du findest ihn auf bognerchess.com.';

  @override
  String get legalOfflineTitle => 'Du bist offline';

  @override
  String get legalOfflineMessage =>
      'Der Text wird vom Server geladen, damit er immer aktuell ist. Verbinde dich mit dem Internet und versuche es erneut.';

  @override
  String get legalLoading => 'Text wird geladen';

  @override
  String legalVersionLine(int version, String date) {
    return 'Version $version · $date';
  }

  @override
  String get legalEnglishOnly =>
      'Dieser Text ist zurzeit nur auf Englisch verfügbar.';

  @override
  String get consentAiClose => 'Schliessen';

  @override
  String get consentAiLoading => 'Text wird geladen';

  @override
  String consentAiProvider(String provider) {
    return 'Die Analysekommentare werden von $provider erzeugt.';
  }

  @override
  String get consentAiProviderUnnamed =>
      'Die Analysekommentare werden von einem KI-Sprachmodell eines externen Anbieters erzeugt.';

  @override
  String get consentAiSentTitle => 'Was an den KI-Anbieter gesendet wird';

  @override
  String get consentAiSentMoves => 'Die Züge der Partie';

  @override
  String get consentAiSentPositions => 'Die Stellungen auf dem Brett';

  @override
  String get consentAiSentEvaluations =>
      'Die Bewertungen und besten Varianten der Schach-Engine';

  @override
  String get consentAiSentColour => 'Welche Farbe du gespielt hast';

  @override
  String get consentAiSentRatingBand =>
      'Ein grober Wertungsbereich, damit die Erklärungen zu deinem Niveau passen';

  @override
  String get consentAiNotSentTitle => 'Was nie gesendet wird';

  @override
  String get consentAiNotSentName => 'Dein Name und der Name deines Gegners';

  @override
  String get consentAiNotSentEmail => 'Deine E-Mail-Adresse';

  @override
  String get consentAiNotSentAccount =>
      'Dein Konto oder etwas, das es identifiziert';

  @override
  String get consentAiNotSentEvent => 'Turnier, Ort und Datum der Partie';

  @override
  String get consentAiAgree => 'Zustimmen und weiter';

  @override
  String get consentAiNotNow => 'Nicht jetzt';

  @override
  String get consentAiSaveFailed =>
      'Deine Zustimmung konnte nicht gespeichert werden. Prüfe deine Verbindung und versuche es erneut.';

  @override
  String get consentAiAlreadyAgreed => 'Du hast dieser Version zugestimmt.';

  @override
  String get consentAiWithdraw => 'Zustimmung widerrufen';

  @override
  String get consentAiOfflineTitle => 'Du bist offline';

  @override
  String get consentAiOfflineMessage =>
      'Die Zustimmung ist nur online möglich, weil der Server sie kennen muss, bevor eine Partie analysiert wird. Deine Partie bleibt auf diesem Gerät gespeichert.';

  @override
  String get consentAiErrorMessage =>
      'Der Zustimmungstext konnte nicht geladen werden. Bitte versuch es erneut.';

  @override
  String get consentAiUnavailableTitle => 'Noch nicht verfügbar';

  @override
  String get consentAiUnavailableMessage =>
      'Der Zustimmungstext für die KI-Analyse ist noch nicht verfügbar. Deine Partien sind gespeichert; bitte versuche es später erneut.';

  @override
  String get consentAnalyticsTitle => 'Hilfst du, die App zu verbessern?';

  @override
  String get consentAnalyticsBody =>
      'Darf die App Nutzungsstatistiken und Absturzberichte senden? Sie zeigen uns, welche Ansichten genutzt werden und wo die App Fehler hat. Sie enthalten nie deine Partien, deine Züge oder deinen Namen.';

  @override
  String get consentAnalyticsFootnote =>
      'Das ist ausgeschaltet, solange du es nicht erlaubst, und du kannst es jederzeit in den Einstellungen ändern. Es gilt auch für Absturzberichte.';

  @override
  String get consentAnalyticsAllow => 'Erlauben';

  @override
  String get consentAnalyticsDecline => 'Nein danke';

  @override
  String get settingsAccountSignedIn => 'Angemeldet';

  @override
  String get settingsSectionAnalyses => 'Analysen';

  @override
  String get settingsSectionBoard => 'Brett';

  @override
  String get settingsSectionEntry => 'Züge eingeben';

  @override
  String get settingsSectionPrivacy => 'Deine Daten';

  @override
  String get settingsAutoQueenHint =>
      'Überspringt die Wahl der Figur, wenn ein Bauer die letzte Reihe erreicht.';

  @override
  String get settingsAnalytics => 'Nutzungsstatistiken und Absturzberichte';

  @override
  String get settingsAnalyticsHint =>
      'Hilft uns, die App zu verbessern. Enthält nie deine Partien oder deinen Namen.';

  @override
  String get settingsAiConsent => 'Zustimmung zur KI-Analyse';

  @override
  String settingsAiConsentAgreed(int version) {
    return 'Zugestimmt (Version $version)';
  }

  @override
  String get settingsAiConsentNewVersion =>
      'Der Text wurde geändert. Bitte lies ihn erneut.';

  @override
  String get settingsAiConsentNotYet =>
      'Noch nicht zugestimmt. Du wirst vor deiner ersten Analyse gefragt.';

  @override
  String get settingsAiConsentUnknown =>
      'Der Status konnte nicht geladen werden.';

  @override
  String get settingsAiConsentLoading => 'Wird geladen…';

  @override
  String get settingsAiConsentReview => 'Ansehen';

  @override
  String get settingsUsageToday => 'Heute';

  @override
  String get settingsUsageMonth => 'Diesen Monat';

  @override
  String settingsUsageOf(int used, int limit) {
    return '$used von $limit';
  }

  @override
  String settingsUsageCount(int used) {
    String _temp0 = intl.Intl.pluralLogic(
      used,
      locale: localeName,
      other: '$used Analysen',
      one: '1 Analyse',
    );
    return '$_temp0';
  }

  @override
  String settingsUsageResetsAt(String time) {
    return 'Wird um $time Uhr zurückgesetzt.';
  }

  @override
  String settingsUsageResetsOn(String date) {
    return 'Wird am $date zurückgesetzt.';
  }

  @override
  String get settingsUsageLimitReached => 'Limit erreicht.';

  @override
  String get settingsUsageUnlimited => 'Unbegrenzt';

  @override
  String settingsUsageQueued(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Analysen laufen',
      one: '1 Analyse läuft',
    );
    return '$_temp0 (höchstens $max gleichzeitig)';
  }

  @override
  String get settingsUsageError => 'Die Zahlen konnten nicht geladen werden.';

  @override
  String get settingsUsageLoading => 'Analysekontingent wird geladen';

  @override
  String get settingsBoardPieces => 'Figuren';

  @override
  String get settingsBoardColors => 'Brettfarben';

  @override
  String get settingsBoardColorsBrown => 'Braun';

  @override
  String get settingsBoardColorsBlue => 'Blau';

  @override
  String get settingsBoardColorsGreen => 'Grün';

  @override
  String get settingsBoardColorsOlive => 'Oliv';

  @override
  String settingsBoardPreviewLabel(String pieces, String colours) {
    return 'Brettvorschau: Figuren $pieces, $colours';
  }

  @override
  String get updateRequiredTitle => 'Bitte aktualisiere die App';

  @override
  String get updateRequiredMessage =>
      'Diese Version von Bogner Chess wird nicht mehr unterstützt. Installiere die aktuelle Version, um weiterzumachen. Deine Partien und Entwürfe bleiben erhalten.';

  @override
  String get updateRequiredAction => 'App Store öffnen';

  @override
  String get accountSameAccount =>
      'Das ist dein Konto von bognerchess.com. App und Website teilen es: dieselbe Anmeldung, dieselben Partien.';

  @override
  String get accountEmailNotVerified =>
      'Deine E-Mail-Adresse ist noch nicht bestätigt. Öffne den Link in der E-Mail, die wir dir geschickt haben.';

  @override
  String get accountSignOut => 'Abmelden';

  @override
  String get accountSignOutHint =>
      'Partien, die du noch nicht gesendet hast, bleiben auf diesem Gerät.';

  @override
  String get accountSignOutConfirmTitle => 'Abmelden?';

  @override
  String get accountSignOutConfirmMessage =>
      'Deine Partien bleiben in deinem Konto. Entwürfe, die du noch nicht gesendet hast, bleiben auf diesem Gerät und sind wieder da, wenn du dich erneut anmeldest.';

  @override
  String get accountCancel => 'Abbrechen';

  @override
  String get accountBack => 'Zurück';

  @override
  String get accountDeleteSection => 'Konto löschen';

  @override
  String get accountDeleteTeaser =>
      'Löscht dein Konto von bognerchess.com mit allen Partien und Analysen, in der App und auf der Website.';

  @override
  String get accountDelete => 'Konto löschen…';

  @override
  String get accountDeleteTitle => 'Konto löschen';

  @override
  String get accountDeleteSameAccountTitle =>
      'Damit löschst du dein Konto von bognerchess.com';

  @override
  String get accountDeleteSameAccountBody =>
      'Die App hat kein eigenes Konto. Du meldest dich mit deinem Konto von bognerchess.com an, und genau dieses Konto wird gelöscht: Du verlierst auch den Zugang zur Website, nicht nur zu dieser App.';

  @override
  String get accountDeleteWhatGoesTitle => 'Was gelöscht wird';

  @override
  String get accountDeleteGoesGames =>
      'Alle deine Partien, Analysen und Coach-Kommentare';

  @override
  String get accountDeleteGoesProfile =>
      'Dein Profil und deine Anmeldung; deine persönlichen Daten werden anonymisiert';

  @override
  String get accountDeleteGoesDevice =>
      'Alles, was die App auf diesem Gerät gespeichert hat, auch Entwürfe';

  @override
  String get accountDeleteWhatStaysTitle => 'Was wir aufbewahren müssen';

  @override
  String get accountDeleteStaysInvoices =>
      'Bezahlte Rechnungen, solange das Gesetz ihre Aufbewahrung verlangt';

  @override
  String get accountDeleteGoodToKnowTitle => 'Bevor du weitermachst';

  @override
  String get accountDeleteIrreversible =>
      'Das lässt sich nicht rückgängig machen. Niemand kann ein gelöschtes Konto wiederherstellen, auch unser Support nicht.';

  @override
  String get accountDeleteMayBeBlocked =>
      'Konten mit aktiver Mitgliedschaft, offenen Rechnungen oder verknüpften Kinderkonten können hier nicht gelöscht werden. Falls das auf dich zutrifft, sagen wir dir, was zu tun ist.';

  @override
  String accountDeleteTypeInstruction(String word) {
    return 'Tippe zur Bestätigung $word in das Feld.';
  }

  @override
  String accountDeleteFieldLabel(String word) {
    return '$word eintippen';
  }

  @override
  String get accountDeleteConfirm => 'Mein Konto endgültig löschen';

  @override
  String get accountDeleteRetry => 'Erneut versuchen';

  @override
  String get accountDeleteInProgress => 'Konto wird gelöscht';

  @override
  String get accountDeleteFailed =>
      'Das Konto konnte nicht gelöscht werden. Es wurde nichts geändert. Bitte versuche es erneut.';

  @override
  String get accountDeleteFailedOffline =>
      'Du bist offline. Das Konto kann nur mit Verbindung gelöscht werden. Es wurde nichts geändert.';

  @override
  String get accountDeleteBlockedTitle =>
      'Dieses Konto kann hier nicht gelöscht werden';

  @override
  String get accountDeleteBlockedKid =>
      'Das ist ein Kinderkonto. Es gehört zum Konto eines Elternteils, und nur dieser kann es löschen lassen. Bitte ihn darum oder schreib uns.';

  @override
  String get accountDeleteBlockedDependents =>
      'Mit deinem Konto sind Kinderkonten verknüpft, die ihren Zugang verlieren würden. Schreib uns, dann klären wir das zuerst mit dir.';

  @override
  String get accountDeleteBlockedMembership =>
      'Du hast eine aktive Mitgliedschaft. Beende sie zuerst auf bognerchess.com oder schreib uns; danach kann das Konto gelöscht werden.';

  @override
  String get accountDeleteBlockedInvoices =>
      'Auf deinem Konto gibt es offene Rechnungen. Sobald sie beglichen sind, kann das Konto gelöscht werden. Schreib uns bei Fragen.';

  @override
  String get accountDeleteBlockedOther =>
      'Bei deinem Konto muss noch etwas geklärt werden, bevor es gelöscht werden kann. Schreib uns, wir kümmern uns darum.';

  @override
  String get accountDeleteBlockedNothingDeleted => 'Es wurde nichts gelöscht.';

  @override
  String get accountDeleteContactSupport => 'Support schreiben';

  @override
  String get accountDeleteSupportSubject => 'Mein Bogner-Chess-Konto löschen';

  @override
  String get accountDeletedTitle => 'Dein Konto wurde gelöscht';

  @override
  String get accountDeletedMessage =>
      'Deine Partien, Analysen und persönlichen Daten werden entfernt, und alles, was die App auf diesem Gerät gespeichert hat, ist weg. Danke, dass du mit uns gespielt hast.';

  @override
  String get accountDeletedDone => 'Fertig';

  @override
  String get pushExplainerTitle => 'Erfahre, wann deine Analyse fertig ist';

  @override
  String get pushExplainerBody =>
      'Eine Analyse dauert ein paar Minuten. Wir sagen dir Bescheid, sobald deine Analyse fertig ist, damit du hier nicht warten musst. Keine Werbung, keine Erinnerungen.';

  @override
  String get pushExplainerAllow => 'Benachrichtige mich';

  @override
  String get pushExplainerNotNow => 'Nicht jetzt';

  @override
  String get pushSettingsDeniedHint =>
      'Mitteilungen sind für Bogner Chess ausgeschaltet. Du kannst sie in der Einstellungen-App einschalten.';

  @override
  String get pushSettingsOpenSettings => 'Einstellungen öffnen';

  @override
  String get newGameSaveAndAnalyse => 'Speichern & analysieren';

  @override
  String get newGameSaveOnly => 'Nur speichern';

  @override
  String get newGameSavedUploading =>
      'Partie gespeichert. Sie wird hochgeladen.';

  @override
  String get newGameSavedAnalysing =>
      'Partie gespeichert. Sie wird hochgeladen und analysiert.';

  @override
  String get newGameSavedOffline =>
      'Partie gespeichert. Sie wird hochgeladen, sobald du online bist.';

  @override
  String get newGameSavedWithoutConsent =>
      'Partie ohne Analyse gespeichert. Du kannst die Analyse später bei der Partie starten.';

  @override
  String get newGameAlreadySaved => 'Diese Partie wurde bereits gespeichert.';

  @override
  String get newGameSaveFailed =>
      'Die Partie konnte nicht gespeichert werden. Bitte versuche es noch einmal.';

  @override
  String submitQueueUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien werden hochgeladen…',
      one: '1 Partie wird hochgeladen…',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien warten auf den Upload',
      one: '1 Partie wartet auf den Upload',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaitingOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien warten auf den Upload · offline',
      one: '1 Partie wartet auf den Upload · offline',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaitingRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Partien warten auf den Upload · neuer Versuch folgt automatisch',
      one: '1 Partie wartet auf den Upload · neuer Versuch folgt automatisch',
    );
    return '$_temp0';
  }

  @override
  String submitQueueFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien konnten nicht hochgeladen werden',
      one: '1 Partie konnte nicht hochgeladen werden',
    );
    return '$_temp0';
  }

  @override
  String get submitQueueRetry => 'Erneut versuchen';

  @override
  String get submitQueueDetails => 'Details';

  @override
  String get submitQueueSheetTitle => 'Uploads';

  @override
  String get submitQueueSheetEmpty => 'Alle Partien sind hochgeladen.';

  @override
  String get submitQueueDraftUntitled => 'Partie ohne Namen';

  @override
  String submitQueueDraftPlayers(String white, String black) {
    return '$white – $black';
  }

  @override
  String get submitQueueDraftUnknownPlayer => '?';

  @override
  String get submitQueueStateWaiting => 'Wartet auf den Upload';

  @override
  String get submitQueueStateUploading => 'Wird hochgeladen…';

  @override
  String submitQueueStateRetrying(String reason) {
    return 'Letzter Versuch fehlgeschlagen: $reason Neuer Versuch folgt automatisch.';
  }

  @override
  String submitQueueStateFailed(String reason) {
    return 'Nicht hochgeladen: $reason';
  }

  @override
  String get submitQueueDelete => 'Löschen';

  @override
  String get submitQueueDeleteTitle => 'Diese Partie löschen?';

  @override
  String get submitQueueDeleteMessage =>
      'Sie existiert nur auf diesem Gerät. Das Löschen kann nicht rückgängig gemacht werden.';

  @override
  String get submitQueueCancel => 'Abbrechen';

  @override
  String get submitQueueErrorNetwork => 'Keine Verbindung zum Server.';

  @override
  String get submitQueueErrorServer => 'Der Server hatte ein Problem.';

  @override
  String get submitQueueErrorRateLimited => 'Zu viele Anfragen in kurzer Zeit.';

  @override
  String get submitQueueErrorUnauthenticated =>
      'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.';

  @override
  String get submitQueueErrorPgnInvalid =>
      'Der Server konnte die Züge nicht lesen.';

  @override
  String submitQueueErrorPgnInvalidAt(int moveNumber, String san) {
    return 'Der Server konnte die Züge nicht lesen (Zug $moveNumber: $san).';
  }

  @override
  String get submitQueueErrorRejected =>
      'Der Server hat diese Partie nicht angenommen.';

  @override
  String get submitQueueErrorInternal => 'In der App ist etwas schiefgegangen.';

  @override
  String get submitQueueUploaded => 'Partie hochgeladen.';

  @override
  String get submitQueueUploadedAnalysing =>
      'Partie hochgeladen. Die Analyse läuft.';

  @override
  String submitQueueUploadedHeld(String reason) {
    return 'Partie gespeichert. Analyse nicht gestartet: $reason';
  }

  @override
  String get submitQueueOpenGame => 'Öffnen';

  @override
  String get submitQueueHoldLimitReached =>
      'Dein Analyse-Limit ist aufgebraucht.';

  @override
  String get submitQueueHoldQueueFull =>
      'Es warten noch zu viele deiner Analysen.';

  @override
  String get submitQueueHoldRateLimited => 'Zu viele Anfragen in kurzer Zeit.';

  @override
  String get submitQueueHoldEmailNotVerified =>
      'Deine E-Mail-Adresse ist noch nicht bestätigt.';

  @override
  String get submitQueueHoldAiConsentRequired =>
      'Deine Einwilligung zur KI-Analyse fehlt.';

  @override
  String get submitQueueHoldRequestFailed => 'Die Anfrage kam nicht durch.';

  @override
  String get librarySearchHint => 'Spieler oder Turnier suchen';

  @override
  String get librarySearchClear => 'Suche löschen';

  @override
  String get libraryFilterDates => 'Datum';

  @override
  String libraryFilterDatesRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get libraryFilterDatesClear => 'Datumsfilter entfernen';

  @override
  String get libraryDatePickerHelp => 'Partien gespielt zwischen';

  @override
  String get libraryNoMatchesTitle => 'Keine Partien gefunden';

  @override
  String get libraryNoMatchesMessage =>
      'Versuch es mit einem anderen Namen oder einem grösseren Zeitraum.';

  @override
  String get libraryClearFilters => 'Filter zurücksetzen';

  @override
  String get libraryOfflineBanner =>
      'Du bist offline. Das sind die auf diesem Gerät gespeicherten Partien.';

  @override
  String get libraryOfflineEmpty =>
      'Du bist offline, und auf diesem Gerät sind noch keine Partien gespeichert.';

  @override
  String get libraryRefreshFailedBanner =>
      'Die Liste konnte nicht aktualisiert werden.';

  @override
  String libraryPlayersVs(String white, String black) {
    return '$white – $black';
  }

  @override
  String get libraryWhite => 'Weiss';

  @override
  String get libraryBlack => 'Schwarz';

  @override
  String get libraryDateUnknown => 'Ohne Datum';

  @override
  String get libraryStatusDraft => 'Entwurf';

  @override
  String get libraryStatusWaiting => 'Wartet auf Upload';

  @override
  String get libraryStatusUploadFailed => 'Upload fehlgeschlagen';

  @override
  String get libraryStatusAnalysing => 'Wird analysiert…';

  @override
  String get libraryCoachComments => 'Mit Kommentaren vom Coach';

  @override
  String get libraryStatusReady => 'Analyse bereit';

  @override
  String get libraryStatusFailed => 'Analyse fehlgeschlagen';

  @override
  String get libraryStatusNotAnalysed => 'Nicht analysiert';

  @override
  String get libraryDeleteTitle => 'Diese Partie löschen?';

  @override
  String get libraryDeleteMessage =>
      'Die Partie und ihre Analyse werden aus deinem Konto entfernt, auch auf der Website. Das lässt sich nicht rückgängig machen.';

  @override
  String get libraryDeleteDraftTitle => 'Diesen Entwurf löschen?';

  @override
  String get libraryDeleteDraftMessage =>
      'Die eingegebenen Züge gehen verloren.';

  @override
  String get libraryDeleteConfirm => 'Löschen';

  @override
  String get libraryDeleteCancel => 'Abbrechen';

  @override
  String get libraryDeleted => 'Partie gelöscht';

  @override
  String get libraryDraftDeleted => 'Entwurf gelöscht';

  @override
  String get libraryDeleteFailed =>
      'Das konnte nicht gelöscht werden. Versuch es noch einmal.';

  @override
  String get libraryDraftWaitingInfo =>
      'Diese Partie wird gesendet, sobald du online bist.';

  @override
  String get libraryDraftFailedInfo =>
      'Diese Partie konnte nicht hochgeladen werden.';

  @override
  String get libraryLoadingMore => 'Weitere Partien werden geladen';

  @override
  String get gameDetailNotFoundTitle => 'Partie nicht gefunden';

  @override
  String get gameDetailNotFoundMessage =>
      'Vielleicht wurde sie auf einem anderen Gerät gelöscht.';

  @override
  String get gameDetailOutcomeWin => 'Du hast gewonnen';

  @override
  String get gameDetailOutcomeLoss => 'Du hast verloren';

  @override
  String get gameDetailOutcomeDraw => 'Remis';

  @override
  String gameDetailMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Züge',
      one: '1 Zug',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailFinalPosition => 'Schlussstellung';

  @override
  String get gameDetailDelete => 'Partie löschen';

  @override
  String get gameDetailAnalyse => 'Partie analysieren';

  @override
  String get gameDetailAnalyseHint =>
      'Der Coach geht deine Partie durch und erklärt dir die Schlüsselmomente. Das dauert ein paar Minuten.';

  @override
  String get gameDetailOpenAnalysis => 'Analyse öffnen';

  @override
  String get gameDetailReadyMessage => 'Deine Analyse ist bereit.';

  @override
  String get gameDetailQueuedTitle => 'In der Warteschlange';

  @override
  String get gameDetailQueuedNext => 'Deine Partie ist als nächste dran.';

  @override
  String gameDetailQueuedPosition(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien sind vor deiner dran.',
      one: '1 Partie ist vor deiner dran.',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailRunningTitle => 'Deine Partie wird analysiert';

  @override
  String get gameDetailStageEngine => 'Die Engine prüft jeden Zug.';

  @override
  String get gameDetailStageCoach => 'Der Coach schreibt die Kommentare.';

  @override
  String get gameDetailStageOther => 'Das dauert ein paar Minuten.';

  @override
  String get gameDetailLeaveHint =>
      'Du kannst die App verlassen. Wir benachrichtigen dich, sobald die Analyse bereit ist.';

  @override
  String get gameDetailFailedTitle => 'Die Analyse ist fehlgeschlagen';

  @override
  String get gameDetailFailedMessage =>
      'Bei uns ist etwas schiefgegangen. Dieser Versuch zählt nicht zu deinem Limit.';

  @override
  String get gameDetailSheetClose => 'Schliessen';

  @override
  String get gameDetailLimitTitleDay => 'Tageslimit erreicht';

  @override
  String get gameDetailLimitTitleMonth => 'Monatslimit erreicht';

  @override
  String get gameDetailLimitTitleOther => 'Analyselimit erreicht';

  @override
  String gameDetailLimitBodyDay(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'Du kannst $limit Partien pro Tag analysieren lassen und hast heute alle genutzt.',
      one: 'Du kannst 1 Partie pro Tag analysieren lassen und hast sie heute schon genutzt.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitBodyMonth(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'Du kannst $limit Partien pro Monat analysieren lassen und hast diesen Monat alle genutzt.',
      one: 'Du kannst 1 Partie pro Monat analysieren lassen und hast sie diesen Monat schon genutzt.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitBodyOther(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Du hast alle $limit Analysen genutzt.',
      one: 'Du hast deine 1 Analyse genutzt.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitReset(String when) {
    return 'Ab $when kannst du wieder Analysen anfordern.';
  }

  @override
  String get gameDetailLimitSaved =>
      'Deine Partie ist gespeichert. Du kannst sie später analysieren lassen.';

  @override
  String get gameDetailLimitFree =>
      'Partien eingeben, importieren und ansehen kannst du immer unbegrenzt.';

  @override
  String get gameDetailQueueFullTitle => 'Zu viele Analysen gleichzeitig';

  @override
  String gameDetailQueueFullBody(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other:
          'Es können nur $max deiner Partien gleichzeitig analysiert werden. Warte, bis eine fertig ist, und versuch es dann noch einmal.',
      one: 'Es kann nur 1 deiner Partien gleichzeitig analysiert werden. Warte, bis sie fertig ist, und versuch es dann noch einmal.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailRateLimited(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Zu viele Anfragen. Versuch es in $seconds Sekunden noch einmal.',
      one: 'Zu viele Anfragen. Versuch es in 1 Sekunde noch einmal.',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailEmailTitle => 'Bestätige deine E-Mail-Adresse';

  @override
  String get gameDetailEmailBody =>
      'Um Partien analysieren zu lassen, öffne den Link in der E-Mail, die wir dir bei der Registrierung geschickt haben. Komm dann zurück und tippe unten auf den Knopf.';

  @override
  String get gameDetailEmailAction => 'Ich habe sie bestätigt';

  @override
  String get gameDetailEmailStill => 'Deine Adresse ist noch nicht bestätigt.';

  @override
  String get gameDetailConsentNeeded =>
      'Für die Analyse brauchen wir deine Einwilligung zur KI-Verarbeitung.';

  @override
  String get gameDetailRequestFailed =>
      'Die Analyse konnte nicht angefordert werden. Versuch es noch einmal.';

  @override
  String get gameDetailRequestOffline =>
      'Du bist offline. Verbinde dich mit dem Internet und versuch es noch einmal.';

  @override
  String get usageTitle => 'Analysen';

  @override
  String usageDailyLeft(int remaining, int limit, String time) {
    return 'Heute noch $remaining von $limit Analysen · neu ab $time';
  }

  @override
  String usageDailyNone(String time) {
    return 'Heute keine Analysen mehr · neu ab $time';
  }

  @override
  String usageMonthlyLeft(int remaining, int limit, String date) {
    return 'Diesen Monat noch $remaining von $limit Analysen · neu ab $date';
  }

  @override
  String usageMonthlyNone(String date) {
    return 'Diesen Monat keine Analysen mehr · neu ab $date';
  }

  @override
  String get usageUnlimited => 'Unbegrenzte Analysen';

  @override
  String get usageUnavailable => 'Die Zahlen sind gerade nicht abrufbar.';

  @override
  String get analysisNoticeReady => 'Deine Analyse ist bereit.';

  @override
  String analysisNoticeReadyOpponent(String name) {
    return 'Deine Partie gegen $name ist analysiert.';
  }

  @override
  String get analysisNoticeOpen => 'Öffnen';

  @override
  String get analysisNoticeFailed =>
      'Eine Analyse ist fehlgeschlagen. Sie zählt nicht zu deinem Limit.';

  @override
  String get analysisNoticeView => 'Ansehen';

  @override
  String get gameDetailStagedHint =>
      'Die Engine geht jeden Zug durch und markiert die Stellungen, die einen genaueren Blick wert sind. Das dauert ein paar Minuten und ist kostenlos.';

  @override
  String get gameDetailStageStripLabel => 'Schritte der Analyse';

  @override
  String get gameDetailStageNameEngine => 'Engine';

  @override
  String get gameDetailStageNameKeyPositions => 'Schlüsselstellungen';

  @override
  String get gameDetailStageNameDeep => 'Tiefenanalyse';

  @override
  String get gameDetailStageNameCoach => 'Coach';

  @override
  String get gameDetailStageStateNotRun => 'Noch nicht gestartet';

  @override
  String get gameDetailStageStateWaiting => 'Wartet';

  @override
  String get gameDetailStageStateRunning => 'Läuft…';

  @override
  String gameDetailStageStateProgress(int done, int total) {
    return '$done von $total';
  }

  @override
  String get gameDetailStageStateReady => 'Fertig';

  @override
  String get gameDetailStageStateFailed => 'Fehlgeschlagen';

  @override
  String get gameDetailStageStateStale => 'Veraltet';

  @override
  String gameDetailStageRowSemantics(String stage, String state) {
    return '$stage: $state';
  }

  @override
  String get gameDetailAskCoach => 'Coach-Kommentare holen';

  @override
  String get gameDetailAskCoachHint =>
      'Der Coach schreibt über deine Schlüsselmomente. Nur dieser Schritt zählt zu deinem Limit.';

  @override
  String get gameDetailStepFailedTitle => 'Dieser Schritt ist fehlgeschlagen';

  @override
  String get gameDetailRetryStage => 'Schritt noch einmal versuchen';

  @override
  String get gameDetailFailureInputMissing =>
      'Ein früherer Schritt muss noch einmal laufen.';

  @override
  String get gameDetailFailureInvalidPgn =>
      'Wir konnten die Züge dieser Partie nicht lesen.';

  @override
  String get gameDetailFailureTimeout =>
      'Es hat zu lange gedauert. Versuch es noch einmal.';

  @override
  String get gameDetailFailureTooManyAttempts =>
      'Zu viele Versuche. Versuch es später noch einmal.';

  @override
  String get gameDetailStaleTitle => 'Deine Züge haben sich geändert';

  @override
  String get gameDetailStaleMessage =>
      'Die Analyse wurde für die früheren Züge gemacht.';

  @override
  String get gameDetailReanalyse => 'Noch einmal analysieren';

  @override
  String get analysisNoticeEngineReady =>
      'Die Engine-Analyse deiner Partie ist bereit.';

  @override
  String analysisNoticeEngineReadyOpponent(String name) {
    return 'Deine Partie gegen $name wurde von der Engine analysiert.';
  }

  @override
  String get analysisNoticeStageFailed =>
      'Ein Schritt der Analyse ist fehlgeschlagen.';

  @override
  String get analysisNoticeStale =>
      'Deine Züge haben sich geändert, darum wurde die Analyse gestoppt.';

  @override
  String get reviewStageRunning => 'Die Analyse läuft…';

  @override
  String get reviewStageLookingForKeyPositions =>
      'Engine-Analyse fertig. Wir suchen die Schlüsselstellungen…';

  @override
  String get reviewStageDeepRunning =>
      'Schlüsselstellungen markiert. Die Tiefenanalyse läuft…';

  @override
  String get reviewStageDeepReady => 'Tiefenanalyse fertig.';

  @override
  String get reviewStageCoachWriting => 'Dein Coach schreibt…';

  @override
  String get reviewStageFailed => 'Dieser Schritt ist fehlgeschlagen.';

  @override
  String get reviewStageStale =>
      'Deine Züge haben sich seit dieser Analyse geändert.';

  @override
  String get reviewAskCoach => 'Coach fragen';

  @override
  String get reviewStageRetry => 'Erneut versuchen';

  @override
  String get reviewSummaryNoCoach => 'Der Coach hat noch nichts geschrieben.';

  @override
  String get libraryStatusEngineReady => 'Engine-Analyse';

  @override
  String get gameDetailRerunCoach => 'Coach noch einmal fragen';

  @override
  String get gameDetailAnalyseIntro =>
      'Die Analyse dauert ein paar Minuten und ist kostenlos. Die Kommentare des Coachs sind begrenzt.';

  @override
  String get gameDetailPhaseReading => 'Deine Partie wird gelesen…';

  @override
  String get gameDetailPhaseCritical =>
      'Die kritischen Momente werden angeschaut…';

  @override
  String get gameDetailPhaseCoach => 'Dein Coach schreibt…';

  @override
  String get gameDetailTryAgain => 'Erneut versuchen';

  @override
  String gameDetailNoCoach(String reason) {
    return 'Der Coach wurde nicht gefragt: $reason';
  }

  @override
  String get gameDetailReasonLimit =>
      'dein Limit für Coach-Kommentare ist aufgebraucht.';

  @override
  String get gameDetailReasonQueue =>
      'es werden gerade zu viele deiner Partien gleichzeitig analysiert.';

  @override
  String get gameDetailReasonRateLimited =>
      'du hast in kurzer Zeit viel angefordert.';

  @override
  String get gameDetailReasonEmail =>
      'deine E-Mail-Adresse ist noch nicht bestätigt.';

  @override
  String get gameDetailReasonConsent =>
      'du hast der KI-Verarbeitung noch nicht zugestimmt.';

  @override
  String get gameDetailReasonOther =>
      'der Coach ist im Moment nicht verfügbar.';

  @override
  String get gameDetailAnalysisRunsAnyway =>
      'Deine Analyse läuft. Es fehlen nur die Kommentare des Coachs.';

  @override
  String get analysisNoticeCoachReady =>
      'Dein Coach hat über deine Partie geschrieben.';

  @override
  String analysisNoticeCoachReadyOpponent(String name) {
    return 'Dein Coach hat über deine Partie gegen $name geschrieben.';
  }

  @override
  String get reviewAnalysisFailed => 'Die Analyse ist fehlgeschlagen.';

  @override
  String get chessComTitle => 'Chess.com';

  @override
  String chessComConnectTitle(String site) {
    return '$site-Konto verbinden';
  }

  @override
  String chessComConnectHint(String site) {
    return 'Gib deinen $site-Benutzernamen ein. Deine Partien sind dort öffentlich, darum braucht es kein Passwort. Der Server holt sie und analysiert deine neusten Partien.';
  }

  @override
  String chessComUsernameLabel(String site) {
    return '$site-Benutzername';
  }

  @override
  String get chessComConnect => 'Verbinden';

  @override
  String chessComNotFound(String site) {
    return 'Es gibt keinen $site-Spieler mit diesem Namen.';
  }

  @override
  String chessComUnavailable(String site) {
    return '$site ist gerade nicht erreichbar. Versuche es nochmals.';
  }

  @override
  String get chessComDisconnect => 'Trennen';

  @override
  String chessComConnectedAs(String username) {
    return 'Verbunden als $username';
  }

  @override
  String get chessComNoGames => 'Auf diesem Konto gibt es noch keine Partien.';

  @override
  String get chessComLoadOlder => 'Ältere Partien laden';

  @override
  String chessComOutcome(String outcome) {
    String _temp0 = intl.Intl.selectLogic(outcome, {
      'win': 'Gewonnen',
      'loss': 'Verloren',
      'other': 'Remis',
    });
    return '$_temp0';
  }

  @override
  String chessComTimeClass(String timeClass) {
    String _temp0 = intl.Intl.selectLogic(timeClass, {
      'bullet': 'Bullet',
      'blitz': 'Blitz',
      'rapid': 'Schnellschach',
      'classical': 'Klassisch',
      'daily': 'Fernschach',
      'other': 'Partie',
    });
    return '$_temp0';
  }

  @override
  String chessComOpponent(String name) {
    return 'gegen $name';
  }

  @override
  String get chessComAnalyseTitle => 'Diese Partie analysieren?';

  @override
  String chessComAnalyseBody(String name) {
    return 'Deine Partie gegen $name kommt zu deinen Partien, und der Coach analysiert sie.';
  }

  @override
  String get chessComAnalyse => 'Analysieren';

  @override
  String get chessComImported => 'In deinen Partien';

  @override
  String get chessComUnreadable => 'Diese Partie konnte nicht gelesen werden.';

  @override
  String get reviewExplainMove => 'Zug erklären';

  @override
  String get coachChatExplainQuestion =>
      'Erkläre diesen Zug: War er gut oder schlecht, warum, und was wäre besser gewesen?';

  @override
  String get coachChatAsk => 'Frage zu diesem Zug';

  @override
  String coachChatTitle(String move) {
    return 'Frage zum Zug $move';
  }

  @override
  String get coachChatEmpty =>
      'Frag alles zu diesem Zug: warum er gut oder schlecht war, was sonst möglich war oder was der Plan ist.';

  @override
  String get coachChatHint => 'Deine Frage';

  @override
  String get coachChatSend => 'Senden';

  @override
  String get coachChatThinking => 'Der Coach denkt nach…';

  @override
  String get coachChatLoadFailed => 'Der Chat konnte nicht geladen werden.';

  @override
  String get coachChatSendFailed =>
      'Die Frage konnte nicht gesendet werden. Versuch es noch einmal.';

  @override
  String get coachChatRateLimited =>
      'Du hast sehr viele Fragen gestellt. Versuch es später noch einmal.';

  @override
  String get coachChatNeedsConsent =>
      'Der KI-Coach braucht deine Einwilligung. Fordere einmal eine Analyse an, um sie zu geben.';

  @override
  String get coachChatNeedsEmail =>
      'Bitte bestätige deine E-Mail-Adresse, um den KI-Coach zu nutzen.';

  @override
  String get coachChatBackToGame => 'Zurück zur Partie';

  @override
  String chessComRemoveAccount(String name) {
    return '$name entfernen';
  }

  @override
  String chessComMonthGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
    );
    return '$_temp0';
  }

  @override
  String get chessComMonthNotLoaded => 'Noch nicht auf diesem Gerät';

  @override
  String get chessComLoadMonth => 'Laden';

  @override
  String get chessComMonthEmpty =>
      'In diesem Monat keine Partien, die analysiert werden können.';

  @override
  String libraryMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
    );
    return '$_temp0';
  }

  @override
  String get libraryMonthUndated => 'Partien ohne Datum';

  @override
  String get chessComOpenFailed =>
      'Die Partie konnte nicht geöffnet werden. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String get coachUsageTitle => 'Verbrauch des Coachs';

  @override
  String get coachUsageAnalysis => 'Analyse';

  @override
  String coachUsageChat(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chat ($count Antworten)',
      one: 'Chat (1 Antwort)',
    );
    return '$_temp0';
  }

  @override
  String coachUsageLine(String tokensIn, String tokensOut, String cost) {
    return '$tokensIn ein · $tokensOut aus · $cost';
  }

  @override
  String coachUsageTotal(String cost) {
    return 'Gesamt ≈ $cost';
  }

  @override
  String get coachUsageCostUnknown => 'Preis unbekannt';

  @override
  String coachUsageModel(String model) {
    return 'Modell: $model';
  }

  @override
  String get engineFactChances => 'Gewinnchancen Weiss : Schwarz';

  @override
  String get engineFactBest => 'bester Zug';

  @override
  String get engineFactPlayedBest => 'bester Zug, gespielt';

  @override
  String get engineFactAlternative => 'Alternative';

  @override
  String get engineFactFound =>
      'der Spieler dieser Stärke finden den besten Zug';

  @override
  String get tabOverview => 'Übersicht';

  @override
  String insightsSummary(int games, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games Partien analysiert',
      one: '1 Partie analysiert',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes Fehler',
      one: '1 Fehler',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String insightsFewGames(int count) {
    return 'Ein erster Eindruck: verlässlich werden die Muster nach etwa $count analysierten Partien.';
  }

  @override
  String get insightsEmptyTitle => 'Noch keine Muster';

  @override
  String get insightsEmptyMessage =>
      'Lass ein paar deiner Partien analysieren. Jede Analyse trägt ihre Fehler hier ein, sortiert nach dem, was dich am meisten kostet.';

  @override
  String get insightsEmptyAction => 'Zu meinen Partien';

  @override
  String insightsPatternCount(int count, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal',
      one: 'einmal',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games Partien',
      one: '1 Partie',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String insightsPeersFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count davon vermeiden die meisten Spieler deiner Stärke.',
      one: 'Einen davon vermeiden die meisten Spieler deiner Stärke.',
    );
    return '$_temp0';
  }

  @override
  String insightsBetter(String san) {
    return 'besser $san';
  }

  @override
  String insightsVersus(String name) {
    return 'gegen $name';
  }

  @override
  String get mistakeIgnoredThreat => 'Drohung übersehen';

  @override
  String get mistakeIgnoredThreatTip =>
      'Dein Gegner hatte schon etwas gedroht, und dein Zug hat nichts dagegen getan. Frage nach jedem gegnerischen Zug: Was will dieser Zug? Prüfe dann, ob deine Antwort das verhindert.';

  @override
  String get mistakeHungPiece => 'Figur eingestellt';

  @override
  String get mistakeHungPieceTip =>
      'Nach deinem Zug konnte der Gegner einfach etwas schlagen. Bevor du eine Figur loslässt: Ist jede deiner Figuren angegriffen, und ist sie ausreichend gedeckt?';

  @override
  String get mistakeAllowedTactic => 'Taktik zugelassen';

  @override
  String get mistakeAllowedTacticTip =>
      'Dein Zug hat eine Gabel, Fesselung, einen Spiess oder eine Mattidee erlaubt. Prüfe vor dem Ziehen die Schachs, Schlagzüge und Drohungen des Gegners nach deinem Zug.';

  @override
  String get mistakeBadTrade => 'Verlustreicher Abtausch';

  @override
  String get mistakeBadTradeTip =>
      'Du hast einen Abtausch begonnen, der Material kostet. Zähle vor dem Schlagen Angreifer und Verteidiger auf dem Feld und den Wert jeder Figur.';

  @override
  String get mistakeMissedPunishment => 'Gegnerfehler nicht bestraft';

  @override
  String get mistakeMissedPunishmentTip =>
      'Dein Gegner hatte gerade einen Fehler gemacht, und du hast ihn nicht genutzt. Suche nach jedem gegnerischen Zug, was jetzt frei oder ungedeckt ist.';

  @override
  String get mistakeMissedTactic => 'Taktik verpasst';

  @override
  String get mistakeMissedTacticTip =>
      'Für dich gab es eine Taktik oder Materialgewinn. Beginne jeden Zug mit deinen Schachs, Schlagzügen und Drohungen, erst die forcierenden Züge.';

  @override
  String get mistakeKingSafety => 'Königssicherheit';

  @override
  String get mistakeKingSafetyTip =>
      'Der Zug hat deinen König geschwächt: Bauern vor ihm gezogen oder auf die Rochade verzichtet. Lass das Bauernschild stehen, wenn du keinen konkreten Grund hast.';

  @override
  String get mistakeDeeperTactic => 'Tiefere Taktik';

  @override
  String get mistakeDeeperTacticTip =>
      'Ein grober Fehler, dessen Widerlegung erst nach ein paar Zügen sichtbar wird. Öffne den Zug und spiele die Engine-Variante durch, um die Idee zu finden.';

  @override
  String get mistakeOpening => 'Eröffnung';

  @override
  String get mistakeOpeningTip =>
      'Fehler in den ersten Zügen. Entwickle Springer und Läufer, rochiere früh, und ziehe nicht dieselbe Figur zweimal oder die Dame früh heraus.';

  @override
  String get mistakePositional => 'Plan und Stellung';

  @override
  String get mistakePositionalTip =>
      'Keine einzelne Taktik, aber die Stellung wurde schlechter. Frage dich, welche deiner Figuren am schlechtesten steht, und verbessere sie, und welche Bauernzüge sich nicht zurücknehmen lassen.';

  @override
  String get mistakeEndgame => 'Endspieltechnik';

  @override
  String get mistakeEndgameTip =>
      'Fehler, wenn die meisten Figuren getauscht sind. Aktiviere den König, schiebe Freibauern, und stelle Türme hinter Freibauern.';

  @override
  String get mistakeOther => 'Sonstige';

  @override
  String get mistakeOtherTip => 'Öffne die Züge, um zu sehen, was schiefging.';

  @override
  String get mistakeThrewWin => 'Gewinn verschenkt';

  @override
  String get mistakeThrewWinHint => 'Fehler, als du klar besser standest.';

  @override
  String get mistakeTilt => 'Nach einem Fehler';

  @override
  String get mistakeTiltHint =>
      'Fehler innerhalb von drei Zügen nach einem anderen.';

  @override
  String get mistakeTimeTrouble => 'Zeitnot';

  @override
  String get mistakeTimeTroubleHint => 'Fehler mit wenig Zeit auf der Uhr.';

  @override
  String get mistakeRushed => 'Zu schnell gezogen';

  @override
  String get mistakeRushedHint =>
      'Fehler in Sekunden gespielt, obwohl Zeit zum Nachdenken war.';

  @override
  String get tabLearn => 'Lernen';

  @override
  String get learnMistakesTitle => 'Fehleranalyse';

  @override
  String get learnMistakesSubtitle =>
      'Was dir immer wieder passiert, mit den Zügen und wie du es vermeidest';

  @override
  String get overviewCleanEyebrow => 'Saubere Partien';

  @override
  String overviewCleanOf(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'von $games analysierten Partien ohne Fehler',
      one: 'von 1 analysierten Partie ohne Fehler',
    );
    return '$_temp0';
  }

  @override
  String overviewNextMilestone(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Noch $left saubere Partien bis $goal',
      one: 'Noch 1 saubere Partie bis $goal',
    );
    return '$_temp0';
  }

  @override
  String get overviewAllMilestones => 'Alle Meilensteine erreicht.';

  @override
  String get overviewStreak => 'Serie';

  @override
  String overviewStreakHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Partien in Folge mit höchstens einem Fehler',
      one: 'Partie in Folge mit höchstens einem Fehler',
    );
    return '$_temp0';
  }

  @override
  String overviewBestStreak(int count) {
    return 'Rekord: $count';
  }

  @override
  String get overviewTrend => 'Fehler pro Partie';

  @override
  String overviewTrendLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'letzte $count Partien',
      one: 'letzte Partie',
    );
    return '$_temp0';
  }

  @override
  String overviewTrendEarlier(String value) {
    return 'Davor: $value';
  }

  @override
  String overviewTrendFew(int count) {
    return 'Sichtbar ab $count analysierten Partien.';
  }

  @override
  String get overviewGames => 'Deine Partien';

  @override
  String get overviewBucketClean => 'Ohne Fehler';

  @override
  String get overviewBucketOne => '1 Fehler';

  @override
  String get overviewBucketFew => '2–3 Fehler';

  @override
  String get overviewBucketMany => '4 und mehr';

  @override
  String get overviewRecent => 'Letzte Partien';

  @override
  String overviewRecentLabel(int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes Fehler',
      one: '1 Fehler',
      zero: 'Saubere Partie',
    );
    return '$_temp0';
  }

  @override
  String get overviewPlayHint =>
      'Jede analysierte Partie zählt. Spiel sauber und verbessere deine Zahlen.';

  @override
  String get overviewPlayAction => 'Neue Partie analysieren';

  @override
  String get overviewCommon => 'Häufigste Fehler';

  @override
  String get overviewEmptyTitle => 'Starte deine Bilanz';

  @override
  String get overviewEmptyMessage =>
      'Füge eine Partie hinzu und lass sie analysieren. Jede Partie ohne Fehler zählt hier.';

  @override
  String get overviewEmptyAction => 'Partie hinzufügen';

  @override
  String get insightsNoneOfKind => 'Keine Fehler dieser Art in diesen Partien.';

  @override
  String get gameAccountsTitle => 'Spielkonten';

  @override
  String get gameAccountsOwn => 'Meine Partien';

  @override
  String get gameAccountsOwnSection => 'Eigene Partien';

  @override
  String get gameAccountsOwnHint =>
      'Partien, die du eingegeben oder importiert hast';

  @override
  String get gameAccountsManage => 'Konten verwalten';

  @override
  String get gameAccountsSwitch => 'Konto';

  @override
  String gameAccountsAdd(String site) {
    return '$site-Konto hinzufügen';
  }

  @override
  String gameAccountsRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get gameAccountsRemoveMessage =>
      'Die Partien des Kontos werden in der App nicht mehr angezeigt, und der Server holt keine neuen mehr.';

  @override
  String get gameAccountsRemove => 'Entfernen';

  @override
  String get gameAccountsLimitReached =>
      'Du hast die maximale Anzahl Konten. Entferne zuerst eines.';

  @override
  String get gameAccountsRemoveFailed =>
      'Das Konto konnte nicht entfernt werden. Prüfe deine Verbindung und versuche es nochmals.';

  @override
  String libraryCheckingNew(String site) {
    return 'Neue Partien von $site werden gesucht…';
  }

  @override
  String get libraryFetchingTitle => 'Deine Partien werden geholt';

  @override
  String libraryFetchingMessage(String site) {
    return 'Deine Partien von $site erscheinen hier, sobald sie da sind, die neusten zuerst.';
  }

  @override
  String libraryFetchingBanner(String site) {
    return 'Ältere Partien von $site werden noch geholt.';
  }

  @override
  String libraryStatusMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
      zero: 'Keine Fehler',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailCoachOnDemand =>
      'Die Engine hat diese Partie analysiert. Der Coach kann dir ihre wichtigsten Momente erklären.';

  @override
  String overviewAnalysisProgress(int analysed, int target) {
    return '$analysed von $target Partien analysiert';
  }

  @override
  String get overviewAnalysisRunning =>
      'Die Engine analysiert sie im Hintergrund. Deine Statistik füllt sich laufend.';

  @override
  String get overviewAnalysisDone =>
      'Alle gewählten Partien sind analysiert. Neue Partien werden laufend analysiert.';

  @override
  String overviewAnalysisLimited(int limit) {
    return 'Kostenlos: die neusten $limit Partien.';
  }

  @override
  String get overviewAnalyseMore => 'Weitere Partien analysieren';

  @override
  String get overviewAnalysisEmptyTitle => 'Deine Partien werden analysiert';

  @override
  String get overviewAnalysisEmptyMessage =>
      'Deine Statistik erscheint hier, sobald die ersten Partien fertig sind.';

  @override
  String get analysisRangeTitle => 'Welche Partien sollen analysiert werden?';

  @override
  String analysisRangeRecent(int count) {
    return 'Letzte $count Partien';
  }

  @override
  String get analysisRangeSixMonths => 'Letzte 6 Monate';

  @override
  String analysisRangeAll(int count) {
    return 'Alle Partien ($count)';
  }

  @override
  String get analysisRangeAllUnknown => 'Alle Partien';

  @override
  String analysisRangeFreeNote(int limit) {
    return 'Die Engine analysiert kostenlos bis zu $limit Partien pro Konto, die neusten zuerst. Bullet-Partien zählen nicht.';
  }

  @override
  String get analysisRangeFailed =>
      'Die Auswahl konnte nicht gespeichert werden. Prüfe deine Verbindung und versuche es nochmals.';

  @override
  String get learnOpeningsTitle => 'Eröffnungen';

  @override
  String get learnOpeningsSubtitle =>
      'Die Eröffnungen, die du spielst: deine Partien, deine Bilanz und dein Training';

  @override
  String openingsSummary(int games, int openings) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games Partien',
      one: '1 Partie',
    );
    String _temp1 = intl.Intl.pluralLogic(
      openings,
      locale: localeName,
      other: '$openings Eröffnungen',
      one: '1 Eröffnung',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get openingsWithWhite => 'Mit Weiss';

  @override
  String get openingsWithBlack => 'Mit Schwarz';

  @override
  String get openingsFilterName => 'Eröffnung';

  @override
  String get openingsFilterAll => 'Alle Eröffnungen';

  @override
  String get openingsSortLabel => 'Sortieren';

  @override
  String get openingsSortMostPlayed => 'Am meisten gespielt';

  @override
  String get openingsSortBest => 'Beste Bilanz';

  @override
  String get openingsSortWorst => 'Schwächste Bilanz';

  @override
  String get openingsSortAccuracy => 'Genauigkeit';

  @override
  String get openingsNoneForColor =>
      'Mit dieser Farbe noch keine analysierte Partie.';

  @override
  String openingsGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
    );
    return '$_temp0';
  }

  @override
  String openingsRecord(int wins, int draws, int losses) {
    return '$wins S · $draws R · $losses N';
  }

  @override
  String openingsAccuracy(int value) {
    return 'Genauigkeit $value %';
  }

  @override
  String openingsTheoryAverage(int move) {
    return 'Im Schnitt Theorie bis Zug $move';
  }

  @override
  String openingsLeftFirst(int count, int games) {
    return 'Du verlässt die Theorie zuerst in $count von $games Partien';
  }

  @override
  String openingsMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler in der Eröffnung',
      one: '1 Fehler in der Eröffnung',
    );
    return '$_temp0';
  }

  @override
  String openingsTheoryUntil(int move) {
    return 'Theorie bis Zug $move';
  }

  @override
  String get openingsNoTheory => 'Ab dem ersten Zug aus der Theorie';

  @override
  String get openingsYouLeft => 'dann verlässt du sie';

  @override
  String get openingsOpponentLeft => 'dann verlässt dein Gegner sie';

  @override
  String get openingsResultWin => 'Gewonnen';

  @override
  String get openingsResultDraw => 'Remis';

  @override
  String get openingsResultLoss => 'Verloren';

  @override
  String get openingsResultUnfinished => 'Nicht beendet';

  @override
  String get openingsEmptyTitle => 'Noch keine Eröffnungen';

  @override
  String get openingsEmptyMessage =>
      'Sobald deine Partien analysiert sind, siehst du hier, welche Eröffnungen du spielst und wie gut.';

  @override
  String get overviewAllMistakes => 'Alle Fehler';

  @override
  String get overviewTopOpenings => 'Deine Eröffnungen';

  @override
  String get overviewOpeningMostPlayed => 'Am meisten gespielt';

  @override
  String get overviewOpeningBest => 'Beste Bilanz';

  @override
  String get overviewOpeningWorst => 'Schwächste Bilanz';

  @override
  String get overviewAllOpenings => 'Alle Eröffnungen';

  @override
  String overviewOpeningGames(int count, String side) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
    );
    String _temp1 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return '$_temp0 mit $_temp1';
  }

  @override
  String get learnConversationsTitle => 'Gespräche mit dem Coach';

  @override
  String get learnConversationsSubtitle =>
      'Alle Fragen an den Coach, nach Partie und Zug';

  @override
  String conversationsMove(int move, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return 'Zug $move, $_temp0';
  }

  @override
  String conversationsMessages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nachrichten',
      one: '1 Nachricht',
    );
    return '$_temp0';
  }

  @override
  String get conversationsNoAnswer => 'Noch keine Antwort';

  @override
  String get conversationsEmptyTitle => 'Noch keine Gespräche';

  @override
  String get conversationsEmptyMessage =>
      'Frag den Coach in der Partieanalyse zu einem Zug. Jedes Gespräch findest du dann hier.';

  @override
  String get learnCoachTitle => 'Trainingsplan vom Coach';

  @override
  String get learnCoachSubtitle =>
      'Was du als Nächstes üben solltest, aus deinen analysierten Partien';

  @override
  String get coachPlanEmptyTitle => 'Dein Trainingsplan';

  @override
  String get coachPlanEmptyMessage =>
      'Der Coach liest die Zahlen deiner analysierten Partien und schlägt vor, woran du als Nächstes arbeiten solltest.';

  @override
  String get coachPlanNoGames =>
      'Analysiere zuerst ein paar Partien. Der Coach schreibt den Plan aus ihren Fehlern und Eröffnungen.';

  @override
  String get coachPlanWrite => 'Plan schreiben lassen';

  @override
  String get coachPlanRewrite => 'Neuen Plan schreiben lassen';

  @override
  String get coachPlanWriting => 'Der Coach schreibt deinen Plan…';

  @override
  String get coachPlanFocus => 'Woran du arbeiten kannst';

  @override
  String get coachPlanNextStep => 'Diese Woche';

  @override
  String coachPlanWritten(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
    );
    return 'Geschrieben am $date aus $_temp0';
  }

  @override
  String coachPlanNewGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seither $count Partien analysiert',
      one: 'Seither 1 Partie analysiert',
    );
    return '$_temp0';
  }

  @override
  String get coachPlanFailed =>
      'Der Plan konnte nicht geschrieben werden. Versuch es gleich noch einmal.';

  @override
  String get coachPlanLoadFailed => 'Der Plan konnte nicht geladen werden.';

  @override
  String get coachPlanRateLimited =>
      'Du hast heute schon viele Pläne angefordert. Versuch es morgen wieder.';

  @override
  String get coachPlanOpenMistakes => 'Züge ansehen';

  @override
  String get coachPlanOpenOpenings => 'Eröffnungen ansehen';

  @override
  String get trainingTactics => 'Taktikaufgaben';

  @override
  String get trainingCalculation => 'Rechnen';

  @override
  String get trainingBlunderCheck => 'Kontrollblick';

  @override
  String get trainingOpeningStudy => 'Eröffnungen lernen';

  @override
  String get trainingEndgamePractice => 'Endspiele üben';

  @override
  String get trainingSlowGames => 'Längere Partien';

  @override
  String get trainingGameReview => 'Partien durchgehen';

  @override
  String get trainingTimeManagement => 'Zeiteinteilung';

  @override
  String get overviewCoachPlan => 'Plan vom Coach';

  @override
  String get overviewCoachPlanEmpty =>
      'Lass dir vom Coach vorschlagen, was du als Nächstes üben solltest.';

  @override
  String get overviewCoachPlanOpen => 'Zum Plan';

  @override
  String get learnExercisesTitle => 'Übungen aus deinen Partien';

  @override
  String get learnExercisesSubtitle =>
      'Finde den besseren Zug, wo du danebengelegen hast';

  @override
  String exercisesPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return '$_temp0 am Zug. Finde einen besseren Zug als in deiner Partie.';
  }

  @override
  String get exercisesWrong => 'Nicht dieser. Versuch es noch einmal.';

  @override
  String exercisesSolved(String move) {
    return 'Gefunden: $move.';
  }

  @override
  String exercisesRevealed(String move) {
    return 'Der bessere Zug: $move.';
  }

  @override
  String exercisesPlayed(String move) {
    return 'In der Partie hast du $move gespielt.';
  }

  @override
  String get exercisesShowSolution => 'Lösung zeigen';

  @override
  String get exercisesNext => 'Weiter';

  @override
  String get exercisesOpenGame => 'Zur Partie';

  @override
  String get exercisesDoneTitle => 'Für jetzt alles geübt';

  @override
  String get exercisesEmptyTitle => 'Noch keine Übungen';

  @override
  String get exercisesEmptyMessage =>
      'Übungen entstehen aus den Fehlern deiner analysierten Partien.';

  @override
  String exercisesVs(String name) {
    return 'gegen $name';
  }

  @override
  String get coachPlanPractise => 'Üben';

  @override
  String get exercisesChecking => 'Dein Zug wird geprüft…';

  @override
  String exercisesAlsoGood(String move, String best) {
    return 'Auch gut: $move. Die Engine spielt $best.';
  }

  @override
  String exercisesGoodEnough(String move, String best) {
    return 'Geht auch: $move. $best ist etwas stärker.';
  }

  @override
  String get exercisesCheckFailed =>
      'Der Zug konnte nicht geprüft werden. Versuch es noch einmal.';

  @override
  String exercisesSummary(int practised, int total, int due) {
    return '$practised von $total geübt · $due fällig';
  }

  @override
  String get exercisesTagRepeat => 'Wiederholung';

  @override
  String get exercisesTagNew => 'Neu';

  @override
  String get insightsPaceAll => 'Alle';

  @override
  String openingsRates(int wins, int draws, int losses) {
    return '$wins % gewonnen · $draws % remis · $losses % verloren';
  }

  @override
  String exercisesDoneNext(String when) {
    return 'Die nächste Wiederholung ist $when.';
  }

  @override
  String get exercisesDoneLater =>
      'Neue Übungen entstehen aus deinen nächsten analysierten Partien.';

  @override
  String exercisesToday(int count) {
    return 'Heute geübt: $count';
  }

  @override
  String exercisesNextDue(String when) {
    return 'Nächste Wiederholung $when';
  }

  @override
  String exercisesComesBack(String when) {
    return 'Kommt $when wieder.';
  }

  @override
  String exercisesWhenInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Stunden',
      one: 'in einer Stunde',
    );
    return '$_temp0';
  }

  @override
  String exercisesWhenToday(String time) {
    return 'heute um $time';
  }

  @override
  String exercisesWhenTomorrow(String time) {
    return 'morgen um $time';
  }

  @override
  String exercisesWhenOn(String date) {
    return 'am $date';
  }

  @override
  String get exercisesInfoTitle => 'So funktioniert die Wiederholung';

  @override
  String get exercisesInfoText =>
      'Jede Stellung, die du auf Anhieb löst, kommt in wachsenden Abständen wieder: nach 1 Tag, nach 3 Tagen, nach 1 Woche, danach alle 3 Wochen. Brauchst du mehrere Versuche, wird der Abstand nicht grösser. Lässt du dir die Lösung zeigen, kommt sie schon nach einer Stunde wieder. So bleibt das Muster hängen, ohne dass du jeden Tag alles wiederholst.';

  @override
  String get exercisesInfoClose => 'Verstanden';

  @override
  String get exercisesInfoLabel => 'Wie funktioniert die Wiederholung?';

  @override
  String get analysisBoardTitle => 'Analyse';

  @override
  String analysisBoardDepth(int depth) {
    return 'Stockfish · Tiefe $depth';
  }

  @override
  String get analysisBoardThinking => 'Die Engine rechnet…';

  @override
  String get analysisBoardFailed => 'Die Engine konnte nicht starten.';

  @override
  String get analysisBoardGameOver => 'Die Partie ist hier zu Ende.';

  @override
  String get analysisBoardHint =>
      'Zieh frei für beide Seiten. Tipp auf eine Variante, um ihren ersten Zug zu spielen.';

  @override
  String get analysisBoardBack => 'Zug zurück';

  @override
  String get analysisBoardForward => 'Zug vor';

  @override
  String get analysisBoardStart => 'Zur Ausgangsstellung';

  @override
  String get exercisesAnalyse => 'Analysieren';

  @override
  String get reviewAnalyse => 'Stellung analysieren';

  @override
  String rewardsProgress(int progress, int target) {
    return '$progress von $target';
  }

  @override
  String insightsNow(String perGame) {
    return 'Jetzt: $perGame Fehler pro Partie';
  }

  @override
  String insightsNowWindow(int games) {
    return 'in den letzten $games Partien';
  }

  @override
  String insightsNowBetter(String delta, int games) {
    return '$delta weniger als in den $games Partien davor';
  }

  @override
  String insightsNowWorse(String delta, int games) {
    return '$delta mehr als in den $games Partien davor';
  }

  @override
  String insightsNowSame(int games) {
    return 'So viele wie in den $games Partien davor';
  }

  @override
  String insightsPatternRecent(int count, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal',
      one: 'einmal',
      zero: 'keinmal',
    );
    return 'Jetzt: $_temp0 in den letzten $games Partien';
  }

  @override
  String insightsPatternExercises(int practised, int total) {
    return 'Übungen: $practised von $total geübt';
  }

  @override
  String get insightsStatusInTraining => 'Im Training';

  @override
  String get insightsStatusTrained => 'Trainiert';

  @override
  String get insightsStatusRelapse => 'Wieder da';

  @override
  String get insightsFixedSection => 'Behoben';

  @override
  String insightsFixedBeforeAfter(String before, String after, int games) {
    return 'Vorher $before pro Partie, seit dem Training $after ($games Partien)';
  }

  @override
  String get rewardsTitle => 'Stufen';

  @override
  String rewardsButton(int streak, int earned) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Stufen, $streak Tage in Folge',
      one: 'Stufen, 1 Tag in Folge',
    );
    return '$_temp0, $earned Abzeichen';
  }

  @override
  String get rewardsInfoTitle => 'So funktionieren Stufen';

  @override
  String get rewardsInfoClose => 'Verstanden';

  @override
  String get rewardsInfoButton => 'So funktionieren Stufen';

  @override
  String insightsInfoButton(String name) {
    return 'Mehr zu $name';
  }

  @override
  String get insightsInfoClose => 'Verstanden';

  @override
  String get openingTrainerTitle => 'Eröffnungstrainer';

  @override
  String get openingTrainerWhite => 'Mit Weiss';

  @override
  String get openingTrainerBlack => 'Mit Schwarz';

  @override
  String get openingTrainerEmptyTitle => 'Noch keine Linien';

  @override
  String get openingTrainerEmptyMessage =>
      'Deine Linien entstehen aus deinen analysierten Partien und den Zügen, die starke Spieler wählen. Analysiere zuerst ein paar Partien mit dieser Farbe.';

  @override
  String get openingTrainerInfoTitle => 'So funktioniert der Trainer';

  @override
  String get openingTrainerInfoText =>
      'Deine Linien entstehen aus den Eröffnungen, die du spielst, und den Zügen, die starke Spieler darin wählen. Wo du schon einen guten Zug spielst, bleibt er.\n\nLernen: Geh eine Linie mit den Erklärungen des Coachs durch und spiel sie dann einmal aus dem Gedächtnis. Danach kommen ihre Züge in die Wiederholung.\n\nWiederholen: Ein gelernter Zug kommt nach einer Stunde, einem Tag, drei Tagen, einer Woche und drei Wochen wieder. Ein falscher Zug kommt früher wieder.';

  @override
  String get openingTrainerInfoClose => 'Verstanden';

  @override
  String get openingTrainerDoneTitle => 'Für jetzt alles geübt';

  @override
  String get openingTrainerDoneNothing => 'Gerade ist nichts fällig.';

  @override
  String openingTrainerNextDue(String when) {
    return 'Nächste Wiederholung $when';
  }

  @override
  String get openingTrainerRepeatPrompt => 'Dein Zug?';

  @override
  String openingTrainerWrong(String move) {
    return 'Nicht dieser. Der Zug ist $move: spiel ihn.';
  }

  @override
  String openingTrainerAgainLater(String move) {
    return '$move. Kommt am Ende noch einmal.';
  }

  @override
  String openingTrainerRight(String move) {
    return 'Richtig: $move';
  }

  @override
  String get openingTrainerShow => 'Zug zeigen';

  @override
  String get openingTrainerUnnamed => 'Linie';

  @override
  String get openingTrainerTagNew => 'Neu';

  @override
  String get openingTrainerTagOwn => 'Aus deinen Partien';

  @override
  String get openingTrainerLearnTitle => 'Linie lernen';

  @override
  String get openingTrainerReviewTitle => 'Wiederholen';

  @override
  String openingTrainerReviewDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Züge zu wiederholen',
      one: '1 Zug zu wiederholen',
      zero: 'Nichts zu wiederholen',
    );
    return '$_temp0';
  }

  @override
  String openingTrainerReviewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Züge',
      one: 'Noch 1 Zug',
    );
    return '$_temp0';
  }

  @override
  String openingTrainerReviewDone(int recalled, int total) {
    return '$recalled von $total aus dem Gedächtnis';
  }

  @override
  String openingTrainerLineMoves(int learned, int total) {
    return '$learned von $total Zügen gelernt';
  }

  @override
  String get openingTrainerLineLearned => 'Gelernt';

  @override
  String get openingTrainerStudyStart =>
      'Geh die Linie Zug für Zug durch. Der Coach erklärt jeden Zug.';

  @override
  String openingTrainerStudyYours(String move) {
    return 'Du spielst $move';
  }

  @override
  String openingTrainerStudyReplyWhite(String move) {
    return 'Weiss spielt $move';
  }

  @override
  String openingTrainerStudyReplyBlack(String move) {
    return 'Schwarz spielt $move';
  }

  @override
  String get openingTrainerPrevious => 'Vorheriger Zug';

  @override
  String get openingTrainerNextMove => 'Nächster Zug';

  @override
  String get openingTrainerStartCheck => 'Jetzt aus dem Gedächtnis spielen';

  @override
  String get openingTrainerCheckTag => 'Aus dem Gedächtnis';

  @override
  String get openingTrainerLineDoneTitle => 'Linie gelernt';

  @override
  String openingTrainerLineDoneText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Fehler. Die Züge kommen jetzt in die Wiederholung, der erste in einer Stunde.',
      one: '1 Fehler. Die Züge kommen jetzt in die Wiederholung, der erste in einer Stunde.',
      zero: 'Ohne Fehler. Die Züge kommen jetzt in die Wiederholung, der erste in einer Stunde.',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerLineAgain => 'Noch einmal';

  @override
  String get openingTrainerLineNext => 'Nächste Linie';

  @override
  String openingTrainerFamilyLines(int learned, int total) {
    return '$learned von $total Linien gelernt';
  }

  @override
  String openingTrainerNothingDue(String when) {
    return 'Nichts zu wiederholen · nächste $when';
  }

  @override
  String get openingTrainerLineGames => 'Deine Partien';

  @override
  String openingTrainerLinePlayed(int count, int kept, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
    );
    return '$_temp0 · zuletzt $kept von $total richtig';
  }

  @override
  String get openingTrainerLineNeverPlayed => 'Noch nicht in deinen Partien';

  @override
  String get openingTrainerRecordCurrent => 'Aktuell';

  @override
  String get openingTrainerRecordBest => 'Bester';

  @override
  String get openingTrainerRecordWorst => 'Schlechtester';

  @override
  String openingTrainerRecordKept(int kept, int total) {
    return '$kept von $total';
  }

  @override
  String get openingTrainerRecordMovesRight => 'Züge richtig';

  @override
  String get openingTrainerRecordNoMistake => 'kein Fehler';

  @override
  String get openingTrainerRecordChart =>
      'Richtige Züge pro Partie, von alt nach neu';

  @override
  String get openingTrainerRecordTrainingStart => 'Training begonnen';

  @override
  String get openingTrainerRecordEmptyMessage =>
      'Diese Linie kommt aus der Theorie: Starke Spieler kommen hier hin. Sobald eine deiner analysierten Partien ihr folgt, steht sie hier.';

  @override
  String openingTrainerGameMistake(int number, String played, String right) {
    return 'Zug $number: $played gespielt, richtig ist $right';
  }

  @override
  String openingTrainerGameOpponentLeft(int number) {
    return 'Dein Gegner wich bei Zug $number ab';
  }

  @override
  String get openingTrainerGameWhole => 'Ganze Linie gespielt';

  @override
  String openingTrainerGameEnded(int number) {
    return 'Partie endete bei Zug $number';
  }

  @override
  String get openingTrainerOutcomeWin => 'Gewonnen';

  @override
  String get openingTrainerOutcomeLoss => 'Verloren';

  @override
  String get openingTrainerOutcomeDraw => 'Remis';

  @override
  String get openingTrainerOutcomeOngoing => 'Offen';

  @override
  String get openingTrainerGameOpponent => 'Gegner';

  @override
  String openingTrainerInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count Stunden',
      one: 'in 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerTomorrow => 'morgen';

  @override
  String openingTrainerOn(String date) {
    return 'am $date';
  }

  @override
  String get learnOpeningTrainerTitle => 'Eröffnungstrainer';

  @override
  String get learnOpeningTrainerSubtitle =>
      'Lerne deine Linien Zug für Zug, mit Wiederholung';

  @override
  String get openingTrainerEffectBefore => 'Vor dem Training';

  @override
  String get openingTrainerEffectSince => 'Seit dem Training';

  @override
  String openingTrainerEffectRate(int percent) {
    return '$percent % Fehler';
  }

  @override
  String openingTrainerEffectGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
      zero: 'Keine Partie',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerEffectNotStarted => 'Noch nicht begonnen';

  @override
  String openingTrainerEffectTrained(int learned, int total) {
    return 'Training: $learned von $total Zügen gelernt';
  }

  @override
  String get openingTrainerEffectHint =>
      'Fehler: eine Partie, in der du selbst von der Linie abgewichen bist.';

  @override
  String get gameDetailAccuracy => 'Genauigkeit';

  @override
  String get gameDetailOpening => 'Eröffnung';

  @override
  String get gameDetailOpeningLater =>
      'Die Eröffnung steht hier nach der Analyse.';

  @override
  String gameDetailBookMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Züge Theorie',
      one: '1 Zug Theorie',
      zero: 'Sofort aus der Theorie',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailLeftBookYou => 'Du bist zuerst abgewichen';

  @override
  String get gameDetailLeftBookOpponent => 'Dein Gegner ist zuerst abgewichen';

  @override
  String get gameDetailStayedInBook => 'Bis zum Ende in der Theorie';

  @override
  String gameDetailMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
      zero: 'Keine Fehler',
    );
    return '$_temp0';
  }

  @override
  String gameDetailBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Patzer',
      one: '1 Patzer',
    );
    return '$_temp0';
  }

  @override
  String get openingPuzzlesTitle => 'Eröffnungstaktik';

  @override
  String get openingPuzzlesEntry => 'Taktik aus dieser Eröffnung';

  @override
  String get openingPuzzlesEntrySubtitle =>
      'Aufgaben aus echten Partien deiner Varianten';

  @override
  String openingPuzzlesPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return '$_temp0 am Zug. Finde den besten Zug.';
  }

  @override
  String get openingPuzzlesKeepGoing => 'Gut. Weiter so.';

  @override
  String get openingPuzzlesWrong => 'Nicht dieser. Versuch es noch einmal.';

  @override
  String get openingPuzzlesSolved => 'Gelöst.';

  @override
  String openingPuzzlesSolution(String moves) {
    return 'Lösung: $moves';
  }

  @override
  String get openingPuzzlesShowSolution => 'Lösung zeigen';

  @override
  String get openingPuzzlesNext => 'Weiter';

  @override
  String openingPuzzlesFrom(String opening) {
    return 'Aus $opening';
  }

  @override
  String get openingPuzzlesAgain => 'Nochmal';

  @override
  String openingPuzzlesSolvedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gelöst',
      one: '1 gelöst',
    );
    return '$_temp0';
  }

  @override
  String get openingPuzzlesEmptyTitle =>
      'Noch keine Aufgaben zu dieser Eröffnung';

  @override
  String get openingPuzzlesEmptyMessage =>
      'Die Sammlung hat keine Taktik aus Partien dieser Varianten.';

  @override
  String get openingPuzzlesDoneTitle => 'Alle Aufgaben gelöst';

  @override
  String get openingPuzzlesDoneMessage =>
      'Du hast alle Aufgaben dieser Eröffnung gelöst.';

  @override
  String openingsRecentGames(int count, int recent) {
    return '$count Partien · letzte $recent';
  }

  @override
  String overviewGamesLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien geladen',
      one: '1 Partie geladen',
    );
    return '$_temp0';
  }

  @override
  String get openingCoachEmpty =>
      'Frag zu diesem Zug: warum er gespielt wird, warum nicht ein anderer Zug, was der Plan ist. Der Coach prüft jeden Zug, den du nennst, mit der Engine.';

  @override
  String get openingCoachWhy => 'Warum dieser Zug?';

  @override
  String get openingsTrain => 'Trainieren';

  @override
  String get openingsNotTrained =>
      'Für diese Eröffnung gibt es noch keine Linien zum Trainieren.';

  @override
  String get openingsTactics => 'Taktik';

  @override
  String get openingTrainerFamilyGames => 'Deine Partien';

  @override
  String get overviewTrainingTitle => 'Heutiges Training';

  @override
  String overviewTrainingStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage in Folge',
      one: '1 Tag in Folge',
      zero: 'Noch keine Serie',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingExercises => 'Übungen';

  @override
  String overviewTrainingDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zu wiederholen',
      one: '1 zu wiederholen',
    );
    return '$_temp0';
  }

  @override
  String overviewTrainingNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue',
      one: '1 neue',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingNothingDue => 'Nichts fällig';

  @override
  String overviewTrainingLearned(int learned, int total) {
    return '$learned von $total gelernt';
  }

  @override
  String overviewTrainingMovesDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Züge zu wiederholen',
      one: '1 Zug zu wiederholen',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingStart => 'Training starten';

  @override
  String get overviewTrainingStartExercises => 'Eigene Fehler';

  @override
  String get overviewTrainingStartOpenings => 'Eröffnungen';

  @override
  String get overviewTrainingStartTactics => 'Taktik';

  @override
  String get overviewTrainingStartBot => 'Bot-Partie';

  @override
  String get overviewTrainingBotStatus => 'Spielt wie ein Mensch';

  @override
  String overviewTrainingTactics(int rating, int best) {
    return '$rating · Rekord $best';
  }

  @override
  String get overviewTrainingAllDone =>
      'Für heute alles erledigt. Morgen geht es weiter.';

  @override
  String get newGamePlayBot => 'Gegen einen Bot spielen';

  @override
  String get newGamePlayBotHint =>
      'Bots spielen wie ein Mensch der gewählten Wertung, direkt auf deinem Gerät, auch offline.';

  @override
  String get botsTitle => 'Bots';

  @override
  String get botsEmpty =>
      'Noch keine Bots. Erstelle einen mit der Stärke und Eröffnung, die du üben willst.';

  @override
  String get botsCreate => 'Neuer Bot';

  @override
  String get botsLoadFailed => 'Deine Bots konnten nicht geladen werden.';

  @override
  String get botsEdit => 'Bearbeiten';

  @override
  String botRating(int elo) {
    return 'Wertung $elo';
  }

  @override
  String get botSideWhite => 'Du spielst Weiss';

  @override
  String get botSideBlack => 'Du spielst Schwarz';

  @override
  String get botSideRandom => 'Zufällige Farbe';

  @override
  String get botAnyOpening => 'Keine feste Eröffnung';

  @override
  String get botEditorNew => 'Neuer Bot';

  @override
  String get botEditorEdit => 'Bot bearbeiten';

  @override
  String get botName => 'Name';

  @override
  String get botStrength => 'Stärke';

  @override
  String get botSide => 'Deine Farbe';

  @override
  String get botWhite => 'Weiss';

  @override
  String get botBlack => 'Schwarz';

  @override
  String get botRandom => 'Zufall';

  @override
  String get botOpening => 'Eröffnung';

  @override
  String get botOpeningNone =>
      'Keine: der Bot spielt von Anfang an eigene Züge';

  @override
  String get botLines => 'Varianten';

  @override
  String botLinesAll(String opening) {
    return 'Jede Variante von $opening';
  }

  @override
  String get botLineOnly => 'Nur diese Variante';

  @override
  String get botLinesHint =>
      'Mit einer Variante spielt der Bot immer diese. Mit einer ganzen Eröffnung wählt er jede Partie eine andere.';

  @override
  String get botOpeningSearch => 'Eröffnungen suchen';

  @override
  String get botYourOpenings => 'Deine Eröffnungen';

  @override
  String get botAllOpenings => 'Alle Eröffnungen';

  @override
  String get botSave => 'Speichern';

  @override
  String get botDelete => 'Bot löschen';

  @override
  String botDeleteConfirm(String name) {
    return '$name löschen?';
  }

  @override
  String get botCancel => 'Abbrechen';

  @override
  String get botSaveFailed => 'Der Bot konnte nicht gespeichert werden.';

  @override
  String get botPlay => 'Spielen';

  @override
  String botThinking(String name) {
    return '$name überlegt…';
  }

  @override
  String get botYourMove => 'Du bist am Zug';

  @override
  String get botResign => 'Aufgeben';

  @override
  String get botResignConfirm => 'Diese Partie aufgeben?';

  @override
  String get botWon => 'Du hast gewonnen';

  @override
  String get botLost => 'Du hast verloren';

  @override
  String get botDraw => 'Remis';

  @override
  String get botEndCheckmate => 'Schachmatt';

  @override
  String get botEndStalemate => 'Patt';

  @override
  String get botEndInsufficient => 'Zu wenig Material zum Mattsetzen';

  @override
  String get botEndRepetition => 'Dreifache Stellungswiederholung';

  @override
  String get botEndFiftyMoves => 'Fünfzig Züge ohne Schlagen oder Bauernzug';

  @override
  String get botEndResigned => 'Aufgegeben';

  @override
  String get botAnalyse => 'Speichern und analysieren';

  @override
  String get botSaveOnly => 'Nur speichern';

  @override
  String get botPlayAgain => 'Nochmal spielen';

  @override
  String get botEngineFailed =>
      'Der Bot konnte nicht ziehen. Bitte versuche es später noch einmal.';

  @override
  String get botLeaveConfirm => 'Partie verlassen?';

  @override
  String get botLeave => 'Verlassen';

  @override
  String get botEventName => 'Bot-Partie';

  @override
  String get openingsPlayBot => 'Gegen Bot spielen';

  @override
  String get botYou => 'Du';

  @override
  String get botViewingEarlier => 'Du siehst einen früheren Zug';

  @override
  String get libraryBotGame => 'Bot';

  @override
  String get libraryFilterBots => 'Bot-Partien';

  @override
  String get openingsWins => 'Siege';

  @override
  String get openingsDraws => 'Remis';

  @override
  String get openingsLosses => 'Niederlagen';

  @override
  String openingsGoalGames(int goal) {
    return 'Ziel: $goal Partien';
  }

  @override
  String openingsGoalProgress(int games, int goal) {
    return '$games von $goal';
  }

  @override
  String openingsGoalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Partien bis zum Ziel',
      one: 'Noch 1 Partie bis zum Ziel',
    );
    return '$_temp0';
  }

  @override
  String openingsPositionLabel(String name) {
    return 'Stellung: $name';
  }

  @override
  String get openingsGamesAndDetails => 'Partien und Details';

  @override
  String get openingsAccuracyLabel => 'Genauigkeit';

  @override
  String get learnEndgamesTitle => 'Endspiele';

  @override
  String get learnEndgamesSubtitle =>
      'Wie du deine Endspiele spielst: Turmendspiele, Bauernendspiele und mehr';

  @override
  String get endgameTopicEndgame => 'Alle Endspiele';

  @override
  String get endgameTopicEndgameTip =>
      'Alle Endspiele deiner Partien zusammen: Hast du gehalten, was du hattest?';

  @override
  String get endgameTopicQueenMate => 'Damenmatt';

  @override
  String get endgameTopicQueenMateTip =>
      'Den König mit der Dame an den Rand drängen, ohne patt zu setzen.';

  @override
  String get endgameTopicRookMate => 'Turmmatt';

  @override
  String get endgameTopicRookMateTip =>
      'König und Turm drängen den König Reihe für Reihe an den Rand.';

  @override
  String get endgameTopicSquareRule => 'Quadratregel';

  @override
  String get endgameTopicSquareRuleTip =>
      'Erreicht der König das Quadrat des Freibauern, holt er ihn ein.';

  @override
  String get endgameTopicKingPawn => 'König und Bauer gegen König';

  @override
  String get endgameTopicKingPawnTip =>
      'Opposition und Schlüsselfelder entscheiden über Gewinn oder Remis.';

  @override
  String get endgameTopicStalemateTrap => 'Pattfalle';

  @override
  String get endgameTopicStalemateTrapTip =>
      'Vor jedem Zug prüfen: Hat der Gegner noch einen Zug?';

  @override
  String get endgameTopicQueenVsPawn => 'Dame gegen Bauer';

  @override
  String get endgameTopicQueenVsPawnTip =>
      'Die Dame gewinnt gegen Mittel- und Springerbauern, gegen Läufer- und Randbauern oft nur remis.';

  @override
  String get endgameTopicPawnEndgame => 'Bauernendspiele';

  @override
  String get endgameTopicPawnEndgameTip =>
      'Tempi zählen: entfernter Freibauer, Durchbruch, Dreiecksmanöver.';

  @override
  String get endgameTopicKnightVsPawn => 'Springer gegen Bauer';

  @override
  String get endgameTopicKnightVsPawnTip =>
      'Der Springer hält den Bauern auf, am schwersten gegen den Randbauern.';

  @override
  String get endgameTopicRookVsPawn => 'Turm gegen Bauer';

  @override
  String get endgameTopicRookVsPawnTip =>
      'Züge zählen und den gegnerischen König abschneiden.';

  @override
  String get endgameTopicWrongRookPawn => 'Falscher Randbauer';

  @override
  String get endgameTopicWrongRookPawnTip =>
      'Kontrolliert der Läufer das Umwandlungsfeld nicht, ist es remis.';

  @override
  String get endgameTopicLucena => 'Lucena-Stellung';

  @override
  String get endgameTopicLucenaTip =>
      'Brückenbau: Der Turm schirmt den König vor den Schachs ab.';

  @override
  String get endgameTopicPhilidor => 'Philidor-Stellung';

  @override
  String get endgameTopicPhilidorTip =>
      'Der Turm hält die dritte Reihe, dann Schachs von hinten.';

  @override
  String get endgameTopicRookEndgame => 'Turmendspiele';

  @override
  String get endgameTopicRookEndgameTip =>
      'Den Turm aktiv halten, Türme gehören hinter die Freibauern.';

  @override
  String get endgameTopicOppositeBishops => 'Ungleichfarbige Läufer';

  @override
  String get endgameTopicOppositeBishopsTip =>
      'Oft remis: Der Verteidiger baut eine Festung.';

  @override
  String get endgameTopicQueenEndgame => 'Damenendspiele';

  @override
  String get endgameTopicQueenEndgameTip =>
      'Dauerschach droht immer: Den eigenen König schützen.';

  @override
  String endgamesSummary(int endgames, int games) {
    return 'Endspiele in $endgames von $games analysierten Partien';
  }

  @override
  String endgamesReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mal erreicht',
      one: '1 Mal erreicht',
    );
    return '$_temp0';
  }

  @override
  String get endgamesKeptLabel => 'Gehalten';

  @override
  String endgamesConverted(int done, int total) {
    return 'Gewinnstellungen verwertet: $done von $total';
  }

  @override
  String endgamesHeld(int done, int total) {
    return 'Ausgeglichene Stellungen gehalten: $done von $total';
  }

  @override
  String endgamesSaved(int done, int total) {
    return 'Verluststellungen gerettet: $done von $total';
  }

  @override
  String endgamesErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fehler in $count Partien',
      one: 'Fehler in 1 Partie',
    );
    return '$_temp0';
  }

  @override
  String endgamesPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Partien werden noch ausgewertet. Zum Aktualisieren nach unten ziehen.',
      one: '1 Partie wird noch ausgewertet. Zum Aktualisieren nach unten ziehen.',
    );
    return '$_temp0';
  }

  @override
  String get endgamesEmptyTitle => 'Noch keine Endspiele';

  @override
  String get endgamesEmptyMessage =>
      'Sobald eine analysierte Partie ein Endspiel erreicht, siehst du hier, wie du es gespielt hast.';

  @override
  String get endgamesValueWin => 'Gewinn';

  @override
  String get endgamesValueDraw => 'Remis';

  @override
  String get endgamesValueLoss => 'Verlust';

  @override
  String endgamesChange(String entry, String exit) {
    return '$entry → $exit';
  }

  @override
  String get endgamesShowGames => 'Deine Partien';

  @override
  String get coachPlanOpenEndgames => 'Endspiele ansehen';

  @override
  String get endgamesExact => 'exakt geprüft';

  @override
  String get endgameTrainerTitle => 'Endspieltrainer';

  @override
  String get endgameTrainerEntry => 'Endspiele trainieren';

  @override
  String get endgameTrainerEntrySubtitle =>
      'Lehrbuchstellungen gegen einen perfekten Gegner, dazu Taktik';

  @override
  String endgameTrainerDue(int count) {
    return '$count fällig';
  }

  @override
  String endgameTrainerPositions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stellungen',
      one: '1 Stellung',
    );
    return '$_temp0';
  }

  @override
  String get endgameTrainerTactics => 'Taktik';

  @override
  String get endgameTrainerIdea => 'Die Idee';

  @override
  String get endgameTrainerPlayOut => 'Ausspielen';

  @override
  String get endgameTrainerPuzzles => 'Taktikaufgaben';

  @override
  String get endgameGoalMate => 'Setze matt';

  @override
  String get endgameGoalWin =>
      'Gewinne: verwandle den Bauern oder erreiche ein einfaches Matt';

  @override
  String endgameGoalDraw(int moves) {
    return 'Halte das Remis $moves Züge lang';
  }

  @override
  String get endgameDrillNew => 'Neu';

  @override
  String get endgameDrillDueNow => 'Fällig';

  @override
  String endgameDrillAgain(String when) {
    return 'Wieder $when';
  }

  @override
  String endgameDrillPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return 'Du spielst $_temp0. Du bist am Zug.';
  }

  @override
  String endgameDrillMovesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Züge halten',
      one: 'Noch 1 Zug halten',
    );
    return '$_temp0';
  }

  @override
  String get endgameDrillThrownWin => 'Damit ist der Gewinn weg.';

  @override
  String get endgameDrillThrownDraw => 'Damit verlierst du.';

  @override
  String endgameDrillBetter(String moves) {
    return 'Besser: $moves';
  }

  @override
  String get endgameDrillTryAgain => 'Erneut versuchen';

  @override
  String get endgameDrillRestart => 'Von vorn';

  @override
  String get endgameDrillCheckmate => 'Schachmatt!';

  @override
  String get endgameDrillConverted =>
      'Gewonnen: der Rest ist ein einfaches Matt.';

  @override
  String get endgameDrillHeld => 'Remis gehalten.';

  @override
  String get endgameDrillDraw => 'Remis.';

  @override
  String get endgameDrillNext => 'Nächste Stellung';

  @override
  String get endgameDrillError =>
      'Der Zug konnte nicht geprüft werden. Versuch es nochmal.';

  @override
  String get endgamePuzzlesEmpty =>
      'Zu diesem Thema gibt es noch keine Aufgaben.';

  @override
  String get endgameLessonStepsTitle => 'So geht es';

  @override
  String get endgameLessonMistakeTitle => 'Typischer Fehler';

  @override
  String get endgameLessonExampleTitle => 'Beispiel';

  @override
  String get endgameLessonQueenMateSteps =>
      'Sperre den König mit der Dame allein ein: stell sie einen Springerzug vom König entfernt hin und folge jedem Königszug, so wird der Käfig kleiner.\nSteht der König am Rand, halte an und hol deinen König heran.\nSetze am Rand matt, die Dame gedeckt von deinem König oder mit den Königen in Opposition.';

  @override
  String get endgameLessonQueenMateMistake =>
      'Patt. Hat der König nur noch ein oder zwei Felder, prüfe vor jedem Damenzug, ob er noch einen Zug hat.';

  @override
  String get endgameLessonQueenMateExample => 'Dc8 ist matt. Dc7 wäre patt.';

  @override
  String get endgameLessonRookMateSteps =>
      'Schneide den König mit dem Turm auf einer Reihe oder Linie ab.\nBring deinen König heran, bis die Könige sich gegenüberstehen, ein Feld dazwischen.\nStehen sie sich gegenüber, gib Schach von der Seite: der König muss zurück.\nWeicht der König stattdessen seitlich aus, mach mit dem Turm einen Wartezug auf seiner Linie.\nWiederhole das, bis der König am Rand steht; das Schach dort ist matt.';

  @override
  String get endgameLessonRookMateMistake =>
      'Schach geben, wenn die Könige sich nicht gegenüberstehen, oder den Turm ungedeckt neben den gegnerischen König stellen.';

  @override
  String get endgameLessonRookMateExample =>
      'Die Könige stehen sich gegenüber: Ta8 ist matt.';

  @override
  String get endgameLessonSquareRuleSteps =>
      'Zieh ein Quadrat vom Freibauern bis zu seiner Umwandlungsreihe: jede Seite ist so lang wie sein Weg zum Umwandlungsfeld.\nKann der verteidigende König ins Quadrat treten, holt er den Bauern ein.\nKann er es nicht, wird der Bauer Dame, ausser der eigene König steht ihm im Weg.\nEin Bauer auf seiner Ausgangsreihe darf zwei Felder ziehen: zähl sein Quadrat ab der nächsten Reihe.';

  @override
  String get endgameLessonSquareRuleMistake =>
      'Zuerst etwas anderes ziehen. Ein Tempo entscheidet das Rennen.';

  @override
  String get endgameLessonSquareRuleExample =>
      'Schwarz am Zug: nur Ke5 hält remis, der König tritt ins Quadrat des b-Bauern.';

  @override
  String get endgameLessonKingPawnSteps =>
      'Stell deinen König vor den Bauern, nicht dahinter.\nZiel sind die Schlüsselfelder: zwei Reihen vor dem Bauern; ab der fünften Reihe auch eine Reihe davor.\nStehen sich die Könige gegenüber, hat die Opposition, wer nicht ziehen muss.\nAls Verteidiger: bleib vor dem Bauern und weiche gerade zurück, damit du die Opposition wieder nehmen kannst.\nEin Randbauer ist remis, sobald der verteidigende König die Ecke erreicht.';

  @override
  String get endgameLessonKingPawnMistake =>
      'Den Bauern zu früh ziehen. Steht dein König vorn, kann der Bauer warten.';

  @override
  String get endgameLessonKingPawnExample =>
      'Nur Kd5 gewinnt: der König geht vor den Bauern, auf ein Schlüsselfeld.';

  @override
  String get endgameLessonQueenVsPawnSteps =>
      'Gib Schach oder greif den Bauern an, damit der König sich vor ihn stellen muss.\nJedes Mal, wenn er das tut, kommt dein König einen Zug näher.\nWiederhole das, bis dein König hilft, den Bauern zu gewinnen oder mattzusetzen.\nGegen einen Zentrums- oder Springerbauern gewinnt das immer.\nGegen einen Turm- oder Läuferbauern rettet sich der Verteidiger mit Patt in der Ecke: meist remis, ausser dein König steht schon nah.';

  @override
  String get endgameLessonQueenVsPawnMistake =>
      'Wahllos Schach geben. Jedes Schach soll den König auf das Umwandlungsfeld des Bauern treiben.';

  @override
  String get endgameLessonQueenVsPawnExample =>
      'Ein Zentrumsbauer verliert: Weiss beginnt mit Schach, Dg2+, Dh2+ oder Dg4+.';

  @override
  String get endgameLessonPawnEndgameSteps =>
      'Zähle, bevor du ins Bauernendspiel abtauschst: es gibt kein Zurück.\nBring zuerst deinen König ins Zentrum; im Bauernendspiel ist er deine stärkste Figur.\nEin entfernter Freibauer gewinnt: er lenkt den gegnerischen König ab, und dein König holt die Bauern auf der anderen Seite.\nStehen sich Bauern gegenüber, kann ein Durchbruch einen Freibauern schaffen. Zähle, ob er zuerst Dame wird.\nMit drei Königszügen im Dreieck gibst du das Zugrecht an den Gegner ab.';

  @override
  String get endgameLessonPawnEndgameMistake =>
      'Die letzten Figuren in ein verlorenes Bauernendspiel tauschen, oder Bauern ziehen, bevor der König steht.';

  @override
  String get endgameLessonPawnEndgameExample =>
      'Der Durchbruch: nur b6 gewinnt. Was Schwarz auch schlägt, ein weisser Bauer wird Dame.';

  @override
  String get endgameLessonKnightVsPawnSteps =>
      'Der Springer hält einen Bauern am besten von vorn auf, auf dem Umwandlungsfeld oder dem Feld davor.\nZähle die Springerzüge bis zum Weg des Bauern: kommt der Springer rechtzeitig hin, hält er.\nEin Randbauer ist der schwere Fall: am Rand hat der Springer wenige Felder.\nSteht dein König nah, gewinnt der Springer den Bauern meist.';

  @override
  String get endgameLessonKnightVsPawnMistake =>
      'Dem Bauern von hinten nachlaufen. Geh auf seinen Weg, vor ihn.';

  @override
  String get endgameLessonKnightVsPawnExample =>
      'Nur Sd6 hält: von dort erreicht der Springer rechtzeitig den Weg des Bauern.';

  @override
  String get endgameLessonRookVsPawnSteps =>
      'Zähle: wie viele Züge braucht der Bauer, und wie viele braucht dein König bis zu ihm?\nSchneide den gegnerischen König mit dem Turm vom Bauern ab.\nAm stärksten steht der Turm hinter dem Bauern.\nKommt dein König rechtzeitig, gewinnt der Turm; sonst ist es oft remis, manchmal gewinnt sogar der Bauer.';

  @override
  String get endgameLessonRookVsPawnMistake =>
      'Den König von vorn schachen: er läuft neben seinem Bauern nach vorn.';

  @override
  String get endgameLessonRookVsPawnExample =>
      'Nur Tf7 gewinnt: der Turm geht hinter den Bauern.';

  @override
  String get endgameLessonWrongRookPawnSteps =>
      'Ein Randbauer mit einem Läufer, der das Umwandlungsfeld nicht beherrscht: erreicht der verteidigende König die Ecke, ist es remis.\nAls Verteidiger: lauf in die Ecke; dort kann der König nicht vertrieben werden.\nAls Angreifer: halte den König mit deinem König aus der Ecke; der Läufer allein schafft das nicht.';

  @override
  String get endgameLessonWrongRookPawnMistake =>
      'Als Verteidiger: den Bauern jagen statt in die Ecke zu gehen.';

  @override
  String get endgameLessonWrongRookPawnExample =>
      'Schwarz am Zug: nur Kf7 hält remis. Der König will nach h8, ein Feld, das der Läufer nicht beherrscht.';

  @override
  String get endgameLessonLucenaSteps =>
      'Die Stellung: dein König auf dem Umwandlungsfeld, der Bauer auf der siebten Reihe, der gegnerische König von deinem Turm abgeschnitten, der gegnerische Turm gibt Schach von der Seite.\nStell deinen Turm auf die vierte Reihe.\nBring den König hinaus, in Richtung deines Turms.\nKommen die Schachs, blockt sie der Turm: das ist die Brücke.';

  @override
  String get endgameLessonLucenaMistake =>
      'Den König hinausführen, bevor der Turm bereitsteht: die Schachs hören nie auf.';

  @override
  String get endgameLessonLucenaExample =>
      'Td4 bereitet die Brücke vor: der König läuft hinaus, und der Turm blockt die Schachs auf b4.';

  @override
  String get endgameLessonPhilidorSteps =>
      'Turm gegen Turm und Bauer verteidigen: halte deinen König auf dem Umwandlungsfeld oder vor dem Bauern.\nDein Turm hält deine dritte Reihe, damit der gegnerische König nicht vorrücken kann.\nZieht der Bauer auf diese Reihe, verliert der König seinen Schutz: jetzt gib Schach von hinten, von deiner Grundreihe.';

  @override
  String get endgameLessonPhilidorMistake =>
      'Die dritte Reihe zu früh verlassen, oder passiv auf der Grundreihe warten: der gegnerische König rückt vor, und es wird ein verlorener Lucena.';

  @override
  String get endgameLessonPhilidorExample =>
      'Schwarz hält: der Turm bleibt auf der sechsten Reihe. Zieht der Bauer nach e6, gibt der Turm Schach von hinten.';

  @override
  String get endgameLessonRookEndgameSteps =>
      'Ein aktiver Turm ist einen Bauern wert: greif Bauern an, schneide den König ab, gib Schach aus der Ferne.\nTürme gehören hinter Freibauern, hinter die eigenen und die des Gegners.\nSchneide den gegnerischen König von deinem Freibauern ab.\nIn der Verteidigung halte den Turm aktiv, statt ihn an einen Bauern zu binden.\nViele Turmendspiele mit einem Mehrbauern sind remis: zähle, bevor du abtauschst.';

  @override
  String get endgameLessonRookEndgameMistake =>
      'Ein passiver Turm, vor dem Bauern oder an die Verteidigung gebunden.';

  @override
  String get endgameLessonRookEndgameExample =>
      'Nur Th4 gewinnt: der Turm geht hinter den Freibauern.';

  @override
  String get endgameLessonOppositeBishopsSteps =>
      'Mit ungleichfarbigen Läufern ist selbst ein Plus von zwei Bauern oft remis.\nAls Verteidiger: blockiere die Freibauern auf Feldern in der Farbe deines Läufers; der andere Läufer greift sie nie an.\nAls Angreifer: du brauchst weit getrennte Freibauern, damit König und Läufer nicht beide aufhalten.\nMit weiteren Figuren auf dem Brett ist der Angreifer stärker: sein Läufer trifft Felder, die der andere nicht decken kann.';

  @override
  String get endgameLessonOppositeBishopsMistake =>
      'Als Verteidiger: die eigenen Bauern auf Felder stellen, die der gegnerische Läufer angreift.';

  @override
  String get endgameLessonOppositeBishopsExample =>
      'Schwarz am Zug: nur Ke8 hält. Der König geht vor den Bauern, um ihn zu blockieren.';

  @override
  String get endgameLessonQueenEndgameSteps =>
      'Suche zuerst nach Schachs: Dauerschach rettet viele verlorene Damenendspiele.\nSchütze deinen König vor Schachs, bevor du den Bauern vorziehst.\nEin weit vorgerückter Freibauer zählt mehr als Material.\nZentralisiere die Dame; vom Zentrum erreicht sie beide Flügel.';

  @override
  String get endgameLessonQueenEndgameMistake =>
      'Ein König ohne Deckung: der Gegner gibt ewig Schach oder gewinnt mit einer Gabel Material.';

  @override
  String get endgameLessonQueenEndgameExample =>
      'Schwarz am Zug: nur Dg5+ hält. Schwarz gibt Schach und hört nicht damit auf.';

  @override
  String get endgameLessonEndgameSteps =>
      'Aktiviere deinen König: im Endspiel ist er eine starke Figur.\nSchaffe einen Freibauern und schiebe ihn.\nIm Vorteil Figuren tauschen, im Nachteil Bauern.\nZwei Schwächen: eine Schwäche lässt sich verteidigen, zwei meist nicht.\nEs ist Zeit: denke in Plänen und zähle Züge.';

  @override
  String get endgameLessonEndgameMistake =>
      'Hast. Die meisten Endspiele gehen durch einen schnellen Zug verloren, nicht durch fehlendes Wissen.';

  @override
  String get rewardsInfoMessage =>
      'Jeder Bereich steigt durch deine eigene Arbeit: Trainingsschritte, gelernte Karten, durchgesehene Partien, Fehler, die in deinen Partien nachweislich behoben sind. Jede Stufe kostet etwas mehr als die vorige, bis 99. Disziplin zählt die Tage, an denen du in den letzten 99 Tagen trainiert hast, und sinkt, wenn du pausierst. Alle zehn Stufen ändert sich das Emblem.';

  @override
  String get rewardsBalanceTitle => 'Balance';

  @override
  String get rewardsShareButton => 'Profil teilen';

  @override
  String get rewardsShareFailed =>
      'Teilen hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get rewardsShareSend => 'Teilen';

  @override
  String rewardsShareText(String url) {
    return 'Schau dir meine Schach-Stats an! Trainier mit mir bei Bogner Chess: $url';
  }

  @override
  String get rewardsShareCardTitle => 'Meine Schach-Stats';

  @override
  String get rewardsShareCardCta => 'Trainier mit mir. Hol dir die App:';

  @override
  String get rewardsLanesTitle => 'Bereiche';

  @override
  String get rewardsEarnedTitle => 'Meilensteine';

  @override
  String get rewardsOpenTitle => 'In Arbeit';

  @override
  String get rewardsNoneEarned =>
      'Dein erster Meilenstein kommt mit deinem Training.';

  @override
  String get rewardsNew => 'Neu';

  @override
  String rewardsLaneA11y(String lane, int level) {
    return '$lane, Stufe $level';
  }

  @override
  String rewardsLevel(int level) {
    return 'Stufe $level';
  }

  @override
  String rewardsLevelPoints(int points, int next) {
    return '$points von $next Punkten';
  }

  @override
  String rewardsTopLevel(int points) {
    return 'Höchste Stufe · $points Punkte';
  }

  @override
  String rewardsDisciplineDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days der letzten 99 Tage',
      one: '1 der letzten 99 Tage',
    );
    return '$_temp0';
  }

  @override
  String get rewardsStripAll => 'Alle Stufen';

  @override
  String get rewardsMeasuresTitle => 'Was es zeigt';

  @override
  String get rewardsHowTitle => 'So steigst du auf';

  @override
  String get rewardsLaneStrengthMeaning =>
      'Wie selten du Material verlierst oder eine Taktik zulässt: eingestellte Figuren, übersehene Drohungen, verpasste Taktiken und Bestrafungen.';

  @override
  String get rewardsLaneStrengthHow =>
      'Trainiere die Aufgaben aus deinen eigenen Fehlern dieser Art. Jedes Mal, wenn eine Stellung ein Fach aufsteigt: 1 Punkt. Ein Fehler, der in deinen Partien nachweislich behoben ist: 25 Punkte.';

  @override
  String get rewardsLaneVisionMeaning =>
      'Wie gut du die Stellung beurteilst: Abtausch, Königssicherheit, Pläne.';

  @override
  String get rewardsLaneVisionHow =>
      'Trainiere die Aufgaben aus deinen Fehlern bei Abtausch, Königssicherheit und Stellungsspiel. Jedes Mal, wenn eine Stellung ein Fach aufsteigt: 1 Punkt. Ein Fehler, der in deinen Partien nachweislich behoben ist: 25 Punkte.';

  @override
  String get rewardsLaneKnowledgeMeaning =>
      'Wie gut du deine Eröffnungen kennst.';

  @override
  String get rewardsLaneKnowledgeHow =>
      'Lerne dein Repertoire im Eröffnungstrainer: 2 Punkte pro gelernte Stellung. Aufgaben aus deinen Eröffnungsfehlern: 1 Punkt pro Fach, 25, wenn der Fehler nachweislich behoben ist.';

  @override
  String get rewardsLanePrecisionMeaning => 'Wie sicher du Endspiele führst.';

  @override
  String get rewardsLanePrecisionHow =>
      'Spiele die Endspiel-Drills und die Aufgaben aus deinen Endspielfehlern: 1 Punkt, wenn eine ein Fach aufsteigt, 25, wenn ein Endspielfehler nachweislich behoben ist.';

  @override
  String get rewardsLaneWisdomMeaning =>
      'Wie viel du aus deinen eigenen Partien lernst.';

  @override
  String get rewardsLaneWisdomHow =>
      'Öffne eine analysierte Partie und geh in der Analyse jeden Schlüsselmoment durch: 10 Punkte pro Partie, einmal je Partie. Eine Analyse, die du nie angesehen hast, zählt nicht.';

  @override
  String get rewardsLaneBattleMeaning => 'Wie du in deinen Partien kämpfst.';

  @override
  String get rewardsLaneBattleHow =>
      'Wird noch nicht gezählt. Die Punkte kommen später aus deinen Partien selbst.';

  @override
  String get rewardsLaneDisciplineMeaning =>
      'Wie regelmässig du trainierst: die Tage, an denen du in den letzten 99 Tagen trainiert hast.';

  @override
  String get rewardsLaneDisciplineHow =>
      'Löse an einem Tag mindestens eine Aufgabe, einen Endspiel-Drill oder eine Eröffnungskarte, dann zählt er. Tage, die älter als 99 sind, fallen weg, darum sinkt die Stufe, wenn du pausierst.';

  @override
  String rewardsToNext(int points, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Noch $points Punkte bis Stufe $level',
      one: 'Noch 1 Punkt bis Stufe $level',
    );
    return '$_temp0';
  }

  @override
  String get exercisesLinePrompt => 'Weiter: Was kommt jetzt?';

  @override
  String exercisesLineMissed(String san) {
    return 'Nicht dieser. Die Engine spielt hier $san.';
  }

  @override
  String get exercisesLineDone => 'Das ist die Idee des Zuges.';

  @override
  String get learnTacticsTitle => 'Taktik';

  @override
  String get learnTacticsSubtitle =>
      'Aufgaben nach Thema und Wertung; sie zählen für deine Stärke';

  @override
  String get tacticsTitle => 'Taktik';

  @override
  String get tacticsRatingTitle => 'Wertung der Aufgaben';

  @override
  String tacticsRatingRange(int min, int max) {
    return '$min bis $max';
  }

  @override
  String get tacticsRandomTitle => 'Zufällige Aufgaben';

  @override
  String get tacticsRandomSubtitle =>
      'Alle Themen gemischt, in deinem Wertungsbereich';

  @override
  String get tacticsThemesTitle => 'Oder wähle Themen';

  @override
  String get tacticsGroupMotifs => 'Motive';

  @override
  String get tacticsGroupMates => 'Mattbilder';

  @override
  String get tacticsGroupPhases => 'Partiephase';

  @override
  String tacticsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mit $count Themen starten',
      one: 'Mit 1 Thema starten',
    );
    return '$_temp0';
  }

  @override
  String tacticsPuzzleRating(int rating) {
    return 'Wertung $rating';
  }

  @override
  String get tacticsEmptyTitle => 'Hier gibt es keine Aufgaben';

  @override
  String get tacticsEmptyMessage =>
      'Keine ungelösten Aufgaben für diese Auswahl. Erweitere die Wertung oder wähle andere Themen.';

  @override
  String get tacticsDoneMessage =>
      'Du hast alle Aufgaben dieser Auswahl gelöst.';

  @override
  String tacticsTheme(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'fork': 'Gabel',
      'pin': 'Fesselung',
      'skewer': 'Spiess',
      'discoveredAttack': 'Abzugsangriff',
      'doubleCheck': 'Doppelschach',
      'hangingPiece': 'Ungedeckte Figur',
      'trappedPiece': 'Gefangene Figur',
      'sacrifice': 'Opfer',
      'deflection': 'Ablenkung',
      'attraction': 'Hinlenkung',
      'clearance': 'Räumung',
      'interference': 'Verstellung',
      'xRayAttack': 'Röntgenangriff',
      'intermezzo': 'Zwischenzug',
      'quietMove': 'Stiller Zug',
      'defensiveMove': 'Verteidigungszug',
      'capturingDefender': 'Verteidiger schlagen',
      'exposedKing': 'Offener König',
      'kingsideAttack': 'Angriff am Königsflügel',
      'attackingF2F7': 'Angriff auf f2/f7',
      'promotion': 'Umwandlung',
      'advancedPawn': 'Vorgerückter Bauer',
      'mateIn1': 'Matt in 1',
      'mateIn2': 'Matt in 2',
      'mateIn3': 'Matt in 3',
      'backRankMate': 'Grundreihenmatt',
      'smotheredMate': 'Ersticktes Matt',
      'arabianMate': 'Arabisches Matt',
      'anastasiaMate': 'Anastasias Matt',
      'hookMate': 'Hakenmatt',
      'opening': 'Eröffnung',
      'middlegame': 'Mittelspiel',
      'endgame': 'Endspiel',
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
    return 'Stufe $level erreicht';
  }

  @override
  String puzzleTallyRight(int count) {
    return '$count richtig';
  }

  @override
  String puzzleTallyWrong(int count) {
    return '$count falsch';
  }

  @override
  String puzzleTallyStreak(int count) {
    return 'Serie $count';
  }

  @override
  String puzzleTallyStrength(String points) {
    return 'Stärke $points';
  }

  @override
  String puzzleTallyRating(int rating) {
    return 'Deine Wertung $rating';
  }

  @override
  String puzzleTallyBest(int count) {
    return 'Rekord $count';
  }

  @override
  String puzzleStreakBonus(int streak, String factor) {
    return 'Serie $streak: Punkte ×$factor';
  }

  @override
  String puzzleTallyPoints(String points) {
    return 'Punkte $points';
  }

  @override
  String get learnCoursesTitle => 'Kurse';

  @override
  String get learnCoursesSubtitle =>
      'Schritt für Schritt lernen, mit Videos und Aufgaben';

  @override
  String get coursesTitle => 'Kurse';

  @override
  String get coursesEmptyTitle => 'Noch keine Kurse';

  @override
  String get coursesEmptyMessage => 'Bald findest du hier Kurse zum Lernen.';

  @override
  String get coursesFree => 'Kostenlos';

  @override
  String get coursesLocked => 'Bald verfügbar';

  @override
  String coursesLessonsDone(int done, int total) {
    return '$done von $total Lektionen';
  }

  @override
  String get coursesLevelBeginner => 'Einsteiger';

  @override
  String get coursesLevelIntermediate => 'Fortgeschritten';

  @override
  String get coursesLevelAdvanced => 'Erfahren';

  @override
  String get coursesLockedTitle => 'Noch nicht verfügbar';

  @override
  String get coursesLockedMessage => 'Dieser Kurs ist bald für dich verfügbar.';

  @override
  String get coursesMissingTitle => 'Kurs nicht gefunden';

  @override
  String get coursesMissingMessage =>
      'Vielleicht braucht es eine neuere Version der App.';

  @override
  String get coursesStart => 'Kurs starten';

  @override
  String get coursesStartAgain => 'Noch einmal von vorn';

  @override
  String coursesContinue(String lesson) {
    return 'Weiter: $lesson';
  }

  @override
  String get coursesVideoFailed => 'Das Video konnte nicht geladen werden.';

  @override
  String get coursesVideoPlay => 'Abspielen';

  @override
  String get coursesVideoPause => 'Pause';

  @override
  String get coursesRight => 'Richtig!';

  @override
  String get coursesTryAgain => 'Nicht ganz. Versuch es noch einmal.';

  @override
  String get coursesTargetsDone => 'Geschafft: alle Ziele erreicht.';

  @override
  String get coursesTargetsCheck =>
      'Greif hier den König nicht an. Versuch einen anderen Zug.';

  @override
  String get coursesTargetsTooMany => 'Zu viele Züge. Noch einmal von vorn.';

  @override
  String coursesTargetsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Ziele',
      one: 'Noch 1 Ziel',
    );
    return '$_temp0';
  }

  @override
  String coursesTargetsLeftOf(int count, int moves, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Ziele',
      one: 'Noch 1 Ziel',
    );
    return '$_temp0 · Zug $moves von $max';
  }

  @override
  String get coursesNext => 'Weiter';

  @override
  String get coursesFinishLesson => 'Lektion abschliessen';

  @override
  String get coursesLessonDone => 'Lektion geschafft';

  @override
  String get coursesSaveFailed =>
      'Dein Fortschritt konnte nicht gespeichert werden. Mach die Lektion später noch einmal.';

  @override
  String coursesNextLesson(String lesson) {
    return 'Nächste Lektion: $lesson';
  }

  @override
  String get coursesBackToCourse => 'Zur Kursübersicht';

  @override
  String get puzzleAnalyse => 'Analysieren';

  @override
  String get puzzleLeaveTitle => 'Aufgaben verlassen?';

  @override
  String get puzzleLeaveMessage =>
      'Deine Sitzung endet. Gelöste Aufgaben bleiben gespeichert.';

  @override
  String get puzzleLeaveConfirm => 'Verlassen';

  @override
  String get puzzleLeaveCancel => 'Weiter lösen';

  @override
  String puzzleClock(String puzzle, String session) {
    return 'Aufgabe $puzzle · Sitzung $session';
  }

  @override
  String get tacticsStandingTitle => 'Dein Stand';

  @override
  String tacticsStandingRating(int rating) {
    return 'Taktikwertung $rating';
  }

  @override
  String tacticsStandingStreak(int streak, int best) {
    return 'Serie $streak · Rekord $best';
  }

  @override
  String tacticsStandingTime(String time) {
    return 'Zeit mit Aufgaben: $time';
  }

  @override
  String tacticsDuration(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String get tacticsSolvedTitle => 'Gelöste Aufgaben';

  @override
  String get tacticsSolvedSubtitle =>
      'Schau dir deine gelösten Aufgaben noch einmal an';

  @override
  String get tacticsSolvedEmptyTitle => 'Noch nichts gelöst';

  @override
  String get tacticsSolvedEmptyMessage =>
      'Hier stehen die Aufgaben, die du gelöst hast.';

  @override
  String get tacticsSolvedClean => 'Im ersten Versuch';

  @override
  String get tacticsSolvedAfterMistake => 'Nach einem Fehlversuch';

  @override
  String tacticsSolvedLine(int rating, String date) {
    return 'Wertung $rating · $date';
  }

  @override
  String get tacticsSolvedReplay => 'Lösung';

  @override
  String get achievementsTitle => 'Abzeichen';

  @override
  String achievementsCount(int earned, int total) {
    return '$earned von $total verdient';
  }

  @override
  String get achievementsNoneEarned =>
      'Dein erstes Abzeichen wartet: spiel eine Partie oder löse eine Aufgabe.';

  @override
  String get achievementsRarityCommon => 'Gewöhnlich';

  @override
  String get achievementsRarityRare => 'Selten';

  @override
  String get achievementsRarityEpic => 'Episch';

  @override
  String get achievementsRarityLegendary => 'Legendär';

  @override
  String achievementsEarnedOn(String date) {
    return 'Verdient am $date';
  }

  @override
  String achievementsTileEarned(String name) {
    return '$name, verdient';
  }

  @override
  String achievementsTileOpen(String name) {
    return '$name, offen';
  }

  @override
  String achievementsNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Abzeichen',
      one: 'Neues Abzeichen',
    );
    return '$_temp0';
  }

  @override
  String get achievementsShowAll => 'Alle Abzeichen';

  @override
  String get achievementsShareCardTitle => 'Abzeichen verdient';

  @override
  String achievementsShareText(String name, String url) {
    return 'Ich habe das Abzeichen $name bei Bogner Chess verdient! Trainier mit mir: $url';
  }

  @override
  String get achievementsShareButton => 'Abzeichen teilen';

  @override
  String get learnPrepTitle => 'Partievorbereitung';

  @override
  String get learnPrepSubtitle =>
      'Linien gegen den nächsten Gegner, auswendig gelernt';

  @override
  String get prepTitle => 'Vorbereitung';

  @override
  String get prepNew => 'Neue Vorbereitung';

  @override
  String get prepEmpty =>
      'Noch keine Vorbereitung. Sammle vor der nächsten Partie die Linien, die du gegen deinen Gegner erwartest, und lerne sie hier.';

  @override
  String get prepLoadFailed => 'Die Vorbereitung konnte nicht geladen werden.';

  @override
  String get prepSaveFailed =>
      'Das hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get prepShowArchived => 'Archivierte zeigen';

  @override
  String get prepHideArchived => 'Archivierte ausblenden';

  @override
  String get prepArchivedTag => 'Archiviert';

  @override
  String get prepSourceAi => 'KI-Coach';

  @override
  String get prepSourceCoach => 'Von deinem Lehrer';

  @override
  String get prepWithWhite => 'Mit Weiss';

  @override
  String get prepWithBlack => 'Mit Schwarz';

  @override
  String get prepWhite => 'Weiss';

  @override
  String get prepBlack => 'Schwarz';

  @override
  String get prepDetails => 'Details';

  @override
  String get prepDefaultTitle => 'Vorbereitung';

  @override
  String get prepFieldTitle => 'Titel';

  @override
  String get prepFieldTitleHint => 'z. B. Runde 5';

  @override
  String get prepFieldSide => 'Deine Farbe';

  @override
  String get prepFieldDate => 'Datum der Partie';

  @override
  String get prepFieldDateNone => 'Nicht gesetzt';

  @override
  String get prepFieldOpponent => 'Gegner';

  @override
  String get prepFieldOpponentNone => 'Kein Gegner';

  @override
  String get prepFieldRating => 'Wertung des Gegners';

  @override
  String get prepCreate => 'Anlegen';

  @override
  String get prepSave => 'Speichern';

  @override
  String get prepCancel => 'Abbrechen';

  @override
  String get prepEdit => 'Bearbeiten';

  @override
  String get prepOpponentNew => 'Neuer Gegner';

  @override
  String get prepOpponentsEmpty => 'Noch keine Gegner.';

  @override
  String get prepOpponentFideSearch => 'Name oder FIDE-ID';

  @override
  String get prepOpponentFideSearchHint => 'z. B. Mangasaryan Arsen';

  @override
  String get prepOpponentFideNone =>
      'Die FIDE kennt niemanden mit diesem Namen oder dieser ID.';

  @override
  String prepOpponentFideBorn(int year) {
    return 'Jg. $year';
  }

  @override
  String get prepOpponentFideFailed =>
      'Die FIDE ist nicht erreichbar. Versuch es gleich nochmal.';

  @override
  String get prepNotes => 'Notizen';

  @override
  String get prepNotesEmpty => 'Noch keine Notizen.';

  @override
  String get prepNotesHint =>
      'Was spielt dein Gegner? Worauf willst du hinaus?';

  @override
  String get prepLines => 'Linien';

  @override
  String get prepLinesEmpty =>
      'Noch keine Linien. Lege sie auf dem Brett an oder importiere ein PGN.';

  @override
  String get prepLinesEmptyReadOnly =>
      'Diese Vorbereitung hat noch keine Linien.';

  @override
  String prepLinesKnown(int known, int total) {
    return '$known von $total Linien sitzen';
  }

  @override
  String get prepEditLines => 'Linien bearbeiten';

  @override
  String get prepViewLines => 'Linien ansehen';

  @override
  String get prepDrillLearn => 'Lernen';

  @override
  String get prepDrillLearnHint => 'Geh jede Linie mit ihren Notizen durch.';

  @override
  String get prepDrillRecall => 'Aus dem Kopf spielen';

  @override
  String get prepDrillRecallHint =>
      'Verpasste Linien kommen wieder, bis jeder Zug zweimal hintereinander sitzt.';

  @override
  String get prepDrillCheck => 'Letzter Check';

  @override
  String get prepDrillCheckHint =>
      'Jede Linie einmal vor der Partie, danach die verpassten noch einmal.';

  @override
  String get prepOpponentGames => 'Partien des Gegners';

  @override
  String get prepOpponentGamesNoOpponent =>
      'Wähle in den Details einen Gegner, um seine Partien zu importieren.';

  @override
  String get prepOpponentGamesNone => 'Kein Gegner für diese Vorbereitung.';

  @override
  String prepOpponentGamesCount(int count, String side, int total) {
    return '$count Partien mit $side ($total insgesamt)';
  }

  @override
  String get prepOpponentGamesHint =>
      'Importiere seine Partien als PGN, z. B. aus ChessBase Online oder von einer Turnierseite. Der Editor zeigt dann, was er in jeder Stellung gespielt hat.';

  @override
  String get prepOpponentGamesNoneYet =>
      'Noch keine Partien des Gegners importiert.';

  @override
  String get prepOpponentImport => 'Partien importieren (PGN)';

  @override
  String prepOpponentImportNone(String name) {
    return 'Keine Partie mit $name als Weiss oder Schwarz gefunden.';
  }

  @override
  String prepOpponentImported(int added, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added neue Partien',
      one: '1 neue Partie',
      zero: 'Keine neuen Partien',
    );
    return '$_temp0, $skipped übersprungen';
  }

  @override
  String prepOpponentHere(int games) {
    return 'Der Gegner hier ($games Partien)';
  }

  @override
  String get prepOpponentHereNone => 'In seinen Partien nicht erreicht.';

  @override
  String prepOpponentMoveGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Partien',
      one: '1 Partie',
    );
    return '$_temp0';
  }

  @override
  String get prepPgnPaste => 'PGN einfügen';

  @override
  String get prepPgnPasteHint => '1. e4 c6 2. d4 d5…';

  @override
  String get prepPgnFile => 'PGN-Datei wählen';

  @override
  String get prepPgnUse => 'Importieren';

  @override
  String get prepPgnUnreadable => 'Das PGN konnte nicht gelesen werden.';

  @override
  String prepPgnInvalid(int number, String san) {
    return 'Zug $number ($san) ist nicht legal; die Linien wurden nicht gespeichert.';
  }

  @override
  String get prepPgnCopied => 'PGN kopiert';

  @override
  String get prepCopyPgn => 'PGN kopieren';

  @override
  String get prepArchive => 'Archivieren';

  @override
  String get prepUnarchive => 'Zurück in die Liste';

  @override
  String get prepDelete => 'Löschen';

  @override
  String prepDeleteConfirm(String title) {
    return '$title löschen?';
  }

  @override
  String get prepEditorEmpty => 'Spiele den ersten Zug auf dem Brett.';

  @override
  String get prepImportPgn => 'PGN importieren';

  @override
  String get prepImportReplace => 'Die Linien durch die importierten ersetzen?';

  @override
  String get prepImportReplaceYes => 'Ersetzen';

  @override
  String get prepLinesSaved => 'Linien gespeichert';

  @override
  String get prepUnsaved => 'Änderungen an den Linien speichern?';

  @override
  String get prepDiscard => 'Verwerfen';

  @override
  String get prepBack => 'Zurück';

  @override
  String get prepForward => 'Vor';

  @override
  String get prepComment => 'Kommentar';

  @override
  String prepCommentOn(String move) {
    return 'Kommentar zu $move';
  }

  @override
  String get prepCommentHint => 'Warum dieser Zug? Was will der Gegner?';

  @override
  String get prepPromote => 'Zur Hauptvariante machen';

  @override
  String get prepDeleteMove => 'Zug und Folgezüge löschen';

  @override
  String prepDrillLineOf(int current, int total) {
    return 'Linie $current von $total';
  }

  @override
  String prepDrillKnown(int known, int total) {
    return '$known/$total sitzen';
  }

  @override
  String get prepDrillLearnStart =>
      'Die Ausgangsstellung. Geh die Linie vorwärts durch.';

  @override
  String get prepDrillLineEnd => 'Ende der Linie.';

  @override
  String get prepDrillLineDone => 'Linie geschafft.';

  @override
  String prepDrillWrong(String move) {
    return 'Nicht dieser: $move. Spiel ihn auf dem Brett.';
  }

  @override
  String get prepDrillYourMove => 'Du bist am Zug.';

  @override
  String get prepDrillNextMove => 'Nächster Zug';

  @override
  String get prepDrillNextLine => 'Nächste Linie';

  @override
  String get prepDrillDoneTitle => 'Geschafft';

  @override
  String prepDrillDoneLearn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Linien durchgegangen.',
      one: '1 Linie durchgegangen.',
    );
    return '$_temp0';
  }

  @override
  String prepDrillDoneText(int lines, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines Linien',
      one: '1 Linie',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes Fehler',
      one: '1 Fehler',
      zero: 'keine Fehler',
    );
    return '$_temp0, $_temp1.';
  }

  @override
  String get prepDrillAgain => 'Noch einmal';

  @override
  String get prepDrillBack => 'Zurück zur Vorbereitung';

  @override
  String get gameDetailEdit => 'Angaben bearbeiten';

  @override
  String get gameDetailCopyPgn => 'PGN kopieren';

  @override
  String get gameDetailPgnCopied =>
      'PGN kopiert. Du kannst sie überall einfügen.';

  @override
  String get gameDetailEditSaved => 'Gespeichert.';

  @override
  String get gameDetailEditFailed =>
      'Speichern hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get metadataColorLocked =>
      'Eine Analyse läuft. Die Farbe kannst du ändern, sobald sie fertig ist.';

  @override
  String get gameDetailColorChangeTitle => 'Farbe ändern?';

  @override
  String get gameDetailColorChangeMessage =>
      'Analyse, Coach-Kommentare und Übungen dieser Partie gelten für die andere Seite und werden gelöscht. Beim ersten Mal zählt die Analyse nicht für dein Limit, du kannst die Partie also noch einmal analysieren lassen.';

  @override
  String get gameDetailColorChangeConfirm => 'Farbe ändern';

  @override
  String get prepAiCreate => 'Vom Coach vorbereiten lassen';

  @override
  String get prepAiCreateHint =>
      'Der KI-Coach baut die Linien aus den importierten Partien deines Gegners und deinem Repertoire und erklärt deine Züge. Bis zu drei pro Tag.';

  @override
  String get prepAiNeedsOpponent =>
      'Wähle zuerst den Gegner: Der Coach bereitet dich auf seine Partien vor.';

  @override
  String prepAiLimit(int hours) {
    return 'Der Coach bereitet drei Partien pro Tag vor. Versuch es in $hours Std. wieder.';
  }

  @override
  String get prepAiPreparingTag => 'In Arbeit';

  @override
  String get prepAiPreparingTitle => 'Der Coach bereitet deine Linien vor';

  @override
  String get prepAiPreparingBody =>
      'Das dauert ein paar Minuten. Du kannst den Bildschirm verlassen; du bekommst eine Mitteilung, wenn sie fertig ist.';

  @override
  String get prepAiFailedTitle =>
      'Der Coach konnte diese Partie nicht vorbereiten';

  @override
  String get prepAiFailedBody =>
      'Lösche sie und frag noch einmal, oder bereite dich selbst vor.';

  @override
  String get entryVoice => 'Züge ansagen';

  @override
  String get entryVoiceStop => 'Zuhören beenden';

  @override
  String get voiceStarting => 'Mikrofon wird vorbereitet…';

  @override
  String get voicePrompt => 'Sag deinen Zug, z. B. »Springer f3« oder »e4«.';

  @override
  String voicePlayed(String san) {
    return '$san gespielt';
  }

  @override
  String get voiceListeningOn => 'Ich höre auf den nächsten Zug.';

  @override
  String get voiceUndone => 'Zug zurückgenommen';

  @override
  String voiceHeard(String text) {
    return 'Gehört: »$text«';
  }

  @override
  String get voiceInstead => 'Etwas anderes gemeint?';

  @override
  String get voiceWhich => 'Welcher Zug? Tipp ihn an oder sag ihn noch einmal.';

  @override
  String get voiceNotUnderstood =>
      'Darin steckt kein erlaubter Zug. Versuch es noch einmal.';

  @override
  String get voiceNoSpeech =>
      'Nichts gehört. Tippe aufs Mikrofon, um weiterzumachen.';

  @override
  String get voicePermission =>
      'Erlaube in den Einstellungen Mikrofon und Spracherkennung, um Züge anzusagen.';

  @override
  String get voiceOpenSettings => 'Einstellungen';

  @override
  String get voiceUnavailable =>
      'Die Spracherkennung für diese Sprache geht auf diesem Gerät nicht ohne Internet. Schalte unter Einstellungen › Allgemein › Tastatur das Diktieren ein, mit dieser Sprache als Tastatur.';

  @override
  String get voiceAudio =>
      'Das Mikrofon ist gerade belegt. Versuch es gleich noch einmal.';

  @override
  String get voiceFailed =>
      'Die Spracherkennung hat nicht geklappt. Versuch es noch einmal.';

  @override
  String voiceSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get entryAppleSpeech => 'Apple-Spracherkennung verwenden';

  @override
  String get voiceTacticsTitle => 'Linie vorlesen';

  @override
  String get voiceTacticsCardSubtitle =>
      'Sag deine ganze Lösung laut, das Brett bleibt stehen. Punkte für jeden richtigen Zug.';

  @override
  String get voiceTacticsWhiteToMove =>
      'Weiss am Zug. Lies deine Linie vor, mit den Zügen beider Seiten.';

  @override
  String get voiceTacticsBlackToMove =>
      'Schwarz am Zug. Lies deine Linie vor, mit den Zügen beider Seiten.';

  @override
  String get voiceTacticsLineEmpty =>
      'Deine Linie erscheint hier, während du sprichst.';

  @override
  String get voiceTacticsUndo => 'Zurück';

  @override
  String get voiceTacticsSubmit => 'Prüfen';

  @override
  String get voiceTacticsDoneHint =>
      'Sag »fertig« oder tippe auf Prüfen, wenn deine Linie vollständig ist.';

  @override
  String get voiceTacticsJudging => 'Deine Linie wird geprüft…';

  @override
  String voiceTacticsResult(int correct, int total, int percent) {
    return '$correct von $total Zügen richtig · $percent %';
  }

  @override
  String get voiceTacticsSolved => 'Gelöst!';

  @override
  String voiceTacticsPoints(String points) {
    return '$points Punkte';
  }

  @override
  String voiceTacticsSolution(String line) {
    return 'Lösung: $line';
  }

  @override
  String get voiceTacticsShowSolution => 'Lösung zeigen';

  @override
  String get voiceTacticsNext => 'Nächste Aufgabe';

  @override
  String get voiceTacticsEmpty => 'Keine Aufgaben in diesem Wertungsbereich.';

  @override
  String get voiceTacticsFailed => 'Die Aufgaben konnten nicht geladen werden.';

  @override
  String get voiceTacticsRetry => 'Erneut versuchen';

  @override
  String get tacticsModeAdaptive => 'Adaptiv';

  @override
  String get tacticsModeRange => 'Fester Bereich';

  @override
  String get tacticsAdaptiveHint =>
      'Beginnt bei deiner Wertung. Jede Lösung hebt das Niveau, jeder Fehler senkt es ein wenig.';

  @override
  String get tacticsRandomSubtitleAdaptive =>
      'Alle Themen gemischt, auf deinem Niveau';

  @override
  String puzzleTallyLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String puzzleLevelUp(int level) {
    return 'Niveau steigt auf $level';
  }

  @override
  String puzzleLevelDown(int level) {
    return 'Niveau sinkt auf $level';
  }

  @override
  String get prepAiAskTitle => 'Den Coach fragen';

  @override
  String get prepAiAskBody =>
      'Der Coach geht deine Linien mit den Partien deines Gegners durch: Er ergänzt dessen andere Antworten und eigene Züge als Varianten, erklärt Züge ohne Notiz und setzt neben einen schwachen Zug einen besseren. Deine Züge und Notizen bleiben. Bis zu drei pro Tag.';

  @override
  String get prepAiAskButton => 'Vom Coach ergänzen lassen';

  @override
  String get prepAiAddingTitle => 'Der Coach ergänzt deine Linien';

  @override
  String get prepAiAddFailedTitle =>
      'Der Coach konnte deine Linien nicht ergänzen';

  @override
  String get prepAiAddFailedBody =>
      'Deine Linien sind unverändert. Versuch es später noch einmal.';

  @override
  String get choiceTacticsTitle => 'Multiple Choice';

  @override
  String get choiceTacticsCardSubtitle =>
      'Wähle den besten von drei Zügen. Weniger Punkte als auf dem Brett; zählt für dein Niveau, nicht für deine Wertung.';

  @override
  String choicePrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Weiss',
      'other': 'Schwarz',
    });
    return '$_temp0 am Zug. Welchen Zug würdest du spielen?';
  }

  @override
  String get choiceWrong => 'Dieser Zug scheitert. Sieh dir die Antwort an.';

  @override
  String get questsTitle => 'Tagesaufgaben';

  @override
  String questsCount(int done, int total) {
    return '$done von $total';
  }

  @override
  String get questsAllDone => 'Alle drei geschafft. Bis morgen.';

  @override
  String get learnTeachingTitle => 'Unterricht';

  @override
  String get learnTeachingSubtitle => 'Lehrer, Schüler und Kontakte';

  @override
  String get teachingTitle => 'Unterricht';

  @override
  String get teachingLoadFailed =>
      'Der Unterricht konnte nicht geladen werden.';

  @override
  String get teachingSetupTitle => 'Dein Profil im Unterricht';

  @override
  String get teachingSetupIntro =>
      'Lehrer und Schüler finden dich über deinen Benutzernamen. Sie sehen deinen Benutzernamen, deinen Anzeigenamen und deine Stufen, sonst nichts.';

  @override
  String get teachingHandleLabel => 'Benutzername';

  @override
  String get teachingHandleHelp =>
      '3 bis 20 Zeichen: Buchstaben a–z, Ziffern und _, am Anfang ein Buchstabe';

  @override
  String get teachingHandleTooShort => 'Mindestens 3 Zeichen';

  @override
  String get teachingHandleTooLong => 'Höchstens 20 Zeichen';

  @override
  String get teachingHandleCharacters => 'Nur Buchstaben a–z, Ziffern und _';

  @override
  String get teachingHandleStart => 'Am Anfang muss ein Buchstabe stehen';

  @override
  String get teachingHandleReserved => 'Dieser Benutzername ist reserviert';

  @override
  String get teachingHandleTaken => 'Diesen Benutzernamen hat schon jemand';

  @override
  String get teachingDisplayNameLabel => 'Anzeigename';

  @override
  String get teachingDisplayNameDefault =>
      'Leer: dein Vorname und der erste Buchstabe deines Nachnamens';

  @override
  String get teachingDisplayNameTooLong => 'Höchstens 40 Zeichen';

  @override
  String get teachingSave => 'Speichern';

  @override
  String get teachingSaveFailed =>
      'Speichern hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get teachingEditProfile => 'Profil bearbeiten';

  @override
  String get teachingProfileTitle => 'Dein Profil';

  @override
  String get teachingMyTeachers => 'Meine Lehrer';

  @override
  String get teachingMyTeachersEmpty => 'Noch kein Lehrer.';

  @override
  String get teachingMyStudents => 'Meine Schüler';

  @override
  String get teachingMyStudentsEmpty => 'Noch keine Schüler.';

  @override
  String get teachingContacts => 'Kontakte';

  @override
  String get teachingContactsEmpty =>
      'Finde Leute über ihren genauen Benutzernamen und füge sie zu deinen Kontakten hinzu.';

  @override
  String get teachingSearchHint => 'Benutzername suchen';

  @override
  String get teachingNotFound => 'Niemand mit diesem Namen';

  @override
  String get teachingNotFoundHint =>
      'Prüfe die Schreibweise: nur der genaue Benutzername wird gefunden.';

  @override
  String get teachingSearchRateLimited =>
      'Zu viele Suchen. Bitte warte eine Minute.';

  @override
  String get teachingAddContact => 'Zu Kontakten hinzufügen';

  @override
  String get teachingRemoveContact => 'Aus Kontakten entfernen';

  @override
  String teachingRemoveContactConfirm(String name) {
    return '$name aus deinen Kontakten entfernen?';
  }

  @override
  String teachingRemoveContactMessage(String name) {
    return '$name erfährt davon nichts.';
  }

  @override
  String get teachingRemove => 'Entfernen';

  @override
  String get teachingCancel => 'Abbrechen';

  @override
  String get teachingIsContact => 'In deinen Kontakten';

  @override
  String get teachingThisIsYou => 'Das bist du';

  @override
  String get teachingLevels => 'Stufen';

  @override
  String get teachingContactFailed =>
      'Das hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get teachingContactLimit => 'Du hast 500 Kontakte, mehr geht nicht.';

  @override
  String get teachingRequests => 'Anfragen';

  @override
  String teachingRequestIncoming(String name) {
    return '$name möchte dich als Lehrer';
  }

  @override
  String teachingRequestOutgoing(String name) {
    return 'Wartet auf Antwort von $name';
  }

  @override
  String get teachingAccept => 'Annehmen';

  @override
  String get teachingDecline => 'Ablehnen';

  @override
  String teachingDeclineConfirm(String name) {
    return 'Anfrage von $name ablehnen?';
  }

  @override
  String teachingDeclineMessage(String name) {
    return '$name kann dich frühestens in 7 Tagen wieder anfragen.';
  }

  @override
  String get teachingWithdraw => 'Zurückziehen';

  @override
  String get teachingAskTeacher => 'Als Lehrer anfragen';

  @override
  String teachingAskTitle(String name) {
    return '$name als Lehrer anfragen';
  }

  @override
  String teachingAskIntro(String name) {
    return '$name sieht, was du hier teilst. Du kannst es jederzeit ändern.';
  }

  @override
  String get teachingShareProfile => 'Profil';

  @override
  String get teachingShareProfileHint =>
      'Stufen, Meilensteine, Serie und Taktik-Wertung';

  @override
  String get teachingSharePreps => 'Vorbereitungen';

  @override
  String get teachingSharePrepsHint => 'Vorbereitungen und Drill-Fortschritt';

  @override
  String get teachingSendRequest => 'Anfrage senden';

  @override
  String teachingRequestTooSoon(String date) {
    return 'Du kannst ab $date wieder anfragen.';
  }

  @override
  String get teachingRequestTooSoonLater =>
      'Du kannst noch nicht wieder anfragen.';

  @override
  String get teachingRequestRateLimited =>
      'Zu viele Anfragen heute. Versuche es morgen wieder.';

  @override
  String get teachingActionFailed =>
      'Das hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get teachingRequestSent => 'Anfrage gesendet';

  @override
  String get teachingAsksYou => 'Möchte dich als Lehrer';

  @override
  String get teachingIsYourTeacher => 'Dein Lehrer';

  @override
  String get teachingIsYourStudent => 'Dein Schüler';

  @override
  String get teachingTeacherTitle => 'Lehrer';

  @override
  String get teachingStudentTitle => 'Schüler';

  @override
  String teachingSince(String date) {
    return 'Seit $date';
  }

  @override
  String teachingWhatTheySee(String name) {
    return 'Was $name sieht';
  }

  @override
  String teachingWhatTheyShare(String name) {
    return 'Was $name teilt';
  }

  @override
  String get teachingShared => 'Geteilt';

  @override
  String get teachingNotShared => 'Nicht geteilt';

  @override
  String get teachingEnd => 'Unterricht beenden';

  @override
  String teachingEndConfirm(String name) {
    return 'Unterricht mit $name beenden?';
  }

  @override
  String teachingEndMessageStudent(String name) {
    return '$name behält nur lesend, was du geteilt hast, und sieht nichts Neues mehr. Kommentare und Vorbereitungen von $name bleiben bei dir.';
  }

  @override
  String teachingEndMessageTeacher(String name) {
    return 'Du siehst danach weiter, was $name bis dahin geteilt hat, und deine Kommentare, ändern kannst du nichts mehr. Neues siehst du nicht.';
  }

  @override
  String get teachingEnded => 'Dieser Unterricht ist beendet.';

  @override
  String get teachingProfileGone => 'Gelöschtes Profil';

  @override
  String get teachingNearby => 'In der Nähe';

  @override
  String get teachingNearbyIntro =>
      'Haltet eure iPhones nah zusammen und öffnet beide diese Seite. Ihr seht euch dann hier und könnt euch als Kontakt hinzufügen.';

  @override
  String teachingNearbyVisibleAs(String name, String handle) {
    return 'Andere in der Nähe sehen dich als $name (@$handle), solange diese Seite offen ist.';
  }

  @override
  String get teachingNearbySearching => 'Suche nach Leuten in der Nähe…';

  @override
  String get teachingNearbyAdd => 'Hinzufügen';

  @override
  String get teachingNearbyAlreadyContact => 'Schon in deinen Kontakten';

  @override
  String get teachingNearbyGone => 'Diesen Benutzernamen gibt es nicht mehr.';

  @override
  String get teachingNearbyFailed =>
      'Die Suche in der Nähe geht gerade nicht. Schalte Bluetooth und WLAN ein und erlaube Bogner Chess unter Einstellungen › Datenschutz & Sicherheit › Lokales Netzwerk.';

  @override
  String get teachingNearbyUnsupported =>
      'Die Suche in der Nähe geht nur auf dem iPhone.';

  @override
  String get teachingNearbyNeedsHandle =>
      'Wähle zuerst einen Benutzernamen; den sehen andere in der Nähe.';

  @override
  String get teachingShareGame => 'Mit Coach teilen';

  @override
  String get teachingShareGameHint =>
      'Deine Coaches sehen diese Partie mit ihrer Analyse, bis du das Teilen ausschaltest.';

  @override
  String get teachingStudent => 'Schüler';

  @override
  String get teachingStudentLink => 'Zum Unterricht';

  @override
  String get teachingStudentGone => 'Dieser Unterricht ist beendet.';

  @override
  String get teachingStudentGames => 'Partien';

  @override
  String get teachingStudentProfile => 'Profil';

  @override
  String get teachingStudentPreps => 'Vorbereitung';

  @override
  String get teachingStudentGameNoAnalysis =>
      'Diese Partie ist noch nicht analysiert.';

  @override
  String get teachingStudentGamesEmpty => 'Noch keine geteilten Partien';

  @override
  String get teachingStudentGamesEmptyHint =>
      'Dein Schüler teilt Partien einzeln mit „Mit Lehrer teilen“.';

  @override
  String get teachingStudentProfileHidden =>
      'Dein Schüler teilt sein Profil nicht.';

  @override
  String get teachingStudentStreak => 'Serie';

  @override
  String get teachingStudentLongestStreak => 'Längste Serie';

  @override
  String get teachingStudentTactics => 'Taktik-Wertung';

  @override
  String teachingStudentDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get teachingStudentPrepsHidden =>
      'Dein Schüler teilt seine Vorbereitungen nicht.';

  @override
  String get teachingStudentPrepsEmpty => 'Noch keine Vorbereitungen';

  @override
  String teachingStudentPrepProgress(int known, int total) {
    return '$known von $total Zügen sitzen';
  }

  @override
  String get teachingAnnotate => 'Kommentieren';

  @override
  String get teachingAnnotateTitle => 'Deine Kommentare';

  @override
  String get teachingAnnotationNew => 'Noch nicht gespeichert';

  @override
  String get teachingAnnotationDraft => 'Entwurf – nur du siehst ihn';

  @override
  String teachingAnnotationPublished(String name) {
    return 'Veröffentlicht – $name sieht deine Kommentare';
  }

  @override
  String get teachingAnnotationPublish => 'Veröffentlichen';

  @override
  String teachingAnnotationPublishedToast(String name) {
    return '$name sieht jetzt deine Kommentare.';
  }

  @override
  String get teachingAnnotationDelete => 'Kommentare löschen';

  @override
  String get teachingAnnotationDeleteConfirm =>
      'Deine Kommentare zu dieser Partie löschen?';

  @override
  String teachingAnnotationDeleteMessage(String name) {
    return '$name sieht sie dann nicht mehr.';
  }

  @override
  String get teachingAnnotationSaved => 'Kommentare gespeichert';

  @override
  String get teachingAnnotationNotTheGame =>
      'Die Züge der Partie müssen die Hauptvariante bleiben. Andere Züge gehören in Varianten.';

  @override
  String get teachingAnnotationHint =>
      'Spiele einen Zug, um eine Variante hinzuzufügen; die Züge der Partie bleiben, wie sie sind. Tippe auf einen Zug, um ihn zu kommentieren.';

  @override
  String get teachingGameNotShared => 'Diese Partie ist nicht mehr geteilt.';

  @override
  String get teachingTooMany =>
      'Zu viele auf einmal. Versuche es in einer Minute wieder.';

  @override
  String teachingTeacherComments(String name) {
    return 'Kommentare von $name';
  }

  @override
  String get teachingTeacherCommentsTitle => 'Kommentare vom Lehrer';

  @override
  String get teachingTeacherCommentsUpdated => 'Aktualisiert';

  @override
  String get teachingTeacherCommentsGone =>
      'Diese Kommentare gibt es nicht mehr.';

  @override
  String get teachingMessages => 'Nachrichten';

  @override
  String teachingMessagesWith(String name) {
    return 'Nachrichten mit $name';
  }

  @override
  String get teachingMessageHint => 'Nachricht schreiben';

  @override
  String get teachingMessagesEmpty =>
      'Noch keine Nachrichten. Frag oder erkläre etwas zu dieser Partie.';

  @override
  String get teachingMessageSend => 'Senden';

  @override
  String get teachingMessageFailed => 'Die Nachricht wurde nicht gesendet.';

  @override
  String teachingMessageAboutMove(int number) {
    return 'Zug $number';
  }

  @override
  String teachingMessagesWithTeacher(String name) {
    return 'Nachrichten an $name';
  }

  @override
  String get teachingSharedGames => 'Geteilte Partien';

  @override
  String teachingSharedWith(String name) {
    return 'Mit $name geteilt';
  }

  @override
  String get teachingSharedGamesEmpty => 'Noch keine Partien geteilt';

  @override
  String get teachingSharedGamesEmptyHint =>
      'Öffne eine Partie und wähle „Mit Lehrer teilen“.';

  @override
  String get teachingHandleChangeRule =>
      'Du kannst ihn einmal in 30 Tagen ändern.';

  @override
  String teachingHandleChangeTooSoon(String date) {
    return 'Du kannst deinen Benutzernamen am $date wieder ändern.';
  }

  @override
  String get teachingHandleChangeTooSoonLater =>
      'Du hast deinen Benutzernamen vor weniger als 30 Tagen geändert.';

  @override
  String teachingMessageAbout(String move) {
    return 'Zu $move';
  }

  @override
  String teachingMessageMoveFallback(int number, String side) {
    return 'Zug $number, $side';
  }

  @override
  String get teachingMessageWholeGame => 'Zur ganzen Partie';

  @override
  String teachingMessageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Nachrichten',
      one: '1 Nachricht',
    );
    return '$_temp0';
  }

  @override
  String teachingMessageUnread(int count) {
    return '$count neu';
  }

  @override
  String get teachingUnreadTitle => 'Neue Nachrichten';

  @override
  String teachingUnreadMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Gespräche',
      one: '1 weiteres Gespräch',
    );
    return '$_temp0';
  }

  @override
  String get achievementsEarnedFor => 'Verdient für';

  @override
  String get achievementsNewNext => 'Weiter';

  @override
  String get achievementsNewDone => 'Fertig';

  @override
  String achievementsNewPage(int index, int count) {
    return 'Abzeichen $index von $count';
  }

  @override
  String get puzzleFocus => 'Fokus: nur das Brett';

  @override
  String get puzzleFocusExit => 'Fokus beenden';

  @override
  String get gameDetailAnalyseOnDevice => 'Auf dem Gerät analysieren';

  @override
  String get gameDetailAnalyseOnDeviceHint =>
      'Geh die Partie mit der Engine auf diesem Gerät durch. Kostenlos, ohne Coach.';

  @override
  String get analysisBoardGameStart => 'Ausgangsstellung';

  @override
  String analysisBoardGameMove(int index, int count) {
    return 'Zug $index von $count';
  }

  @override
  String get analysisBoardBackToGame => 'Zurück zur Partie';

  @override
  String get streakTitle => 'Aufgaben-Serie';

  @override
  String get streakCardSubtitle =>
      'Mit jeder Lösung schwerer. Drei Fehler und du bist raus.';

  @override
  String streakCardBest(int points) {
    return 'Bestleistung: $points Punkte';
  }

  @override
  String streakSeries(int count) {
    return 'Serie $count';
  }

  @override
  String streakPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Punkte',
      one: '1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String streakWorth(int points) {
    return 'Diese Aufgabe: +$points';
  }

  @override
  String streakStrikesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch $count Fehler',
      one: 'Noch 1 Fehler',
      zero: 'Keine Fehler mehr übrig',
    );
    return '$_temp0';
  }

  @override
  String get streakSeeResult => 'Zum Ergebnis';

  @override
  String get streakNewBest => 'Neue Bestleistung';

  @override
  String streakSolved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben gelöst',
      one: '1 Aufgabe gelöst',
      zero: 'Keine Aufgabe gelöst',
    );
    return '$_temp0';
  }

  @override
  String streakBest(int points, int count) {
    return 'Deine Bestleistung: $points Punkte, $count in Folge';
  }

  @override
  String get streakCountsHint =>
      'Jede Aufgabe zählt für deine Taktik-Wertung und Stärke.';

  @override
  String get streakAgain => 'Nochmal';

  @override
  String get streakDone => 'Fertig';

  @override
  String questsBonus(String bonus) {
    return 'Alle drei: $bonus';
  }

  @override
  String questsBonusEarned(String bonus) {
    return 'Bonus erhalten: $bonus';
  }

  @override
  String get rushTitle => 'Aufgaben-Rush';

  @override
  String get rushCardSubtitle =>
      'So viele Aufgaben wie möglich in 3, 5 oder 10 Minuten.';

  @override
  String get rushIntro =>
      'Löse so viele Aufgaben wie möglich, bevor die Zeit abläuft. Sie werden mit jeder Aufgabe schwerer; ein Fehler kostet nur den Zug.';

  @override
  String rushMinutes(int minutes) {
    return '$minutes Minuten';
  }

  @override
  String rushBestShort(int count) {
    return 'Bestwert $count';
  }

  @override
  String get rushStart => 'Los';

  @override
  String get rushSkip => 'Überspringen';

  @override
  String rushTimeLeft(String time) {
    return 'Noch $time';
  }

  @override
  String rushTimeIsUp(int minutes) {
    return 'Zeit abgelaufen · $minutes Minuten';
  }

  @override
  String rushMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
      zero: 'Kein Fehler',
    );
    return '$_temp0';
  }

  @override
  String rushBest(int minutes, int count) {
    return 'Dein Bestwert in $minutes Minuten: $count';
  }

  @override
  String get rushOtherTime => 'Andere Zeit';

  @override
  String get openingTrainerOtherLine =>
      'Auch dein Zug, in einer anderen Linie. Hier ist der Zug dieser Linie gefragt.';

  @override
  String openingTrainerOtherLineOf(String line) {
    return 'Auch dein Zug, in einer anderen Linie. Hier gefragt: $line.';
  }

  @override
  String get openingsAll => 'Alle Eröffnungen';

  @override
  String openingsAllGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count Partien',
      one: 'Die Partie',
    );
    return '$_temp0';
  }

  @override
  String get listShowMore => 'Mehr anzeigen';

  @override
  String get signInAppleExistsMessage =>
      'Zur E-Mail-Adresse dieser Apple-ID gibt es schon ein Bogner-Chess-Konto. Melde dich so an, wie du dich registriert hast: mit Google oder mit deiner E-Mail-Adresse.';

  @override
  String get signInAppleNoAccountMessage =>
      'Auf diesem Gerät ist keine Apple-ID angemeldet. Melde dich in den Einstellungen mit deiner Apple-ID an oder wähle unten einen anderen Weg.';

  @override
  String signInErrorCode(String code) {
    return 'Fehlercode: $code';
  }

  @override
  String get emailAuthSignUpTitle => 'Konto erstellen';

  @override
  String get emailAuthEmailLabel => 'E-Mail-Adresse';

  @override
  String get emailAuthPasswordLabel => 'Passwort';

  @override
  String get emailAuthPasswordHint => 'Mindestens 8 Zeichen';

  @override
  String get emailAuthShowPassword => 'Passwort anzeigen';

  @override
  String get emailAuthHidePassword => 'Passwort verbergen';

  @override
  String get emailAuthSignInButton => 'Anmelden';

  @override
  String get emailAuthSignUpButton => 'Konto erstellen';

  @override
  String get emailAuthForgotPassword => 'Passwort vergessen?';

  @override
  String get emailAuthToSignUp => 'Noch kein Konto? Jetzt erstellen';

  @override
  String get emailAuthToSignIn => 'Schon ein Konto? Anmelden';

  @override
  String get emailAuthInvalidEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get emailAuthPasswordMissing => 'Gib dein Passwort ein.';

  @override
  String get emailAuthPasswordTooShort =>
      'Das Passwort braucht mindestens 8 Zeichen.';

  @override
  String get emailAuthWrongCredentials =>
      'E-Mail-Adresse oder Passwort stimmt nicht. Wenn du dich mit Apple oder Google registriert hast, melde dich so an.';

  @override
  String get emailAuthNotSetUp =>
      'Dein Konto ist noch nicht fertig eingerichtet. Bestätige deine E-Mail-Adresse über den Link in unserer Mail, oder tippe auf „Passwort vergessen?“.';

  @override
  String get emailAuthDisabled => 'Dieses Konto ist gesperrt.';

  @override
  String get emailAuthTaken =>
      'Für diese E-Mail-Adresse gibt es schon ein Konto. Melde dich an, oder setze dein Passwort zurück.';

  @override
  String get emailAuthRateLimited =>
      'Zu viele Versuche. Warte bitte ein paar Minuten.';

  @override
  String get emailAuthFailed =>
      'Das hat nicht geklappt. Prüfe deine Verbindung und versuche es noch einmal.';

  @override
  String emailAuthResetSent(String email) {
    return 'Wenn es für $email ein Konto gibt, haben wir dir einen Link zum Zurücksetzen des Passworts geschickt.';
  }

  @override
  String get accountResendVerification => 'Link erneut senden';

  @override
  String get accountVerificationSent =>
      'Wir haben dir den Link noch einmal geschickt.';

  @override
  String get accountVerificationFailed =>
      'Der Link konnte nicht gesendet werden. Versuche es später noch einmal.';

  @override
  String get signInLichess => 'Mit Lichess fortfahren';

  @override
  String get engineFactChancesShort => 'Weiss : Schwarz';

  @override
  String get engineFactFoundShort => 'finden den Zug';

  @override
  String get teachingContactsFind => 'Leute suchen oder in der Nähe hinzufügen';

  @override
  String get profileSetupTitle => 'Dein Profil';

  @override
  String get profileSetupIntro =>
      'Andere finden dich über deinen Benutzernamen und fügen dich als Kontakt hinzu. Sie sehen deinen Benutzernamen, deinen Anzeigenamen und deine Stufen, sonst nichts.';

  @override
  String get teachingSendContactRequest => 'Kontaktanfrage senden';

  @override
  String get teachingWithdrawContactRequest => 'Anfrage zurückziehen';

  @override
  String get teachingContactAsksYou => 'Möchte dein Kontakt sein';

  @override
  String get teachingContactRequests => 'Anfragen';

  @override
  String teachingContactRequestIncoming(String name) {
    return '$name möchte dein Kontakt sein';
  }

  @override
  String get teachingContactRequestTooSoon =>
      'Diese Person hat abgelehnt. Du kannst sie in ein paar Tagen wieder anfragen.';

  @override
  String get teachingNearbyRequested => 'Angefragt';

  @override
  String teachingContactsWithRequests(int count) {
    return 'Kontakte, $count neue Anfragen';
  }

  @override
  String teachingRemoveContactMutualMessage(String name) {
    return 'Ihr seid dann beide keine Kontakte mehr. $name wird nicht benachrichtigt.';
  }

  @override
  String get teachingContactsEmptyRequests =>
      'Finde Leute über ihren genauen Benutzernamen und schick ihnen eine Kontaktanfrage. Sobald sie annehmen, seid ihr verbunden.';

  @override
  String get teachingReport => 'Melden';

  @override
  String get teachingBlock => 'Blockieren';

  @override
  String get teachingUnblock => 'Blockierung aufheben';

  @override
  String get teachingBlocked => 'Blockiert';

  @override
  String teachingBlockConfirm(String name) {
    return '$name blockieren?';
  }

  @override
  String teachingBlockMessage(String name) {
    return '$name findet dich nicht mehr und kann dir keine Anfragen und Nachrichten mehr schicken. Euer Kontakt und euer Unterricht enden. $name erfährt davon nichts.';
  }

  @override
  String teachingUnblockConfirm(String name) {
    return 'Blockierung von $name aufheben?';
  }

  @override
  String get teachingUnblockMessage =>
      'Ihr könnt euch wieder finden und anfragen. Kontakt und Unterricht kommen nicht von selbst zurück.';

  @override
  String get teachingBlockedPlayers => 'Blockierte Personen';

  @override
  String get teachingBlockedPlayersEmpty => 'Du hast niemanden blockiert.';

  @override
  String teachingReportTitle(String name) {
    return '$name melden';
  }

  @override
  String teachingReportMessageTitle(String name) {
    return 'Nachricht von $name melden';
  }

  @override
  String get teachingReportReasonHarassment => 'Belästigung oder Beleidigung';

  @override
  String get teachingReportReasonSpam => 'Spam';

  @override
  String get teachingReportReasonInappropriate => 'Unangemessene Inhalte';

  @override
  String get teachingReportReasonOther => 'Anderes';

  @override
  String get teachingReportDetails => 'Was ist passiert? (optional)';

  @override
  String get teachingReportAlsoBlock => 'Auch blockieren';

  @override
  String get teachingReportSend => 'Meldung senden';

  @override
  String get teachingReportSent =>
      'Danke. Wir prüfen deine Meldung innerhalb von 24 Stunden.';

  @override
  String get teachingReportFailed =>
      'Die Meldung konnte nicht gesendet werden. Bitte versuche es noch einmal.';

  @override
  String get teachingReportRateLimited =>
      'Du hast heute schon viele Meldungen gesendet. Bitte versuche es morgen wieder.';

  @override
  String get teachingPlayerBlocked =>
      'Du hast diese Person blockiert. Hebe die Blockierung zuerst auf.';

  @override
  String get settingsSectionLanguage => 'Sprache';

  @override
  String get settingsLanguageSystem => 'Wie auf dem Gerät';

  @override
  String get playTitle => 'Spielen';

  @override
  String playCardYourMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du bist in $count Partien am Zug',
      one: 'Du bist in 1 Partie am Zug',
    );
    return '$_temp0';
  }

  @override
  String playCardChallenges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Herausforderungen',
      one: '1 neue Herausforderung',
    );
    return '$_temp0';
  }

  @override
  String get playSectionYourMove => 'Du bist am Zug';

  @override
  String get playSectionTheirMove => 'Gegner am Zug';

  @override
  String get playSectionIncoming => 'Herausforderungen an dich';

  @override
  String get playSectionOutgoing => 'Deine Herausforderungen';

  @override
  String get playSectionEnded => 'Kürzlich beendet';

  @override
  String playDaysPerMove(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage pro Zug',
      one: '1 Tag pro Zug',
    );
    return '$_temp0';
  }

  @override
  String get playYouPlayWhite => 'Du spielst Weiss';

  @override
  String get playYouPlayBlack => 'Du spielst Schwarz';

  @override
  String get playColorDrawn => 'Farben werden ausgelost';

  @override
  String get playAccept => 'Annehmen';

  @override
  String get playDecline => 'Ablehnen';

  @override
  String get playWithdraw => 'Zurückziehen';

  @override
  String get playEmptyTitle => 'Noch keine Partien';

  @override
  String get playEmptyMessage =>
      'Fordere einen Kontakt heraus, als Fernpartie mit Tagen pro Zug oder live mit Uhr.';

  @override
  String get playEmptyAction => 'Kontakte';

  @override
  String get playLoadFailed => 'Deine Partien konnten nicht geladen werden.';

  @override
  String get playOutcomeWon => 'Gewonnen';

  @override
  String get playOutcomeLost => 'Verloren';

  @override
  String get playOutcomeDraw => 'Remis';

  @override
  String get playOutcomeAborted => 'Abgebrochen';

  @override
  String get playOutcomeEnded => 'Beendet';

  @override
  String get playChallengeDeclined => 'Herausforderung abgelehnt';

  @override
  String get playChallengeCancelled => 'Herausforderung zurückgezogen';

  @override
  String get playChallengeExpired => 'Herausforderung abgelaufen';

  @override
  String get playReasonCheckmate => 'durch Matt';

  @override
  String get playReasonStalemate => 'durch Patt';

  @override
  String get playReasonResignation => 'durch Aufgabe';

  @override
  String get playReasonTimeout => 'durch Zeitüberschreitung';

  @override
  String get playReasonAgreement => 'durch Einigung';

  @override
  String get playReasonRepetition => 'durch Stellungswiederholung';

  @override
  String get playReasonFiftyMoves => 'durch die 50-Züge-Regel';

  @override
  String get playReasonInsufficient => 'durch ungenügendes Material';

  @override
  String playLeftDays(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return 'noch $_temp0 $hours Std.';
  }

  @override
  String playLeftHours(int hours, int minutes) {
    return 'noch $hours Std. $minutes Min.';
  }

  @override
  String playLeftMinutes(int minutes) {
    return 'noch $minutes Min.';
  }

  @override
  String playDeadlineDate(String date) {
    return 'bis $date';
  }

  @override
  String get playDeadlinePassed => 'Zeit abgelaufen';

  @override
  String playTheirMove(String name) {
    return '$name ist am Zug';
  }

  @override
  String get playOfferDraw => 'Remis anbieten';

  @override
  String get playDrawOfferedByMe => 'Du hast Remis angeboten.';

  @override
  String playDrawOfferedToMe(String name) {
    return '$name bietet Remis an.';
  }

  @override
  String get playResign => 'Aufgeben';

  @override
  String get playResignConfirm => 'Diese Partie aufgeben?';

  @override
  String playResignMessage(String name) {
    return '$name gewinnt die Partie.';
  }

  @override
  String get playAbort => 'Partie abbrechen';

  @override
  String get playAbortConfirm => 'Diese Partie abbrechen?';

  @override
  String get playAbortMessage => 'Sie zählt nicht und wird nicht gespeichert.';

  @override
  String get playCancel => 'Abbrechen';

  @override
  String get playFlip => 'Brett drehen';

  @override
  String get playMoveFailed =>
      'Der Zug wurde nicht gesendet. Bitte versuche es noch einmal.';

  @override
  String get playMoveIllegal =>
      'Dieser Zug ist hier nicht möglich. Die Partie wurde neu geladen.';

  @override
  String get playMoveStale =>
      'Die Partie ist weitergegangen und wurde neu geladen.';

  @override
  String get playGameOver => 'Die Partie ist zu Ende.';

  @override
  String get playActionFailed =>
      'Das hat nicht geklappt. Bitte versuche es noch einmal.';

  @override
  String get playGameGone => 'Diese Partie gibt es nicht mehr.';

  @override
  String get playAnalyseInLibrary => 'In der Bibliothek analysieren';

  @override
  String playChallengeWaiting(String name) {
    return '$name hat noch nicht geantwortet.';
  }

  @override
  String playChallengesYou(String name) {
    return '$name fordert dich heraus.';
  }

  @override
  String get playChallenge => 'Herausfordern';

  @override
  String playChallengeTitle(String name) {
    return '$name herausfordern';
  }

  @override
  String get playDaysLabel => 'Tage pro Zug';

  @override
  String playDaysOption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get playColorLabel => 'Deine Farbe';

  @override
  String get playColorWhite => 'Weiss';

  @override
  String get playColorBlack => 'Schwarz';

  @override
  String get playColorRandom => 'Zufall';

  @override
  String get playSendChallenge => 'Herausforderung senden';

  @override
  String get playChallengeSent => 'Herausforderung gesendet.';

  @override
  String get playChallengeOpen =>
      'Zwischen euch gibt es schon eine offene Herausforderung.';

  @override
  String get playLimitReached =>
      'Du hast schon 30 offene Partien und Herausforderungen. Beende zuerst eine.';

  @override
  String get playOpponentLimit =>
      'Dieser Kontakt hat gerade zu viele offene Partien.';

  @override
  String get playNotContact => 'Du kannst nur gegen deine Kontakte spielen.';

  @override
  String get playRateLimited => 'Zu viel auf einmal. Bitte warte einen Moment.';

  @override
  String get playShowGame => 'Partie ansehen';

  @override
  String get playShowChallenge => 'Herausforderung ansehen';

  @override
  String get playKindDaily => 'Fernpartie';

  @override
  String get playKindLive => 'Live';

  @override
  String get playTimeControlLabel => 'Bedenkzeit';

  @override
  String get playCategoryBlitz => 'Blitz';

  @override
  String get playCategoryRapid => 'Schnellschach';

  @override
  String get playCategoryClassical => 'Klassisch';

  @override
  String get playLiveChip => 'Live';

  @override
  String playWaitingFor(String name) {
    return 'Warte auf $name';
  }

  @override
  String get playWaitingHint =>
      'Die Herausforderung läuft nach einer Minute ab.';

  @override
  String playSecondsLeft(int seconds) {
    return 'noch $seconds s';
  }

  @override
  String get playBackToList => 'Zurück zu Spielen';

  @override
  String playFirstMoveYou(int seconds) {
    return 'Dein erster Zug: noch $seconds s';
  }

  @override
  String playFirstMoveThem(String name, int seconds) {
    return 'Erster Zug von $name: noch $seconds s';
  }

  @override
  String get playFirstMoveHint => 'Sonst wird die Partie abgebrochen.';

  @override
  String get playReconnecting => 'Verbindung wird wiederhergestellt…';

  @override
  String playLiveChallengeTitle(String name) {
    return '$name fordert dich zu einer Live-Partie heraus';
  }

  @override
  String get playLiveBusy =>
      'Du spielst schon eine Live-Partie oder wartest auf eine Antwort.';

  @override
  String get playOpponentLiveBusy =>
      'Dieser Kontakt spielt gerade eine Live-Partie.';

  @override
  String get playClockWhite => 'Uhr von Weiss';

  @override
  String get playClockBlack => 'Uhr von Schwarz';

  @override
  String get teachingPictureChange => 'Profilbild ändern';

  @override
  String get teachingPictureTitle => 'Profilbild';

  @override
  String get teachingPhotoSection => 'Foto';

  @override
  String get teachingPhotoChoose => 'Foto auswählen';

  @override
  String get teachingPhotoTake => 'Foto aufnehmen';

  @override
  String get teachingPhotoRemove => 'Foto entfernen';

  @override
  String get teachingPhotoHint =>
      'Nur deine Kontakte sehen dein Foto. Wenn du eine Kontaktanfrage annimmst, sieht es auch diese Person. Alle anderen sehen deinen Avatar.';

  @override
  String get teachingAvatarSection => 'Avatar';

  @override
  String get teachingAvatarNone => 'Kein Avatar';

  @override
  String teachingAvatarLabel(int number) {
    return 'Avatar $number';
  }

  @override
  String get teachingPictureFailed =>
      'Das Profilbild konnte nicht gespeichert werden.';

  @override
  String get teachingPhotoInvalid => 'Dieses Bild kann nicht verwendet werden.';

  @override
  String get newGamePlayContact => 'Gegen einen Kontakt spielen';

  @override
  String get newGamePlayContactHint =>
      'Fernpartien oder live mit Uhr, gegen deine Kontakte.';

  @override
  String get playNewChallenge => 'Neue Partie';

  @override
  String get playPickContact => 'Wen forderst du heraus?';

  @override
  String get playNoContacts =>
      'Du hast noch keine Kontakte. Füge zuerst jemanden hinzu.';

  @override
  String get playChallengePending => 'Herausforderung offen';

  @override
  String get playMoveSending => 'Zug wird gesendet…';

  @override
  String get playOfferDrawConfirm => 'Remis anbieten?';

  @override
  String playOfferDrawMessage(String name) {
    return '$name kann annehmen oder ablehnen. Das Angebot gilt bis zum nächsten Zug.';
  }

  @override
  String get playChallengeNotOpen =>
      'Diese Herausforderung ist nicht mehr offen.';

  @override
  String get playDrawOfferNotAllowed => 'Du kannst gerade kein Remis anbieten.';

  @override
  String get playNoDrawOffer => 'Das Remisangebot ist nicht mehr offen.';

  @override
  String get playAbortNotAllowed =>
      'Die Partie kann nicht mehr abgebrochen werden.';

  @override
  String get playProfileRequired =>
      'Lege zuerst dein Profil an, um gegen Kontakte zu spielen.';

  @override
  String get botLeaveMessage => 'Sie wird nicht gespeichert.';

  @override
  String botResignMessage(String name) {
    return '$name gewinnt die Partie.';
  }

  @override
  String get botDeleteMessage => 'Das lässt sich nicht rückgängig machen.';

  @override
  String get teachingPhotoCameraDenied =>
      'Die App hat keinen Zugriff auf die Kamera.';

  @override
  String get teachingPhotoLibraryDenied =>
      'Die App hat keinen Zugriff auf deine Fotos.';

  @override
  String get teachingPhotoOpenSettings => 'Einstellungen';

  @override
  String get teachingPhotoPickFailed =>
      'Das Bild konnte nicht geöffnet werden.';

  @override
  String get teachingPictureRateLimited =>
      'Zu viele Änderungen. Versuche es später wieder.';

  @override
  String get teachingPhotoConfirmTitle => 'Dieses Foto verwenden?';

  @override
  String get teachingPhotoConfirmMessage => 'So sehen dich deine Kontakte.';

  @override
  String get teachingPhotoUse => 'Verwenden';

  @override
  String get teachingThreadOpenGame => 'Zur Partie';

  @override
  String get gameAccountsAddFailed =>
      'Das Konto konnte nicht hinzugefügt werden. Versuch es später noch einmal.';

  @override
  String get gameDetailLeaveHintNoPush =>
      'Du kannst die App verlassen. Die Analyse läuft weiter, du findest sie dann hier.';

  @override
  String rewardsLaneName(String lane) {
    String _temp0 = intl.Intl.selectLogic(lane, {
      'strength': 'Stärke',
      'vision': 'Weitblick',
      'knowledge': 'Wissen',
      'precision': 'Präzision',
      'wisdom': 'Weisheit',
      'battle': 'Kampf',
      'discipline': 'Disziplin',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get teachingAnnotationUnsaved =>
      'Änderungen an den Kommentaren speichern?';

  @override
  String get prepDeleteMessage =>
      'Die Vorbereitung und ihre Linien werden gelöscht. Das lässt sich nicht rückgängig machen.';

  @override
  String get prepImportReplaceMessage =>
      'Die bisherigen Linien und ihre Kommentare gehen verloren.';

  @override
  String get prepUnsavedMessage =>
      'Ohne Speichern gehen deine Änderungen verloren.';

  @override
  String prepDeleteMoveConfirm(String move) {
    return '$move und die Folgezüge löschen?';
  }

  @override
  String prepDeleteMoveMessage(int count) {
    return '$count Züge werden gelöscht, mit ihren Kommentaren.';
  }

  @override
  String get consentAiWithdrawConfirm => 'Zustimmung widerrufen?';

  @override
  String get consentAiWithdrawMessage =>
      'Neue Partien werden nicht mehr analysiert, bis du wieder zustimmst. Deine bisherigen Analysen bleiben.';

  @override
  String get consentAiWithdrawYes => 'Widerrufen';

  @override
  String get consentAiWithdrawCancel => 'Abbrechen';

  @override
  String get pushExplainerPlayTitle => 'Erfahre, wann du am Zug bist';

  @override
  String get pushExplainerPlayBody =>
      'Wir sagen dir Bescheid, wenn dich jemand herausfordert, deine Herausforderung annimmt oder du in einer Partie am Zug bist. Keine Werbung, keine Erinnerungen.';

  @override
  String get pushSettingsOffHint =>
      'Mitteilungen sind ausgeschaltet. Schalte sie ein, damit du erfährst, wann deine Analyse fertig ist und wann du am Zug bist.';

  @override
  String get pushSettingsTurnOn => 'Mitteilungen einschalten';

  @override
  String get playPushOffHint =>
      'Mitteilungen sind ausgeschaltet: Du erfährst nicht, wenn dich jemand herausfordert oder du am Zug bist.';

  @override
  String get contentNotAllowed =>
      'Diese Nachricht ist nicht erlaubt. Bitte bleib freundlich.';

  @override
  String get contentNotAllowedName =>
      'Dieser Name ist nicht erlaubt. Bitte wähle einen anderen.';

  @override
  String rushDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String rushTimeIsUpDuration(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Zeit abgelaufen · $minutes Minuten',
      one: 'Zeit abgelaufen · 1 Minute',
    );
    return '$_temp0';
  }

  @override
  String rushBestDuration(int minutes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Dein Bestwert in $minutes Minuten: $count',
      one: 'Dein Bestwert in 1 Minute: $count',
    );
    return '$_temp0';
  }

  @override
  String get rushCardSubtitleDurations =>
      'So viele Aufgaben wie möglich in 1, 3, 5 oder 10 Minuten.';

  @override
  String get blindTitle => 'Blindaufgaben';

  @override
  String get blindCardSubtitle =>
      'Sieh dir die Stellung ein paar Sekunden an, dann sag die Lösung Zug für Zug.';

  @override
  String get blindIntro =>
      'Die Stellung ist so lange zu sehen, wie du wählst, dann verschwindet sie. Sag deinen Zug: Die Antwort erscheint als Text, dann sagst du den nächsten. Ein falscher Zug ist ein Fehler, nach drei ist Schluss.';

  @override
  String blindSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds Sekunden',
      one: '1 Sekunde',
    );
    return '$_temp0';
  }

  @override
  String get blindMemorize => 'Merk dir die Stellung';

  @override
  String get blindHidden => 'Brett verdeckt. Sag deinen Zug.';

  @override
  String blindLastMove(String move) {
    return 'Letzter Zug: $move';
  }

  @override
  String blindLine(String line) {
    return 'Züge: $line';
  }

  @override
  String blindReply(String move) {
    return 'Antwort: $move';
  }

  @override
  String get blindTypeHint => 'z. B. Sf3';

  @override
  String get blindTypeInvalid => 'Das ist hier kein legaler Zug.';

  @override
  String get blindTypeSend => 'Spielen';

  @override
  String blindWrong(String move) {
    return '$move ist es nicht.';
  }

  @override
  String get blindSolved => 'Gelöst!';

  @override
  String blindResultHeading(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Stellung $seconds Sekunden gezeigt',
      one: 'Stellung 1 Sekunde gezeigt',
    );
    return '$_temp0';
  }

  @override
  String blindBest(int seconds, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Dein Bestwert mit $seconds Sekunden: $count',
      one: 'Dein Bestwert mit 1 Sekunde: $count',
    );
    return '$_temp0';
  }

  @override
  String get blindWhiteToMove => 'Weiss am Zug';

  @override
  String get blindBlackToMove => 'Schwarz am Zug';

  @override
  String get blindCardSubtitleModes =>
      'Sieh dir die Stellung ein paar Sekunden an, dann lös sie aus dem Kopf: mit der Stimme oder auf einem Brett ohne Figuren.';

  @override
  String get blindIntroModes =>
      'Die Stellung ist so lange zu sehen, wie du wählst, dann verschwindet sie. Ein falscher Zug ist ein Fehler, drei beenden die Serie.';

  @override
  String get blindModeSpeak => 'Züge sagen';

  @override
  String get blindModeSpeakHint =>
      'Das Brett verschwindet. Sag jeden Zug, die Antwort erscheint als Text.';

  @override
  String get blindModePieces => 'Figuren verdeckt';

  @override
  String get blindModePiecesHint =>
      'Das Brett bleibt, die Figuren verschwinden. Tipp auf das Feld einer Figur, dann auf das Zielfeld.';

  @override
  String get blindPiecesHidden => 'Figuren verdeckt. Zieh auf dem Brett.';

  @override
  String get blindReady => 'Bereit';

  @override
  String get blindReadyHint =>
      'Schon gemerkt? Tipp auf Bereit: Je schneller du löst, desto mehr Stärke-Punkte.';

  @override
  String blindHiddenEarly(int seconds) {
    return 'Nach $seconds s verdeckt: Tempo bringt mehr Stärke.';
  }

  @override
  String get verifyEmailTitle => 'Bestätige deine E-Mail-Adresse';

  @override
  String verifyEmailBody(String email) {
    return 'Wir haben dir einen Link an $email geschickt. Tippe darauf, um die Adresse zu bestätigen.';
  }

  @override
  String get verifyEmailBodyNoAddress =>
      'Wir haben dir einen Link per E-Mail geschickt. Tippe darauf, um die Adresse zu bestätigen.';

  @override
  String get verifyEmailAutomatic =>
      'Sobald die Adresse bestätigt ist, geht es hier von selbst weiter. Keine Mail da? Schau im Spam-Ordner nach.';

  @override
  String get verifyEmailCheck => 'Ich habe bestätigt';

  @override
  String get verifyEmailNotYet =>
      'Noch nicht bestätigt. Tippe zuerst auf den Link in der Mail.';

  @override
  String get verifyEmailWait =>
      'Warte bitte einen Moment, bevor du einen neuen Link anforderst.';

  @override
  String get verifyEmailOtherAccount => 'Abmelden';

  @override
  String prepSourceTeacher(String name) {
    return 'Von $name';
  }

  @override
  String get prepCopyAsOwn => 'Als eigene Vorbereitung kopieren';

  @override
  String get prepCopiedAsOwn => 'Kopie gespeichert. Die kannst du ändern.';

  @override
  String get teachingStudentPrepsOnlyYours =>
      'Dein Schüler teilt seine eigenen Vorbereitungen nicht. Du siehst nur deine.';

  @override
  String get teachingPrepCreate => 'Vorbereitung erstellen';

  @override
  String get teachingPrepNew => 'Leere Vorbereitung';

  @override
  String get teachingPrepFromMine => 'Aus meinen Vorbereitungen';

  @override
  String get teachingPrepFromMineNone =>
      'Du hast noch keine eigene Vorbereitung mit Zügen.';

  @override
  String get teachingPrepDraftShort => 'Entwurf';

  @override
  String get teachingPrepSharedShort => 'Geteilt';

  @override
  String get teachingPrepTitle => 'Vorbereitung für Schüler';

  @override
  String get teachingPrepDraft => 'Entwurf – nur du siehst sie';

  @override
  String teachingPrepShared(String name) {
    return 'Geteilt – $name trainiert sie';
  }

  @override
  String teachingPrepShare(String name) {
    return 'Mit $name teilen';
  }

  @override
  String teachingPrepSharedToast(String name) {
    return '$name hat die Vorbereitung jetzt.';
  }

  @override
  String get teachingPrepDelete => 'Vorbereitung löschen';

  @override
  String get teachingPrepDeleteConfirm => 'Diese Vorbereitung löschen?';

  @override
  String teachingPrepDeleteMessage(String name) {
    return '$name verliert sie mitsamt dem Trainingsstand.';
  }

  @override
  String get teachingPrepDeleteDraftMessage => 'Der Entwurf ist dann weg.';

  @override
  String get teachingPrepNoLines => 'Füge zuerst Züge hinzu.';

  @override
  String get teachingPrepSide => 'Dein Schüler spielt';

  @override
  String get teachingPrepNotesHint =>
      'Was spielt der Gegner? Worauf soll dein Schüler achten?';

  @override
  String coachCardTitle(String name) {
    return 'Von $name';
  }

  @override
  String get coachCardTitleAny => 'Von deinem Coach';

  @override
  String coachNewCount(int count) {
    return '$count neu';
  }

  @override
  String get coachNew => 'neu';

  @override
  String get coachUpdated => 'aktualisiert';

  @override
  String coachGameAgainst(String name) {
    return 'Partie gegen $name';
  }

  @override
  String coachCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kommentare',
      one: '1 Kommentar',
    );
    return '$_temp0';
  }

  @override
  String coachPrepTitle(String title) {
    return 'Vorbereitung: $title';
  }

  @override
  String coachPrepAgainst(String name) {
    return 'gegen $name';
  }

  @override
  String coachMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere neu',
      one: '1 weiteres neu',
    );
    return '$_temp0';
  }

  @override
  String get tabCoach => 'Coach';

  @override
  String get coachTitle => 'Coach';

  @override
  String get coachManage => 'Verwalten';

  @override
  String get coachFilterAll => 'Alle';

  @override
  String get coachFilterComments => 'Kommentare';

  @override
  String get coachFilterPreps => 'Vorbereitungen';

  @override
  String get coachEmpty =>
      'Noch nichts von deinem Coach. Teile eine Partie, damit er sie kommentieren kann.';

  @override
  String get coachEmptyFiltered => 'Hier ist noch nichts.';

  @override
  String get coachFromTeacher => 'Von deinem Coach';

  @override
  String get coachLoadMore => 'Ältere laden';

  @override
  String teachingCommentOf(int index, int count) {
    return 'Kommentar $index von $count';
  }

  @override
  String get teachingNextComment => 'Nächster Kommentar';

  @override
  String get teachingPreviousComment => 'Vorheriger Kommentar';

  @override
  String get teachingFirstComment => 'Zum ersten Kommentar';

  @override
  String get teachingAllComments => 'Alle Kommentare';

  @override
  String get teachingVariation => 'Vorschlag';

  @override
  String get teachingGameComment => 'Zur Partie';

  @override
  String teachingCommentsBanner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kommentare',
      one: '1 Kommentar',
    );
    return '$name hat $_temp0 geschrieben';
  }

  @override
  String get teachingCommentsRead => 'Lesen';

  @override
  String get teachingCommented => 'Kommentiert';

  @override
  String get teachingCommentedNew => 'Kommentiert · neu';

  @override
  String teachingSuggestionFrom(String name) {
    return 'Vorschlag von $name:';
  }

  @override
  String get prepOwnSection => 'Deine Vorbereitungen';

  @override
  String teachingAnnotationSeen(String name, String date) {
    return 'Veröffentlicht – $name hat sie am $date gelesen';
  }

  @override
  String teachingAnnotationNotSeen(String name) {
    return 'Veröffentlicht – $name hat sie noch nicht gelesen';
  }

  @override
  String teachingPrepSeen(String date) {
    return 'gelesen am $date';
  }

  @override
  String get teachingPrepNotSeen => 'noch nicht gelesen';

  @override
  String get coachPromoTitle => 'Trainierst du mit einem Coach?';

  @override
  String get coachPromoBody =>
      'Verbinde dich mit deinem Coach: Er sieht die Partien, die du mit ihm teilst, kommentiert sie und bereitet dich auf deine Gegner vor. Alles davon findest du hier.';

  @override
  String get coachPromoFind => 'Coach suchen';

  @override
  String get coachPromoTeacher => 'Selbst Coach? Bewirb dich bei uns';

  @override
  String get coachDirectoryTitle => 'Coach finden';

  @override
  String get coachDirectoryIntro =>
      'Trainerinnen und Trainer, die wir geprüft haben. Schick eine Anfrage: Sobald der Coach annimmt, arbeitet ihr hier zusammen.';

  @override
  String get coachDirectoryEmpty => 'Keine Coaches für diese Auswahl';

  @override
  String get coachDirectoryEmptyHint => 'Nimm einen Filter weg.';

  @override
  String get coachFilterLevel => 'Niveau';

  @override
  String get coachFilterAnyLevel => 'Jedes Niveau';

  @override
  String get coachFormatOnline => 'Online';

  @override
  String get coachFormatInPerson => 'Vor Ort';

  @override
  String get coachLevelBeginner => 'Einsteiger';

  @override
  String get coachLevelIntermediate => 'Fortgeschrittene';

  @override
  String get coachLevelClub => 'Vereinsspieler';

  @override
  String get coachLevelAdvanced => 'Leistungsspieler';

  @override
  String get coachAgeKids => 'Kinder';

  @override
  String get coachAgeJuniors => 'Jugendliche';

  @override
  String get coachAgeAdults => 'Erwachsene';

  @override
  String get coachFocusOpenings => 'Eröffnungen';

  @override
  String get coachFocusMiddlegame => 'Mittelspiel';

  @override
  String get coachFocusEndgames => 'Endspiele';

  @override
  String get coachFocusTactics => 'Taktik';

  @override
  String get coachFocusStrategy => 'Strategie';

  @override
  String get coachFocusCalculation => 'Rechnen';

  @override
  String get coachFocusVisualization => 'Visualisierung';

  @override
  String get coachFocusGameAnalysis => 'Partieanalyse';

  @override
  String get coachFocusTournamentPrep => 'Turniervorbereitung';

  @override
  String get coachFocusBlitz => 'Blitz';

  @override
  String get coachHasVideo => 'Mit Begrüssungsvideo';

  @override
  String get coachNotFound => 'Dieser Coach ist nicht mehr gelistet';

  @override
  String get coachFactElo => 'Elo';

  @override
  String get coachFactPeak => 'Höchste Elo';

  @override
  String get coachFactExperience => 'Erfahrung';

  @override
  String get coachSectionAbout => 'Über mich';

  @override
  String get coachSectionApproach => 'So arbeite ich';

  @override
  String get coachSectionLessons => 'Unterricht';

  @override
  String get coachSectionFocus => 'Schwerpunkte';

  @override
  String get coachSectionLicences => 'Trainerlizenzen';

  @override
  String get coachSectionCareer => 'Laufbahn';

  @override
  String get coachSectionAchievements => 'Erfolge';

  @override
  String get coachLanguages => 'Sprachen';

  @override
  String get coachToday => 'heute';

  @override
  String get coachRequest => 'Als Coach anfragen';

  @override
  String get coachRequestSent => 'Anfrage gesendet';

  @override
  String get coachIsYours => 'Dein Coach';

  @override
  String get coachNeedsProfile =>
      'Für eine Anfrage brauchst du zuerst einen Benutzernamen.';

  @override
  String get coachChooseHandle => 'Benutzernamen wählen';

  @override
  String coachCardElo(int rating) {
    return 'Elo $rating';
  }

  @override
  String coachSinceYear(String year) {
    return 'seit $year';
  }

  @override
  String coachYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Jahre',
      one: '1 Jahr',
    );
    return '$_temp0';
  }

  @override
  String coachRequestSentHint(String name) {
    return 'Sobald $name annimmt, findest du hier die Kontaktdaten.';
  }

  @override
  String coachContactNone(String name) {
    return '$name hat keine Kontaktdaten hinterlegt. Schreibt euch über eure geteilten Partien.';
  }

  @override
  String get coachFindMore => 'Weitere Coaches finden';

  @override
  String get coachFindMoreHint =>
      'Du kannst mehrere Coaches haben. Eine geteilte Partie sehen alle.';

  @override
  String get coachRequested => 'Angefragt';

  @override
  String get coachManageLessons => 'Teilen und Unterricht verwalten';

  @override
  String get teachingShareGameSwitch => 'Mit meinen Coaches teilen';

  @override
  String get teachingFormerStudents => 'Frühere Schüler';

  @override
  String teachingEndedReadOnlyTeacher(String name) {
    return 'Der Unterricht mit $name ist beendet. Du siehst weiter die geteilten Partien, deine Kommentare und Vorbereitungen, ändern kannst du nichts mehr.';
  }

  @override
  String get teachingEndedNoChanges =>
      'Der Unterricht ist beendet: nur noch lesen.';

  @override
  String get teachingAnnotationsView => 'Deine Kommentare';

  @override
  String get inviteFriends => 'Freunde einladen';

  @override
  String get inviteFriendsHint =>
      'Sie legen kostenlos ein Konto an und probieren aus.';

  @override
  String get inviteShareCardTitle => 'Spiel mit mir';

  @override
  String get inviteShareCardHint =>
      'Link öffnen oder in der App bei „Hat dich jemand eingeladen?“ den Code eingeben, dann sind wir gleich Kontakte.';

  @override
  String inviteShareText(String code, String url) {
    return 'Spiel mit mir auf Bogner Chess! Das Konto ist kostenlos, mein Einladungscode: $code. $url';
  }

  @override
  String get invitedByTitle => 'Hat dich jemand eingeladen?';

  @override
  String get invitedByBody =>
      'Füg die Einladung ein oder gib den Code ein, dann seid ihr gleich Kontakte.';

  @override
  String get invitedByNeedsProfile =>
      'Leg zuerst deinen Benutzernamen an, dann seid ihr gleich Kontakte.';

  @override
  String get invitedByCreateProfile => 'Benutzernamen anlegen';

  @override
  String get invitedByNoOne => 'Niemand';

  @override
  String get invitedByConfirm => 'Bestätigen';

  @override
  String invitedByDone(String name) {
    return 'Du und $name seid jetzt Kontakte.';
  }

  @override
  String get invitedByTooLate =>
      'Das geht nur in den ersten 30 Tagen nach der Anmeldung.';

  @override
  String get invitedByAlreadyClaimed =>
      'Du hast schon jemand anderen angegeben.';

  @override
  String get inviteCodeLabel => 'Einladungscode';

  @override
  String get invitedByPaste => 'Einladung einfügen';

  @override
  String get invitedByCodeHint => 'Code, z. B. K7QX2M';

  @override
  String get invitedByNoCode =>
      'In der Zwischenablage ist keine Einladung. Gib den Code ein.';

  @override
  String get invitedByUnknownCode => 'Diesen Code gibt es nicht.';

  @override
  String get invitedByOwnCode => 'Das ist dein eigener Code.';

  @override
  String invitedByFound(String name) {
    return '$name hat dich eingeladen.';
  }

  @override
  String get invitedByOtherCode => 'Anderer Code';
}
