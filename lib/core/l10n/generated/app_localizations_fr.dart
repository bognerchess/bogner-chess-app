// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Bogner Chess';

  @override
  String get tabGames => 'Parties';

  @override
  String get tabNewGame => 'Nouvelle partie';

  @override
  String get tabSettings => 'Réglages';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonErrorTitle => 'Un problème est survenu';

  @override
  String get commonErrorMessage => 'Vérifie ta connexion et réessaie.';

  @override
  String get commonPlaceholderMessage => 'Cet écran n’est pas encore prêt.';

  @override
  String get notFoundTitle => 'Page introuvable';

  @override
  String get notFoundMessage => 'Ce lien ne mène nulle part dans l’app.';

  @override
  String get notFoundAction => 'Vers mes parties';

  @override
  String get libraryTitle => 'Parties';

  @override
  String get libraryEmptyTitle => 'Pas encore de parties';

  @override
  String get libraryEmptyMessage =>
      'Saisis une partie ou importe un PGN pour la faire analyser.';

  @override
  String get libraryEmptyAction => 'Nouvelle partie';

  @override
  String get libraryGameTitle => 'Partie';

  @override
  String get newGameTitle => 'Nouvelle partie';

  @override
  String get newGameEnterMoves => 'Saisir les coups';

  @override
  String get newGameEnterMovesHint =>
      'Rejoue la partie sur l’échiquier, coup par coup.';

  @override
  String get newGameImportPgn => 'Importer un PGN';

  @override
  String get newGameImportPgnHint => 'Colle le texte ou ouvre un fichier PGN.';

  @override
  String get entryTitle => 'Saisir les coups';

  @override
  String get importTitle => 'Importer un PGN';

  @override
  String get reviewTitle => 'Analyse';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsLegal => 'Confidentialité et conditions';

  @override
  String get settingsAbout => 'À propos et licences';

  @override
  String settingsVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get accountTitle => 'Compte';

  @override
  String get legalTitle => 'Confidentialité et conditions';

  @override
  String get aboutTitle => 'À propos et licences';

  @override
  String get consentAiTitle => 'Coach IA';

  @override
  String get signInTitle => 'Connexion';

  @override
  String get metadataTitle => 'Détails de la partie';

  @override
  String get metadataSave => 'Enregistrer';

  @override
  String get metadataSaveNeedsColor => 'Choisis la couleur que tu as jouée.';

  @override
  String get metadataSaveNeedsFix => 'Vérifie les champs marqués.';

  @override
  String get metadataColorLabel => 'Ma couleur';

  @override
  String get metadataColorWhite => 'Blancs';

  @override
  String get metadataColorBlack => 'Noirs';

  @override
  String get metadataResultLabel => 'Résultat';

  @override
  String get metadataResultUnknown => 'Inconnu';

  @override
  String get metadataResultWhiteWinsA11y => 'Les Blancs ont gagné, 1-0';

  @override
  String get metadataResultBlackWinsA11y => 'Les Noirs ont gagné, 0-1';

  @override
  String get metadataResultDrawA11y => 'Nulle, un demi-point chacun';

  @override
  String get metadataOutcomeWin => 'Tu as gagné.';

  @override
  String get metadataOutcomeLoss => 'Tu as perdu.';

  @override
  String get metadataOutcomeDraw => 'Nulle.';

  @override
  String get metadataPlayersLabel => 'Joueurs';

  @override
  String get metadataOpponentName => 'Adversaire';

  @override
  String get metadataPlayerName => 'Ton nom';

  @override
  String get metadataRatingLabel => 'Elo';

  @override
  String get metadataPlayerRatingA11y => 'Ton classement Elo';

  @override
  String get metadataOpponentRatingA11y => 'Classement Elo de l’adversaire';

  @override
  String get metadataWhiteRatingA11y => 'Classement Elo des Blancs';

  @override
  String get metadataBlackRatingA11y => 'Classement Elo des Noirs';

  @override
  String get metadataRatingHint =>
      'Avec ton Elo, le coach explique à ton niveau. Un classement en ligne ou une estimation suffit.';

  @override
  String get metadataDateLabel => 'Date';

  @override
  String get metadataDateUnknown => 'Inconnue';

  @override
  String get metadataDateClear => 'Effacer la date';

  @override
  String get metadataDateFuture => 'Cette date est dans le futur.';

  @override
  String get metadataEventLabel => 'Tournoi';

  @override
  String get metadataEventHint => 'p. ex. Championnat du club';

  @override
  String get metadataTimeControlLabel => 'Cadence';

  @override
  String get metadataTimeControlClassical => 'Classique';

  @override
  String get metadataTimeControlRapid => 'Rapide';

  @override
  String get metadataTimeControlBlitz => 'Blitz';

  @override
  String get metadataTimeControlBullet => 'Bullet';

  @override
  String get metadataTimeControlOther => 'Autre';

  @override
  String get metadataTimeControlDetail => 'Minutes + incrément';

  @override
  String get metadataTimeControlDetailHint => 'p. ex. 90+30';

  @override
  String metadataRatingError(int min, int max) {
    return '$min–$max';
  }

  @override
  String get aboutDescription =>
      'Bogner Chess t’aide à apprendre de tes propres parties. Saisis une partie sur l’échiquier ou importe un PGN, fais-la analyser sur bognerchess.com et revois-la avec les commentaires du coach IA.';

  @override
  String get aboutNotAffiliated =>
      'Bogner Chess n’est ni affilié à Lichess ni soutenu par Lichess. L’app utilise des logiciels libres publiés par le projet Lichess.';

  @override
  String get aboutFreeSoftwareNotice =>
      'Copyright © 2026 les auteurs de Bogner Chess. Cette app est un logiciel libre : tu peux la redistribuer et la modifier selon les termes de la GNU General Public License, version 3 ou toute version ultérieure. Elle est fournie sans aucune garantie.';

  @override
  String get aboutSourceForBuild => 'Code source de cette version';

  @override
  String get aboutGplLicence => 'GNU General Public License v3';

  @override
  String get aboutGplLicenceHint => 'Texte complet de la licence, en anglais';

  @override
  String get aboutAppStorePermission =>
      'Autorisation supplémentaire pour les app stores';

  @override
  String get aboutAppStorePermissionDraft => 'Brouillon, pas encore en vigueur';

  @override
  String get aboutAppStorePermissionDraftBanner =>
      'Ce texte est un brouillon. Il n’accorde aucun droit tant que le titulaire des droits d’auteur n’a pas publié la version définitive. D’ici là, seule la GNU General Public License s’applique.';

  @override
  String get aboutThirdPartyNotices => 'Mentions de tiers';

  @override
  String get aboutThirdPartyNoticesHint =>
      'Pièces d’échecs et code source d’autres projets';

  @override
  String get aboutOpenSourceLicences => 'Licences open source';

  @override
  String get aboutOpenSourceLicencesHint =>
      'Les paquets avec lesquels cette app est construite';

  @override
  String get aboutLinkFailed => 'Impossible d’ouvrir le lien.';

  @override
  String get aboutDocumentLoadFailed =>
      'Impossible de charger ce texte. Il fait aussi partie du code source de cette app.';

  @override
  String get importPasteButton => 'Coller depuis le presse-papiers';

  @override
  String get importOpenFileButton => 'Ouvrir un fichier…';

  @override
  String get importFieldLabel => 'PGN ou coups';

  @override
  String get importFieldHint => '1. e4 e5 2. Nf3 Nc6 3. Bb5…';

  @override
  String get importClear => 'Effacer';

  @override
  String get importEmptyHint =>
      'Colle une partie d’une autre app d’échecs, ouvre un fichier PGN ou tape les coups. Les tags comme [White \"…\"] sont facultatifs.';

  @override
  String get importChecking => 'Vérification des coups…';

  @override
  String get importClipboardEmpty =>
      'Le presse-papiers ne contient pas de texte.';

  @override
  String get importFileUnreadable => 'Impossible de lire ce fichier.';

  @override
  String get importErrorTitleGame => 'Impossible d’importer cette partie';

  @override
  String get importErrorTitleText => 'Impossible d’importer ce texte';

  @override
  String get importErrorTooLarge =>
      'Le texte est trop volumineux. Tu peux importer au maximum 2 Mo à la fois.';

  @override
  String importErrorTooManyGames(int max) {
    return 'Ce texte contient plus de $max parties. Importe un fichier plus petit.';
  }

  @override
  String get importErrorNoGames =>
      'Aucune partie d’échecs trouvée dans ce texte. Une partie ressemble à ceci : 1. e4 e5 2. Nf3 Nc6';

  @override
  String get importErrorNoMoves => 'Cette partie ne contient aucun coup.';

  @override
  String get importErrorCustomStart =>
      'Cette partie commence à partir d’une position préparée (FEN). Pour l’instant, seules les parties qui partent de la position initiale peuvent être importées.';

  @override
  String importErrorVariant(String variant) {
    return 'C’est une partie de $variant. Seuls les échecs classiques peuvent être importés.';
  }

  @override
  String importErrorIllegalMove(String move) {
    return '$move n’est pas un coup légal dans cette position.';
  }

  @override
  String importErrorAmbiguousMove(String move) {
    return '$move est ambigu : plusieurs pièces peuvent jouer ce coup. Ajoute la colonne ou la rangée de départ, comme dans Nbd7.';
  }

  @override
  String importErrorUnreadable(String token) {
    return '« $token » n’est pas un coup d’échecs.';
  }

  @override
  String get importErrorUnreadableHint =>
      'Les coups utilisent les lettres anglaises des pièces K, Q, R, B et N.';

  @override
  String get importErrorUnterminatedComment =>
      'Un commentaire ouvert par une accolade n’est jamais fermé.';

  @override
  String get importErrorUnterminatedVariation =>
      'Une variante ouverte par une parenthèse n’est jamais fermée.';

  @override
  String importErrorWhereLine(int line) {
    return 'Ligne $line';
  }

  @override
  String importErrorWhereLineMove(int line, int number) {
    return 'Ligne $line, au coup $number';
  }

  @override
  String get importErrorFixHint =>
      'Corrige le texte ci-dessus. Il est revérifié pendant que tu tapes.';

  @override
  String importGamesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties trouvées',
      one: '1 partie trouvée',
    );
    return '$_temp0';
  }

  @override
  String get importChooseGame => 'Choisis la partie que tu veux importer.';

  @override
  String get importGameNotImportable => 'Impossible à importer';

  @override
  String get importChooseAnother => 'Choisir une autre partie';

  @override
  String get importPreviewTitle => 'Prête à importer';

  @override
  String importPlayers(String white, String black) {
    return '$white – $black';
  }

  @override
  String get importPlayerWhite => 'Blancs';

  @override
  String get importPlayerBlack => 'Noirs';

  @override
  String importMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coups',
      one: '1 coup',
    );
    return '$_temp0';
  }

  @override
  String get importResultOpen => 'Sans résultat';

  @override
  String get importFinalPosition => 'Position finale';

  @override
  String get importWarningVariations =>
      'Les variantes ont été supprimées. Seule la ligne principale est importée.';

  @override
  String get importWarningComments =>
      'Les commentaires et les symboles d’annotation ont été supprimés.';

  @override
  String get importContinue => 'Continuer';

  @override
  String get entryFlipBoard => 'Retourner l’échiquier';

  @override
  String get entryMoreOptions => 'Plus d’options';

  @override
  String get entryAutoQueen => 'Toujours promouvoir en dame';

  @override
  String get entryUndo => 'Annuler';

  @override
  String get entryRedo => 'Avancer';

  @override
  String get entryDone => 'Terminé';

  @override
  String get entryMoveListEmpty => 'Joue le premier coup sur l’échiquier.';

  @override
  String get entryMoveListStart => 'Début';

  @override
  String entryMoveSemantics(int number, String side, String san) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Blancs',
      'other': 'Noirs',
    });
    return '$number. $_temp0, $san';
  }

  @override
  String entryStatusToMove(int number, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Trait aux Blancs',
      'other': 'Trait aux Noirs',
    });
    return 'Coup $number · $_temp0';
  }

  @override
  String entryStatusCheckmate(String winner) {
    String _temp0 = intl.Intl.selectLogic(winner, {
      'white': 'Les Blancs gagnent',
      'other': 'Les Noirs gagnent',
    });
    return 'Échec et mat · $_temp0';
  }

  @override
  String get entryStatusStalemate => 'Pat · nulle';

  @override
  String get entryStatusInsufficientMaterial => 'Nulle · matériel insuffisant';

  @override
  String entryOverwriteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Remplacer les $count coups suivants ?',
      one: 'Remplacer le coup suivant ?',
    );
    return '$_temp0';
  }

  @override
  String entryOverwriteMessage(String newSan, String oldSan) {
    return '$newSan n’est pas le coup que tu avais saisi ici ($oldSan). Tout à partir de $oldSan sera supprimé.';
  }

  @override
  String get entryOverwriteConfirm => 'Remplacer';

  @override
  String get entryOverwriteCancel => 'Garder les coups';

  @override
  String get entrySavedAsDraft => 'Enregistrée comme brouillon';

  @override
  String boardSquareEmpty(String square) {
    return '$square, vide';
  }

  @override
  String boardSquarePiece(String square, String piece) {
    String _temp0 = intl.Intl.selectLogic(piece, {
      'whiteKing': 'roi blanc',
      'whiteQueen': 'dame blanche',
      'whiteRook': 'tour blanche',
      'whiteBishop': 'fou blanc',
      'whiteKnight': 'cavalier blanc',
      'whitePawn': 'pion blanc',
      'blackKing': 'roi noir',
      'blackQueen': 'dame noire',
      'blackRook': 'tour noire',
      'blackBishop': 'fou noir',
      'blackKnight': 'cavalier noir',
      'other': 'pion noir',
    });
    return '$square, $_temp0';
  }

  @override
  String boardPromoteTo(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'queen': 'dame',
      'rook': 'tour',
      'bishop': 'fou',
      'other': 'cavalier',
    });
    return 'Promouvoir en $_temp0';
  }

  @override
  String get boardCancelPromotion => 'Annuler la promotion';

  @override
  String get signInTagline =>
      'Saisis ou importe tes parties, fais-les analyser et revois-les avec les commentaires du coach.';

  @override
  String get signInPrimary => 'Se connecter avec un e-mail';

  @override
  String get signInRegister => 'Nouveau ici ? Crée un compte avec ton e-mail';

  @override
  String get signInApple => 'Continuer avec Apple';

  @override
  String get signInGoogle => 'Continuer avec Google';

  @override
  String get signInOr => 'ou';

  @override
  String get signInSameAccount =>
      'Le même compte fonctionne sur bognerchess.com.';

  @override
  String get signInLegal =>
      'En te connectant, tu acceptes les conditions d’utilisation.';

  @override
  String get signInBusy => 'En attente de la page de connexion…';

  @override
  String get signInErrorOfflineTitle => 'Pas de connexion';

  @override
  String get signInErrorOfflineMessage =>
      'La page de connexion est inaccessible. Vérifie ta connexion internet et réessaie.';

  @override
  String get signInErrorTitle => 'La connexion a échoué';

  @override
  String get signInErrorMessage =>
      'Un problème est survenu de notre côté. Réessaie dans un instant.';

  @override
  String get signInVerifyTitle => 'Confirme ton adresse e-mail';

  @override
  String get signInVerifyBody =>
      'Nous t’avons envoyé un e-mail avec un lien de confirmation. Ouvre le lien (il peut s’ouvrir dans Safari, ce n’est pas grave), puis reviens ici et connecte-toi.';

  @override
  String get signInVerifyAction => 'J’ai confirmé – me connecter';

  @override
  String reviewSideName(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Blancs',
      'other': 'Noirs',
    });
    return '$_temp0';
  }

  @override
  String reviewAccuracySemantics(String side, String value) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Blancs',
      'other': 'Noirs',
    });
    return 'Précision des $_temp0 : $value pour cent';
  }

  @override
  String get reviewMenu => 'Options de l’échiquier';

  @override
  String get reviewShowBestArrow => 'Montrer le meilleur coup';

  @override
  String get reviewShowPlayedArrow => 'Montrer le coup joué';

  @override
  String get reviewFlipBoard => 'Retourner l’échiquier';

  @override
  String get reviewGoToStart => 'Aller au début';

  @override
  String get reviewPreviousMove => 'Coup précédent';

  @override
  String get reviewNextMove => 'Coup suivant';

  @override
  String get reviewGoToEnd => 'Aller à la fin';

  @override
  String get reviewPreviousMoment => 'Moment clé précédent';

  @override
  String get reviewNextMoment => 'Moment clé suivant';

  @override
  String get reviewTabCoach => 'Coach';

  @override
  String get reviewTabMoves => 'Coups';

  @override
  String get reviewTabSummary => 'Bilan';

  @override
  String reviewClassification(String classification) {
    String _temp0 = intl.Intl.selectLogic(classification, {
      'book': 'Coup théorique',
      'best': 'Meilleur coup',
      'good': 'Bon coup',
      'inaccuracy': 'Imprécision',
      'mistake': 'Erreur',
      'blunder': 'Gaffe',
      'strong': 'Coup fort',
      'other': 'Coup',
    });
    return '$_temp0';
  }

  @override
  String reviewTheme(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'opening': 'Ouverture',
      'development': 'Développement',
      'centralBreak': 'Rupture centrale',
      'kingSafety': 'Sécurité du roi',
      'tactics': 'Tactique',
      'hangingPiece': 'Pièce en prise',
      'calculation': 'Calcul',
      'pieceActivity': 'Activité des pièces',
      'pawnStructure': 'Structure de pions',
      'endgame': 'Finale',
      'materialConversion': 'Convertir un avantage',
      'other': 'Échecs',
    });
    return '$_temp0';
  }

  @override
  String get reviewEvalEqual => 'Position égale';

  @override
  String reviewEvalSlight(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Les Blancs sont légèrement mieux',
      'other': 'Les Noirs sont légèrement mieux',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalClear(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Les Blancs sont nettement mieux',
      'other': 'Les Noirs sont nettement mieux',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalWinning(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Les Blancs sont gagnants',
      'other': 'Les Noirs sont gagnants',
    });
    return '$_temp0';
  }

  @override
  String reviewEvalMate(int count, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Blancs',
      'other': 'Noirs',
    });
    return 'Mat en $count pour les $_temp0';
  }

  @override
  String reviewEvalCheckmate(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Échec et mat. Les Blancs gagnent',
      'black': 'Échec et mat. Les Noirs gagnent',
      'other': 'Échec et mat',
    });
    return '$_temp0';
  }

  @override
  String reviewMomentCounter(int index, int total) {
    return 'Moment clé $index sur $total';
  }

  @override
  String get reviewCoachAiNote => 'Généré par IA. Peut contenir des erreurs.';

  @override
  String get reviewThumbUp => 'Utile';

  @override
  String get reviewThumbDown => 'Pas utile';

  @override
  String get reviewFeedbackFailed => 'Impossible d’enregistrer ton avis.';

  @override
  String reviewShowLine(String label) {
    return 'Montrer la variante : $label';
  }

  @override
  String reviewFactBetterWas(String san) {
    return '$san était meilleur.';
  }

  @override
  String get reviewStartPositionTitle => 'Les moments décisifs';

  @override
  String get reviewStartPositionHint =>
      'Le coach a choisi les moments qui ont décidé de cette partie. Fais-les défiler, ou parcours chaque coup.';

  @override
  String get reviewFirstMoment => 'Premier moment clé';

  @override
  String get reviewOpenSummary => 'Voir tes leçons';

  @override
  String reviewLineKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bestLine': 'Meilleure suite',
      'refutation': 'Pourquoi le coup échoue',
      'alternative': 'Une autre bonne option',
      'other': 'Variante',
    });
    return '$_temp0';
  }

  @override
  String get reviewLineBack => 'Retour à la partie';

  @override
  String get reviewLinePrevious => 'Coup précédent de la variante';

  @override
  String get reviewLineNext => 'Coup suivant de la variante';

  @override
  String get reviewMoveHasComment => 'avec commentaire du coach';

  @override
  String get reviewLessonsTitle => 'À retenir';

  @override
  String reviewLessonEvidence(String label) {
    return 'Coup $label';
  }

  @override
  String get reviewLessonsEmpty => 'Il n’y a pas de leçons pour cette partie.';

  @override
  String get reviewQualityTitle => 'Qualité des coups';

  @override
  String get reviewAccuracy => 'Précision';

  @override
  String get reviewGraphLabel => 'Courbe d’évaluation';

  @override
  String get reviewUpdateBanner => 'Mets l’app à jour pour voir cette analyse.';

  @override
  String get reviewInvalidMessage => 'Impossible de lire cette analyse.';

  @override
  String get reviewStartPosition => 'Position de départ';

  @override
  String get reviewLoading => 'Chargement de l’analyse';

  @override
  String get legalPrivacyPolicy => 'Politique de confidentialité';

  @override
  String get legalTerms => 'Conditions d’utilisation';

  @override
  String get legalDraftLabel => 'BROUILLON';

  @override
  String get legalDraftHint =>
      'Ce texte est provisoire et n’a pas fait l’objet d’une vérification juridique.';

  @override
  String get legalNotPublishedTitle => 'Pas encore disponible';

  @override
  String get legalNotPublishedMessage =>
      'Ce texte n’a pas encore été publié. Tu le trouveras sur bognerchess.com.';

  @override
  String get legalOfflineTitle => 'Tu es hors ligne';

  @override
  String get legalOfflineMessage =>
      'Le texte est chargé depuis le serveur pour être toujours à jour. Connecte-toi à internet et réessaie.';

  @override
  String get legalLoading => 'Chargement du texte';

  @override
  String legalVersionLine(int version, String date) {
    return 'Version $version · $date';
  }

  @override
  String get legalEnglishOnly =>
      'Ce texte n’est disponible qu’en anglais pour le moment.';

  @override
  String get consentAiClose => 'Fermer';

  @override
  String get consentAiLoading => 'Chargement du texte';

  @override
  String consentAiProvider(String provider) {
    return 'Les commentaires d’analyse sont générés par $provider.';
  }

  @override
  String get consentAiProviderUnnamed =>
      'Les commentaires d’analyse sont générés par un modèle de langage IA d’un fournisseur externe.';

  @override
  String get consentAiSentTitle => 'Ce qui est envoyé au fournisseur d’IA';

  @override
  String get consentAiSentMoves => 'Les coups de la partie';

  @override
  String get consentAiSentPositions => 'Les positions sur l’échiquier';

  @override
  String get consentAiSentEvaluations =>
      'Les évaluations et les meilleures variantes du moteur d’échecs';

  @override
  String get consentAiSentColour => 'La couleur que tu as jouée';

  @override
  String get consentAiSentRatingBand =>
      'Une fourchette Elo approximative, pour que les explications soient à ton niveau';

  @override
  String get consentAiNotSentTitle => 'Ce qui n’est jamais envoyé';

  @override
  String get consentAiNotSentName => 'Ton nom et celui de ton adversaire';

  @override
  String get consentAiNotSentEmail => 'Ton adresse e-mail';

  @override
  String get consentAiNotSentAccount =>
      'Ton compte ou tout ce qui permet de l’identifier';

  @override
  String get consentAiNotSentEvent =>
      'Le tournoi, le lieu et la date de la partie';

  @override
  String get consentAiAgree => 'Accepter et continuer';

  @override
  String get consentAiNotNow => 'Pas maintenant';

  @override
  String get consentAiSaveFailed =>
      'Impossible d’enregistrer ton consentement. Vérifie ta connexion et réessaie.';

  @override
  String get consentAiAlreadyAgreed => 'Tu as accepté cette version.';

  @override
  String get consentAiWithdraw => 'Retirer le consentement';

  @override
  String get consentAiOfflineTitle => 'Tu es hors ligne';

  @override
  String get consentAiOfflineMessage =>
      'Le consentement ne peut être donné qu’en ligne, car le serveur doit le connaître avant qu’une partie soit analysée. Ta partie reste enregistrée sur cet appareil.';

  @override
  String get consentAiErrorMessage =>
      'Impossible de charger le texte de consentement. Réessaie.';

  @override
  String get consentAiUnavailableTitle => 'Pas encore disponible';

  @override
  String get consentAiUnavailableMessage =>
      'Le texte de consentement pour l’analyse IA n’est pas encore disponible. Tes parties sont enregistrées ; réessaie plus tard.';

  @override
  String get consentAnalyticsTitle => 'Aider à améliorer l’app ?';

  @override
  String get consentAnalyticsBody =>
      'L’app peut-elle envoyer des statistiques d’utilisation et des rapports de plantage ? Ils nous montrent quels écrans sont utilisés et où l’app plante. Ils ne contiennent jamais tes parties, tes coups ni ton nom.';

  @override
  String get consentAnalyticsFootnote =>
      'C’est désactivé tant que tu ne l’autorises pas, et tu peux le changer à tout moment dans les réglages. Cela couvre aussi les rapports de plantage.';

  @override
  String get consentAnalyticsAllow => 'Autoriser';

  @override
  String get consentAnalyticsDecline => 'Non merci';

  @override
  String get settingsAccountSignedIn => 'Connecté';

  @override
  String get settingsSectionAnalyses => 'Analyses';

  @override
  String get settingsSectionBoard => 'Échiquier';

  @override
  String get settingsSectionEntry => 'Saisie des coups';

  @override
  String get settingsSectionPrivacy => 'Tes données';

  @override
  String get settingsAutoQueenHint =>
      'Saute le choix de la pièce quand un pion atteint la dernière rangée.';

  @override
  String get settingsAnalytics =>
      'Statistiques d’utilisation et rapports de plantage';

  @override
  String get settingsAnalyticsHint =>
      'Nous aide à améliorer l’app. Ne contient jamais tes parties ni ton nom.';

  @override
  String get settingsAiConsent => 'Consentement à l’analyse IA';

  @override
  String settingsAiConsentAgreed(int version) {
    return 'Accepté (version $version)';
  }

  @override
  String get settingsAiConsentNewVersion => 'Le texte a changé. Relis-le.';

  @override
  String get settingsAiConsentNotYet =>
      'Pas encore accepté. On te le demandera avant ta première analyse.';

  @override
  String get settingsAiConsentUnknown => 'Impossible de charger le statut.';

  @override
  String get settingsAiConsentLoading => 'Chargement…';

  @override
  String get settingsAiConsentReview => 'Voir';

  @override
  String get settingsUsageToday => 'Aujourd’hui';

  @override
  String get settingsUsageMonth => 'Ce mois-ci';

  @override
  String settingsUsageOf(int used, int limit) {
    return '$used sur $limit';
  }

  @override
  String settingsUsageCount(int used) {
    String _temp0 = intl.Intl.pluralLogic(
      used,
      locale: localeName,
      other: '$used analyses',
      one: '1 analyse',
    );
    return '$_temp0';
  }

  @override
  String settingsUsageResetsAt(String time) {
    return 'Remise à zéro à $time.';
  }

  @override
  String settingsUsageResetsOn(String date) {
    return 'Remise à zéro le $date.';
  }

  @override
  String get settingsUsageLimitReached => 'Limite atteinte.';

  @override
  String get settingsUsageUnlimited => 'Illimité';

  @override
  String settingsUsageQueued(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count analyses en cours',
      one: '1 analyse en cours',
    );
    return '$_temp0 (au maximum $max à la fois)';
  }

  @override
  String get settingsUsageError => 'Impossible de charger les chiffres.';

  @override
  String get settingsUsageLoading => 'Chargement du quota d’analyses';

  @override
  String get settingsBoardPieces => 'Pièces';

  @override
  String get settingsBoardColors => 'Couleurs de l’échiquier';

  @override
  String get settingsBoardColorsBrown => 'Marron';

  @override
  String get settingsBoardColorsBlue => 'Bleu';

  @override
  String get settingsBoardColorsGreen => 'Vert';

  @override
  String get settingsBoardColorsOlive => 'Olive';

  @override
  String settingsBoardPreviewLabel(String pieces, String colours) {
    return 'Aperçu de l’échiquier : pièces $pieces, $colours';
  }

  @override
  String get updateRequiredTitle => 'Mets l’app à jour';

  @override
  String get updateRequiredMessage =>
      'Cette version de Bogner Chess n’est plus prise en charge. Installe la version actuelle pour continuer. Tes parties et tes brouillons sont conservés.';

  @override
  String get updateRequiredAction => 'Ouvrir l’App Store';

  @override
  String get accountSameAccount =>
      'C’est ton compte bognerchess.com. L’app et le site le partagent : la même connexion, les mêmes parties.';

  @override
  String get accountEmailNotVerified =>
      'Ton adresse e-mail n’est pas encore confirmée. Ouvre le lien dans l’e-mail que nous t’avons envoyé.';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountSignOutHint =>
      'Les parties que tu n’as pas encore envoyées restent sur cet appareil.';

  @override
  String get accountSignOutConfirmTitle => 'Se déconnecter ?';

  @override
  String get accountSignOutConfirmMessage =>
      'Tes parties restent dans ton compte. Les brouillons que tu n’as pas encore envoyés restent sur cet appareil et seront là quand tu te reconnecteras.';

  @override
  String get accountCancel => 'Annuler';

  @override
  String get accountBack => 'Retour';

  @override
  String get accountDeleteSection => 'Supprimer le compte';

  @override
  String get accountDeleteTeaser =>
      'Supprime ton compte bognerchess.com avec toutes tes parties et analyses, dans l’app et sur le site.';

  @override
  String get accountDelete => 'Supprimer le compte…';

  @override
  String get accountDeleteTitle => 'Supprimer le compte';

  @override
  String get accountDeleteSameAccountTitle =>
      'Tu supprimes ainsi ton compte bognerchess.com';

  @override
  String get accountDeleteSameAccountBody =>
      'L’app n’a pas de compte à elle. Tu te connectes avec ton compte bognerchess.com, et c’est ce compte qui est supprimé : tu perds aussi l’accès au site, pas seulement à cette app.';

  @override
  String get accountDeleteWhatGoesTitle => 'Ce qui est supprimé';

  @override
  String get accountDeleteGoesGames =>
      'Toutes tes parties, analyses et commentaires du coach';

  @override
  String get accountDeleteGoesProfile =>
      'Ton profil et ta connexion ; tes données personnelles sont anonymisées';

  @override
  String get accountDeleteGoesDevice =>
      'Tout ce que l’app a enregistré sur cet appareil, brouillons compris';

  @override
  String get accountDeleteWhatStaysTitle => 'Ce que nous devons conserver';

  @override
  String get accountDeleteStaysInvoices =>
      'Les factures payées, aussi longtemps que la loi nous oblige à les conserver';

  @override
  String get accountDeleteGoodToKnowTitle => 'Avant de continuer';

  @override
  String get accountDeleteIrreversible =>
      'C’est irréversible. Personne ne peut restaurer un compte supprimé, pas même notre support.';

  @override
  String get accountDeleteMayBeBlocked =>
      'Les comptes avec un abonnement actif, des factures impayées ou des comptes enfants liés ne peuvent pas être supprimés ici. Si c’est ton cas, nous te disons quoi faire.';

  @override
  String accountDeleteTypeInstruction(String word) {
    return 'Pour confirmer, tape $word dans le champ.';
  }

  @override
  String accountDeleteFieldLabel(String word) {
    return 'Tape $word';
  }

  @override
  String get accountDeleteConfirm => 'Supprimer mon compte définitivement';

  @override
  String get accountDeleteRetry => 'Réessayer';

  @override
  String get accountDeleteInProgress => 'Suppression du compte';

  @override
  String get accountDeleteFailed =>
      'Le compte n’a pas pu être supprimé. Rien n’a été modifié. Réessaie.';

  @override
  String get accountDeleteFailedOffline =>
      'Tu es hors ligne. Le compte ne peut être supprimé qu’avec une connexion. Rien n’a été modifié.';

  @override
  String get accountDeleteBlockedTitle =>
      'Ce compte ne peut pas être supprimé ici';

  @override
  String get accountDeleteBlockedKid =>
      'C’est un compte enfant. Il dépend du compte d’un parent, et lui seul peut le faire supprimer. Demande-lui, ou écris-nous.';

  @override
  String get accountDeleteBlockedDependents =>
      'Des comptes enfants sont liés à ton compte et perdraient leur accès. Écris-nous et nous réglerons d’abord cela avec toi.';

  @override
  String get accountDeleteBlockedMembership =>
      'Tu as un abonnement actif. Résilie-le d’abord sur bognerchess.com ou écris-nous ; ensuite, le compte pourra être supprimé.';

  @override
  String get accountDeleteBlockedInvoices =>
      'Ton compte a des factures impayées. Une fois réglées, le compte pourra être supprimé. Écris-nous si tu as des questions.';

  @override
  String get accountDeleteBlockedOther =>
      'Il faut régler quelque chose sur ton compte avant de pouvoir le supprimer. Écris-nous et nous nous en occupons.';

  @override
  String get accountDeleteBlockedNothingDeleted => 'Rien n’a été supprimé.';

  @override
  String get accountDeleteContactSupport => 'Écrire au support';

  @override
  String get accountDeleteSupportSubject => 'Supprimer mon compte Bogner Chess';

  @override
  String get accountDeletedTitle => 'Ton compte a été supprimé';

  @override
  String get accountDeletedMessage =>
      'Tes parties, analyses et données personnelles sont en cours de suppression, et tout ce que l’app avait enregistré sur cet appareil a disparu. Merci d’avoir joué avec nous.';

  @override
  String get accountDeletedDone => 'Terminé';

  @override
  String get pushExplainerTitle => 'Sache quand ton analyse est prête';

  @override
  String get pushExplainerBody =>
      'Une analyse prend quelques minutes. Nous te prévenons quand ton analyse est prête, pour que tu n’aies pas à attendre ici. Pas de publicité, pas de rappels.';

  @override
  String get pushExplainerAllow => 'Me prévenir';

  @override
  String get pushExplainerNotNow => 'Pas maintenant';

  @override
  String get pushSettingsDeniedHint =>
      'Les notifications sont désactivées pour Bogner Chess. Tu peux les activer dans l’app Réglages.';

  @override
  String get pushSettingsOpenSettings => 'Ouvrir Réglages';

  @override
  String get newGameSaveAndAnalyse => 'Enregistrer et analyser';

  @override
  String get newGameSaveOnly => 'Enregistrer seulement';

  @override
  String get newGameSavedUploading =>
      'Partie enregistrée. Elle est en cours d’envoi.';

  @override
  String get newGameSavedAnalysing =>
      'Partie enregistrée. Elle est en cours d’envoi et d’analyse.';

  @override
  String get newGameSavedOffline =>
      'Partie enregistrée. Elle sera envoyée dès que tu seras en ligne.';

  @override
  String get newGameSavedWithoutConsent =>
      'Partie enregistrée sans analyse. Tu pourras lancer l’analyse plus tard depuis la partie.';

  @override
  String get newGameAlreadySaved => 'Cette partie a déjà été enregistrée.';

  @override
  String get newGameSaveFailed =>
      'La partie n’a pas pu être enregistrée. Réessaie.';

  @override
  String submitQueueUploading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoi de $count parties…',
      one: 'Envoi de 1 partie…',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties en attente d’envoi',
      one: '1 partie en attente d’envoi',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaitingOffline(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties en attente d’envoi · hors ligne',
      one: '1 partie en attente d’envoi · hors ligne',
    );
    return '$_temp0';
  }

  @override
  String submitQueueWaitingRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties en attente d’envoi · nouvel essai automatique',
      one: '1 partie en attente d’envoi · nouvel essai automatique',
    );
    return '$_temp0';
  }

  @override
  String submitQueueFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties n’ont pas pu être envoyées',
      one: '1 partie n’a pas pu être envoyée',
    );
    return '$_temp0';
  }

  @override
  String get submitQueueRetry => 'Réessayer';

  @override
  String get submitQueueDetails => 'Détails';

  @override
  String get submitQueueSheetTitle => 'Envois';

  @override
  String get submitQueueSheetEmpty => 'Toutes les parties sont envoyées.';

  @override
  String get submitQueueDraftUntitled => 'Partie sans noms';

  @override
  String submitQueueDraftPlayers(String white, String black) {
    return '$white – $black';
  }

  @override
  String get submitQueueDraftUnknownPlayer => '?';

  @override
  String get submitQueueStateWaiting => 'En attente d’envoi';

  @override
  String get submitQueueStateUploading => 'Envoi en cours…';

  @override
  String submitQueueStateRetrying(String reason) {
    return 'Dernier essai échoué : $reason Nouvel essai automatique.';
  }

  @override
  String submitQueueStateFailed(String reason) {
    return 'Non envoyée : $reason';
  }

  @override
  String get submitQueueDelete => 'Supprimer';

  @override
  String get submitQueueDeleteTitle => 'Supprimer cette partie ?';

  @override
  String get submitQueueDeleteMessage =>
      'Elle n’existe que sur cet appareil. La suppression est irréversible.';

  @override
  String get submitQueueCancel => 'Annuler';

  @override
  String get submitQueueErrorNetwork => 'Pas de connexion au serveur.';

  @override
  String get submitQueueErrorServer => 'Le serveur a rencontré un problème.';

  @override
  String get submitQueueErrorRateLimited => 'Trop de demandes en peu de temps.';

  @override
  String get submitQueueErrorUnauthenticated =>
      'Ta session a expiré. Reconnecte-toi.';

  @override
  String get submitQueueErrorPgnInvalid =>
      'Le serveur n’a pas pu lire les coups.';

  @override
  String submitQueueErrorPgnInvalidAt(int moveNumber, String san) {
    return 'Le serveur n’a pas pu lire les coups (coup $moveNumber : $san).';
  }

  @override
  String get submitQueueErrorRejected =>
      'Le serveur n’a pas accepté cette partie.';

  @override
  String get submitQueueErrorInternal => 'Un problème est survenu dans l’app.';

  @override
  String get submitQueueUploaded => 'Partie envoyée.';

  @override
  String get submitQueueUploadedAnalysing =>
      'Partie envoyée. L’analyse a commencé.';

  @override
  String submitQueueUploadedHeld(String reason) {
    return 'Partie enregistrée. Analyse non lancée : $reason';
  }

  @override
  String get submitQueueOpenGame => 'Ouvrir';

  @override
  String get submitQueueHoldLimitReached =>
      'Ta limite d’analyses est atteinte.';

  @override
  String get submitQueueHoldQueueFull =>
      'Trop de tes analyses sont encore en attente.';

  @override
  String get submitQueueHoldRateLimited => 'Trop de demandes en peu de temps.';

  @override
  String get submitQueueHoldEmailNotVerified =>
      'Ton adresse e-mail n’est pas encore confirmée.';

  @override
  String get submitQueueHoldAiConsentRequired =>
      'Il manque ton consentement à l’analyse par IA.';

  @override
  String get submitQueueHoldRequestFailed => 'La demande n’a pas abouti.';

  @override
  String get librarySearchHint => 'Chercher un joueur ou un tournoi';

  @override
  String get librarySearchClear => 'Effacer la recherche';

  @override
  String get libraryFilterDates => 'Date';

  @override
  String libraryFilterDatesRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get libraryFilterDatesClear => 'Retirer le filtre de date';

  @override
  String get libraryDatePickerHelp => 'Parties jouées entre';

  @override
  String get libraryNoMatchesTitle => 'Aucune partie trouvée';

  @override
  String get libraryNoMatchesMessage =>
      'Essaie un autre nom ou une période plus large.';

  @override
  String get libraryClearFilters => 'Effacer les filtres';

  @override
  String get libraryOfflineBanner =>
      'Tu es hors ligne. Voici les parties enregistrées sur cet appareil.';

  @override
  String get libraryOfflineEmpty =>
      'Tu es hors ligne, et aucune partie n’est encore enregistrée sur cet appareil.';

  @override
  String get libraryRefreshFailedBanner =>
      'La liste n’a pas pu être mise à jour.';

  @override
  String libraryPlayersVs(String white, String black) {
    return '$white – $black';
  }

  @override
  String get libraryWhite => 'Blancs';

  @override
  String get libraryBlack => 'Noirs';

  @override
  String get libraryDateUnknown => 'Sans date';

  @override
  String get libraryStatusDraft => 'Brouillon';

  @override
  String get libraryStatusWaiting => 'En attente d’envoi';

  @override
  String get libraryStatusUploadFailed => 'Échec de l’envoi';

  @override
  String get libraryStatusAnalysing => 'Analyse en cours…';

  @override
  String get libraryCoachComments => 'Avec commentaires du coach';

  @override
  String get libraryStatusReady => 'Analyse prête';

  @override
  String get libraryStatusFailed => 'Échec de l’analyse';

  @override
  String get libraryStatusNotAnalysed => 'Non analysée';

  @override
  String get libraryDeleteTitle => 'Supprimer cette partie ?';

  @override
  String get libraryDeleteMessage =>
      'La partie et son analyse sont retirées de ton compte, sur le site aussi. C’est irréversible.';

  @override
  String get libraryDeleteDraftTitle => 'Supprimer ce brouillon ?';

  @override
  String get libraryDeleteDraftMessage =>
      'Les coups que tu as saisis seront perdus.';

  @override
  String get libraryDeleteConfirm => 'Supprimer';

  @override
  String get libraryDeleteCancel => 'Annuler';

  @override
  String get libraryDeleted => 'Partie supprimée';

  @override
  String get libraryDraftDeleted => 'Brouillon supprimé';

  @override
  String get libraryDeleteFailed => 'La suppression a échoué. Réessaie.';

  @override
  String get libraryDraftWaitingInfo =>
      'Cette partie sera envoyée dès que tu seras en ligne.';

  @override
  String get libraryDraftFailedInfo => 'Cette partie n’a pas pu être envoyée.';

  @override
  String get libraryLoadingMore => 'Chargement d’autres parties';

  @override
  String get gameDetailNotFoundTitle => 'Partie introuvable';

  @override
  String get gameDetailNotFoundMessage =>
      'Elle a peut-être été supprimée sur un autre appareil.';

  @override
  String get gameDetailOutcomeWin => 'Tu as gagné';

  @override
  String get gameDetailOutcomeLoss => 'Tu as perdu';

  @override
  String get gameDetailOutcomeDraw => 'Nulle';

  @override
  String gameDetailMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coups',
      one: '1 coup',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailFinalPosition => 'Position finale';

  @override
  String get gameDetailDelete => 'Supprimer la partie';

  @override
  String get gameDetailAnalyse => 'Analyser cette partie';

  @override
  String get gameDetailAnalyseHint =>
      'Le coach parcourt ta partie et t’explique les moments clés. Cela prend quelques minutes.';

  @override
  String get gameDetailOpenAnalysis => 'Ouvrir l’analyse';

  @override
  String get gameDetailReadyMessage => 'Ton analyse est prête.';

  @override
  String get gameDetailQueuedTitle => 'En file d’attente';

  @override
  String get gameDetailQueuedNext => 'Ta partie est la prochaine.';

  @override
  String gameDetailQueuedPosition(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties passent avant la tienne.',
      one: '1 partie passe avant la tienne.',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailRunningTitle => 'Analyse de ta partie';

  @override
  String get gameDetailStageEngine => 'Le moteur vérifie chaque coup.';

  @override
  String get gameDetailStageCoach => 'Le coach rédige les commentaires.';

  @override
  String get gameDetailStageOther => 'Cela prend quelques minutes.';

  @override
  String get gameDetailLeaveHint =>
      'Tu peux quitter l’app. Nous te préviendrons quand l’analyse sera prête.';

  @override
  String get gameDetailFailedTitle => 'L’analyse a échoué';

  @override
  String get gameDetailFailedMessage =>
      'Un problème est survenu de notre côté. Cet essai ne compte pas dans ta limite.';

  @override
  String get gameDetailSheetClose => 'Fermer';

  @override
  String get gameDetailLimitTitleDay => 'Limite quotidienne atteinte';

  @override
  String get gameDetailLimitTitleMonth => 'Limite mensuelle atteinte';

  @override
  String get gameDetailLimitTitleOther => 'Limite d’analyses atteinte';

  @override
  String gameDetailLimitBodyDay(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'Tu peux faire analyser $limit parties par jour, et tu les as toutes utilisées aujourd’hui.',
      one: 'Tu peux faire analyser 1 partie par jour, et tu l’as déjà utilisée aujourd’hui.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitBodyMonth(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other:
          'Tu peux faire analyser $limit parties par mois, et tu les as toutes utilisées ce mois-ci.',
      one: 'Tu peux faire analyser 1 partie par mois, et tu l’as déjà utilisée ce mois-ci.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitBodyOther(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Tu as utilisé tes $limit analyses.',
      one: 'Tu as utilisé ton unique analyse.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailLimitReset(String when) {
    return 'Tu pourras de nouveau demander des analyses à partir de $when.';
  }

  @override
  String get gameDetailLimitSaved =>
      'Ta partie est enregistrée. Tu pourras la faire analyser plus tard.';

  @override
  String get gameDetailLimitFree =>
      'Saisir, importer et revoir des parties n’est jamais limité.';

  @override
  String get gameDetailQueueFullTitle => 'Trop d’analyses à la fois';

  @override
  String gameDetailQueueFullBody(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other:
          'Seules $max de tes parties peuvent être analysées à la fois. Attends que l’une d’elles soit terminée, puis réessaie.',
      one: 'Une seule de tes parties peut être analysée à la fois. Attends qu’elle soit terminée, puis réessaie.',
    );
    return '$_temp0';
  }

  @override
  String gameDetailRateLimited(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Trop de demandes. Réessaie dans $seconds secondes.',
      one: 'Trop de demandes. Réessaie dans 1 seconde.',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailEmailTitle => 'Confirme ton adresse e-mail';

  @override
  String get gameDetailEmailBody =>
      'Pour faire analyser des parties, ouvre le lien dans l’e-mail que nous t’avons envoyé à ton inscription. Reviens ensuite et touche le bouton ci-dessous.';

  @override
  String get gameDetailEmailAction => 'Je l’ai confirmée';

  @override
  String get gameDetailEmailStill => 'Ton adresse n’est pas encore confirmée.';

  @override
  String get gameDetailConsentNeeded =>
      'L’analyse nécessite ton consentement au traitement par IA.';

  @override
  String get gameDetailRequestFailed =>
      'L’analyse n’a pas pu être demandée. Réessaie.';

  @override
  String get gameDetailRequestOffline =>
      'Tu es hors ligne. Connecte-toi à Internet et réessaie.';

  @override
  String get usageTitle => 'Analyses';

  @override
  String usageDailyLeft(int remaining, int limit, String time) {
    return 'Encore $remaining analyses sur $limit aujourd’hui · nouveau quota à $time';
  }

  @override
  String usageDailyNone(String time) {
    return 'Plus d’analyses aujourd’hui · nouveau quota à $time';
  }

  @override
  String usageMonthlyLeft(int remaining, int limit, String date) {
    return 'Encore $remaining analyses sur $limit ce mois-ci · nouveau quota le $date';
  }

  @override
  String usageMonthlyNone(String date) {
    return 'Plus d’analyses ce mois-ci · nouveau quota le $date';
  }

  @override
  String get usageUnlimited => 'Analyses illimitées';

  @override
  String get usageUnavailable =>
      'Les chiffres ne sont pas disponibles pour le moment.';

  @override
  String get analysisNoticeReady => 'Ton analyse est prête.';

  @override
  String analysisNoticeReadyOpponent(String name) {
    return 'Ta partie contre $name a été analysée.';
  }

  @override
  String get analysisNoticeOpen => 'Ouvrir';

  @override
  String get analysisNoticeFailed =>
      'Une analyse a échoué. Elle ne compte pas dans ta limite.';

  @override
  String get analysisNoticeView => 'Voir';

  @override
  String get gameDetailStagedHint =>
      'Le moteur parcourt chaque coup et marque les positions qui méritent un examen plus attentif. Cela prend quelques minutes et c’est gratuit.';

  @override
  String get gameDetailStageStripLabel => 'Étapes de l’analyse';

  @override
  String get gameDetailStageNameEngine => 'Moteur';

  @override
  String get gameDetailStageNameKeyPositions => 'Positions clés';

  @override
  String get gameDetailStageNameDeep => 'Analyse approfondie';

  @override
  String get gameDetailStageNameCoach => 'Coach';

  @override
  String get gameDetailStageStateNotRun => 'Pas encore lancée';

  @override
  String get gameDetailStageStateWaiting => 'En attente';

  @override
  String get gameDetailStageStateRunning => 'En cours…';

  @override
  String gameDetailStageStateProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get gameDetailStageStateReady => 'Prête';

  @override
  String get gameDetailStageStateFailed => 'Échec';

  @override
  String get gameDetailStageStateStale => 'Obsolète';

  @override
  String gameDetailStageRowSemantics(String stage, String state) {
    return '$stage : $state';
  }

  @override
  String get gameDetailAskCoach => 'Obtenir les commentaires du coach';

  @override
  String get gameDetailAskCoachHint =>
      'Le coach écrit sur tes moments clés. C’est la seule étape qui compte dans ton quota.';

  @override
  String get gameDetailStepFailedTitle => 'Cette étape a échoué';

  @override
  String get gameDetailRetryStage => 'Réessayer cette étape';

  @override
  String get gameDetailFailureInputMissing =>
      'Une étape précédente doit être relancée.';

  @override
  String get gameDetailFailureInvalidPgn =>
      'Nous n’avons pas pu lire les coups de cette partie.';

  @override
  String get gameDetailFailureTimeout => 'Cela a pris trop de temps. Réessaie.';

  @override
  String get gameDetailFailureTooManyAttempts =>
      'Trop d’essais. Réessaie plus tard.';

  @override
  String get gameDetailStaleTitle => 'Tes coups ont changé';

  @override
  String get gameDetailStaleMessage =>
      'L’analyse a été faite pour les coups précédents.';

  @override
  String get gameDetailReanalyse => 'Analyser à nouveau';

  @override
  String get analysisNoticeEngineReady =>
      'L’analyse moteur de ta partie est prête.';

  @override
  String analysisNoticeEngineReadyOpponent(String name) {
    return 'Ta partie contre $name a été analysée par le moteur.';
  }

  @override
  String get analysisNoticeStageFailed => 'Une étape de l’analyse a échoué.';

  @override
  String get analysisNoticeStale =>
      'Tes coups ont changé, l’analyse a donc été arrêtée.';

  @override
  String get reviewStageRunning => 'L’analyse est en cours…';

  @override
  String get reviewStageLookingForKeyPositions =>
      'Analyse moteur prête. Recherche des positions clés…';

  @override
  String get reviewStageDeepRunning =>
      'Positions clés marquées. Analyse approfondie en cours…';

  @override
  String get reviewStageDeepReady => 'Analyse approfondie prête.';

  @override
  String get reviewStageCoachWriting => 'Ton coach écrit…';

  @override
  String get reviewStageFailed => 'Cette étape a échoué.';

  @override
  String get reviewStageStale => 'Tes coups ont changé depuis cette analyse.';

  @override
  String get reviewAskCoach => 'Demander au coach';

  @override
  String get reviewStageRetry => 'Réessayer';

  @override
  String get reviewSummaryNoCoach => 'Le coach n’a encore rien écrit.';

  @override
  String get libraryStatusEngineReady => 'Analyse moteur';

  @override
  String get gameDetailRerunCoach => 'Relancer le coach';

  @override
  String get gameDetailAnalyseIntro =>
      'L’analyse prend quelques minutes et elle est gratuite. Les commentaires du coach sont limités.';

  @override
  String get gameDetailPhaseReading => 'Lecture de ta partie…';

  @override
  String get gameDetailPhaseCritical => 'Examen des moments critiques…';

  @override
  String get gameDetailPhaseCoach => 'Ton coach écrit…';

  @override
  String get gameDetailTryAgain => 'Réessayer';

  @override
  String gameDetailNoCoach(String reason) {
    return 'Le coach n’a pas été sollicité : $reason';
  }

  @override
  String get gameDetailReasonLimit =>
      'ta limite de commentaires du coach est atteinte.';

  @override
  String get gameDetailReasonQueue =>
      'trop de tes parties sont analysées en même temps.';

  @override
  String get gameDetailReasonRateLimited =>
      'tu as fait beaucoup de demandes en peu de temps.';

  @override
  String get gameDetailReasonEmail =>
      'ton adresse e-mail n’est pas encore confirmée.';

  @override
  String get gameDetailReasonConsent =>
      'tu n’as pas encore accepté le traitement par IA.';

  @override
  String get gameDetailReasonOther =>
      'le coach n’est pas disponible pour le moment.';

  @override
  String get gameDetailAnalysisRunsAnyway =>
      'Ton analyse est en cours. Seuls les commentaires du coach manquent.';

  @override
  String get analysisNoticeCoachReady => 'Ton coach a écrit sur ta partie.';

  @override
  String analysisNoticeCoachReadyOpponent(String name) {
    return 'Ton coach a écrit sur ta partie contre $name.';
  }

  @override
  String get reviewAnalysisFailed => 'L’analyse a échoué.';

  @override
  String get chessComTitle => 'Chess.com';

  @override
  String chessComConnectTitle(String site) {
    return 'Connecte ton compte $site';
  }

  @override
  String chessComConnectHint(String site) {
    return 'Saisis ton nom d’utilisateur $site. Tes parties y sont publiques, donc pas besoin de mot de passe. Le serveur les récupère et analyse tes parties les plus récentes.';
  }

  @override
  String chessComUsernameLabel(String site) {
    return 'Nom d’utilisateur $site';
  }

  @override
  String get chessComConnect => 'Connecter';

  @override
  String chessComNotFound(String site) {
    return 'Aucun joueur $site ne porte ce nom.';
  }

  @override
  String chessComUnavailable(String site) {
    return '$site est injoignable pour le moment. Réessaie.';
  }

  @override
  String get chessComDisconnect => 'Déconnecter';

  @override
  String chessComConnectedAs(String username) {
    return 'Connecté en tant que $username';
  }

  @override
  String get chessComNoGames => 'Pas encore de parties sur ce compte.';

  @override
  String get chessComLoadOlder => 'Charger des parties plus anciennes';

  @override
  String chessComOutcome(String outcome) {
    String _temp0 = intl.Intl.selectLogic(outcome, {
      'win': 'Gagnée',
      'loss': 'Perdue',
      'other': 'Nulle',
    });
    return '$_temp0';
  }

  @override
  String chessComTimeClass(String timeClass) {
    String _temp0 = intl.Intl.selectLogic(timeClass, {
      'bullet': 'Bullet',
      'blitz': 'Blitz',
      'rapid': 'Rapide',
      'classical': 'Classique',
      'daily': 'Correspondance',
      'other': 'Partie',
    });
    return '$_temp0';
  }

  @override
  String chessComOpponent(String name) {
    return 'contre $name';
  }

  @override
  String get chessComAnalyseTitle => 'Analyser cette partie ?';

  @override
  String chessComAnalyseBody(String name) {
    return 'Ta partie contre $name est ajoutée à tes parties et le coach l’analyse.';
  }

  @override
  String get chessComAnalyse => 'Analyser';

  @override
  String get chessComImported => 'Dans tes parties';

  @override
  String get chessComUnreadable => 'Cette partie n’a pas pu être lue.';

  @override
  String get reviewExplainMove => 'Expliquer ce coup';

  @override
  String get coachChatExplainQuestion =>
      'Explique ce coup : était-il bon ou mauvais, pourquoi, et qu’est-ce qui aurait été mieux ?';

  @override
  String get coachChatAsk => 'Poser une question sur ce coup';

  @override
  String coachChatTitle(String move) {
    return 'Question sur le coup $move';
  }

  @override
  String get coachChatEmpty =>
      'Pose n’importe quelle question sur ce coup : pourquoi il était bon ou mauvais, ce qui était possible d’autre, ou quel est le plan.';

  @override
  String get coachChatHint => 'Ta question';

  @override
  String get coachChatSend => 'Envoyer';

  @override
  String get coachChatThinking => 'Le coach réfléchit…';

  @override
  String get coachChatLoadFailed => 'Le chat n’a pas pu être chargé.';

  @override
  String get coachChatSendFailed =>
      'La question n’a pas pu être envoyée. Réessaie.';

  @override
  String get coachChatRateLimited =>
      'Tu as posé beaucoup de questions. Réessaie plus tard.';

  @override
  String get coachChatNeedsConsent =>
      'Le coach IA a besoin de ton consentement. Demande une analyse une fois pour le donner.';

  @override
  String get coachChatNeedsEmail =>
      'Confirme ton adresse e-mail pour utiliser le coach IA.';

  @override
  String get coachChatBackToGame => 'Retour à la partie';

  @override
  String chessComRemoveAccount(String name) {
    return 'Retirer $name';
  }

  @override
  String chessComMonthGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    return '$_temp0';
  }

  @override
  String get chessComMonthNotLoaded => 'Pas encore sur cet appareil';

  @override
  String get chessComLoadMonth => 'Charger';

  @override
  String get chessComMonthEmpty => 'Aucune partie analysable ce mois-ci.';

  @override
  String libraryMonthCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    return '$_temp0';
  }

  @override
  String get libraryMonthUndated => 'Parties sans date';

  @override
  String get chessComOpenFailed =>
      'La partie n’a pas pu être ouverte. Vérifie ta connexion et réessaie.';

  @override
  String get coachUsageTitle => 'Consommation du coach';

  @override
  String get coachUsageAnalysis => 'Analyse';

  @override
  String coachUsageChat(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chat ($count réponses)',
      one: 'Chat (1 réponse)',
    );
    return '$_temp0';
  }

  @override
  String coachUsageLine(String tokensIn, String tokensOut, String cost) {
    return '$tokensIn en entrée · $tokensOut en sortie · $cost';
  }

  @override
  String coachUsageTotal(String cost) {
    return 'Total ≈ $cost';
  }

  @override
  String get coachUsageCostUnknown => 'prix inconnu';

  @override
  String coachUsageModel(String model) {
    return 'Modèle : $model';
  }

  @override
  String get engineFactChances => 'chances de gain Blancs : Noirs';

  @override
  String get engineFactBest => 'meilleur coup';

  @override
  String get engineFactPlayedBest => 'meilleur coup, joué';

  @override
  String get engineFactAlternative => 'alternative';

  @override
  String get engineFactFound =>
      'des joueurs de ce niveau trouvent le meilleur coup';

  @override
  String get tabOverview => 'Aperçu';

  @override
  String insightsSummary(int games, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties analysées',
      one: '1 partie analysée',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes erreurs',
      one: '1 erreur',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String insightsFewGames(int count) {
    return 'Une première impression : les tendances deviennent fiables après environ $count parties analysées.';
  }

  @override
  String get insightsEmptyTitle => 'Pas encore de tendances';

  @override
  String get insightsEmptyMessage =>
      'Fais analyser quelques-unes de tes parties. Chaque analyse ajoute ici ses erreurs, triées selon ce qui te coûte le plus de points.';

  @override
  String get insightsEmptyAction => 'Voir mes parties';

  @override
  String insightsPatternCount(int count, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: 'une fois',
    );
    String _temp1 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    return '$_temp0 dans $_temp1';
  }

  @override
  String insightsPeersFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La plupart des joueurs de ton niveau en évitent $count.',
      one: 'La plupart des joueurs de ton niveau évitent l’une d’elles.',
    );
    return '$_temp0';
  }

  @override
  String insightsBetter(String san) {
    return 'mieux $san';
  }

  @override
  String insightsVersus(String name) {
    return 'contre $name';
  }

  @override
  String get mistakeIgnoredThreat => 'Menace ignorée';

  @override
  String get mistakeIgnoredThreatTip =>
      'Ton adversaire menaçait déjà quelque chose et ton coup n’y a pas répondu. Après chaque coup adverse, demande-toi : que veut ce coup ? Puis vérifie que ta réponse y fait face.';

  @override
  String get mistakeHungPiece => 'Pièce en prise';

  @override
  String get mistakeHungPieceTip =>
      'Ton coup a laissé quelque chose que ton adversaire pouvait simplement prendre. Avant de lâcher une pièce, vérifie chacune de tes pièces : est-elle attaquée, et est-elle assez défendue ?';

  @override
  String get mistakeAllowedTactic => 'Tactique permise';

  @override
  String get mistakeAllowedTacticTip =>
      'Ton coup a permis une fourchette, un clouage, une enfilade ou une idée de mat. Avant de jouer, regarde les échecs, les prises et les menaces de ton adversaire après ton coup.';

  @override
  String get mistakeBadTrade => 'Échange perdant';

  @override
  String get mistakeBadTradeTip =>
      'Tu as lancé un échange qui perd du matériel. Avant de prendre, compte les attaquants et les défenseurs sur la case, et la valeur de chaque pièce.';

  @override
  String get mistakeMissedPunishment => 'Erreur adverse non punie';

  @override
  String get mistakeMissedPunishmentTip =>
      'Ton adversaire venait de faire une erreur et tu n’en as pas profité. Après chaque coup adverse, cherche ce qui est devenu libre ou mal défendu.';

  @override
  String get mistakeMissedTactic => 'Tactique manquée';

  @override
  String get mistakeMissedTacticTip =>
      'Il y avait une tactique ou un gain de matériel pour toi. Commence chaque coup par tes échecs, tes prises et tes menaces, les coups forcés d’abord.';

  @override
  String get mistakeKingSafety => 'Sécurité du roi';

  @override
  String get mistakeKingSafetyTip =>
      'Le coup a affaibli ton roi : pions devant lui avancés ou roque abandonné. Garde ton bouclier de pions intact, sauf raison concrète.';

  @override
  String get mistakeDeeperTactic => 'Tactique profonde';

  @override
  String get mistakeDeeperTacticTip =>
      'Une gaffe dont la punition ne se voit qu’après quelques coups. Ouvre le coup et joue la variante du moteur pour trouver l’idée.';

  @override
  String get mistakeOpening => 'Ouverture';

  @override
  String get mistakeOpeningTip =>
      'Erreurs dans les premiers coups. Développe cavaliers et fous, roque tôt, et évite de jouer deux fois la même pièce ou de sortir la dame trop tôt.';

  @override
  String get mistakePositional => 'Plan et position';

  @override
  String get mistakePositionalTip =>
      'Pas de tactique précise, mais la position s’est dégradée. Demande-toi quelle est ta pièce la plus mal placée pour l’améliorer, et quels coups de pion sont irréversibles.';

  @override
  String get mistakeEndgame => 'Technique de finale';

  @override
  String get mistakeEndgameTip =>
      'Erreurs une fois la plupart des pièces échangées. Active ton roi, pousse tes pions passés et place tes tours derrière les pions passés.';

  @override
  String get mistakeOther => 'Autres';

  @override
  String get mistakeOtherTip =>
      'Ouvre les coups pour voir ce qui n’a pas marché.';

  @override
  String get mistakeThrewWin => 'Gain gâché';

  @override
  String get mistakeThrewWinHint =>
      'Erreurs commises alors que tu étais nettement mieux.';

  @override
  String get mistakeTilt => 'Après une erreur';

  @override
  String get mistakeTiltHint =>
      'Erreurs dans les trois coups suivant une autre erreur.';

  @override
  String get mistakeTimeTrouble => 'Manque de temps';

  @override
  String get mistakeTimeTroubleHint =>
      'Erreurs commises avec peu de temps à la pendule.';

  @override
  String get mistakeRushed => 'Joué trop vite';

  @override
  String get mistakeRushedHint =>
      'Erreurs jouées en quelques secondes alors qu’il restait du temps pour réfléchir.';

  @override
  String get tabLearn => 'Apprendre';

  @override
  String get learnMistakesTitle => 'Analyse des erreurs';

  @override
  String get learnMistakesSubtitle =>
      'Ce qui coince encore et encore, avec les coups et comment l’éviter';

  @override
  String get overviewCleanEyebrow => 'Parties propres';

  @override
  String overviewCleanOf(int games) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: 'sur $games parties analysées sans erreur',
      one: 'sur 1 partie analysée sans erreur',
    );
    return '$_temp0';
  }

  @override
  String overviewNextMilestone(int left, int goal) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Encore $left parties propres pour atteindre $goal',
      one: 'Encore 1 partie propre pour atteindre $goal',
    );
    return '$_temp0';
  }

  @override
  String get overviewAllMilestones => 'Tous les paliers sont atteints.';

  @override
  String get overviewStreak => 'Série';

  @override
  String overviewStreakHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'parties d’affilée avec au plus une erreur',
      one: 'partie d’affilée avec au plus une erreur',
    );
    return '$_temp0';
  }

  @override
  String overviewBestStreak(int count) {
    return 'Record : $count';
  }

  @override
  String get overviewTrend => 'Erreurs par partie';

  @override
  String overviewTrendLast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dernières parties',
      one: 'dernière partie',
    );
    return '$_temp0';
  }

  @override
  String overviewTrendEarlier(String value) {
    return 'Avant : $value';
  }

  @override
  String overviewTrendFew(int count) {
    return 'Affiché à partir de $count parties analysées.';
  }

  @override
  String get overviewGames => 'Tes parties';

  @override
  String get overviewBucketClean => 'Aucune erreur';

  @override
  String get overviewBucketOne => '1 erreur';

  @override
  String get overviewBucketFew => '2–3 erreurs';

  @override
  String get overviewBucketMany => '4 ou plus';

  @override
  String get overviewRecent => 'Parties récentes';

  @override
  String overviewRecentLabel(int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes erreurs',
      one: '1 erreur',
      zero: 'Partie propre',
    );
    return '$_temp0';
  }

  @override
  String get overviewPlayHint =>
      'Chaque partie analysée compte. Joue proprement et regarde ces chiffres s’améliorer.';

  @override
  String get overviewPlayAction => 'Analyser une nouvelle partie';

  @override
  String get overviewCommon => 'Erreurs les plus fréquentes';

  @override
  String get overviewEmptyTitle => 'Lance ton bilan';

  @override
  String get overviewEmptyMessage =>
      'Ajoute une partie et fais-la analyser. Chaque partie sans erreur compte ici.';

  @override
  String get overviewEmptyAction => 'Ajouter une partie';

  @override
  String get insightsNoneOfKind => 'Aucune erreur de ce type dans ces parties.';

  @override
  String get gameAccountsTitle => 'Comptes de jeu';

  @override
  String get gameAccountsOwn => 'Mes parties';

  @override
  String get gameAccountsOwnSection => 'Mes propres parties';

  @override
  String get gameAccountsOwnHint => 'Parties que tu as saisies ou importées';

  @override
  String get gameAccountsManage => 'Gérer les comptes';

  @override
  String get gameAccountsSwitch => 'Compte';

  @override
  String gameAccountsAdd(String site) {
    return 'Ajouter un compte $site';
  }

  @override
  String gameAccountsRemoveTitle(String name) {
    return 'Retirer $name ?';
  }

  @override
  String get gameAccountsRemoveMessage =>
      'Les parties du compte ne s’affichent plus dans l’app, et le serveur n’en récupère plus de nouvelles.';

  @override
  String get gameAccountsRemove => 'Retirer';

  @override
  String get gameAccountsLimitReached =>
      'Tu as atteint le nombre maximal de comptes. Retires-en un d’abord.';

  @override
  String get gameAccountsRemoveFailed =>
      'Le compte n’a pas pu être retiré. Vérifie ta connexion et réessaie.';

  @override
  String libraryCheckingNew(String site) {
    return 'Recherche de nouvelles parties sur $site…';
  }

  @override
  String get libraryFetchingTitle => 'Récupération de tes parties';

  @override
  String libraryFetchingMessage(String site) {
    return 'Tes parties $site apparaissent ici au fur et à mesure, les plus récentes d’abord.';
  }

  @override
  String libraryFetchingBanner(String site) {
    return 'Les parties $site plus anciennes sont encore en cours de récupération.';
  }

  @override
  String libraryStatusMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
      zero: 'Aucune erreur',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailCoachOnDemand =>
      'Le moteur a analysé cette partie. Le coach peut t’en expliquer les moments clés.';

  @override
  String overviewAnalysisProgress(int analysed, int target) {
    return '$analysed parties analysées sur $target';
  }

  @override
  String get overviewAnalysisRunning =>
      'Le moteur les analyse en arrière-plan. Tes statistiques se remplissent au fur et à mesure.';

  @override
  String get overviewAnalysisDone =>
      'Toutes les parties choisies sont analysées. Les nouvelles parties sont analysées dès qu’elles arrivent.';

  @override
  String overviewAnalysisLimited(int limit) {
    return 'Gratuit : les $limit parties les plus récentes.';
  }

  @override
  String get overviewAnalyseMore => 'Analyser plus de parties';

  @override
  String get overviewAnalysisEmptyTitle =>
      'Tes parties sont en cours d’analyse';

  @override
  String get overviewAnalysisEmptyMessage =>
      'Tes statistiques apparaissent ici dès que les premières parties sont prêtes.';

  @override
  String get analysisRangeTitle => 'Quelles parties analyser ?';

  @override
  String analysisRangeRecent(int count) {
    return '$count dernières parties';
  }

  @override
  String get analysisRangeSixMonths => '6 derniers mois';

  @override
  String analysisRangeAll(int count) {
    return 'Toutes les parties ($count)';
  }

  @override
  String get analysisRangeAllUnknown => 'Toutes les parties';

  @override
  String analysisRangeFreeNote(int limit) {
    return 'Le moteur analyse gratuitement jusqu’à $limit parties par compte, les plus récentes d’abord. Les parties en bullet sont exclues.';
  }

  @override
  String get analysisRangeFailed =>
      'Le choix n’a pas pu être enregistré. Vérifie ta connexion et réessaie.';

  @override
  String get learnOpeningsTitle => 'Ouvertures';

  @override
  String get learnOpeningsSubtitle =>
      'Les ouvertures que tu joues : tes parties, ton score et ton entraînement';

  @override
  String openingsSummary(int games, int openings) {
    String _temp0 = intl.Intl.pluralLogic(
      games,
      locale: localeName,
      other: '$games parties',
      one: '1 partie',
    );
    String _temp1 = intl.Intl.pluralLogic(
      openings,
      locale: localeName,
      other: '$openings ouvertures',
      one: '1 ouverture',
    );
    return '$_temp0 dans $_temp1';
  }

  @override
  String get openingsWithWhite => 'Avec les Blancs';

  @override
  String get openingsWithBlack => 'Avec les Noirs';

  @override
  String get openingsFilterName => 'Ouverture';

  @override
  String get openingsFilterAll => 'Toutes les ouvertures';

  @override
  String get openingsSortLabel => 'Trier';

  @override
  String get openingsSortMostPlayed => 'Les plus jouées';

  @override
  String get openingsSortBest => 'Meilleur score';

  @override
  String get openingsSortWorst => 'Pire score';

  @override
  String get openingsSortAccuracy => 'Précision';

  @override
  String get openingsNoneForColor =>
      'Aucune partie analysée avec cette couleur pour l’instant.';

  @override
  String openingsGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    return '$_temp0';
  }

  @override
  String openingsRecord(int wins, int draws, int losses) {
    return '$wins V · $draws N · $losses D';
  }

  @override
  String openingsAccuracy(int value) {
    return 'Précision $value %';
  }

  @override
  String openingsTheoryAverage(int move) {
    return 'Dans la théorie jusqu’au coup $move en moyenne';
  }

  @override
  String openingsLeftFirst(int count, int games) {
    return 'Tu as quitté la théorie en premier dans $count parties sur $games';
  }

  @override
  String openingsMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs dans l’ouverture',
      one: '1 erreur dans l’ouverture',
    );
    return '$_temp0';
  }

  @override
  String openingsTheoryUntil(int move) {
    return 'Dans la théorie jusqu’au coup $move';
  }

  @override
  String get openingsNoTheory => 'Hors théorie dès le premier coup';

  @override
  String get openingsYouLeft => 'puis tu l’as quittée';

  @override
  String get openingsOpponentLeft => 'puis ton adversaire l’a quittée';

  @override
  String get openingsResultWin => 'Gagnée';

  @override
  String get openingsResultDraw => 'Nulle';

  @override
  String get openingsResultLoss => 'Perdue';

  @override
  String get openingsResultUnfinished => 'Non terminée';

  @override
  String get openingsEmptyTitle => 'Pas encore d’ouvertures';

  @override
  String get openingsEmptyMessage =>
      'Une fois tes parties analysées, tu vois ici quelles ouvertures tu joues et avec quel succès.';

  @override
  String get overviewAllMistakes => 'Toutes les erreurs';

  @override
  String get overviewTopOpenings => 'Tes ouvertures';

  @override
  String get overviewOpeningMostPlayed => 'La plus jouée';

  @override
  String get overviewOpeningBest => 'Meilleur score';

  @override
  String get overviewOpeningWorst => 'Pire score';

  @override
  String get overviewAllOpenings => 'Toutes les ouvertures';

  @override
  String overviewOpeningGames(int count, String side) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    String _temp1 = intl.Intl.selectLogic(side, {
      'white': 'Blancs',
      'other': 'Noirs',
    });
    return '$_temp0 avec les $_temp1';
  }

  @override
  String get learnConversationsTitle => 'Conversations avec le coach';

  @override
  String get learnConversationsSubtitle =>
      'Toutes les questions posées au coach, par partie et par coup';

  @override
  String conversationsMove(int move, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Blancs',
      'other': 'Noirs',
    });
    return 'Coup $move, $_temp0';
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
  String get conversationsNoAnswer => 'Pas encore de réponse';

  @override
  String get conversationsEmptyTitle => 'Pas encore de conversations';

  @override
  String get conversationsEmptyMessage =>
      'Pose une question au coach sur un coup dans l’analyse d’une partie. Chaque conversation est conservée ici.';

  @override
  String get learnCoachTitle => 'Plan d’entraînement du coach';

  @override
  String get learnCoachSubtitle =>
      'Ce que tu devrais travailler ensuite, d’après tes parties analysées';

  @override
  String get coachPlanEmptyTitle => 'Ton plan d’entraînement';

  @override
  String get coachPlanEmptyMessage =>
      'Le coach lit les chiffres de tes parties analysées et te propose quoi travailler ensuite.';

  @override
  String get coachPlanNoGames =>
      'Analyse d’abord quelques parties. Le coach écrit le plan à partir de leurs erreurs et de leurs ouvertures.';

  @override
  String get coachPlanWrite => 'Écrire mon plan';

  @override
  String get coachPlanRewrite => 'Écrire un nouveau plan';

  @override
  String get coachPlanWriting => 'Le coach écrit ton plan…';

  @override
  String get coachPlanFocus => 'À travailler';

  @override
  String get coachPlanNextStep => 'Cette semaine';

  @override
  String coachPlanWritten(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    return 'Écrit le $date à partir de $_temp0';
  }

  @override
  String coachPlanNewGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties analysées depuis',
      one: '1 partie analysée depuis',
    );
    return '$_temp0';
  }

  @override
  String get coachPlanFailed =>
      'Le plan n’a pas pu être écrit. Réessaie dans un instant.';

  @override
  String get coachPlanLoadFailed => 'Le plan n’a pas pu être chargé.';

  @override
  String get coachPlanRateLimited =>
      'Tu as demandé beaucoup de plans aujourd’hui. Réessaie demain.';

  @override
  String get coachPlanOpenMistakes => 'Voir les coups';

  @override
  String get coachPlanOpenOpenings => 'Voir les ouvertures';

  @override
  String get trainingTactics => 'Exercices de tactique';

  @override
  String get trainingCalculation => 'Calcul';

  @override
  String get trainingBlunderCheck => 'Vérification anti-gaffe';

  @override
  String get trainingOpeningStudy => 'Étude des ouvertures';

  @override
  String get trainingEndgamePractice => 'Pratique des finales';

  @override
  String get trainingSlowGames => 'Parties plus lentes';

  @override
  String get trainingGameReview => 'Revue de parties';

  @override
  String get trainingTimeManagement => 'Gestion du temps';

  @override
  String get overviewCoachPlan => 'Plan du coach';

  @override
  String get overviewCoachPlanEmpty =>
      'Laisse le coach te proposer quoi travailler ensuite.';

  @override
  String get overviewCoachPlanOpen => 'Ouvrir le plan';

  @override
  String get learnExercisesTitle => 'Exercices tirés de tes parties';

  @override
  String get learnExercisesSubtitle =>
      'Trouve le meilleur coup là où tu t’es trompé';

  @override
  String exercisesPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Les Blancs',
      'other': 'Les Noirs',
    });
    return '$_temp0 jouent. Trouve un meilleur coup que dans ta partie.';
  }

  @override
  String get exercisesWrong => 'Pas celui-là. Réessaie.';

  @override
  String exercisesSolved(String move) {
    return 'Trouvé : $move.';
  }

  @override
  String exercisesRevealed(String move) {
    return 'Le meilleur coup : $move.';
  }

  @override
  String exercisesPlayed(String move) {
    return 'Dans la partie, tu as joué $move.';
  }

  @override
  String get exercisesShowSolution => 'Voir la solution';

  @override
  String get exercisesNext => 'Suivant';

  @override
  String get exercisesOpenGame => 'Ouvrir la partie';

  @override
  String get exercisesDoneTitle => 'Tout est à jour';

  @override
  String get exercisesEmptyTitle => 'Pas encore d’exercices';

  @override
  String get exercisesEmptyMessage =>
      'Les exercices viennent des erreurs de tes parties analysées.';

  @override
  String exercisesVs(String name) {
    return 'contre $name';
  }

  @override
  String get coachPlanPractise => 'S’entraîner';

  @override
  String get exercisesChecking => 'Vérification de ton coup…';

  @override
  String exercisesAlsoGood(String move, String best) {
    return 'Bien aussi : $move. Le moteur joue $best.';
  }

  @override
  String exercisesGoodEnough(String move, String best) {
    return 'Ça marche : $move. $best est un peu plus fort.';
  }

  @override
  String get exercisesCheckFailed =>
      'Le coup n’a pas pu être vérifié. Réessaie.';

  @override
  String exercisesSummary(int practised, int total, int due) {
    return '$practised sur $total pratiqués · $due à revoir';
  }

  @override
  String get exercisesTagRepeat => 'Révision';

  @override
  String get exercisesTagNew => 'Nouveau';

  @override
  String get insightsPaceAll => 'Toutes';

  @override
  String openingsRates(int wins, int draws, int losses) {
    return '$wins % gagnées · $draws % nulles · $losses % perdues';
  }

  @override
  String exercisesDoneNext(String when) {
    return 'La prochaine révision est $when.';
  }

  @override
  String get exercisesDoneLater =>
      'De nouveaux exercices viendront de tes prochaines parties analysées.';

  @override
  String exercisesToday(int count) {
    return 'Pratiqués aujourd’hui : $count';
  }

  @override
  String exercisesNextDue(String when) {
    return 'Prochaine révision $when';
  }

  @override
  String exercisesComesBack(String when) {
    return 'Revient $when.';
  }

  @override
  String exercisesWhenInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count heures',
      one: 'dans une heure',
    );
    return '$_temp0';
  }

  @override
  String exercisesWhenToday(String time) {
    return 'aujourd’hui à $time';
  }

  @override
  String exercisesWhenTomorrow(String time) {
    return 'demain à $time';
  }

  @override
  String exercisesWhenOn(String date) {
    return 'le $date';
  }

  @override
  String get exercisesInfoTitle => 'Comment fonctionne la révision';

  @override
  String get exercisesInfoText =>
      'Chaque position que tu résous du premier coup revient à intervalles croissants : après 1 jour, après 3 jours, après 1 semaine, puis toutes les 3 semaines. S’il te faut plusieurs essais, l’intervalle n’augmente pas. Si tu regardes la solution, elle revient après une heure. Ainsi, le motif reste en tête sans tout répéter chaque jour.';

  @override
  String get exercisesInfoClose => 'Compris';

  @override
  String get exercisesInfoLabel => 'Comment fonctionne la révision ?';

  @override
  String get analysisBoardTitle => 'Analyse';

  @override
  String analysisBoardDepth(int depth) {
    return 'Stockfish · profondeur $depth';
  }

  @override
  String get analysisBoardThinking => 'Le moteur réfléchit…';

  @override
  String get analysisBoardFailed => 'Le moteur n’a pas pu démarrer.';

  @override
  String get analysisBoardGameOver => 'La partie est terminée ici.';

  @override
  String get analysisBoardHint =>
      'Joue librement pour les deux camps. Touche une variante pour jouer son premier coup.';

  @override
  String get analysisBoardBack => 'Reculer d’un coup';

  @override
  String get analysisBoardForward => 'Avancer d’un coup';

  @override
  String get analysisBoardStart => 'Retour à la position de départ';

  @override
  String get exercisesAnalyse => 'Analyser';

  @override
  String get reviewAnalyse => 'Analyser cette position';

  @override
  String rewardsProgress(int progress, int target) {
    return '$progress sur $target';
  }

  @override
  String insightsNow(String perGame) {
    return 'Maintenant : $perGame erreurs par partie';
  }

  @override
  String insightsNowWindow(int games) {
    return 'sur les $games dernières parties';
  }

  @override
  String insightsNowBetter(String delta, int games) {
    return '$delta de moins que sur les $games parties précédentes';
  }

  @override
  String insightsNowWorse(String delta, int games) {
    return '$delta de plus que sur les $games parties précédentes';
  }

  @override
  String insightsNowSame(int games) {
    return 'Autant que sur les $games parties précédentes';
  }

  @override
  String insightsPatternRecent(int count, int games) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: 'une fois',
      zero: 'jamais',
    );
    return 'Maintenant : $_temp0 sur les $games dernières parties';
  }

  @override
  String insightsPatternExercises(int practised, int total) {
    return 'Exercices : $practised sur $total pratiqués';
  }

  @override
  String get insightsStatusInTraining => 'En entraînement';

  @override
  String get insightsStatusTrained => 'Entraîné';

  @override
  String get insightsStatusRelapse => 'De retour';

  @override
  String get insightsFixedSection => 'Corrigées';

  @override
  String insightsFixedBeforeAfter(String before, String after, int games) {
    return 'Avant $before par partie, depuis l’entraînement $after ($games parties)';
  }

  @override
  String get rewardsTitle => 'Niveaux';

  @override
  String rewardsButton(int streak, int earned) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: 'Niveaux, $streak jours d’affilée',
      one: 'Niveaux, 1 jour d’affilée',
    );
    return '$_temp0, $earned badges';
  }

  @override
  String get rewardsInfoTitle => 'Comment fonctionnent les niveaux';

  @override
  String get rewardsInfoClose => 'Compris';

  @override
  String get rewardsInfoButton => 'Comment fonctionnent les niveaux';

  @override
  String insightsInfoButton(String name) {
    return 'À propos de $name';
  }

  @override
  String get insightsInfoClose => 'Compris';

  @override
  String get openingTrainerTitle => 'Entraîneur d’ouvertures';

  @override
  String get openingTrainerWhite => 'Avec les Blancs';

  @override
  String get openingTrainerBlack => 'Avec les Noirs';

  @override
  String get openingTrainerEmptyTitle => 'Pas encore de lignes';

  @override
  String get openingTrainerEmptyMessage =>
      'Tes lignes viennent de tes parties analysées et des coups que choisissent les joueurs forts. Analyse d’abord quelques parties avec cette couleur.';

  @override
  String get openingTrainerInfoTitle => 'Comment fonctionne l’entraîneur';

  @override
  String get openingTrainerInfoText =>
      'Tes lignes viennent des ouvertures que tu joues et des coups que les joueurs forts y choisissent. Là où tu joues déjà un bon coup, tu le gardes.\n\nApprendre : parcours une ligne avec les explications du coach, puis joue-la une fois de mémoire. Ses coups passent ensuite dans la révision.\n\nRéviser : un coup appris revient après une heure, un jour, trois jours, une semaine et trois semaines. Un coup faux revient plus tôt.';

  @override
  String get openingTrainerInfoClose => 'Compris';

  @override
  String get openingTrainerDoneTitle => 'Terminé pour l’instant';

  @override
  String get openingTrainerDoneNothing => 'Rien à revoir pour le moment.';

  @override
  String openingTrainerNextDue(String when) {
    return 'Prochaine révision $when';
  }

  @override
  String get openingTrainerRepeatPrompt => 'Ton coup ?';

  @override
  String openingTrainerWrong(String move) {
    return 'Pas celui-là. Le coup est $move : joue-le.';
  }

  @override
  String openingTrainerAgainLater(String move) {
    return '$move. Il reviendra encore une fois à la fin.';
  }

  @override
  String openingTrainerRight(String move) {
    return 'Juste : $move';
  }

  @override
  String get openingTrainerShow => 'Montrer le coup';

  @override
  String get openingTrainerUnnamed => 'Ligne';

  @override
  String get openingTrainerTagNew => 'Nouveau';

  @override
  String get openingTrainerTagOwn => 'De tes parties';

  @override
  String get openingTrainerLearnTitle => 'Apprendre la ligne';

  @override
  String get openingTrainerReviewTitle => 'Réviser';

  @override
  String openingTrainerReviewDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coups à réviser',
      one: '1 coup à réviser',
      zero: 'Rien à réviser',
    );
    return '$_temp0';
  }

  @override
  String openingTrainerReviewLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count coups',
      one: 'Encore 1 coup',
    );
    return '$_temp0';
  }

  @override
  String openingTrainerReviewDone(int recalled, int total) {
    return '$recalled sur $total de mémoire';
  }

  @override
  String openingTrainerLineMoves(int learned, int total) {
    return '$learned coups appris sur $total';
  }

  @override
  String get openingTrainerLineLearned => 'Apprise';

  @override
  String get openingTrainerStudyStart =>
      'Parcours la ligne coup par coup. Le coach explique chaque coup.';

  @override
  String openingTrainerStudyYours(String move) {
    return 'Tu joues $move';
  }

  @override
  String openingTrainerStudyReplyWhite(String move) {
    return 'Les Blancs jouent $move';
  }

  @override
  String openingTrainerStudyReplyBlack(String move) {
    return 'Les Noirs jouent $move';
  }

  @override
  String get openingTrainerPrevious => 'Coup précédent';

  @override
  String get openingTrainerNextMove => 'Coup suivant';

  @override
  String get openingTrainerStartCheck => 'Joue-la maintenant de mémoire';

  @override
  String get openingTrainerCheckTag => 'De mémoire';

  @override
  String get openingTrainerLineDoneTitle => 'Ligne apprise';

  @override
  String openingTrainerLineDoneText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count erreurs. Les coups passent maintenant en révision, le premier dans une heure.',
      one: '1 erreur. Les coups passent maintenant en révision, le premier dans une heure.',
      zero: 'Aucune erreur. Les coups passent maintenant en révision, le premier dans une heure.',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerLineAgain => 'Encore une fois';

  @override
  String get openingTrainerLineNext => 'Ligne suivante';

  @override
  String openingTrainerFamilyLines(int learned, int total) {
    return '$learned lignes apprises sur $total';
  }

  @override
  String openingTrainerNothingDue(String when) {
    return 'Rien à réviser · prochain $when';
  }

  @override
  String get openingTrainerLineGames => 'Tes parties';

  @override
  String openingTrainerLinePlayed(int count, int kept, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    return '$_temp0 · la dernière fois $kept sur $total justes';
  }

  @override
  String get openingTrainerLineNeverPlayed => 'Pas encore dans tes parties';

  @override
  String get openingTrainerRecordCurrent => 'Dernière';

  @override
  String get openingTrainerRecordBest => 'Meilleure';

  @override
  String get openingTrainerRecordWorst => 'Pire';

  @override
  String openingTrainerRecordKept(int kept, int total) {
    return '$kept sur $total';
  }

  @override
  String get openingTrainerRecordMovesRight => 'coups justes';

  @override
  String get openingTrainerRecordNoMistake => 'aucune erreur';

  @override
  String get openingTrainerRecordChart =>
      'Tes coups justes par partie, de la plus ancienne à la plus récente';

  @override
  String get openingTrainerRecordTrainingStart => 'Début de l’entraînement';

  @override
  String get openingTrainerRecordEmptyMessage =>
      'Cette ligne vient de la théorie : les joueurs forts y arrivent. Dès qu’une de tes parties analysées la suit, elle apparaît ici.';

  @override
  String openingTrainerGameMistake(int number, String played, String right) {
    return 'Coup $number : tu as joué $played, le bon coup est $right';
  }

  @override
  String openingTrainerGameOpponentLeft(int number) {
    return 'Ton adversaire a quitté la ligne au coup $number';
  }

  @override
  String get openingTrainerGameWhole => 'Ligne jouée en entier';

  @override
  String openingTrainerGameEnded(int number) {
    return 'Partie terminée au coup $number';
  }

  @override
  String get openingTrainerOutcomeWin => 'Gagnée';

  @override
  String get openingTrainerOutcomeLoss => 'Perdue';

  @override
  String get openingTrainerOutcomeDraw => 'Nulle';

  @override
  String get openingTrainerOutcomeOngoing => 'Non terminée';

  @override
  String get openingTrainerGameOpponent => 'Adversaire';

  @override
  String openingTrainerInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count heures',
      one: 'dans 1 heure',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerTomorrow => 'demain';

  @override
  String openingTrainerOn(String date) {
    return 'le $date';
  }

  @override
  String get learnOpeningTrainerTitle => 'Entraîneur d’ouvertures';

  @override
  String get learnOpeningTrainerSubtitle =>
      'Apprends tes lignes coup par coup, avec des révisions';

  @override
  String get openingTrainerEffectBefore => 'Avant l’entraînement';

  @override
  String get openingTrainerEffectSince => 'Depuis l’entraînement';

  @override
  String openingTrainerEffectRate(int percent) {
    return '$percent % d’erreurs';
  }

  @override
  String openingTrainerEffectGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
      zero: 'Aucune partie',
    );
    return '$_temp0';
  }

  @override
  String get openingTrainerEffectNotStarted => 'Pas encore commencé';

  @override
  String openingTrainerEffectTrained(int learned, int total) {
    return 'Entraînement : $learned coups appris sur $total';
  }

  @override
  String get openingTrainerEffectHint =>
      'Erreur : une partie où tu as toi-même quitté la ligne.';

  @override
  String get gameDetailAccuracy => 'Précision';

  @override
  String get gameDetailOpening => 'Ouverture';

  @override
  String get gameDetailOpeningLater =>
      'L’ouverture apparaît ici après l’analyse.';

  @override
  String gameDetailBookMoves(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coups de théorie',
      one: '1 coup de théorie',
      zero: 'Hors théorie dès le départ',
    );
    return '$_temp0';
  }

  @override
  String get gameDetailLeftBookYou => 'Tu as quitté la théorie en premier';

  @override
  String get gameDetailLeftBookOpponent =>
      'Ton adversaire a quitté la théorie en premier';

  @override
  String get gameDetailStayedInBook => 'Dans la théorie jusqu’au bout';

  @override
  String gameDetailMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
      zero: 'Aucune erreur',
    );
    return '$_temp0';
  }

  @override
  String gameDetailBlunders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gaffes',
      one: '1 gaffe',
    );
    return '$_temp0';
  }

  @override
  String get openingPuzzlesTitle => 'Tactique d’ouverture';

  @override
  String get openingPuzzlesEntry => 'Tactique de cette ouverture';

  @override
  String get openingPuzzlesEntrySubtitle =>
      'Des exercices tirés de vraies parties de tes lignes';

  @override
  String openingPuzzlesPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Les Blancs',
      'other': 'Les Noirs',
    });
    return '$_temp0 jouent. Trouve le meilleur coup.';
  }

  @override
  String get openingPuzzlesKeepGoing => 'Bien. Continue.';

  @override
  String get openingPuzzlesWrong => 'Pas celui-là. Réessaie.';

  @override
  String get openingPuzzlesSolved => 'Résolu.';

  @override
  String openingPuzzlesSolution(String moves) {
    return 'Solution : $moves';
  }

  @override
  String get openingPuzzlesShowSolution => 'Voir la solution';

  @override
  String get openingPuzzlesNext => 'Suivant';

  @override
  String openingPuzzlesFrom(String opening) {
    return 'Tiré de : $opening';
  }

  @override
  String get openingPuzzlesAgain => 'À refaire';

  @override
  String openingPuzzlesSolvedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résolus',
      one: '1 résolu',
    );
    return '$_temp0';
  }

  @override
  String get openingPuzzlesEmptyTitle =>
      'Pas encore d’exercices pour cette ouverture';

  @override
  String get openingPuzzlesEmptyMessage =>
      'La collection n’a aucune tactique tirée de parties de ces lignes.';

  @override
  String get openingPuzzlesDoneTitle => 'Tous les exercices résolus';

  @override
  String get openingPuzzlesDoneMessage =>
      'Tu as résolu tous les exercices de cette ouverture.';

  @override
  String openingsRecentGames(int count, int recent) {
    return '$count parties · $recent dernières';
  }

  @override
  String overviewGamesLoaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties chargées',
      one: '1 partie chargée',
    );
    return '$_temp0';
  }

  @override
  String get openingCoachEmpty =>
      'Pose une question sur ce coup : pourquoi on le joue, pourquoi pas un autre coup, quel est le plan. Le coach vérifie avec le moteur chaque coup que tu cites.';

  @override
  String get openingCoachWhy => 'Pourquoi ce coup ?';

  @override
  String get openingsTrain => 'S’entraîner';

  @override
  String get openingsNotTrained =>
      'Pas encore de lignes à travailler pour cette ouverture.';

  @override
  String get openingsTactics => 'Tactique';

  @override
  String get openingTrainerFamilyGames => 'Tes parties';

  @override
  String get overviewTrainingTitle => 'Entraînement du jour';

  @override
  String overviewTrainingStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours d’affilée',
      one: '1 jour d’affilée',
      zero: 'Pas encore de série',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingExercises => 'Exercices';

  @override
  String overviewTrainingDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à réviser',
      one: '1 à réviser',
    );
    return '$_temp0';
  }

  @override
  String overviewTrainingNew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux',
      one: '1 nouveau',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingNothingDue => 'Rien à faire';

  @override
  String overviewTrainingLearned(int learned, int total) {
    return '$learned sur $total appris';
  }

  @override
  String overviewTrainingMovesDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coups à réviser',
      one: '1 coup à réviser',
    );
    return '$_temp0';
  }

  @override
  String get overviewTrainingStart => 'Commencer l’entraînement';

  @override
  String get overviewTrainingStartExercises => 'Tes erreurs';

  @override
  String get overviewTrainingStartOpenings => 'Ouvertures';

  @override
  String get overviewTrainingStartTactics => 'Tactique';

  @override
  String get overviewTrainingStartBot => 'Jouer contre un bot';

  @override
  String get overviewTrainingBotStatus => 'Joue comme un humain';

  @override
  String overviewTrainingTactics(int rating, int best) {
    return '$rating · Record $best';
  }

  @override
  String get overviewTrainingAllDone =>
      'Tout est fait pour aujourd’hui. Reviens demain.';

  @override
  String get newGamePlayBot => 'Jouer contre un bot';

  @override
  String get newGamePlayBotHint =>
      'Les bots jouent comme une personne du classement que tu choisis, directement sur ton appareil, même hors ligne.';

  @override
  String get botsTitle => 'Bots';

  @override
  String get botsEmpty =>
      'Pas encore de bots. Crées-en un avec la force et l’ouverture que tu veux travailler.';

  @override
  String get botsCreate => 'Nouveau bot';

  @override
  String get botsLoadFailed => 'Impossible de charger tes bots.';

  @override
  String get botsEdit => 'Modifier';

  @override
  String botRating(int elo) {
    return 'Elo $elo';
  }

  @override
  String get botSideWhite => 'Tu joues les Blancs';

  @override
  String get botSideBlack => 'Tu joues les Noirs';

  @override
  String get botSideRandom => 'Couleur au hasard';

  @override
  String get botAnyOpening => 'Pas d’ouverture fixée';

  @override
  String get botEditorNew => 'Nouveau bot';

  @override
  String get botEditorEdit => 'Modifier le bot';

  @override
  String get botName => 'Nom';

  @override
  String get botStrength => 'Force';

  @override
  String get botSide => 'Ta couleur';

  @override
  String get botWhite => 'Blancs';

  @override
  String get botBlack => 'Noirs';

  @override
  String get botRandom => 'Au hasard';

  @override
  String get botOpening => 'Ouverture';

  @override
  String get botOpeningNone =>
      'Aucune : le bot joue ses propres coups dès le début';

  @override
  String get botLines => 'Lignes';

  @override
  String botLinesAll(String opening) {
    return 'N’importe quelle ligne de $opening';
  }

  @override
  String get botLineOnly => 'Cette ligne uniquement';

  @override
  String get botLinesHint =>
      'Avec une seule ligne, le bot la joue toujours. Avec une ouverture entière, il choisit une ligne différente à chaque partie.';

  @override
  String get botOpeningSearch => 'Chercher une ouverture';

  @override
  String get botYourOpenings => 'Tes ouvertures';

  @override
  String get botAllOpenings => 'Toutes les ouvertures';

  @override
  String get botSave => 'Enregistrer';

  @override
  String get botDelete => 'Supprimer le bot';

  @override
  String botDeleteConfirm(String name) {
    return 'Supprimer $name ?';
  }

  @override
  String get botCancel => 'Annuler';

  @override
  String get botSaveFailed => 'Impossible d’enregistrer le bot.';

  @override
  String get botPlay => 'Jouer';

  @override
  String botThinking(String name) {
    return '$name réfléchit…';
  }

  @override
  String get botYourMove => 'À toi de jouer';

  @override
  String get botResign => 'Abandonner';

  @override
  String get botResignConfirm => 'Abandonner cette partie ?';

  @override
  String get botWon => 'Tu as gagné';

  @override
  String get botLost => 'Tu as perdu';

  @override
  String get botDraw => 'Nulle';

  @override
  String get botEndCheckmate => 'Échec et mat';

  @override
  String get botEndStalemate => 'Pat';

  @override
  String get botEndInsufficient => 'Pas assez de matériel pour mater';

  @override
  String get botEndRepetition => 'Triple répétition';

  @override
  String get botEndFiftyMoves => 'Cinquante coups sans prise ni coup de pion';

  @override
  String get botEndResigned => 'Abandon';

  @override
  String get botAnalyse => 'Enregistrer et analyser';

  @override
  String get botSaveOnly => 'Enregistrer seulement';

  @override
  String get botPlayAgain => 'Rejouer';

  @override
  String get botEngineFailed => 'Le bot n’a pas pu jouer. Réessaie plus tard.';

  @override
  String get botLeaveConfirm => 'Quitter la partie ?';

  @override
  String get botLeave => 'Quitter';

  @override
  String get botEventName => 'Partie contre un bot';

  @override
  String get openingsPlayBot => 'Jouer contre un bot';

  @override
  String get botYou => 'Toi';

  @override
  String get botViewingEarlier => 'Tu regardes un coup précédent';

  @override
  String get libraryBotGame => 'Bot';

  @override
  String get libraryFilterBots => 'Parties contre un bot';

  @override
  String get openingsWins => 'Victoires';

  @override
  String get openingsDraws => 'Nulles';

  @override
  String get openingsLosses => 'Défaites';

  @override
  String openingsGoalGames(int goal) {
    return 'Objectif : $goal parties';
  }

  @override
  String openingsGoalProgress(int games, int goal) {
    return '$games sur $goal';
  }

  @override
  String openingsGoalLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count parties pour l’atteindre',
      one: 'Encore 1 partie pour l’atteindre',
    );
    return '$_temp0';
  }

  @override
  String openingsPositionLabel(String name) {
    return 'Position : $name';
  }

  @override
  String get openingsGamesAndDetails => 'Parties et détails';

  @override
  String get openingsAccuracyLabel => 'Précision';

  @override
  String get learnEndgamesTitle => 'Finales';

  @override
  String get learnEndgamesSubtitle =>
      'Comment tu joues tes finales : finales de tours, finales de pions et plus';

  @override
  String get endgameTopicEndgame => 'Toutes les finales';

  @override
  String get endgameTopicEndgameTip =>
      'Toutes les finales de tes parties réunies : as-tu gardé ce que tu avais ?';

  @override
  String get endgameTopicQueenMate => 'Mat avec la dame';

  @override
  String get endgameTopicQueenMateTip =>
      'Repousse le roi au bord avec la dame, sans faire pat.';

  @override
  String get endgameTopicRookMate => 'Mat avec la tour';

  @override
  String get endgameTopicRookMateTip =>
      'Le roi et la tour repoussent le roi au bord, rangée par rangée.';

  @override
  String get endgameTopicSquareRule => 'La règle du carré';

  @override
  String get endgameTopicSquareRuleTip =>
      'Si le roi atteint le carré du pion passé, il rattrape le pion.';

  @override
  String get endgameTopicKingPawn => 'Roi et pion contre roi';

  @override
  String get endgameTopicKingPawnTip =>
      'L’opposition et les cases clés décident entre gain et nulle.';

  @override
  String get endgameTopicStalemateTrap => 'Piège du pat';

  @override
  String get endgameTopicStalemateTrapTip =>
      'Avant chaque coup, vérifie que l’adversaire a encore un coup.';

  @override
  String get endgameTopicQueenVsPawn => 'Dame contre pion';

  @override
  String get endgameTopicQueenVsPawnTip =>
      'La dame bat les pions centraux et les pions cavaliers ; les pions fous et les pions tours font souvent nulle.';

  @override
  String get endgameTopicPawnEndgame => 'Finales de pions';

  @override
  String get endgameTopicPawnEndgameTip =>
      'Compte les temps : pion passé éloigné, percée, triangulation.';

  @override
  String get endgameTopicKnightVsPawn => 'Cavalier contre pion';

  @override
  String get endgameTopicKnightVsPawnTip =>
      'Le cavalier arrête le pion ; le pion tour est le cas difficile.';

  @override
  String get endgameTopicRookVsPawn => 'Tour contre pion';

  @override
  String get endgameTopicRookVsPawnTip =>
      'Compte les coups et coupe le roi adverse.';

  @override
  String get endgameTopicWrongRookPawn => 'Mauvais pion tour';

  @override
  String get endgameTopicWrongRookPawnTip =>
      'Si le fou ne contrôle pas la case de promotion, c’est nulle.';

  @override
  String get endgameTopicLucena => 'Position de Lucena';

  @override
  String get endgameTopicLucenaTip =>
      'Construis un pont : la tour protège le roi des échecs.';

  @override
  String get endgameTopicPhilidor => 'Position de Philidor';

  @override
  String get endgameTopicPhilidorTip =>
      'La tour tient la troisième rangée, puis donne des échecs par derrière.';

  @override
  String get endgameTopicRookEndgame => 'Finales de tours';

  @override
  String get endgameTopicRookEndgameTip =>
      'Garde la tour active ; les tours se placent derrière les pions passés.';

  @override
  String get endgameTopicOppositeBishops => 'Fous de couleurs opposées';

  @override
  String get endgameTopicOppositeBishopsTip =>
      'Souvent nulle : le défenseur construit une forteresse.';

  @override
  String get endgameTopicQueenEndgame => 'Finales de dames';

  @override
  String get endgameTopicQueenEndgameTip =>
      'L’échec perpétuel menace toujours : mets ton roi à l’abri.';

  @override
  String endgamesSummary(int endgames, int games) {
    return 'Des finales dans $endgames parties analysées sur $games';
  }

  @override
  String endgamesReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Atteinte $count fois',
      one: 'Atteinte une fois',
    );
    return '$_temp0';
  }

  @override
  String get endgamesKeptLabel => 'Tenu';

  @override
  String endgamesConverted(int done, int total) {
    return 'Gains concrétisés : $done sur $total';
  }

  @override
  String endgamesHeld(int done, int total) {
    return 'Positions égales tenues : $done sur $total';
  }

  @override
  String endgamesSaved(int done, int total) {
    return 'Positions perdues sauvées : $done sur $total';
  }

  @override
  String endgamesErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Erreurs dans $count parties',
      one: 'Erreurs dans 1 partie',
    );
    return '$_temp0';
  }

  @override
  String endgamesPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count parties sont encore en cours d’évaluation. Tire vers le bas pour actualiser.',
      one: '1 partie est encore en cours d’évaluation. Tire vers le bas pour actualiser.',
    );
    return '$_temp0';
  }

  @override
  String get endgamesEmptyTitle => 'Pas encore de finales';

  @override
  String get endgamesEmptyMessage =>
      'Dès qu’une partie analysée atteint une finale, tu vois ici comment tu l’as jouée.';

  @override
  String get endgamesValueWin => 'Gain';

  @override
  String get endgamesValueDraw => 'Nulle';

  @override
  String get endgamesValueLoss => 'Perte';

  @override
  String endgamesChange(String entry, String exit) {
    return '$entry → $exit';
  }

  @override
  String get endgamesShowGames => 'Tes parties';

  @override
  String get coachPlanOpenEndgames => 'Voir les finales';

  @override
  String get endgamesExact => 'vérifié exactement';

  @override
  String get endgameTrainerTitle => 'Entraîneur de finales';

  @override
  String get endgameTrainerEntry => 'Travailler les finales';

  @override
  String get endgameTrainerEntrySubtitle =>
      'Des positions classiques contre un adversaire parfait, et de la tactique';

  @override
  String endgameTrainerDue(int count) {
    return '$count à faire';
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
  String get endgameTrainerTactics => 'Tactique';

  @override
  String get endgameTrainerIdea => 'L’idée';

  @override
  String get endgameTrainerPlayOut => 'À toi de jouer';

  @override
  String get endgameTrainerPuzzles => 'Exercices de tactique';

  @override
  String get endgameGoalMate => 'Fais mat';

  @override
  String get endgameGoalWin =>
      'Gagne : promeus le pion ou atteins un mat élémentaire';

  @override
  String endgameGoalDraw(int moves) {
    return 'Tiens la nulle pendant $moves coups';
  }

  @override
  String get endgameDrillNew => 'Nouveau';

  @override
  String get endgameDrillDueNow => 'À faire';

  @override
  String endgameDrillAgain(String when) {
    return 'À refaire $when';
  }

  @override
  String endgameDrillPrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Blancs',
      'other': 'Noirs',
    });
    return 'Tu joues les $_temp0. À toi de jouer.';
  }

  @override
  String endgameDrillMovesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count coups à tenir',
      one: 'Encore 1 coup à tenir',
    );
    return '$_temp0';
  }

  @override
  String get endgameDrillThrownWin => 'Ce coup laisse échapper le gain.';

  @override
  String get endgameDrillThrownDraw => 'Ce coup perd.';

  @override
  String endgameDrillBetter(String moves) {
    return 'Mieux : $moves';
  }

  @override
  String get endgameDrillTryAgain => 'Réessayer';

  @override
  String get endgameDrillRestart => 'Recommencer';

  @override
  String get endgameDrillCheckmate => 'Échec et mat !';

  @override
  String get endgameDrillConverted =>
      'Gagné : le reste est un mat élémentaire.';

  @override
  String get endgameDrillHeld => 'Nulle tenue.';

  @override
  String get endgameDrillDraw => 'Nulle.';

  @override
  String get endgameDrillNext => 'Position suivante';

  @override
  String get endgameDrillError => 'Impossible de vérifier le coup. Réessaie.';

  @override
  String get endgamePuzzlesEmpty => 'Pas encore d’exercices pour ce thème.';

  @override
  String get endgameLessonStepsTitle => 'Comment faire';

  @override
  String get endgameLessonMistakeTitle => 'Erreur typique';

  @override
  String get endgameLessonExampleTitle => 'Exemple';

  @override
  String get endgameLessonQueenMateSteps =>
      'Enferme le roi avec la dame seule : place-la à un saut de cavalier du roi et suis chaque coup du roi, pour que la cage rétrécisse.\nUne fois le roi au bord, arrête-toi et rapproche ton propre roi.\nFais mat avec la dame sur le bord, protégée par ton roi ou avec ton roi en face.';

  @override
  String get endgameLessonQueenMateMistake =>
      'Le pat. Quand le roi seul n’a plus qu’une ou deux cases, vérifie avant chaque coup de dame qu’il a encore un coup.';

  @override
  String get endgameLessonQueenMateExample => 'Qc8 est mat. Qc7 serait pat.';

  @override
  String get endgameLessonRookMateSteps =>
      'Coupe le roi avec la tour le long d’une rangée ou d’une colonne.\nRapproche ton roi jusqu’à ce que les rois soient face à face, avec une case entre eux.\nQuand ils sont face à face, donne échec sur le côté : le roi doit reculer.\nSi le roi s’écarte sur le côté à la place, joue un coup d’attente avec la tour le long de sa ligne.\nRecommence jusqu’à ce que le roi soit au bord ; l’échec y est mat.';

  @override
  String get endgameLessonRookMateMistake =>
      'Donner échec quand les rois ne sont pas face à face, ou laisser la tour sans protection à côté du roi adverse.';

  @override
  String get endgameLessonRookMateExample =>
      'Les rois sont face à face : Ra8 est mat.';

  @override
  String get endgameLessonSquareRuleSteps =>
      'Trace un carré du pion passé jusqu’à sa rangée de promotion : chaque côté est aussi long que le chemin du pion jusqu’à la case de promotion.\nSi le roi défenseur peut entrer dans le carré, il rattrape le pion.\nS’il ne peut pas, le pion va à dame, sauf si son propre roi le bloque.\nUn pion sur sa rangée de départ peut avancer de deux cases : compte son carré à partir de la rangée suivante.';

  @override
  String get endgameLessonSquareRuleMistake =>
      'Jouer d’abord un autre coup. Un seul temps décide de la course.';

  @override
  String get endgameLessonSquareRuleExample =>
      'Les Noirs jouent : seul Ke5 fait nulle, en entrant dans le carré du pion b.';

  @override
  String get endgameLessonKingPawnSteps =>
      'Place ton roi devant le pion, pas derrière.\nVise les cases clés : deux rangées devant le pion ; à partir de la cinquième rangée, aussi une rangée devant.\nQuand les rois sont face à face, le camp qui n’a pas à jouer a l’opposition.\nEn défense : reste devant le pion et recule tout droit, pour pouvoir reprendre l’opposition.\nUn pion tour fait nulle dès que le roi défenseur atteint le coin.';

  @override
  String get endgameLessonKingPawnMistake =>
      'Pousser le pion trop tôt. Avec ton roi devant, le pion peut attendre.';

  @override
  String get endgameLessonKingPawnExample =>
      'Seul Kd5 gagne : le roi passe devant le pion, sur une case clé.';

  @override
  String get endgameLessonQueenVsPawnSteps =>
      'Donne échec ou attaque le pion pour que le roi doive se placer devant lui.\nÀ chaque fois, ton roi gagne un coup libre pour se rapprocher.\nRecommence jusqu’à ce que ton roi aide à gagner le pion ou à mater.\nContre un pion central ou un pion cavalier, cela gagne toujours.\nContre un pion tour ou un pion fou, le défenseur utilise le pat dans le coin : en général nulle, sauf si ton roi est déjà proche.';

  @override
  String get endgameLessonQueenVsPawnMistake =>
      'Donner échec au hasard. Chaque échec doit pousser le roi sur la case de promotion du pion.';

  @override
  String get endgameLessonQueenVsPawnExample =>
      'Un pion central perd : les Blancs commencent par un échec, Qg2+, Qh2+ ou Qg4+.';

  @override
  String get endgameLessonPawnEndgameSteps =>
      'Compte avant d’échanger vers une finale de pions : il n’y a pas de retour en arrière.\nAmène d’abord ton roi au centre ; en finale de pions, c’est ta pièce la plus forte.\nUn pion passé éloigné gagne : il attire le roi adverse, et ton roi prend les pions de l’autre côté.\nPions face à face : une percée peut créer un pion passé. Compte s’il va à dame le premier.\nAvec trois coups de roi autour d’une case (triangulation), tu donnes le trait à ton adversaire.';

  @override
  String get endgameLessonPawnEndgameMistake =>
      'Échanger les dernières pièces vers une finale de pions perdue, ou pousser les pions avant que ton roi soit en place.';

  @override
  String get endgameLessonPawnEndgameExample =>
      'La percée : seul b6 gagne. Quoi que prennent les Noirs, un pion blanc va à dame.';

  @override
  String get endgameLessonKnightVsPawnSteps =>
      'Le cavalier arrête le mieux un pion par devant, sur la case de promotion ou la case d’avant.\nCompte les coups de cavalier jusqu’au chemin du pion : si le cavalier y arrive à temps, il tient.\nUn pion tour est le cas difficile : près du bord, le cavalier a peu de cases.\nAvec ton roi proche, le cavalier gagne en général le pion.';

  @override
  String get endgameLessonKnightVsPawnMistake =>
      'Poursuivre le pion par derrière. Va sur son chemin, devant lui.';

  @override
  String get endgameLessonKnightVsPawnExample =>
      'Seul Nd6 tient : de là, le cavalier atteint à temps le chemin du pion.';

  @override
  String get endgameLessonRookVsPawnSteps =>
      'Compte : combien de coups faut-il au pion, et combien à ton roi pour l’atteindre ?\nCoupe le roi adverse du pion avec la tour.\nLa tour est la plus forte derrière le pion.\nSi ton roi arrive à temps, la tour gagne ; sinon c’est souvent nulle, et parfois le pion gagne même.';

  @override
  String get endgameLessonRookVsPawnMistake =>
      'Donner échec au roi par devant : il avance à côté de son pion.';

  @override
  String get endgameLessonRookVsPawnExample =>
      'Seul Rf7 gagne : la tour passe derrière le pion.';

  @override
  String get endgameLessonWrongRookPawnSteps =>
      'Un pion tour avec un fou qui ne contrôle pas la case de promotion : si le roi défenseur atteint le coin, c’est nulle.\nEn défense : cours vers le coin ; une fois là, le roi ne peut plus en être chassé.\nEn attaque : tiens le roi hors du coin avec ton propre roi ; le fou ne peut pas le faire seul.';

  @override
  String get endgameLessonWrongRookPawnMistake =>
      'En défense : courir après le pion au lieu d’aller dans le coin.';

  @override
  String get endgameLessonWrongRookPawnExample =>
      'Les Noirs jouent : seul Kf7 fait nulle. Le roi file vers h8, une case que le fou ne peut pas contrôler.';

  @override
  String get endgameLessonLucenaSteps =>
      'La position : ton roi sur la case de promotion, le pion sur la septième rangée, le roi adverse coupé par ta tour, la tour adverse qui donne échec sur le côté.\nPlace ta tour sur la quatrième rangée.\nSors le roi en direction de ta tour.\nQuand les échecs arrivent, la tour les bloque : c’est le pont.';

  @override
  String get endgameLessonLucenaMistake =>
      'Sortir le roi avant que la tour soit prête : les échecs ne s’arrêtent jamais.';

  @override
  String get endgameLessonLucenaExample =>
      'Rd4 prépare le pont : le roi sort, et la tour bloque les échecs en b4.';

  @override
  String get endgameLessonPhilidorSteps =>
      'Défendre tour contre tour et pion : garde ton roi sur la case de promotion ou devant le pion.\nTa tour tient ta troisième rangée, pour que le roi adverse ne puisse pas avancer.\nQuand le pion avance sur cette rangée, le roi perd son abri : donne alors échec par derrière, depuis ta première rangée.';

  @override
  String get endgameLessonPhilidorMistake =>
      'Quitter la troisième rangée trop tôt, ou attendre passivement sur la dernière rangée : le roi adverse avance et tu te retrouves dans une Lucena perdante.';

  @override
  String get endgameLessonPhilidorExample =>
      'Les Noirs tiennent : la tour garde la sixième rangée. Dès que le pion avance en e6, la tour donne échec par derrière.';

  @override
  String get endgameLessonRookEndgameSteps =>
      'Une tour active vaut un pion : attaque des pions, coupe le roi, donne échec de loin.\nLes tours se placent derrière les pions passés, les tiens comme ceux de l’adversaire.\nCoupe le roi adverse de ton pion passé.\nEn défense, garde la tour active plutôt qu’attachée à un pion.\nBeaucoup de finales de tours avec un pion de plus sont nulles : compte avant d’échanger.';

  @override
  String get endgameLessonRookEndgameMistake =>
      'Une tour passive, devant le pion ou attachée à la défense.';

  @override
  String get endgameLessonRookEndgameExample =>
      'Seul Rh4 gagne : la tour passe derrière le pion passé.';

  @override
  String get endgameLessonOppositeBishopsSteps =>
      'Avec des fous de couleurs opposées, même deux pions de plus font souvent nulle.\nEn défense : bloque les pions passés sur des cases de la couleur de ton fou ; l’autre fou ne pourra jamais les attaquer.\nEn attaque : il te faut des pions passés éloignés l’un de l’autre, pour que le roi et le fou ne puissent pas arrêter les deux.\nAvec d’autres pièces encore sur l’échiquier, l’attaquant est plus fort : le fou frappe des cases que l’autre ne peut pas défendre.';

  @override
  String get endgameLessonOppositeBishopsMistake =>
      'En défense : mettre tes pions sur des cases que le fou adverse attaque.';

  @override
  String get endgameLessonOppositeBishopsExample =>
      'Les Noirs jouent : seul Ke8 tient. Le roi va bloquer le pion.';

  @override
  String get endgameLessonQueenEndgameSteps =>
      'Cherche d’abord les échecs : l’échec perpétuel sauve beaucoup de finales de dames perdues.\nMets ton propre roi à l’abri des échecs avant de pousser.\nUn pion passé très avancé compte plus que le matériel.\nCentralise la dame ; depuis le centre, elle atteint les deux ailes.';

  @override
  String get endgameLessonQueenEndgameMistake =>
      'Un roi sans abri : l’adversaire donne échec sans fin, ou gagne du matériel avec une fourchette.';

  @override
  String get endgameLessonQueenEndgameExample =>
      'Les Noirs jouent : seul Qg5+ tient. Les Noirs donnent échec, et continuent.';

  @override
  String get endgameLessonEndgameSteps =>
      'Active ton roi : en finale, c’est une pièce forte.\nCrée un pion passé et pousse-le.\nAvec l’avantage, échange les pièces ; en retard, échange les pions.\nDeux faiblesses : une faiblesse peut se défendre, deux en général non.\nTu as le temps : pense en plans et compte les coups.';

  @override
  String get endgameLessonEndgameMistake =>
      'La précipitation. La plupart des finales se perdent sur un coup rapide, pas par manque de connaissances.';

  @override
  String get rewardsInfoMessage =>
      'Chaque domaine monte de niveau grâce à ton propre travail : étapes d’entraînement, cartes apprises, parties revues, erreurs dont tes parties prouvent qu’elles sont corrigées. Un niveau coûte un peu plus que le précédent, jusqu’à 99. La discipline compte les jours où tu t’es entraîné parmi les 99 derniers, donc elle baisse quand tu fais une pause. Tous les dix niveaux, l’emblème change.';

  @override
  String get rewardsBalanceTitle => 'Équilibre';

  @override
  String get rewardsShareButton => 'Partager le profil';

  @override
  String get rewardsShareFailed => 'Le partage n’a pas marché. Réessaie.';

  @override
  String get rewardsShareSend => 'Partager';

  @override
  String rewardsShareText(String url) {
    return 'Regarde mes stats d’échecs ! Entraîne-toi avec moi sur Bogner Chess : $url';
  }

  @override
  String get rewardsShareCardTitle => 'Mes stats d’échecs';

  @override
  String get rewardsShareCardCta => 'Entraîne-toi avec moi. Télécharge l’app :';

  @override
  String get rewardsLanesTitle => 'Domaines';

  @override
  String get rewardsEarnedTitle => 'Étapes';

  @override
  String get rewardsOpenTitle => 'En cours';

  @override
  String get rewardsNoneEarned =>
      'Ta première étape viendra avec ton entraînement.';

  @override
  String get rewardsNew => 'Nouveau';

  @override
  String rewardsLaneA11y(String lane, int level) {
    return '$lane, niveau $level';
  }

  @override
  String rewardsLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String rewardsLevelPoints(int points, int next) {
    return '$points points sur $next';
  }

  @override
  String rewardsTopLevel(int points) {
    return 'Niveau maximal · $points points';
  }

  @override
  String rewardsDisciplineDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days des 99 derniers jours',
      one: '1 des 99 derniers jours',
    );
    return '$_temp0';
  }

  @override
  String get rewardsStripAll => 'Tous les niveaux';

  @override
  String get rewardsMeasuresTitle => 'Ce que ça mesure';

  @override
  String get rewardsHowTitle => 'Comment progresser';

  @override
  String get rewardsLaneStrengthMeaning =>
      'À quel point tu perds rarement du matériel ou laisses passer une tactique : pièces en prise, menaces ignorées, tactiques et punitions manquées.';

  @override
  String get rewardsLaneStrengthHow =>
      'Entraîne les exercices tirés de tes propres erreurs de ce type. Chaque fois qu’une position passe dans la boîte suivante : 1 point. Une erreur dont tes parties prouvent qu’elle est corrigée : 25 points.';

  @override
  String get rewardsLaneVisionMeaning =>
      'À quel point tu juges bien la position : échanges, sécurité du roi, plans.';

  @override
  String get rewardsLaneVisionHow =>
      'Entraîne les exercices tirés de tes erreurs d’échanges, de sécurité du roi et de jeu positionnel. Chaque fois qu’une position passe dans la boîte suivante : 1 point. Une erreur dont tes parties prouvent qu’elle est corrigée : 25 points.';

  @override
  String get rewardsLaneKnowledgeMeaning =>
      'À quel point tu connais tes ouvertures.';

  @override
  String get rewardsLaneKnowledgeHow =>
      'Apprends ton répertoire dans l’entraîneur d’ouvertures : 2 points par position apprise. Exercices tirés de tes erreurs d’ouverture : 1 point par boîte gagnée, 25 quand l’erreur est prouvée corrigée.';

  @override
  String get rewardsLanePrecisionMeaning =>
      'À quel point tu joues les finales avec sûreté.';

  @override
  String get rewardsLanePrecisionHow =>
      'Joue les exercices de finale et les exercices tirés de tes erreurs de finale : 1 point chaque fois que l’un passe dans la boîte suivante, 25 quand une erreur de finale est prouvée corrigée.';

  @override
  String get rewardsLaneWisdomMeaning =>
      'Ce que tu apprends de tes propres parties.';

  @override
  String get rewardsLaneWisdomHow =>
      'Ouvre une partie analysée et passe en revue chaque moment clé de son bilan : 10 points par partie, une fois par partie. Une analyse que tu n’as jamais regardée ne compte pas.';

  @override
  String get rewardsLaneBattleMeaning =>
      'Ta façon de te battre dans tes parties.';

  @override
  String get rewardsLaneBattleHow =>
      'Pas encore compté. Les points viendront de tes parties elles-mêmes.';

  @override
  String get rewardsLaneDisciplineMeaning =>
      'La régularité de ton entraînement : les jours où tu t’es entraîné sur les 99 derniers.';

  @override
  String get rewardsLaneDisciplineHow =>
      'Résous au moins un exercice, un exercice de finale ou une carte d’ouverture dans la journée, et elle compte. Les jours de plus de 99 jours sortent du compte, donc le niveau baisse quand tu fais une pause.';

  @override
  String rewardsToNext(int points, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Encore $points points jusqu’au niveau $level',
      one: 'Encore 1 point jusqu’au niveau $level',
    );
    return '$_temp0';
  }

  @override
  String get exercisesLinePrompt => 'Continue : quel est le coup suivant ?';

  @override
  String exercisesLineMissed(String san) {
    return 'Pas celui-là. Le moteur joue $san ici.';
  }

  @override
  String get exercisesLineDone => 'Voilà l’idée du coup.';

  @override
  String get learnTacticsTitle => 'Tactique';

  @override
  String get learnTacticsSubtitle =>
      'Exercices par thème et par classement ; ils comptent pour ta Force';

  @override
  String get tacticsTitle => 'Tactique';

  @override
  String get tacticsRatingTitle => 'Classement des exercices';

  @override
  String tacticsRatingRange(int min, int max) {
    return '$min à $max';
  }

  @override
  String get tacticsRandomTitle => 'Exercices au hasard';

  @override
  String get tacticsRandomSubtitle =>
      'Tous les thèmes mélangés, dans ta plage de classement';

  @override
  String get tacticsThemesTitle => 'Ou choisis des thèmes';

  @override
  String get tacticsGroupMotifs => 'Motifs';

  @override
  String get tacticsGroupMates => 'Mats';

  @override
  String get tacticsGroupPhases => 'Phase de la partie';

  @override
  String tacticsStart(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Commencer avec $count thèmes',
      one: 'Commencer avec 1 thème',
    );
    return '$_temp0';
  }

  @override
  String tacticsPuzzleRating(int rating) {
    return 'Classement $rating';
  }

  @override
  String get tacticsEmptyTitle => 'Aucun exercice ici';

  @override
  String get tacticsEmptyMessage =>
      'Aucun exercice non résolu pour ce choix. Élargis la plage de classement ou choisis d’autres thèmes.';

  @override
  String get tacticsDoneMessage =>
      'Tu as résolu tous les exercices de ce choix.';

  @override
  String tacticsTheme(String theme) {
    String _temp0 = intl.Intl.selectLogic(theme, {
      'fork': 'Fourchette',
      'pin': 'Clouage',
      'skewer': 'Enfilade',
      'discoveredAttack': 'Attaque à la découverte',
      'doubleCheck': 'Échec double',
      'hangingPiece': 'Pièce en prise',
      'trappedPiece': 'Pièce piégée',
      'sacrifice': 'Sacrifice',
      'deflection': 'Déviation',
      'attraction': 'Attraction',
      'clearance': 'Dégagement',
      'interference': 'Interception',
      'xRayAttack': 'Attaque rayons X',
      'intermezzo': 'Coup intermédiaire',
      'quietMove': 'Coup tranquille',
      'defensiveMove': 'Coup défensif',
      'capturingDefender': 'Éliminer le défenseur',
      'exposedKing': 'Roi exposé',
      'kingsideAttack': 'Attaque à l’aile roi',
      'attackingF2F7': 'Attaque sur f2/f7',
      'promotion': 'Promotion',
      'advancedPawn': 'Pion avancé',
      'mateIn1': 'Mat en 1',
      'mateIn2': 'Mat en 2',
      'mateIn3': 'Mat en 3',
      'backRankMate': 'Mat du couloir',
      'smotheredMate': 'Mat étouffé',
      'arabianMate': 'Mat arabe',
      'anastasiaMate': 'Mat d’Anastasia',
      'hookMate': 'Mat de l’hameçon',
      'opening': 'Ouverture',
      'middlegame': 'Milieu de partie',
      'endgame': 'Finale',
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
    return 'Niveau $level atteint';
  }

  @override
  String puzzleTallyRight(int count) {
    return '$count justes';
  }

  @override
  String puzzleTallyWrong(int count) {
    return '$count faux';
  }

  @override
  String puzzleTallyStreak(int count) {
    return 'Série $count';
  }

  @override
  String puzzleTallyStrength(String points) {
    return 'Force $points';
  }

  @override
  String puzzleTallyRating(int rating) {
    return 'Ton classement $rating';
  }

  @override
  String puzzleTallyBest(int count) {
    return 'Record $count';
  }

  @override
  String puzzleStreakBonus(int streak, String factor) {
    return 'Série $streak : points ×$factor';
  }

  @override
  String puzzleTallyPoints(String points) {
    return 'Points $points';
  }

  @override
  String get learnCoursesTitle => 'Cours';

  @override
  String get learnCoursesSubtitle =>
      'Apprends pas à pas, avec des vidéos et des exercices';

  @override
  String get coursesTitle => 'Cours';

  @override
  String get coursesEmptyTitle => 'Pas encore de cours';

  @override
  String get coursesEmptyMessage => 'Les cours arriveront bientôt ici.';

  @override
  String get coursesFree => 'Gratuit';

  @override
  String get coursesLocked => 'Bientôt';

  @override
  String coursesLessonsDone(int done, int total) {
    return '$done leçons sur $total';
  }

  @override
  String get coursesLevelBeginner => 'Débutant';

  @override
  String get coursesLevelIntermediate => 'Intermédiaire';

  @override
  String get coursesLevelAdvanced => 'Avancé';

  @override
  String get coursesLockedTitle => 'Pas encore disponible';

  @override
  String get coursesLockedMessage => 'Ce cours te sera bientôt ouvert.';

  @override
  String get coursesMissingTitle => 'Cours introuvable';

  @override
  String get coursesMissingMessage =>
      'Il faut peut-être une version plus récente de l’app.';

  @override
  String get coursesStart => 'Commencer le cours';

  @override
  String get coursesStartAgain => 'Recommencer';

  @override
  String coursesContinue(String lesson) {
    return 'Continuer : $lesson';
  }

  @override
  String get coursesVideoFailed => 'La vidéo n’a pas pu être chargée.';

  @override
  String get coursesVideoPlay => 'Lire';

  @override
  String get coursesVideoPause => 'Pause';

  @override
  String get coursesRight => 'Juste !';

  @override
  String get coursesTryAgain => 'Pas tout à fait. Réessaie.';

  @override
  String get coursesTargetsDone => 'Terminé : toutes les cibles atteintes.';

  @override
  String get coursesTargetsCheck =>
      'N’attaque pas le roi ici. Essaie un autre coup.';

  @override
  String get coursesTargetsTooMany => 'Trop de coups. Recommence.';

  @override
  String coursesTargetsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count cibles',
      one: 'Encore 1 cible',
    );
    return '$_temp0';
  }

  @override
  String coursesTargetsLeftOf(int count, int moves, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count cibles',
      one: 'Encore 1 cible',
    );
    return '$_temp0 · coup $moves sur $max';
  }

  @override
  String get coursesNext => 'Continuer';

  @override
  String get coursesFinishLesson => 'Terminer la leçon';

  @override
  String get coursesLessonDone => 'Leçon terminée';

  @override
  String get coursesSaveFailed =>
      'Ta progression n’a pas pu être enregistrée. Refais la leçon plus tard.';

  @override
  String coursesNextLesson(String lesson) {
    return 'Leçon suivante : $lesson';
  }

  @override
  String get coursesBackToCourse => 'Retour au cours';

  @override
  String get puzzleAnalyse => 'Analyser';

  @override
  String get puzzleLeaveTitle => 'Quitter les exercices ?';

  @override
  String get puzzleLeaveMessage =>
      'Ta session se termine. Les exercices résolus restent enregistrés.';

  @override
  String get puzzleLeaveConfirm => 'Quitter';

  @override
  String get puzzleLeaveCancel => 'Continuer';

  @override
  String puzzleClock(String puzzle, String session) {
    return 'Exercice $puzzle · Session $session';
  }

  @override
  String get tacticsStandingTitle => 'Ton bilan';

  @override
  String tacticsStandingRating(int rating) {
    return 'Classement tactique $rating';
  }

  @override
  String tacticsStandingStreak(int streak, int best) {
    return 'Série $streak · Record $best';
  }

  @override
  String tacticsStandingTime(String time) {
    return 'Temps passé sur les exercices : $time';
  }

  @override
  String tacticsDuration(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get tacticsSolvedTitle => 'Exercices résolus';

  @override
  String get tacticsSolvedSubtitle => 'Revois les exercices que tu as résolus';

  @override
  String get tacticsSolvedEmptyTitle => 'Rien de résolu pour l’instant';

  @override
  String get tacticsSolvedEmptyMessage =>
      'Les exercices que tu résous apparaissent ici.';

  @override
  String get tacticsSolvedClean => 'Du premier coup';

  @override
  String get tacticsSolvedAfterMistake => 'Après un coup faux';

  @override
  String tacticsSolvedLine(int rating, String date) {
    return 'Classement $rating · $date';
  }

  @override
  String get tacticsSolvedReplay => 'Solution';

  @override
  String get achievementsTitle => 'Badges';

  @override
  String achievementsCount(int earned, int total) {
    return '$earned sur $total obtenus';
  }

  @override
  String get achievementsNoneEarned =>
      'Ton premier badge t’attend : joue une partie ou résous un exercice.';

  @override
  String get achievementsRarityCommon => 'Commun';

  @override
  String get achievementsRarityRare => 'Rare';

  @override
  String get achievementsRarityEpic => 'Épique';

  @override
  String get achievementsRarityLegendary => 'Légendaire';

  @override
  String achievementsEarnedOn(String date) {
    return 'Obtenu le $date';
  }

  @override
  String achievementsTileEarned(String name) {
    return '$name, obtenu';
  }

  @override
  String achievementsTileOpen(String name) {
    return '$name, pas encore obtenu';
  }

  @override
  String achievementsNewTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux badges',
      one: 'Nouveau badge',
    );
    return '$_temp0';
  }

  @override
  String get achievementsShowAll => 'Tous les badges';

  @override
  String get achievementsShareCardTitle => 'Badge obtenu';

  @override
  String achievementsShareText(String name, String url) {
    return 'J’ai obtenu le badge $name sur Bogner Chess ! Entraîne-toi avec moi : $url';
  }

  @override
  String get achievementsShareButton => 'Partager le badge';

  @override
  String get learnPrepTitle => 'Préparation de partie';

  @override
  String get learnPrepSubtitle =>
      'Des lignes contre ton prochain adversaire, apprises par cœur';

  @override
  String get prepTitle => 'Préparation';

  @override
  String get prepNew => 'Nouvelle préparation';

  @override
  String get prepEmpty =>
      'Pas encore de préparation. Avant ta prochaine partie, rassemble les lignes que tu attends contre ton adversaire et apprends-les ici.';

  @override
  String get prepLoadFailed => 'La préparation n’a pas pu être chargée.';

  @override
  String get prepSaveFailed => 'Ça n’a pas marché. Réessaie.';

  @override
  String get prepShowArchived => 'Afficher les archives';

  @override
  String get prepHideArchived => 'Masquer les archives';

  @override
  String get prepArchivedTag => 'Archivée';

  @override
  String get prepSourceAi => 'Coach IA';

  @override
  String get prepSourceCoach => 'De ton professeur';

  @override
  String get prepWithWhite => 'Avec les Blancs';

  @override
  String get prepWithBlack => 'Avec les Noirs';

  @override
  String get prepWhite => 'Blancs';

  @override
  String get prepBlack => 'Noirs';

  @override
  String get prepDetails => 'Détails';

  @override
  String get prepDefaultTitle => 'Préparation';

  @override
  String get prepFieldTitle => 'Titre';

  @override
  String get prepFieldTitleHint => 'p. ex. Ronde 5';

  @override
  String get prepFieldSide => 'Ta couleur';

  @override
  String get prepFieldDate => 'Date de la partie';

  @override
  String get prepFieldDateNone => 'Non définie';

  @override
  String get prepFieldOpponent => 'Adversaire';

  @override
  String get prepFieldOpponentNone => 'Aucun adversaire';

  @override
  String get prepFieldRating => 'Elo de l’adversaire';

  @override
  String get prepCreate => 'Créer';

  @override
  String get prepSave => 'Enregistrer';

  @override
  String get prepCancel => 'Annuler';

  @override
  String get prepEdit => 'Modifier';

  @override
  String get prepOpponentNew => 'Nouvel adversaire';

  @override
  String get prepOpponentsEmpty => 'Pas encore d’adversaires.';

  @override
  String get prepOpponentFideSearch => 'Nom ou ID FIDE';

  @override
  String get prepOpponentFideSearchHint => 'p. ex. Mangasaryan Arsen';

  @override
  String get prepOpponentFideNone =>
      'La FIDE ne connaît personne avec ce nom ou cet ID.';

  @override
  String prepOpponentFideBorn(int year) {
    return 'né en $year';
  }

  @override
  String get prepOpponentFideFailed =>
      'La FIDE est injoignable. Réessaie dans un instant.';

  @override
  String get prepNotes => 'Notes';

  @override
  String get prepNotesEmpty => 'Pas encore de notes.';

  @override
  String get prepNotesHint => 'Que joue ton adversaire ? Que vises-tu ?';

  @override
  String get prepLines => 'Lignes';

  @override
  String get prepLinesEmpty =>
      'Pas encore de lignes. Ajoute-les sur l’échiquier ou importe un PGN.';

  @override
  String get prepLinesEmptyReadOnly =>
      'Cette préparation n’a pas encore de lignes.';

  @override
  String prepLinesKnown(int known, int total) {
    return '$known lignes sur $total maîtrisées';
  }

  @override
  String get prepEditLines => 'Modifier les lignes';

  @override
  String get prepViewLines => 'Voir les lignes';

  @override
  String get prepDrillLearn => 'Apprendre';

  @override
  String get prepDrillLearnHint => 'Parcours chaque ligne avec ses notes.';

  @override
  String get prepDrillRecall => 'Jouer de mémoire';

  @override
  String get prepDrillRecallHint =>
      'Les lignes manquées reviennent jusqu’à ce que chaque coup soit juste deux fois de suite.';

  @override
  String get prepDrillCheck => 'Dernière révision';

  @override
  String get prepDrillCheckHint =>
      'Chaque ligne une fois avant la partie, puis les lignes manquées encore une fois.';

  @override
  String get prepOpponentGames => 'Parties de l’adversaire';

  @override
  String get prepOpponentGamesNoOpponent =>
      'Choisis un adversaire dans les détails pour importer ses parties.';

  @override
  String get prepOpponentGamesNone =>
      'Pas d’adversaire pour cette préparation.';

  @override
  String prepOpponentGamesCount(int count, String side, int total) {
    return '$count parties avec $side ($total au total)';
  }

  @override
  String get prepOpponentGamesHint =>
      'Importe ses parties en PGN, p. ex. depuis ChessBase Online ou un site de tournoi. L’éditeur montre alors ce qu’il a joué dans chaque position.';

  @override
  String get prepOpponentGamesNoneYet =>
      'Aucune partie de l’adversaire importée pour l’instant.';

  @override
  String get prepOpponentImport => 'Importer des parties (PGN)';

  @override
  String prepOpponentImportNone(String name) {
    return 'Aucune partie trouvée avec $name chez les Blancs ou les Noirs.';
  }

  @override
  String prepOpponentImported(int added, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added nouvelles parties',
      one: '1 nouvelle partie',
      zero: 'Aucune nouvelle partie',
    );
    return '$_temp0, $skipped ignorées';
  }

  @override
  String prepOpponentHere(int games) {
    return 'L’adversaire ici ($games parties)';
  }

  @override
  String get prepOpponentHereNone => 'Jamais atteinte dans ses parties.';

  @override
  String prepOpponentMoveGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parties',
      one: '1 partie',
    );
    return '$_temp0';
  }

  @override
  String get prepPgnPaste => 'Coller un PGN';

  @override
  String get prepPgnPasteHint => '1. e4 c6 2. d4 d5…';

  @override
  String get prepPgnFile => 'Choisir un fichier PGN';

  @override
  String get prepPgnUse => 'Importer';

  @override
  String get prepPgnUnreadable => 'Le PGN n’a pas pu être lu.';

  @override
  String prepPgnInvalid(int number, String san) {
    return 'Le coup $number ($san) n’est pas légal ; les lignes n’ont pas été enregistrées.';
  }

  @override
  String get prepPgnCopied => 'PGN copié';

  @override
  String get prepCopyPgn => 'Copier le PGN';

  @override
  String get prepArchive => 'Archiver';

  @override
  String get prepUnarchive => 'Remettre dans la liste';

  @override
  String get prepDelete => 'Supprimer';

  @override
  String prepDeleteConfirm(String title) {
    return 'Supprimer $title ?';
  }

  @override
  String get prepEditorEmpty => 'Joue le premier coup sur l’échiquier.';

  @override
  String get prepImportPgn => 'Importer un PGN';

  @override
  String get prepImportReplace => 'Remplacer les lignes par celles importées ?';

  @override
  String get prepImportReplaceYes => 'Remplacer';

  @override
  String get prepLinesSaved => 'Lignes enregistrées';

  @override
  String get prepUnsaved => 'Enregistrer les modifications des lignes ?';

  @override
  String get prepDiscard => 'Ne pas enregistrer';

  @override
  String get prepBack => 'Retour';

  @override
  String get prepForward => 'Avant';

  @override
  String get prepComment => 'Commentaire';

  @override
  String prepCommentOn(String move) {
    return 'Commentaire sur $move';
  }

  @override
  String get prepCommentHint => 'Pourquoi ce coup ? Que veut l’adversaire ?';

  @override
  String get prepPromote => 'En faire la ligne principale';

  @override
  String get prepDeleteMove => 'Supprimer le coup et la suite';

  @override
  String prepDrillLineOf(int current, int total) {
    return 'Ligne $current sur $total';
  }

  @override
  String prepDrillKnown(int known, int total) {
    return '$known/$total maîtrisées';
  }

  @override
  String get prepDrillLearnStart =>
      'La position de départ. Avance dans la ligne.';

  @override
  String get prepDrillLineEnd => 'Fin de la ligne.';

  @override
  String get prepDrillLineDone => 'Ligne terminée.';

  @override
  String prepDrillWrong(String move) {
    return 'Pas celui-là : $move. Joue-le sur l’échiquier.';
  }

  @override
  String get prepDrillYourMove => 'À toi de jouer.';

  @override
  String get prepDrillNextMove => 'Coup suivant';

  @override
  String get prepDrillNextLine => 'Ligne suivante';

  @override
  String get prepDrillDoneTitle => 'Terminé';

  @override
  String prepDrillDoneLearn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes parcourues.',
      one: '1 ligne parcourue.',
    );
    return '$_temp0';
  }

  @override
  String prepDrillDoneText(int lines, int mistakes) {
    String _temp0 = intl.Intl.pluralLogic(
      lines,
      locale: localeName,
      other: '$lines lignes',
      one: '1 ligne',
    );
    String _temp1 = intl.Intl.pluralLogic(
      mistakes,
      locale: localeName,
      other: '$mistakes erreurs',
      one: '1 erreur',
      zero: 'aucune erreur',
    );
    return '$_temp0, $_temp1.';
  }

  @override
  String get prepDrillAgain => 'Encore une fois';

  @override
  String get prepDrillBack => 'Retour à la préparation';

  @override
  String get gameDetailEdit => 'Modifier les infos';

  @override
  String get gameDetailCopyPgn => 'Copier le PGN';

  @override
  String get gameDetailPgnCopied => 'PGN copié. Colle-le où tu veux.';

  @override
  String get gameDetailEditSaved => 'Enregistré.';

  @override
  String get gameDetailEditFailed => 'Échec de l’enregistrement. Réessaie.';

  @override
  String get metadataColorLocked =>
      'Une analyse est en cours. Tu pourras changer la couleur une fois qu’elle sera terminée.';

  @override
  String get gameDetailColorChangeTitle => 'Changer ta couleur ?';

  @override
  String get gameDetailColorChangeMessage =>
      'L’analyse, les commentaires du coach et les exercices de cette partie ont été faits pour l’autre camp et seront supprimés. La première fois, l’analyse ne compte pas dans ta limite, tu peux donc analyser la partie à nouveau.';

  @override
  String get gameDetailColorChangeConfirm => 'Changer la couleur';

  @override
  String get prepAiCreate => 'Laisser le coach préparer';

  @override
  String get prepAiCreateHint =>
      'Le coach IA construit les lignes à partir des parties importées de ton adversaire et de ton répertoire, et explique tes coups. Jusqu’à trois par jour.';

  @override
  String get prepAiNeedsOpponent =>
      'Choisis d’abord l’adversaire : le coach te prépare contre ses parties.';

  @override
  String prepAiLimit(int hours) {
    return 'Le coach prépare trois parties par jour. Réessaie dans $hours h.';
  }

  @override
  String get prepAiPreparingTag => 'En cours';

  @override
  String get prepAiPreparingTitle => 'Le coach prépare tes lignes';

  @override
  String get prepAiPreparingBody =>
      'Ça prend quelques minutes. Tu peux quitter cet écran ; tu recevras une notification quand ce sera prêt.';

  @override
  String get prepAiFailedTitle => 'Le coach n’a pas pu préparer cette partie';

  @override
  String get prepAiFailedBody =>
      'Supprime-la et redemande, ou fais la préparation toi-même.';

  @override
  String get entryVoice => 'Dicter les coups';

  @override
  String get entryVoiceStop => 'Arrêter l’écoute';

  @override
  String get voiceStarting => 'Préparation du micro…';

  @override
  String get voicePrompt => 'Dis ton coup, p. ex. « knight f3 » ou « e4 ».';

  @override
  String voicePlayed(String san) {
    return '$san joué';
  }

  @override
  String get voiceListeningOn => 'J’écoute le coup suivant.';

  @override
  String get voiceUndone => 'Coup repris';

  @override
  String voiceHeard(String text) {
    return 'Entendu : « $text »';
  }

  @override
  String get voiceInstead => 'Tu voulais dire autre chose ?';

  @override
  String get voiceWhich => 'Quel coup ? Touche-le ou redis-le.';

  @override
  String get voiceNotUnderstood => 'Aucun coup légal là-dedans. Réessaie.';

  @override
  String get voiceNoSpeech => 'Rien entendu. Touche le micro pour continuer.';

  @override
  String get voicePermission =>
      'Autorise le micro et la reconnaissance vocale dans Réglages pour dicter tes coups.';

  @override
  String get voiceOpenSettings => 'Réglages';

  @override
  String get voiceUnavailable =>
      'La reconnaissance vocale pour cette langue ne marche pas hors ligne sur cet appareil. Active la Dictée dans Réglages › Général › Clavier, avec cette langue comme clavier.';

  @override
  String get voiceAudio => 'Le micro est occupé. Réessaie dans un instant.';

  @override
  String get voiceFailed =>
      'La reconnaissance vocale n’a pas marché. Réessaie.';

  @override
  String voiceSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get entryAppleSpeech => 'Utiliser la reconnaissance vocale d’Apple';

  @override
  String get voiceTacticsTitle => 'Lis la ligne';

  @override
  String get voiceTacticsCardSubtitle =>
      'Dis toute ta solution à voix haute ; l’échiquier ne bouge pas. Des points pour chaque coup juste.';

  @override
  String get voiceTacticsWhiteToMove =>
      'Les Blancs jouent. Lis ta ligne, avec les coups des deux camps.';

  @override
  String get voiceTacticsBlackToMove =>
      'Les Noirs jouent. Lis ta ligne, avec les coups des deux camps.';

  @override
  String get voiceTacticsLineEmpty =>
      'Ta ligne apparaît ici pendant que tu parles.';

  @override
  String get voiceTacticsUndo => 'Retour';

  @override
  String get voiceTacticsSubmit => 'Vérifier';

  @override
  String get voiceTacticsDoneHint =>
      'Dis « done » ou touche Vérifier quand ta ligne est complète.';

  @override
  String get voiceTacticsJudging => 'Vérification de ta ligne…';

  @override
  String voiceTacticsResult(int correct, int total, int percent) {
    return '$correct coups justes sur $total · $percent %';
  }

  @override
  String get voiceTacticsSolved => 'Résolu !';

  @override
  String voiceTacticsPoints(String points) {
    return '$points points';
  }

  @override
  String voiceTacticsSolution(String line) {
    return 'Solution : $line';
  }

  @override
  String get voiceTacticsShowSolution => 'Voir la solution';

  @override
  String get voiceTacticsNext => 'Exercice suivant';

  @override
  String get voiceTacticsEmpty =>
      'Aucun exercice dans cette tranche de classement.';

  @override
  String get voiceTacticsFailed => 'Les exercices n’ont pas pu être chargés.';

  @override
  String get voiceTacticsRetry => 'Réessayer';

  @override
  String get tacticsModeAdaptive => 'Adaptatif';

  @override
  String get tacticsModeRange => 'Tranche fixe';

  @override
  String get tacticsAdaptiveHint =>
      'Commence à ton classement. Chaque réussite monte le niveau, chaque échec le baisse un peu.';

  @override
  String get tacticsRandomSubtitleAdaptive =>
      'Tous les thèmes mélangés, à ton niveau';

  @override
  String puzzleTallyLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String puzzleLevelUp(int level) {
    return 'Niveau en hausse : $level';
  }

  @override
  String puzzleLevelDown(int level) {
    return 'Niveau en baisse : $level';
  }

  @override
  String get prepAiAskTitle => 'Demander au coach';

  @override
  String get prepAiAskBody =>
      'Le coach parcourt tes lignes avec les parties de ton adversaire : il ajoute ses autres réponses et ses propres coups en variantes, explique les coups sans note et place un meilleur coup à côté d’un coup faible. Tes coups et tes notes restent. Jusqu’à trois par jour.';

  @override
  String get prepAiAskButton => 'Laisser le coach compléter';

  @override
  String get prepAiAddingTitle => 'Le coach complète tes lignes';

  @override
  String get prepAiAddFailedTitle => 'Le coach n’a pas pu compléter tes lignes';

  @override
  String get prepAiAddFailedBody =>
      'Tes lignes n’ont pas changé. Réessaie plus tard.';

  @override
  String get choiceTacticsTitle => 'Choix multiple';

  @override
  String get choiceTacticsCardSubtitle =>
      'Choisis le meilleur de trois coups. Moins de points que sur l’échiquier ; ça compte pour ton niveau, pas pour ton classement.';

  @override
  String choicePrompt(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'white': 'Les Blancs',
      'other': 'Les Noirs',
    });
    return '$_temp0 jouent. Quel coup jouerais-tu ?';
  }

  @override
  String get choiceWrong => 'Ce coup échoue. Regarde la réponse.';

  @override
  String get questsTitle => 'Quêtes du jour';

  @override
  String questsCount(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get questsAllDone => 'Les trois sont faites. À demain.';

  @override
  String get learnTeachingTitle => 'Enseignement';

  @override
  String get learnTeachingSubtitle => 'Professeurs, élèves et contacts';

  @override
  String get teachingTitle => 'Enseignement';

  @override
  String get teachingLoadFailed => 'Les cours n’ont pas pu être chargés.';

  @override
  String get teachingSetupTitle => 'Ton profil pour les cours';

  @override
  String get teachingSetupIntro =>
      'Les professeurs et les élèves te trouvent par ton nom d’utilisateur. Ils voient ton nom d’utilisateur, ton nom affiché et tes niveaux, rien d’autre.';

  @override
  String get teachingHandleLabel => 'Nom d’utilisateur';

  @override
  String get teachingHandleHelp =>
      '3 à 20 caractères : lettres a–z, chiffres et _, en commençant par une lettre';

  @override
  String get teachingHandleTooShort => 'Au moins 3 caractères';

  @override
  String get teachingHandleTooLong => 'Au plus 20 caractères';

  @override
  String get teachingHandleCharacters =>
      'Uniquement lettres a–z, chiffres et _';

  @override
  String get teachingHandleStart => 'Commence par une lettre';

  @override
  String get teachingHandleReserved => 'Ce nom d’utilisateur est réservé';

  @override
  String get teachingHandleTaken => 'Ce nom d’utilisateur est déjà pris';

  @override
  String get teachingDisplayNameLabel => 'Nom affiché';

  @override
  String get teachingDisplayNameDefault =>
      'Vide : ton prénom et l’initiale de ton nom';

  @override
  String get teachingDisplayNameTooLong => 'Au plus 40 caractères';

  @override
  String get teachingSave => 'Enregistrer';

  @override
  String get teachingSaveFailed => 'Impossible d’enregistrer. Réessaie.';

  @override
  String get teachingEditProfile => 'Modifier le profil';

  @override
  String get teachingProfileTitle => 'Ton profil';

  @override
  String get teachingMyTeachers => 'Mes professeurs';

  @override
  String get teachingMyTeachersEmpty => 'Pas encore de professeur.';

  @override
  String get teachingMyStudents => 'Mes élèves';

  @override
  String get teachingMyStudentsEmpty => 'Pas encore d’élèves.';

  @override
  String get teachingContacts => 'Contacts';

  @override
  String get teachingContactsEmpty =>
      'Trouve des gens par leur nom d’utilisateur exact et ajoute-les à tes contacts.';

  @override
  String get teachingSearchHint => 'Chercher un nom d’utilisateur';

  @override
  String get teachingNotFound => 'Personne avec ce nom d’utilisateur';

  @override
  String get teachingNotFoundHint =>
      'Vérifie l’orthographe : seul le nom d’utilisateur exact est trouvé.';

  @override
  String get teachingSearchRateLimited =>
      'Trop de recherches. Attends une minute.';

  @override
  String get teachingAddContact => 'Ajouter aux contacts';

  @override
  String get teachingRemoveContact => 'Retirer des contacts';

  @override
  String teachingRemoveContactConfirm(String name) {
    return 'Retirer $name de tes contacts ?';
  }

  @override
  String teachingRemoveContactMessage(String name) {
    return '$name n’est pas prévenu.';
  }

  @override
  String get teachingRemove => 'Retirer';

  @override
  String get teachingCancel => 'Annuler';

  @override
  String get teachingIsContact => 'Dans tes contacts';

  @override
  String get teachingThisIsYou => 'C’est toi';

  @override
  String get teachingLevels => 'Niveaux';

  @override
  String get teachingContactFailed => 'Ça n’a pas marché. Réessaie.';

  @override
  String get teachingContactLimit => 'Tu as 500 contacts, le maximum possible.';

  @override
  String get teachingRequests => 'Demandes';

  @override
  String teachingRequestIncoming(String name) {
    return '$name aimerait t’avoir comme professeur';
  }

  @override
  String teachingRequestOutgoing(String name) {
    return 'En attente de la réponse de $name';
  }

  @override
  String get teachingAccept => 'Accepter';

  @override
  String get teachingDecline => 'Refuser';

  @override
  String teachingDeclineConfirm(String name) {
    return 'Refuser la demande de $name ?';
  }

  @override
  String teachingDeclineMessage(String name) {
    return '$name pourra te redemander dans 7 jours au plus tôt.';
  }

  @override
  String get teachingWithdraw => 'Retirer';

  @override
  String get teachingAskTeacher => 'Demander comme professeur';

  @override
  String teachingAskTitle(String name) {
    return 'Demander à $name d’être ton professeur';
  }

  @override
  String teachingAskIntro(String name) {
    return '$name voit ce que tu partages ici. Tu peux le changer à tout moment.';
  }

  @override
  String get teachingShareProfile => 'Profil';

  @override
  String get teachingShareProfileHint =>
      'Niveaux, jalons, série et classement tactique';

  @override
  String get teachingSharePreps => 'Préparations';

  @override
  String get teachingSharePrepsHint => 'Préparations et progrès d’entraînement';

  @override
  String get teachingSendRequest => 'Envoyer la demande';

  @override
  String teachingRequestTooSoon(String date) {
    return 'Tu pourras redemander à partir du $date.';
  }

  @override
  String get teachingRequestTooSoonLater => 'Tu ne peux pas encore redemander.';

  @override
  String get teachingRequestRateLimited =>
      'Trop de demandes aujourd’hui. Réessaie demain.';

  @override
  String get teachingActionFailed => 'Ça n’a pas marché. Réessaie.';

  @override
  String get teachingRequestSent => 'Demande envoyée';

  @override
  String get teachingAsksYou => 'Aimerait t’avoir comme professeur';

  @override
  String get teachingIsYourTeacher => 'Ton professeur';

  @override
  String get teachingIsYourStudent => 'Ton élève';

  @override
  String get teachingTeacherTitle => 'Professeur';

  @override
  String get teachingStudentTitle => 'Élève';

  @override
  String teachingSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String teachingWhatTheySee(String name) {
    return 'Ce que $name voit';
  }

  @override
  String teachingWhatTheyShare(String name) {
    return 'Ce que $name partage';
  }

  @override
  String get teachingShared => 'Partagé';

  @override
  String get teachingNotShared => 'Non partagé';

  @override
  String get teachingEnd => 'Arrêter les cours';

  @override
  String teachingEndConfirm(String name) {
    return 'Arrêter les cours avec $name ?';
  }

  @override
  String teachingEndMessageStudent(String name) {
    return '$name garde ce que tu as partagé, en lecture seule, et ne voit plus rien de nouveau. Les commentaires et préparations de $name restent chez toi.';
  }

  @override
  String teachingEndMessageTeacher(String name) {
    return 'Tu verras toujours ce que $name a partagé jusque-là et tes commentaires, sans rien pouvoir modifier. Rien de nouveau ne t’arrivera.';
  }

  @override
  String get teachingEnded => 'Ces cours sont terminés.';

  @override
  String get teachingProfileGone => 'Profil supprimé';

  @override
  String get teachingNearby => 'À proximité';

  @override
  String get teachingNearbyIntro =>
      'Tenez vos iPhone l’un près de l’autre et ouvrez cette page sur les deux. Vous vous voyez ici et pouvez vous ajouter comme contacts.';

  @override
  String teachingNearbyVisibleAs(String name, String handle) {
    return 'Les autres à proximité te voient comme $name (@$handle) tant que cette page est ouverte.';
  }

  @override
  String get teachingNearbySearching => 'Recherche de personnes à proximité…';

  @override
  String get teachingNearbyAdd => 'Ajouter';

  @override
  String get teachingNearbyAlreadyContact => 'Déjà dans tes contacts';

  @override
  String get teachingNearbyGone => 'Ce nom d’utilisateur n’existe plus.';

  @override
  String get teachingNearbyFailed =>
      'La recherche à proximité ne marche pas pour l’instant. Active le Bluetooth et le Wi-Fi, et autorise Bogner Chess dans Réglages › Confidentialité et sécurité › Réseau local.';

  @override
  String get teachingNearbyUnsupported =>
      'La recherche à proximité ne marche que sur iPhone.';

  @override
  String get teachingNearbyNeedsHandle =>
      'Choisis d’abord un nom d’utilisateur ; c’est ce que voient les autres à proximité.';

  @override
  String get teachingShareGame => 'Partager avec le coach';

  @override
  String get teachingShareGameHint =>
      'Tes coachs voient cette partie avec son analyse jusqu’à ce que tu arrêtes le partage.';

  @override
  String get teachingStudent => 'Élève';

  @override
  String get teachingStudentLink => 'À propos des cours';

  @override
  String get teachingStudentGone => 'Ces cours sont terminés.';

  @override
  String get teachingStudentGames => 'Parties';

  @override
  String get teachingStudentProfile => 'Profil';

  @override
  String get teachingStudentPreps => 'Préparations';

  @override
  String get teachingStudentGameNoAnalysis =>
      'Cette partie n’a pas encore été analysée.';

  @override
  String get teachingStudentGamesEmpty => 'Pas encore de parties partagées';

  @override
  String get teachingStudentGamesEmptyHint =>
      'Ton élève partage les parties une par une avec « Partager avec le professeur ».';

  @override
  String get teachingStudentProfileHidden =>
      'Ton élève ne partage pas son profil.';

  @override
  String get teachingStudentStreak => 'Série';

  @override
  String get teachingStudentLongestStreak => 'Plus longue série';

  @override
  String get teachingStudentTactics => 'Classement tactique';

  @override
  String teachingStudentDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get teachingStudentPrepsHidden =>
      'Ton élève ne partage pas ses préparations.';

  @override
  String get teachingStudentPrepsEmpty => 'Pas encore de préparations';

  @override
  String teachingStudentPrepProgress(int known, int total) {
    return '$known coups sur $total maîtrisés';
  }

  @override
  String get teachingAnnotate => 'Commenter';

  @override
  String get teachingAnnotateTitle => 'Tes commentaires';

  @override
  String get teachingAnnotationNew => 'Pas encore enregistré';

  @override
  String get teachingAnnotationDraft => 'Brouillon – toi seul le vois';

  @override
  String teachingAnnotationPublished(String name) {
    return 'Publié – $name voit tes commentaires';
  }

  @override
  String get teachingAnnotationPublish => 'Publier';

  @override
  String teachingAnnotationPublishedToast(String name) {
    return '$name voit maintenant tes commentaires.';
  }

  @override
  String get teachingAnnotationDelete => 'Supprimer les commentaires';

  @override
  String get teachingAnnotationDeleteConfirm =>
      'Supprimer tes commentaires sur cette partie ?';

  @override
  String teachingAnnotationDeleteMessage(String name) {
    return '$name ne les verra plus.';
  }

  @override
  String get teachingAnnotationSaved => 'Commentaires enregistrés';

  @override
  String get teachingAnnotationNotTheGame =>
      'Les coups de la partie doivent rester la ligne principale. Mets les autres coups en variantes.';

  @override
  String get teachingAnnotationHint =>
      'Joue un coup pour ajouter une variante ; les coups de la partie restent tels quels. Touche un coup pour le commenter.';

  @override
  String get teachingGameNotShared => 'Cette partie n’est plus partagée.';

  @override
  String get teachingTooMany => 'Trop à la fois. Réessaie dans une minute.';

  @override
  String teachingTeacherComments(String name) {
    return 'Commentaires de $name';
  }

  @override
  String get teachingTeacherCommentsTitle => 'Commentaires du professeur';

  @override
  String get teachingTeacherCommentsUpdated => 'Mis à jour';

  @override
  String get teachingTeacherCommentsGone => 'Ces commentaires n’existent plus.';

  @override
  String get teachingMessages => 'Messages';

  @override
  String teachingMessagesWith(String name) {
    return 'Messages avec $name';
  }

  @override
  String get teachingMessageHint => 'Écris un message';

  @override
  String get teachingMessagesEmpty =>
      'Pas encore de messages. Pose une question ou explique quelque chose sur cette partie.';

  @override
  String get teachingMessageSend => 'Envoyer';

  @override
  String get teachingMessageFailed => 'Le message n’a pas été envoyé.';

  @override
  String teachingMessageAboutMove(int number) {
    return 'Coup $number';
  }

  @override
  String teachingMessagesWithTeacher(String name) {
    return 'Messages à $name';
  }

  @override
  String get teachingSharedGames => 'Parties partagées';

  @override
  String teachingSharedWith(String name) {
    return 'Partagé avec $name';
  }

  @override
  String get teachingSharedGamesEmpty => 'Pas encore de parties partagées';

  @override
  String get teachingSharedGamesEmptyHint =>
      'Ouvre une partie et choisis « Partager avec le professeur ».';

  @override
  String get teachingHandleChangeRule =>
      'Tu peux le changer une fois tous les 30 jours.';

  @override
  String teachingHandleChangeTooSoon(String date) {
    return 'Tu pourras changer ton nom d’utilisateur à nouveau le $date.';
  }

  @override
  String get teachingHandleChangeTooSoonLater =>
      'Tu as changé ton nom d’utilisateur il y a moins de 30 jours.';

  @override
  String teachingMessageAbout(String move) {
    return 'À propos de $move';
  }

  @override
  String teachingMessageMoveFallback(int number, String side) {
    return 'coup $number, $side';
  }

  @override
  String get teachingMessageWholeGame => 'Sur toute la partie';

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
    return '$count nouveaux';
  }

  @override
  String get teachingUnreadTitle => 'Nouveaux messages';

  @override
  String teachingUnreadMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres conversations',
      one: '1 autre conversation',
    );
    return '$_temp0';
  }

  @override
  String get achievementsEarnedFor => 'Obtenu pour';

  @override
  String get achievementsNewNext => 'Suivant';

  @override
  String get achievementsNewDone => 'Terminé';

  @override
  String achievementsNewPage(int index, int count) {
    return 'Badge $index sur $count';
  }

  @override
  String get puzzleFocus => 'Mode focus : l’échiquier seul';

  @override
  String get puzzleFocusExit => 'Quitter le mode focus';

  @override
  String get gameDetailAnalyseOnDevice => 'Analyser sur ce téléphone';

  @override
  String get gameDetailAnalyseOnDeviceHint =>
      'Parcours la partie avec le moteur de ton téléphone. Gratuit, sans coach.';

  @override
  String get analysisBoardGameStart => 'Position de départ';

  @override
  String analysisBoardGameMove(int index, int count) {
    return 'coup $index sur $count';
  }

  @override
  String get analysisBoardBackToGame => 'Retour à la partie';

  @override
  String get streakTitle => 'Série d’exercices';

  @override
  String get streakCardSubtitle =>
      'Plus difficile à chaque réussite. Trois erreurs et c’est fini.';

  @override
  String streakCardBest(int points) {
    return 'Record : $points points';
  }

  @override
  String streakSeries(int count) {
    return 'Série $count';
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
    return 'Cet exercice : +$points';
  }

  @override
  String streakStrikesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count erreurs permises',
      one: 'Encore 1 erreur permise',
      zero: 'Plus aucune erreur permise',
    );
    return '$_temp0';
  }

  @override
  String get streakSeeResult => 'Voir le résultat';

  @override
  String get streakNewBest => 'Nouveau record';

  @override
  String streakSolved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercices résolus',
      one: '1 exercice résolu',
      zero: 'Aucun exercice résolu',
    );
    return '$_temp0';
  }

  @override
  String streakBest(int points, int count) {
    return 'Ton record : $points points, $count d’affilée';
  }

  @override
  String get streakCountsHint =>
      'Chaque exercice a compté pour ton classement tactique et ta Force.';

  @override
  String get streakAgain => 'Rejouer';

  @override
  String get streakDone => 'Terminé';

  @override
  String questsBonus(String bonus) {
    return 'Les trois : $bonus';
  }

  @override
  String questsBonusEarned(String bonus) {
    return 'Bonus obtenu : $bonus';
  }

  @override
  String get rushTitle => 'Course d’exercices';

  @override
  String get rushCardSubtitle =>
      'Le plus d’exercices possible en 3, 5 ou 10 minutes.';

  @override
  String get rushIntro =>
      'Résous le plus d’exercices possible avant la fin du temps. Ils deviennent plus durs à chaque exercice ; une erreur ne coûte que le coup.';

  @override
  String rushMinutes(int minutes) {
    return '$minutes minutes';
  }

  @override
  String rushBestShort(int count) {
    return 'Record $count';
  }

  @override
  String get rushStart => 'C’est parti';

  @override
  String get rushSkip => 'Passer';

  @override
  String rushTimeLeft(String time) {
    return 'Encore $time';
  }

  @override
  String rushTimeIsUp(int minutes) {
    return 'Temps écoulé · $minutes minutes';
  }

  @override
  String rushMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count manqués',
      one: '1 manqué',
      zero: 'Aucune erreur',
    );
    return '$_temp0';
  }

  @override
  String rushBest(int minutes, int count) {
    return 'Ton record en $minutes minutes : $count';
  }

  @override
  String get rushOtherTime => 'Autre durée';

  @override
  String get openingTrainerOtherLine =>
      'C’est aussi ton coup, dans une autre ligne. Ici, on demande le coup de cette ligne.';

  @override
  String openingTrainerOtherLineOf(String line) {
    return 'C’est aussi ton coup, dans une autre ligne. Ici : $line.';
  }

  @override
  String get openingsAll => 'Toutes les ouvertures';

  @override
  String openingsAllGames(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Les $count parties',
      one: 'La partie',
    );
    return '$_temp0';
  }

  @override
  String get listShowMore => 'Afficher plus';

  @override
  String get signInAppleExistsMessage =>
      'L’adresse e-mail de cet identifiant Apple a déjà un compte Bogner Chess. Connecte-toi comme lors de ton inscription, avec Google ou avec ton adresse e-mail.';

  @override
  String get signInAppleNoAccountMessage =>
      'Aucun identifiant Apple n’est connecté sur cet appareil. Connecte-toi à ton identifiant Apple dans Réglages, ou choisis un autre moyen ci-dessous.';

  @override
  String signInErrorCode(String code) {
    return 'Code d’erreur : $code';
  }

  @override
  String get emailAuthSignUpTitle => 'Créer un compte';

  @override
  String get emailAuthEmailLabel => 'Adresse e-mail';

  @override
  String get emailAuthPasswordLabel => 'Mot de passe';

  @override
  String get emailAuthPasswordHint => 'Au moins 8 caractères';

  @override
  String get emailAuthShowPassword => 'Afficher le mot de passe';

  @override
  String get emailAuthHidePassword => 'Masquer le mot de passe';

  @override
  String get emailAuthSignInButton => 'Se connecter';

  @override
  String get emailAuthSignUpButton => 'Créer un compte';

  @override
  String get emailAuthForgotPassword => 'Mot de passe oublié ?';

  @override
  String get emailAuthToSignUp => 'Pas encore de compte ? Crée-en un';

  @override
  String get emailAuthToSignIn => 'Déjà un compte ? Connecte-toi';

  @override
  String get emailAuthInvalidEmail => 'Saisis une adresse e-mail valide.';

  @override
  String get emailAuthPasswordMissing => 'Saisis ton mot de passe.';

  @override
  String get emailAuthPasswordTooShort =>
      'Le mot de passe doit faire au moins 8 caractères.';

  @override
  String get emailAuthWrongCredentials =>
      'Adresse e-mail ou mot de passe incorrect. Si tu t’es inscrit avec Apple ou Google, connecte-toi de cette façon.';

  @override
  String get emailAuthNotSetUp =>
      'Ton compte n’est pas entièrement configuré. Confirme ton adresse e-mail avec le lien dans notre e-mail, ou touche « Mot de passe oublié ? ».';

  @override
  String get emailAuthDisabled => 'Ce compte est désactivé.';

  @override
  String get emailAuthTaken =>
      'Il existe déjà un compte pour cette adresse e-mail. Connecte-toi ou réinitialise ton mot de passe.';

  @override
  String get emailAuthRateLimited =>
      'Trop de tentatives. Attends quelques minutes.';

  @override
  String get emailAuthFailed =>
      'Ça n’a pas marché. Vérifie ta connexion et réessaie.';

  @override
  String emailAuthResetSent(String email) {
    return 'S’il existe un compte pour $email, nous t’avons envoyé un lien pour réinitialiser le mot de passe.';
  }

  @override
  String get accountResendVerification => 'Renvoyer le lien';

  @override
  String get accountVerificationSent => 'Nous t’avons renvoyé le lien.';

  @override
  String get accountVerificationFailed =>
      'Le lien n’a pas pu être envoyé. Réessaie plus tard.';

  @override
  String get signInLichess => 'Continuer avec Lichess';

  @override
  String get engineFactChancesShort => 'Blancs : Noirs';

  @override
  String get engineFactFoundShort => 'trouvent ce coup';

  @override
  String get teachingContactsFind => 'Chercher des gens ou ajouter à proximité';

  @override
  String get profileSetupTitle => 'Ton profil';

  @override
  String get profileSetupIntro =>
      'Les autres te trouvent par ton nom d’utilisateur et t’ajoutent comme contact. Ils voient ton nom d’utilisateur, ton nom affiché et tes niveaux, rien d’autre.';

  @override
  String get teachingSendContactRequest => 'Envoyer une demande de contact';

  @override
  String get teachingWithdrawContactRequest => 'Retirer la demande';

  @override
  String get teachingContactAsksYou => 'Veut être ton contact';

  @override
  String get teachingContactRequests => 'Demandes';

  @override
  String teachingContactRequestIncoming(String name) {
    return '$name veut être ton contact';
  }

  @override
  String get teachingContactRequestTooSoon =>
      'Cette personne a refusé. Tu pourras redemander dans quelques jours.';

  @override
  String get teachingNearbyRequested => 'Demandé';

  @override
  String teachingContactsWithRequests(int count) {
    return 'Contacts, $count nouvelles demandes';
  }

  @override
  String teachingRemoveContactMutualMessage(String name) {
    return 'Vous ne serez plus contacts l’un de l’autre. $name n’est pas prévenu.';
  }

  @override
  String get teachingContactsEmptyRequests =>
      'Trouve des gens par leur nom d’utilisateur exact et envoie-leur une demande de contact. Dès qu’ils acceptent, vous êtes connectés.';

  @override
  String get teachingReport => 'Signaler';

  @override
  String get teachingBlock => 'Bloquer';

  @override
  String get teachingUnblock => 'Débloquer';

  @override
  String get teachingBlocked => 'Bloqué';

  @override
  String teachingBlockConfirm(String name) {
    return 'Bloquer $name ?';
  }

  @override
  String teachingBlockMessage(String name) {
    return '$name ne pourra plus te trouver ni t’envoyer de demandes ou de messages. Votre contact et vos cours prennent fin. $name n’est pas prévenu.';
  }

  @override
  String teachingUnblockConfirm(String name) {
    return 'Débloquer $name ?';
  }

  @override
  String get teachingUnblockMessage =>
      'Vous pouvez à nouveau vous trouver et vous faire des demandes. Votre contact et vos cours ne reviennent pas d’eux-mêmes.';

  @override
  String get teachingBlockedPlayers => 'Personnes bloquées';

  @override
  String get teachingBlockedPlayersEmpty => 'Tu n’as bloqué personne.';

  @override
  String teachingReportTitle(String name) {
    return 'Signaler $name';
  }

  @override
  String teachingReportMessageTitle(String name) {
    return 'Signaler un message de $name';
  }

  @override
  String get teachingReportReasonHarassment => 'Harcèlement ou insultes';

  @override
  String get teachingReportReasonSpam => 'Spam';

  @override
  String get teachingReportReasonInappropriate => 'Contenu inapproprié';

  @override
  String get teachingReportReasonOther => 'Autre chose';

  @override
  String get teachingReportDetails => 'Que s’est-il passé ? (facultatif)';

  @override
  String get teachingReportAlsoBlock => 'Bloquer aussi';

  @override
  String get teachingReportSend => 'Envoyer le signalement';

  @override
  String get teachingReportSent =>
      'Merci. Nous examinons ton signalement sous 24 heures.';

  @override
  String get teachingReportFailed =>
      'Le signalement n’a pas pu être envoyé. Réessaie.';

  @override
  String get teachingReportRateLimited =>
      'Tu as envoyé beaucoup de signalements aujourd’hui. Réessaie demain.';

  @override
  String get teachingPlayerBlocked =>
      'Tu as bloqué cette personne. Débloque-la d’abord.';

  @override
  String get settingsSectionLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Langue de l’appareil';

  @override
  String get playTitle => 'Jouer';

  @override
  String playCardYourMove(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'À toi de jouer dans $count parties',
      one: 'À toi de jouer dans 1 partie',
    );
    return '$_temp0';
  }

  @override
  String playCardChallenges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux défis',
      one: '1 nouveau défi',
    );
    return '$_temp0';
  }

  @override
  String get playSectionYourMove => 'À toi de jouer';

  @override
  String get playSectionTheirMove => 'Au tour de l’adversaire';

  @override
  String get playSectionIncoming => 'Défis reçus';

  @override
  String get playSectionOutgoing => 'Tes défis';

  @override
  String get playSectionEnded => 'Terminées récemment';

  @override
  String playDaysPerMove(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours par coup',
      one: '1 jour par coup',
    );
    return '$_temp0';
  }

  @override
  String get playYouPlayWhite => 'Tu joues les Blancs';

  @override
  String get playYouPlayBlack => 'Tu joues les Noirs';

  @override
  String get playColorDrawn => 'Couleurs tirées au sort';

  @override
  String get playAccept => 'Accepter';

  @override
  String get playDecline => 'Refuser';

  @override
  String get playWithdraw => 'Retirer';

  @override
  String get playEmptyTitle => 'Pas encore de parties';

  @override
  String get playEmptyMessage =>
      'Défie un contact, par correspondance avec des jours par coup ou en direct avec une pendule.';

  @override
  String get playEmptyAction => 'Contacts';

  @override
  String get playLoadFailed => 'Tes parties n’ont pas pu être chargées.';

  @override
  String get playOutcomeWon => 'Tu as gagné';

  @override
  String get playOutcomeLost => 'Tu as perdu';

  @override
  String get playOutcomeDraw => 'Nulle';

  @override
  String get playOutcomeAborted => 'Annulée';

  @override
  String get playOutcomeEnded => 'Terminée';

  @override
  String get playChallengeDeclined => 'Défi refusé';

  @override
  String get playChallengeCancelled => 'Défi retiré';

  @override
  String get playChallengeExpired => 'Défi expiré';

  @override
  String get playReasonCheckmate => 'par mat';

  @override
  String get playReasonStalemate => 'par pat';

  @override
  String get playReasonResignation => 'par abandon';

  @override
  String get playReasonTimeout => 'au temps';

  @override
  String get playReasonAgreement => 'd’un commun accord';

  @override
  String get playReasonRepetition => 'par répétition';

  @override
  String get playReasonFiftyMoves => 'par la règle des 50 coups';

  @override
  String get playReasonInsufficient => 'par manque de matériel';

  @override
  String playLeftDays(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return 'encore $_temp0 $hours h';
  }

  @override
  String playLeftHours(int hours, int minutes) {
    return 'encore $hours h $minutes min';
  }

  @override
  String playLeftMinutes(int minutes) {
    return 'encore $minutes min';
  }

  @override
  String playDeadlineDate(String date) {
    return 'jusqu’au $date';
  }

  @override
  String get playDeadlinePassed => 'Temps écoulé';

  @override
  String playTheirMove(String name) {
    return 'Au tour de $name';
  }

  @override
  String get playOfferDraw => 'Proposer la nulle';

  @override
  String get playDrawOfferedByMe => 'Tu as proposé la nulle.';

  @override
  String playDrawOfferedToMe(String name) {
    return '$name propose la nulle.';
  }

  @override
  String get playResign => 'Abandonner';

  @override
  String get playResignConfirm => 'Abandonner cette partie ?';

  @override
  String playResignMessage(String name) {
    return '$name gagne la partie.';
  }

  @override
  String get playAbort => 'Annuler la partie';

  @override
  String get playAbortConfirm => 'Annuler cette partie ?';

  @override
  String get playAbortMessage => 'Elle ne compte pas et n’est pas enregistrée.';

  @override
  String get playCancel => 'Annuler';

  @override
  String get playFlip => 'Tourner l’échiquier';

  @override
  String get playMoveFailed => 'Le coup n’a pas été envoyé. Réessaie.';

  @override
  String get playMoveIllegal =>
      'Ce coup n’est pas possible ici. La partie a été rechargée.';

  @override
  String get playMoveStale => 'La partie a avancé et a été rechargée.';

  @override
  String get playGameOver => 'La partie est terminée.';

  @override
  String get playActionFailed => 'Ça n’a pas marché. Réessaie.';

  @override
  String get playGameGone => 'Cette partie n’existe plus.';

  @override
  String get playAnalyseInLibrary => 'Analyser dans la bibliothèque';

  @override
  String playChallengeWaiting(String name) {
    return '$name n’a pas encore répondu.';
  }

  @override
  String playChallengesYou(String name) {
    return '$name te défie.';
  }

  @override
  String get playChallenge => 'Défier';

  @override
  String playChallengeTitle(String name) {
    return 'Défier $name';
  }

  @override
  String get playDaysLabel => 'Jours par coup';

  @override
  String playDaysOption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get playColorLabel => 'Ta couleur';

  @override
  String get playColorWhite => 'Blancs';

  @override
  String get playColorBlack => 'Noirs';

  @override
  String get playColorRandom => 'Au hasard';

  @override
  String get playSendChallenge => 'Envoyer le défi';

  @override
  String get playChallengeSent => 'Défi envoyé.';

  @override
  String get playChallengeOpen =>
      'Il y a déjà un défi en cours entre vous deux.';

  @override
  String get playLimitReached =>
      'Tu as déjà 30 parties et défis en cours. Termines-en un d’abord.';

  @override
  String get playOpponentLimit => 'Ce contact a trop de parties en cours.';

  @override
  String get playNotContact => 'Tu ne peux jouer que contre tes contacts.';

  @override
  String get playRateLimited => 'Trop d’un coup. Attends un instant.';

  @override
  String get playShowGame => 'Voir la partie';

  @override
  String get playShowChallenge => 'Voir le défi';

  @override
  String get playKindDaily => 'Par correspondance';

  @override
  String get playKindLive => 'En direct';

  @override
  String get playTimeControlLabel => 'Cadence';

  @override
  String get playCategoryBlitz => 'Blitz';

  @override
  String get playCategoryRapid => 'Rapide';

  @override
  String get playCategoryClassical => 'Classique';

  @override
  String get playLiveChip => 'En direct';

  @override
  String playWaitingFor(String name) {
    return 'En attente de $name';
  }

  @override
  String get playWaitingHint => 'Le défi expire au bout d’une minute.';

  @override
  String playSecondsLeft(int seconds) {
    return 'encore $seconds s';
  }

  @override
  String get playBackToList => 'Retour à Jouer';

  @override
  String playFirstMoveYou(int seconds) {
    return 'Ton premier coup : encore $seconds s';
  }

  @override
  String playFirstMoveThem(String name, int seconds) {
    return 'Premier coup de $name : encore $seconds s';
  }

  @override
  String get playFirstMoveHint => 'Sinon, la partie est annulée.';

  @override
  String get playReconnecting => 'Reconnexion…';

  @override
  String playLiveChallengeTitle(String name) {
    return '$name te défie pour une partie en direct';
  }

  @override
  String get playLiveBusy =>
      'Tu joues déjà une partie en direct ou tu attends une réponse.';

  @override
  String get playOpponentLiveBusy =>
      'Ce contact joue une partie en direct en ce moment.';

  @override
  String get playClockWhite => 'Pendule des Blancs';

  @override
  String get playClockBlack => 'Pendule des Noirs';

  @override
  String get teachingPictureChange => 'Changer de photo de profil';

  @override
  String get teachingPictureTitle => 'Photo de profil';

  @override
  String get teachingPhotoSection => 'Photo';

  @override
  String get teachingPhotoChoose => 'Choisir une photo';

  @override
  String get teachingPhotoTake => 'Prendre une photo';

  @override
  String get teachingPhotoRemove => 'Supprimer la photo';

  @override
  String get teachingPhotoHint =>
      'Seuls tes contacts voient ta photo. Si tu acceptes une demande de contact, cette personne la voit aussi. Les autres voient ton avatar.';

  @override
  String get teachingAvatarSection => 'Avatar';

  @override
  String get teachingAvatarNone => 'Aucun avatar';

  @override
  String teachingAvatarLabel(int number) {
    return 'Avatar $number';
  }

  @override
  String get teachingPictureFailed =>
      'La photo de profil n’a pas pu être enregistrée.';

  @override
  String get teachingPhotoInvalid => 'Cette image ne peut pas être utilisée.';

  @override
  String get newGamePlayContact => 'Jouer contre un contact';

  @override
  String get newGamePlayContactHint =>
      'Parties par correspondance ou en direct contre tes contacts.';

  @override
  String get playNewChallenge => 'Nouvelle partie';

  @override
  String get playPickContact => 'Qui veux-tu défier ?';

  @override
  String get playNoContacts =>
      'Tu n’as pas encore de contacts. Ajoute d’abord quelqu’un.';

  @override
  String get playChallengePending => 'Défi en attente';

  @override
  String get playMoveSending => 'Envoi du coup…';

  @override
  String get playOfferDrawConfirm => 'Proposer la nulle ?';

  @override
  String playOfferDrawMessage(String name) {
    return '$name peut accepter ou refuser. La proposition vaut jusqu’au prochain coup.';
  }

  @override
  String get playChallengeNotOpen => 'Ce défi n’est plus ouvert.';

  @override
  String get playDrawOfferNotAllowed =>
      'Tu ne peux pas proposer la nulle pour le moment.';

  @override
  String get playNoDrawOffer => 'La proposition de nulle n’est plus ouverte.';

  @override
  String get playAbortNotAllowed => 'Cette partie ne peut plus être annulée.';

  @override
  String get playProfileRequired =>
      'Crée d’abord ton profil pour jouer contre tes contacts.';

  @override
  String get botLeaveMessage => 'Elle ne sera pas enregistrée.';

  @override
  String botResignMessage(String name) {
    return '$name gagne la partie.';
  }

  @override
  String get botDeleteMessage => 'Cette action est irréversible.';

  @override
  String get teachingPhotoCameraDenied =>
      'L’app n’a pas accès à l’appareil photo.';

  @override
  String get teachingPhotoLibraryDenied => 'L’app n’a pas accès à tes photos.';

  @override
  String get teachingPhotoOpenSettings => 'Réglages';

  @override
  String get teachingPhotoPickFailed => 'L’image n’a pas pu être ouverte.';

  @override
  String get teachingPictureRateLimited =>
      'Trop de modifications. Réessaie plus tard.';

  @override
  String get teachingPhotoConfirmTitle => 'Utiliser cette photo ?';

  @override
  String get teachingPhotoConfirmMessage =>
      'C’est ainsi que tes contacts te voient.';

  @override
  String get teachingPhotoUse => 'Utiliser';

  @override
  String get teachingThreadOpenGame => 'Ouvrir la partie';

  @override
  String get gameAccountsAddFailed =>
      'Le compte n’a pas pu être ajouté. Réessaie plus tard.';

  @override
  String get gameDetailLeaveHintNoPush =>
      'Tu peux quitter l’app. L’analyse continue, tu la retrouveras ici.';

  @override
  String rewardsLaneName(String lane) {
    String _temp0 = intl.Intl.selectLogic(lane, {
      'strength': 'Force',
      'vision': 'Vision',
      'knowledge': 'Savoir',
      'precision': 'Précision',
      'wisdom': 'Sagesse',
      'battle': 'Combat',
      'discipline': 'Discipline',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get teachingAnnotationUnsaved =>
      'Enregistrer les modifications des commentaires ?';

  @override
  String get prepDeleteMessage =>
      'La préparation et ses lignes sont supprimées. C’est irréversible.';

  @override
  String get prepImportReplaceMessage =>
      'Les lignes actuelles et leurs commentaires sont perdus.';

  @override
  String get prepUnsavedMessage =>
      'Sans enregistrement, tes modifications sont perdues.';

  @override
  String prepDeleteMoveConfirm(String move) {
    return 'Supprimer $move et la suite ?';
  }

  @override
  String prepDeleteMoveMessage(int count) {
    return '$count coups sont supprimés, avec leurs commentaires.';
  }

  @override
  String get consentAiWithdrawConfirm => 'Retirer ton consentement ?';

  @override
  String get consentAiWithdrawMessage =>
      'Les nouvelles parties ne sont plus analysées tant que tu n’as pas de nouveau donné ton accord. Tes analyses existantes restent.';

  @override
  String get consentAiWithdrawYes => 'Retirer';

  @override
  String get consentAiWithdrawCancel => 'Annuler';

  @override
  String get pushExplainerPlayTitle => 'Sache quand c’est à toi de jouer';

  @override
  String get pushExplainerPlayBody =>
      'On te prévient quand quelqu’un te défie, accepte ton défi ou quand c’est à toi de jouer dans une partie. Pas de pub, pas de rappels.';

  @override
  String get pushSettingsOffHint =>
      'Les notifications sont désactivées. Active-les pour savoir quand ton analyse est prête et quand c’est à toi de jouer.';

  @override
  String get pushSettingsTurnOn => 'Activer les notifications';

  @override
  String get playPushOffHint =>
      'Les notifications sont désactivées : tu ne sauras pas quand quelqu’un te défie ou quand c’est à toi de jouer.';

  @override
  String get contentNotAllowed =>
      'Ce message n’est pas autorisé. Reste aimable, s’il te plaît.';

  @override
  String get contentNotAllowedName =>
      'Ce nom n’est pas autorisé. Choisis-en un autre, s’il te plaît.';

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
      other: 'Temps écoulé · $minutes minutes',
      one: 'Temps écoulé · 1 minute',
    );
    return '$_temp0';
  }

  @override
  String rushBestDuration(int minutes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Ton record en $minutes minutes : $count',
      one: 'Ton record en 1 minute : $count',
    );
    return '$_temp0';
  }

  @override
  String get rushCardSubtitleDurations =>
      'Le plus d’exercices possible en 1, 3, 5 ou 10 minutes.';

  @override
  String get blindTitle => 'Exercices à l’aveugle';

  @override
  String get blindCardSubtitle =>
      'Regarde la position quelques secondes, puis dis la solution coup par coup.';

  @override
  String get blindIntro =>
      'La position reste visible le temps que tu choisis, puis elle disparaît. Dis ton coup : la réponse s’affiche en texte, puis tu dis le suivant. Un coup faux est une erreur, après trois c’est fini.';

  @override
  String blindSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds secondes',
      one: '1 seconde',
    );
    return '$_temp0';
  }

  @override
  String get blindMemorize => 'Mémorise la position';

  @override
  String get blindHidden => 'Échiquier caché. Dis ton coup.';

  @override
  String blindLastMove(String move) {
    return 'Dernier coup : $move';
  }

  @override
  String blindLine(String line) {
    return 'Coups : $line';
  }

  @override
  String blindReply(String move) {
    return 'Réponse : $move';
  }

  @override
  String get blindTypeHint => 'par ex. Cf3';

  @override
  String get blindTypeInvalid => 'Ce coup n’est pas légal ici.';

  @override
  String get blindTypeSend => 'Jouer';

  @override
  String blindWrong(String move) {
    return '$move, ce n’est pas ça.';
  }

  @override
  String get blindSolved => 'Résolu !';

  @override
  String blindResultHeading(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Position montrée $seconds secondes',
      one: 'Position montrée 1 seconde',
    );
    return '$_temp0';
  }

  @override
  String blindBest(int seconds, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Ton record avec $seconds secondes : $count',
      one: 'Ton record avec 1 seconde : $count',
    );
    return '$_temp0';
  }

  @override
  String get blindWhiteToMove => 'Les blancs jouent';

  @override
  String get blindBlackToMove => 'Les noirs jouent';

  @override
  String get blindCardSubtitleModes =>
      'Regarde la position quelques secondes, puis résous-la de mémoire : à la voix ou sur un échiquier sans pièces.';

  @override
  String get blindIntroModes =>
      'La position reste visible le temps que tu choisis, puis elle disparaît. Un coup faux est une erreur, trois terminent la série.';

  @override
  String get blindModeSpeak => 'Dire les coups';

  @override
  String get blindModeSpeakHint =>
      'L’échiquier disparaît. Dis chaque coup, la réponse s’affiche en texte.';

  @override
  String get blindModePieces => 'Pièces cachées';

  @override
  String get blindModePiecesHint =>
      'L’échiquier reste, les pièces disparaissent. Touche la case d’une pièce, puis la case d’arrivée.';

  @override
  String get blindPiecesHidden =>
      'Pièces cachées. Joue ton coup sur l’échiquier.';

  @override
  String get blindReady => 'Prêt';

  @override
  String get blindReadyHint =>
      'Tu l’as déjà ? Touche Prêt : plus tu résous vite, plus tu gagnes de points de Force.';

  @override
  String blindHiddenEarly(int seconds) {
    return 'Caché après $seconds s : la vitesse rapporte plus de Force.';
  }

  @override
  String get verifyEmailTitle => 'Confirme ton adresse e-mail';

  @override
  String verifyEmailBody(String email) {
    return 'Nous t’avons envoyé un lien à $email. Touche-le pour confirmer l’adresse.';
  }

  @override
  String get verifyEmailBodyNoAddress =>
      'Nous t’avons envoyé un lien par e-mail. Touche-le pour confirmer l’adresse.';

  @override
  String get verifyEmailAutomatic =>
      'L’app continue toute seule dès que l’adresse est confirmée. Pas de mail ? Regarde dans les courriers indésirables.';

  @override
  String get verifyEmailCheck => 'J’ai confirmé';

  @override
  String get verifyEmailNotYet =>
      'Pas encore confirmé. Touche d’abord le lien dans l’e-mail.';

  @override
  String get verifyEmailWait =>
      'Attends un instant avant de demander un nouveau lien.';

  @override
  String get verifyEmailOtherAccount => 'Se déconnecter';

  @override
  String prepSourceTeacher(String name) {
    return 'De $name';
  }

  @override
  String get prepCopyAsOwn => 'Copier comme ma préparation';

  @override
  String get prepCopiedAsOwn => 'Copie enregistrée. Tu peux la modifier.';

  @override
  String get teachingStudentPrepsOnlyYours =>
      'Ton élève ne partage pas ses propres préparations. Tu ne vois que les tiennes.';

  @override
  String get teachingPrepCreate => 'Créer une préparation';

  @override
  String get teachingPrepNew => 'Préparation vide';

  @override
  String get teachingPrepFromMine => 'À partir de mes préparations';

  @override
  String get teachingPrepFromMineNone =>
      'Tu n’as pas encore de préparation avec des coups.';

  @override
  String get teachingPrepDraftShort => 'Brouillon';

  @override
  String get teachingPrepSharedShort => 'Partagée';

  @override
  String get teachingPrepTitle => 'Préparation pour l’élève';

  @override
  String get teachingPrepDraft => 'Brouillon – toi seul la vois';

  @override
  String teachingPrepShared(String name) {
    return 'Partagée – $name l’entraîne';
  }

  @override
  String teachingPrepShare(String name) {
    return 'Partager avec $name';
  }

  @override
  String teachingPrepSharedToast(String name) {
    return '$name a maintenant la préparation.';
  }

  @override
  String get teachingPrepDelete => 'Supprimer la préparation';

  @override
  String get teachingPrepDeleteConfirm => 'Supprimer cette préparation ?';

  @override
  String teachingPrepDeleteMessage(String name) {
    return '$name la perd, avec son entraînement.';
  }

  @override
  String get teachingPrepDeleteDraftMessage => 'Le brouillon disparaît alors.';

  @override
  String get teachingPrepNoLines => 'Ajoute d’abord des coups.';

  @override
  String get teachingPrepSide => 'Ton élève joue';

  @override
  String get teachingPrepNotesHint =>
      'Que joue l’adversaire ? Que doit viser ton élève ?';

  @override
  String coachCardTitle(String name) {
    return 'De $name';
  }

  @override
  String get coachCardTitleAny => 'De ton coach';

  @override
  String coachNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux',
      one: '1 nouveau',
    );
    return '$_temp0';
  }

  @override
  String get coachNew => 'nouveau';

  @override
  String get coachUpdated => 'mis à jour';

  @override
  String coachGameAgainst(String name) {
    return 'Partie contre $name';
  }

  @override
  String coachCommentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
    );
    return '$_temp0';
  }

  @override
  String coachPrepTitle(String title) {
    return 'Préparation : $title';
  }

  @override
  String coachPrepAgainst(String name) {
    return 'contre $name';
  }

  @override
  String coachMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres nouveaux',
      one: '1 autre nouveau',
    );
    return '$_temp0';
  }

  @override
  String get tabCoach => 'Coach';

  @override
  String get coachTitle => 'Coach';

  @override
  String get coachManage => 'Gérer';

  @override
  String get coachFilterAll => 'Tout';

  @override
  String get coachFilterComments => 'Commentaires';

  @override
  String get coachFilterPreps => 'Préparations';

  @override
  String get coachEmpty =>
      'Rien de ton coach pour l’instant. Partage une partie pour qu’il la commente.';

  @override
  String get coachEmptyFiltered => 'Rien ici pour l’instant.';

  @override
  String get coachFromTeacher => 'De ton coach';

  @override
  String get coachLoadMore => 'Charger les plus anciens';

  @override
  String teachingCommentOf(int index, int count) {
    return 'Commentaire $index sur $count';
  }

  @override
  String get teachingNextComment => 'Commentaire suivant';

  @override
  String get teachingPreviousComment => 'Commentaire précédent';

  @override
  String get teachingFirstComment => 'Au premier commentaire';

  @override
  String get teachingAllComments => 'Tous les commentaires';

  @override
  String get teachingVariation => 'Suggestion';

  @override
  String get teachingGameComment => 'Sur la partie';

  @override
  String teachingCommentsBanner(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
    );
    return '$name a écrit $_temp0';
  }

  @override
  String get teachingCommentsRead => 'Lire';

  @override
  String get teachingCommented => 'Commentée';

  @override
  String get teachingCommentedNew => 'Commentée · nouveau';

  @override
  String teachingSuggestionFrom(String name) {
    return 'Suggestion de $name :';
  }

  @override
  String get prepOwnSection => 'Tes préparations';

  @override
  String teachingAnnotationSeen(String name, String date) {
    return 'Publié – $name les a lus le $date';
  }

  @override
  String teachingAnnotationNotSeen(String name) {
    return 'Publié – $name ne les a pas encore lus';
  }

  @override
  String teachingPrepSeen(String date) {
    return 'lue le $date';
  }

  @override
  String get teachingPrepNotSeen => 'pas encore lue';

  @override
  String get coachPromoTitle => 'Tu t’entraînes avec un coach ?';

  @override
  String get coachPromoBody =>
      'Connecte-toi à ton coach : il voit les parties que tu partages, les commente et te prépare à tes adversaires. Tu retrouves tout ici.';

  @override
  String get coachPromoFind => 'Trouver ton coach';

  @override
  String get coachPromoTeacher => 'Tu es coach ? Pose ta candidature';

  @override
  String get coachDirectoryTitle => 'Trouver un coach';

  @override
  String get coachDirectoryIntro =>
      'Des entraîneurs que nous avons vérifiés. Envoie une demande : dès que le coach accepte, vous travaillez ensemble ici.';

  @override
  String get coachDirectoryEmpty => 'Aucun coach pour ce choix';

  @override
  String get coachDirectoryEmptyHint => 'Retire un filtre.';

  @override
  String get coachFilterLevel => 'Niveau';

  @override
  String get coachFilterAnyLevel => 'Tous niveaux';

  @override
  String get coachFormatOnline => 'En ligne';

  @override
  String get coachFormatInPerson => 'En présentiel';

  @override
  String get coachLevelBeginner => 'Débutant';

  @override
  String get coachLevelIntermediate => 'Intermédiaire';

  @override
  String get coachLevelClub => 'Joueur de club';

  @override
  String get coachLevelAdvanced => 'Confirmé';

  @override
  String get coachAgeKids => 'Enfants';

  @override
  String get coachAgeJuniors => 'Jeunes';

  @override
  String get coachAgeAdults => 'Adultes';

  @override
  String get coachFocusOpenings => 'Ouvertures';

  @override
  String get coachFocusMiddlegame => 'Milieu de partie';

  @override
  String get coachFocusEndgames => 'Finales';

  @override
  String get coachFocusTactics => 'Tactique';

  @override
  String get coachFocusStrategy => 'Stratégie';

  @override
  String get coachFocusCalculation => 'Calcul';

  @override
  String get coachFocusVisualization => 'Visualisation';

  @override
  String get coachFocusGameAnalysis => 'Analyse de parties';

  @override
  String get coachFocusTournamentPrep => 'Préparation de tournoi';

  @override
  String get coachFocusBlitz => 'Blitz';

  @override
  String get coachHasVideo => 'Avec une vidéo de présentation';

  @override
  String get coachNotFound => 'Ce coach n’est plus dans la liste';

  @override
  String get coachFactElo => 'Elo';

  @override
  String get coachFactPeak => 'Elo maximal';

  @override
  String get coachFactExperience => 'Expérience';

  @override
  String get coachSectionAbout => 'À propos';

  @override
  String get coachSectionApproach => 'Ma méthode';

  @override
  String get coachSectionLessons => 'Cours';

  @override
  String get coachSectionFocus => 'Spécialités';

  @override
  String get coachSectionLicences => 'Licences d’entraîneur';

  @override
  String get coachSectionCareer => 'Parcours';

  @override
  String get coachSectionAchievements => 'Palmarès';

  @override
  String get coachLanguages => 'Langues';

  @override
  String get coachToday => 'aujourd’hui';

  @override
  String get coachRequest => 'Demander comme coach';

  @override
  String get coachRequestSent => 'Demande envoyée';

  @override
  String get coachIsYours => 'Ton coach';

  @override
  String get coachNeedsProfile =>
      'Pour envoyer une demande, choisis d’abord un nom d’utilisateur.';

  @override
  String get coachChooseHandle => 'Choisir un nom d’utilisateur';

  @override
  String coachCardElo(int rating) {
    return 'Elo $rating';
  }

  @override
  String coachSinceYear(String year) {
    return 'depuis $year';
  }

  @override
  String coachYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String coachRequestSentHint(String name) {
    return 'Dès que $name accepte, tu trouves ses coordonnées ici.';
  }

  @override
  String coachContactNone(String name) {
    return '$name n’a pas laissé de coordonnées. Écrivez-vous sur vos parties partagées.';
  }

  @override
  String get coachFindMore => 'Trouver d’autres coachs';

  @override
  String get coachFindMoreHint =>
      'Tu peux avoir plusieurs coachs. Une partie partagée va à tous.';

  @override
  String get coachRequested => 'Demandé';

  @override
  String get coachManageLessons => 'Partage et cours';

  @override
  String get teachingShareGameSwitch => 'Partager avec mes coachs';

  @override
  String get teachingFormerStudents => 'Anciens élèves';

  @override
  String teachingEndedReadOnlyTeacher(String name) {
    return 'Les cours avec $name sont terminés. Tu vois toujours les parties partagées, tes commentaires et tes préparations, mais tu ne peux plus les modifier.';
  }

  @override
  String get teachingEndedNoChanges =>
      'Les cours sont terminés : lecture seule.';

  @override
  String get teachingAnnotationsView => 'Tes commentaires';

  @override
  String get inviteFriends => 'Inviter des amis';

  @override
  String get inviteFriendsHint =>
      'Ils créent un compte gratuit et essaient l’app.';

  @override
  String get inviteShareCardTitle => 'Joue avec moi';

  @override
  String get inviteShareCardHint =>
      'Ouvre le lien ou saisis le code sous « Quelqu’un t’a invité ? » dans l’app, et nous serons contacts tout de suite.';

  @override
  String inviteShareText(String code, String url) {
    return 'Joue avec moi sur Bogner Chess ! Le compte est gratuit, mon code d’invitation : $code. $url';
  }

  @override
  String get invitedByTitle => 'Quelqu’un t’a invité ?';

  @override
  String get invitedByBody =>
      'Colle l’invitation ou saisis le code, et vous serez contacts tout de suite.';

  @override
  String get invitedByNeedsProfile =>
      'Choisis d’abord ton nom d’utilisateur, puis vous serez contacts tout de suite.';

  @override
  String get invitedByCreateProfile => 'Choisir un nom d’utilisateur';

  @override
  String get invitedByNoOne => 'Personne';

  @override
  String get invitedByConfirm => 'Confirmer';

  @override
  String invitedByDone(String name) {
    return '$name et toi êtes maintenant contacts.';
  }

  @override
  String get invitedByTooLate =>
      'Ce n’est possible que dans les 30 premiers jours après l’inscription.';

  @override
  String get invitedByAlreadyClaimed => 'Tu as déjà indiqué quelqu’un d’autre.';

  @override
  String get inviteCodeLabel => 'Code d’invitation';

  @override
  String get invitedByPaste => 'Coller l’invitation';

  @override
  String get invitedByCodeHint => 'Code, par ex. K7QX2M';

  @override
  String get invitedByNoCode =>
      'Il n’y a pas d’invitation dans le presse-papiers. Saisis le code.';

  @override
  String get invitedByUnknownCode => 'Ce code n’existe pas.';

  @override
  String get invitedByOwnCode => 'C’est ton propre code.';

  @override
  String invitedByFound(String name) {
    return '$name t’a invité.';
  }

  @override
  String get invitedByOtherCode => 'Autre code';
}
