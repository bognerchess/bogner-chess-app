// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/mistake_models.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/game/game_scope.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/links/link_target.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/widgets/not_found_screen.dart';
import 'package:bogner_chess/core/ui/widgets/tab_shell.dart';
import 'package:bogner_chess/features/about/ui/about_screen.dart';
import 'package:bogner_chess/features/account/ui/account_screen.dart';
import 'package:bogner_chess/features/analysis_board/domain/analysis_board_controller.dart';
import 'package:bogner_chess/features/analysis_board/ui/analysis_board_screen.dart';
import 'package:bogner_chess/features/auth/ui/sign_in_screen.dart';
import 'package:bogner_chess/features/auth/ui/verify_email_screen.dart';
import 'package:bogner_chess/features/bots/ui/bot_editor_screen.dart';
import 'package:bogner_chess/features/bots/ui/bot_game_screen.dart';
import 'package:bogner_chess/features/bots/ui/bots_screen.dart';
import 'package:bogner_chess/features/coach_plan/ui/coach_plan_screen.dart';
import 'package:bogner_chess/features/consent/ui/ai_consent_screen.dart';
import 'package:bogner_chess/features/conversations/ui/conversations_screen.dart';
import 'package:bogner_chess/features/courses/ui/course_screen.dart';
import 'package:bogner_chess/features/courses/ui/courses_screen.dart';
import 'package:bogner_chess/features/courses/ui/lesson_screen.dart';
import 'package:bogner_chess/features/endgames/ui/endgame_drill_screen.dart';
import 'package:bogner_chess/features/endgames/ui/endgame_trainer_screen.dart';
import 'package:bogner_chess/features/endgames/ui/endgames_screen.dart';
import 'package:bogner_chess/features/entry/ui/entry_screen.dart';
import 'package:bogner_chess/features/game_accounts/ui/add_game_account_screen.dart';
import 'package:bogner_chess/features/game_accounts/ui/game_accounts_screen.dart';
import 'package:bogner_chess/features/game_detail/game_detail.dart'
    show EditGameRequest;
import 'package:bogner_chess/features/game_detail/ui/game_detail_screen.dart';
import 'package:bogner_chess/features/import/ui/import_screen.dart';
import 'package:bogner_chess/features/insights/ui/achievements_screen.dart';
import 'package:bogner_chess/features/insights/ui/exercise_screen.dart';
import 'package:bogner_chess/features/insights/ui/mistakes_screen.dart';
import 'package:bogner_chess/features/insights/ui/overview_screen.dart';
import 'package:bogner_chess/features/insights/ui/rewards_screen.dart';
import 'package:bogner_chess/features/learn/ui/learn_screen.dart';
import 'package:bogner_chess/features/legal/domain/legal_documents.dart';
import 'package:bogner_chess/features/legal/ui/legal_document_screen.dart';
import 'package:bogner_chess/features/legal/ui/legal_screen.dart';
import 'package:bogner_chess/features/library/ui/library_screen.dart';
import 'package:bogner_chess/features/metadata/ui/metadata_screen.dart';
import 'package:bogner_chess/features/new_game/domain/new_game_save_request.dart';
import 'package:bogner_chess/features/new_game/ui/new_game_flow.dart';
import 'package:bogner_chess/features/new_game/ui/new_game_screen.dart';
import 'package:bogner_chess/features/openings/ui/line_record_screen.dart';
import 'package:bogner_chess/features/openings/ui/line_study_screen.dart';
import 'package:bogner_chess/features/openings/ui/opening_puzzles_screen.dart';
import 'package:bogner_chess/features/openings/ui/opening_review_screen.dart';
import 'package:bogner_chess/features/openings/ui/opening_trainer_screen.dart';
import 'package:bogner_chess/features/openings/ui/openings_screen.dart';
import 'package:bogner_chess/features/play/play.dart';
import 'package:bogner_chess/features/play/ui/contact_game_screen.dart';
import 'package:bogner_chess/features/play/ui/play_screen.dart';
import 'package:bogner_chess/features/prep/domain/prep_drill.dart';
import 'package:bogner_chess/features/prep/ui/prep_drill_screen.dart';
import 'package:bogner_chess/features/prep/ui/prep_editor_screen.dart';
import 'package:bogner_chess/features/prep/ui/prep_form_screen.dart';
import 'package:bogner_chess/features/prep/ui/prep_list_screen.dart';
import 'package:bogner_chess/features/prep/ui/prep_screen.dart';
import 'package:bogner_chess/features/review/ui/review_screen.dart';
import 'package:bogner_chess/features/settings/ui/settings_screen.dart';
import 'package:bogner_chess/features/submit_queue/ui/submit_queue_banner.dart';
import 'package:bogner_chess/features/tactics/domain/voice_tactics.dart';
import 'package:bogner_chess/features/tactics/ui/blind_screen.dart';
import 'package:bogner_chess/features/tactics/ui/rush_screen.dart';
import 'package:bogner_chess/features/tactics/ui/solved_puzzles_screen.dart';
import 'package:bogner_chess/features/tactics/ui/streak_screen.dart';
import 'package:bogner_chess/features/tactics/ui/tactics_puzzles_screen.dart';
import 'package:bogner_chess/features/tactics/ui/tactics_screen.dart';
import 'package:bogner_chess/features/tactics/ui/voice_tactics_screen.dart';
import 'package:bogner_chess/features/teaching/domain/game_messages.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart'
    show coachBadgeProvider;
import 'package:bogner_chess/features/teaching/ui/annotate_game_screen.dart';
import 'package:bogner_chess/features/teaching/ui/blocked_players_screen.dart';
import 'package:bogner_chess/features/teaching/ui/coach_directory_screen.dart';
import 'package:bogner_chess/features/teaching/ui/coach_profile_screen.dart';
import 'package:bogner_chess/features/teaching/ui/coach_screen.dart';
import 'package:bogner_chess/features/teaching/ui/contacts_screen.dart';
import 'package:bogner_chess/features/teaching/ui/game_thread_screen.dart';
import 'package:bogner_chess/features/teaching/ui/nearby_screen.dart';
import 'package:bogner_chess/features/teaching/ui/picture_screen.dart';
import 'package:bogner_chess/features/teaching/ui/player_screen.dart';
import 'package:bogner_chess/features/teaching/ui/profile_form.dart';
import 'package:bogner_chess/features/teaching/ui/shared_games_screen.dart';
import 'package:bogner_chess/features/teaching/ui/student_screen.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_comments_screen.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_link_screen.dart';
import 'package:bogner_chess/features/teaching/ui/teacher_prep_screen.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_screen.dart';
import 'package:dartchess/dartchess.dart' show Chess, Setup, Side;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// This file is edited by many branches at once. To keep them mergeable:
// one constant per line and one route per block, every section in
// alphabetical order, append instead of rearranging.

/// Every location in the app. Navigate with these, never with literals:
/// `context.go(AppRoutes.gameReview(id))`.
abstract final class AppRoutes {
  // Alphabetical.
  static const String consentAi = '/consent/ai';
  static const String gameAccounts = '/accounts';
  static const String games = '/games';
  static const String insights = '/insights';
  static const String learn = '/learn';
  static const String learnCoach = '/learn/coach';
  static const String learnConversations = '/learn/conversations';
  static const String learnExercises = '/learn/exercises';
  static const String analysis = '/analysis';
  static const String fenParam = 'fen';
  static const String sideParam = 'side';
  static const String lineParam = 'line';
  static const String openingParam = 'opening';
  static const String focusParam = 'focus';
  static const String learnMistakes = '/learn/mistakes';
  static const String learnOpenings = '/learn/openings';
  static const String learnEndgames = '/learn/endgames';
  static const String learnEndgameTrainer = '/learn/endgames/trainer';
  static const String topicParam = 'topic';
  static const String drillParam = 'drill';

  /// One topic of the endgame trainer.
  static String learnEndgameTopicOf(String topic) => Uri(
    path: '$learnEndgameTrainer/topic',
    queryParameters: {topicParam: topic},
  ).toString();

  /// One drill of the endgame trainer, played out.
  static String learnEndgameDrillOf({
    required String topic,
    required String drill,
  }) => Uri(
    path: '$learnEndgameTrainer/drill',
    queryParameters: {topicParam: topic, drillParam: drill},
  ).toString();

  /// The tactics puzzles of one endgame topic.
  static String learnEndgamePuzzlesOf(String topic) => Uri(
    path: '$learnEndgameTrainer/puzzles',
    queryParameters: {topicParam: topic},
  ).toString();
  static const String learnOpeningTrainer = '/learn/openings/trainer';
  static const String newGame = '/new';
  static const String newGameEntry = '/new/entry';
  static const String newGameImport = '/new/import';
  static const String newGameMetadata = '/new/metadata';
  static const String newBots = '/new/bots';
  static const String newBotEdit = '/new/bots/edit';
  static const String newBotPlay = '/new/bots/play';
  static const String rewards = '/rewards';
  static const String achievements = '/rewards/achievements';
  static const String settings = '/settings';

  /// The Coach tab (TEACH-22), in Settings' place for players with a
  /// teacher or a student.
  static const String coach = '/coach';
  static const String settingsAbout = '/settings/about';
  static const String settingsAccount = '/settings/account';
  static const String settingsLegal = '/settings/legal';
  static const String signIn = '/sign-in';

  /// A signed-in user whose e-mail address is not confirmed waits here.
  static const String verifyEmail = '/verify-email';

  // Locations with parameters, alphabetical.
  static String gameAccountsAdd(String siteKey) =>
      '/accounts/add/${Uri.encodeComponent(siteKey)}';
  static String game(String id) => '/games/${Uri.encodeComponent(id)}';

  /// The form for a game's details. Push it with `extra: EditGameRequest`.
  static String gameEdit(String id) => '${game(id)}/edit';
  static String gameReview(String id) => '${game(id)}/review';

  /// A teacher's published comments on the game.
  static const String annotationParam = 'annotation';

  /// The teacher's comments on the game when the annotation is not known.
  static String gameComments(String id) => '${game(id)}/comments';
  static String gameTeacherComments(String id, String annotationId) => Uri(
    path: '${game(id)}/comments',
    queryParameters: {annotationParam: annotationId},
  ).toString();
  static String gameReviewAt(String id, int ply) =>
      Uri(path: gameReview(id), queryParameters: {plyParam: '$ply'}).toString();

  /// The review at [ply] with the chat about that move open.
  static String gameReviewChat(String id, int ply) => Uri(
    path: gameReview(id),
    queryParameters: {plyParam: '$ply', chatParam: '1'},
  ).toString();
  static String insightsMistakes(MistakePattern pattern) => Uri(
    path: '/insights/mistakes',
    queryParameters: {patternParam: pattern.name},
  ).toString();

  /// Exercises of one kind of mistake.
  static String learnExercisesOf(MistakePattern pattern) => Uri(
    path: learnExercises,
    queryParameters: {patternParam: pattern.name},
  ).toString();

  /// The free analysis board from [fen], [orientation] at the bottom.
  static String analysisOf(String fen, Side orientation) => Uri(
    path: analysis,
    queryParameters: {
      fenParam: fen,
      sideParam: orientation == Side.white ? 'white' : 'black',
    },
  ).toString();

  /// The opening trainer, starting with [white]'s lines; scrolled to the
  /// opening [family] when given.
  static String learnOpeningTrainerOf({required bool white, String? family}) =>
      Uri(
        path: learnOpeningTrainer,
        queryParameters: {
          sideParam: white ? 'white' : 'black',
          focusParam: ?family,
        },
      ).toString();

  static const String learnOpening = '/learn/openings/opening';

  /// The page of one opening of the student's: [name] played with [white].
  static String learnOpeningOf({required bool white, required String name}) =>
      Uri(
        path: learnOpening,
        queryParameters: {
          sideParam: white ? 'white' : 'black',
          openingParam: name,
        },
      ).toString();

  /// The openings page on [white]'s openings, the opening [family] open.
  static String learnOpeningsOf({required bool white, String? family}) => Uri(
    path: learnOpenings,
    queryParameters: {
      sideParam: white ? 'white' : 'black',
      focusParam: ?family,
    },
  ).toString();

  /// Line [line] of [white]'s repertoire, with the coach.
  static String learnOpeningLineOf({required bool white, required int line}) =>
      Uri(
        path: '$learnOpeningTrainer/line',
        queryParameters: {
          sideParam: white ? 'white' : 'black',
          lineParam: '$line',
        },
      ).toString();

  /// The games along line [line] of [white]'s repertoire.
  static String learnOpeningLineGamesOf({
    required bool white,
    required int line,
  }) => Uri(
    path: '$learnOpeningTrainer/line/games',
    queryParameters: {sideParam: white ? 'white' : 'black', lineParam: '$line'},
  ).toString();

  /// Tactics from games of [white]'s lines in the opening [family].
  static String learnOpeningPuzzlesOf({
    required bool white,
    required String family,
  }) => Uri(
    path: '$learnOpeningTrainer/puzzles',
    queryParameters: {
      sideParam: white ? 'white' : 'black',
      openingParam: family,
    },
  ).toString();

  /// The due moves of [white], from memory.
  static String learnOpeningReviewOf({required bool white}) => Uri(
    path: '$learnOpeningTrainer/review',
    queryParameters: {sideParam: white ? 'white' : 'black'},
  ).toString();

  /// The mistakes of one kind, inside the Learn tab; with [pace], only
  /// that time control's games.
  static String learnMistakesOf(
    MistakePattern pattern, {
    TimeControlKind? pace,
  }) => Uri(
    path: learnMistakes,
    queryParameters: {patternParam: pattern.name, paceParam: ?pace?.name},
  ).toString();
  static String legalDocument(String slug) =>
      '/legal/${Uri.encodeComponent(slug)}';

  /// The location a fresh start opens.
  static const String initial = insights;

  /// Query parameter of [signIn]: where to go once signed in.
  static const String fromParam = 'from';

  /// Path parameter of [game] and [gameReview].
  static const String gameIdParam = 'id';

  /// Path parameter of [gameAccountsAdd]: the site's key.
  static const String siteParam = 'site';

  /// Query parameter of [insightsMistakes]: the kind of mistake to show.
  static const String patternParam = 'pattern';

  /// Query parameter of [learnMistakesOf]: the time control picked.
  static const String paceParam = 'pace';

  /// Query parameter of [gameReviewAt]: the move to open the review at.
  static const String plyParam = 'ply';
  static const String chatParam = 'chat';

  /// Query parameter of [newGameEntry]: the draft to resume.
  static const String draftIdParam = 'draftId';

  /// Path parameter of [legalDocument]: a `LegalPage.slug`.
  static const String legalDocParam = 'doc';

  /// Query parameter of [newBotEdit] and [newBotPlay]: the bot.
  static const String botParam = 'bot';

  /// The bot editor: the bot [id], or a new bot playing [opening] with the
  /// user on the side [white].
  static String newBotEditOf({String? id, String? opening, bool? white}) => Uri(
    path: newBotEdit,
    queryParameters: {
      botParam: ?id,
      openingParam: ?opening,
      if (white != null) sideParam: white ? 'white' : 'black',
    },
  ).toString();

  /// A game against the bot [id].
  static String newBotPlayOf(String id) =>
      Uri(path: newBotPlay, queryParameters: {botParam: id}).toString();

  /// [newGameEntry], resuming the draft with [draftId].
  static String newGameEntryResume(String draftId) => Uri(
    path: newGameEntry,
    queryParameters: {draftIdParam: draftId},
  ).toString();

  /// The tactics trainer: its start, and its puzzles of [themes] (all when
  /// empty) rated between [minRating] and [maxRating].
  static const String learnTactics = '/learn/tactics';
  static const String learnTacticsPlay = '/learn/tactics/play';
  static const String learnTacticsSolved = '/learn/tactics/solved';
  static const String learnTacticsVoice = '/learn/tactics/voice';
  static const String learnTacticsStreak = '/learn/tactics/streak';
  static const String learnTacticsRush = '/learn/tactics/rush';
  static const String learnTacticsBlind = '/learn/tactics/blind';
  static const String themesParam = 'themes';
  static const String minRatingParam = 'min';
  static const String maxRatingParam = 'max';

  /// Adaptive tactics: puzzles follow the results; no range.
  static const String adaptiveParam = 'adaptive';

  /// Multiple choice: the move picked out of three.
  static const String choiceParam = 'choice';
  static String learnTacticsPlayOf({
    List<String> themes = const [],
    int? minRating,
    int? maxRating,
    bool adaptive = false,
    bool choice = false,
  }) => Uri(
    path: learnTacticsPlay,
    queryParameters: {
      if (themes.isNotEmpty) themesParam: themes.join(','),
      if (adaptive) adaptiveParam: '1',
      if (choice) choiceParam: '1',
      if (!adaptive && minRating != null) minRatingParam: '$minRating',
      if (!adaptive && maxRating != null) maxRatingParam: '$maxRating',
    },
  ).toString();

  /// The voice tactics trainer, with the same choice of puzzles.
  static String learnTacticsVoiceOf({
    List<String> themes = const [],
    int? minRating,
    int? maxRating,
    bool adaptive = false,
  }) => Uri(
    path: learnTacticsVoice,
    queryParameters: {
      if (themes.isNotEmpty) themesParam: themes.join(','),
      if (adaptive) adaptiveParam: '1',
      if (!adaptive && minRating != null) minRatingParam: '$minRating',
      if (!adaptive && maxRating != null) maxRatingParam: '$maxRating',
    },
  ).toString();

  /// Courses: the list, one course, one lesson of it.
  static const String learnCourses = '/learn/courses';
  static const String learnCourse = '/learn/courses/course';
  static const String learnLesson = '/learn/courses/lesson';
  static const String courseParam = 'course';
  static const String lessonParam = 'lesson';
  static String learnCourseOf(String slug) =>
      Uri(path: learnCourse, queryParameters: {courseParam: slug}).toString();
  static String learnLessonOf(String slug, String lesson) => Uri(
    path: learnLesson,
    queryParameters: {courseParam: slug, lessonParam: lesson},
  ).toString();

  /// Game prep: the list, a new prep or its details, one prep, its lines in
  /// the editor, its drill.
  static const String learnPrep = '/learn/prep';
  static const String learnPrepForm = '/learn/prep/form';
  static const String learnPrepView = '/learn/prep/view';
  static const String learnPrepEditor = '/learn/prep/editor';
  static const String learnPrepDrill = '/learn/prep/drill';
  static const String prepParam = 'prep';
  static const String drillModeParam = 'drill-mode';
  static String learnPrepOf(String id) =>
      Uri(path: learnPrepView, queryParameters: {prepParam: id}).toString();
  static String learnPrepFormOf(String id) =>
      Uri(path: learnPrepForm, queryParameters: {prepParam: id}).toString();
  static String learnPrepEditorOf(String id) =>
      Uri(path: learnPrepEditor, queryParameters: {prepParam: id}).toString();
  static String learnPrepDrillOf(String id, String mode) => Uri(
    path: learnPrepDrill,
    queryParameters: {prepParam: id, drillModeParam: mode},
  ).toString();

  /// Unterricht: the home, the own profile, a public profile by username.
  static const String learnTeaching = '/learn/teaching';
  static const String learnTeachingProfile = '/learn/teaching/profile';
  static const String learnTeachingPlayer = '/learn/teaching/player';
  static const String handleParam = 'handle';
  static String learnTeachingPlayerOf(String handle) => Uri(
    path: learnTeachingPlayer,
    queryParameters: {handleParam: handle},
  ).toString();
  static const String learnTeachingLink = '/learn/teaching/link';
  static const String linkIdParam = 'id';
  static String learnTeachingLinkOf(String linkId) => Uri(
    path: learnTeachingLink,
    queryParameters: {linkIdParam: linkId},
  ).toString();
  static const String learnTeachingNearby = '/learn/teaching/nearby';
  static const String learnTeachingStudent = '/learn/teaching/student';
  static String learnTeachingStudentOf(String linkId) => Uri(
    path: learnTeachingStudent,
    queryParameters: {linkIdParam: linkId},
  ).toString();
  static const String learnTeachingStudentGame = '/learn/teaching/student/game';
  static const String studentGameParam = 'game';
  static String learnTeachingStudentGameOf(String linkId, String gameId) => Uri(
    path: learnTeachingStudentGame,
    queryParameters: {linkIdParam: linkId, studentGameParam: gameId},
  ).toString();
  static const String learnTeachingAnnotate =
      '/learn/teaching/student/annotate';
  static String learnTeachingAnnotateOf(String linkId, String gameId) => Uri(
    path: learnTeachingAnnotate,
    queryParameters: {linkIdParam: linkId, studentGameParam: gameId},
  ).toString();

  /// A prep the teacher makes for the student of the link.
  static const String learnTeachingStudentPrep = '/learn/teaching/student/prep';
  static const String studentPrepParam = 'prep';
  static String learnTeachingStudentPrepOf(String linkId, String prepId) => Uri(
    path: learnTeachingStudentPrep,
    queryParameters: {linkIdParam: linkId, studentPrepParam: prepId},
  ).toString();
  static const String learnTeachingShared = '/learn/teaching/shared';
  static String learnTeachingSharedOf(String linkId) => Uri(
    path: learnTeachingShared,
    queryParameters: {linkIdParam: linkId},
  ).toString();
  static const String learnTeachingThread = '/learn/teaching/thread';
  static String learnTeachingThreadOf(String linkId, String gameId) => Uri(
    path: learnTeachingThread,
    queryParameters: {linkIdParam: linkId, studentGameParam: gameId},
  ).toString();

  /// The thread, with the move after [ply] attached to the next message.
  static String learnTeachingThreadAt(String linkId, String gameId, int ply) =>
      Uri(
        path: learnTeachingThread,
        queryParameters: {
          linkIdParam: linkId,
          studentGameParam: gameId,
          plyParam: '$ply',
        },
      ).toString();

  /// The teacher's read-only review of a student's game at [ply].
  static const String movesParam = 'moves';

  /// The analysis board with a game: from [fen], its [movesUci] to step
  /// through, the device's engine on every position.
  static String analysisOfGame(
    String fen,
    Side orientation,
    List<String> movesUci,
  ) => Uri(
    path: analysis,
    queryParameters: {
      fenParam: fen,
      sideParam: orientation == Side.white ? 'white' : 'black',
      movesParam: movesUci.join(' '),
    },
  ).toString();

  static String learnTeachingStudentGameAt(
    String linkId,
    String gameId,
    int ply,
  ) => Uri(
    path: learnTeachingStudentGame,
    queryParameters: {
      linkIdParam: linkId,
      studentGameParam: gameId,
      plyParam: '$ply',
    },
  ).toString();

  /// Contacts: above the tabs, from the Overview's top bar and Unterricht.
  static const String contacts = '/contacts';
  static const String contactsPlayer = '/contacts/player';
  static String contactsPlayerOf(String handle) => Uri(
    path: contactsPlayer,
    queryParameters: {handleParam: handle},
  ).toString();
  static const String contactsNearby = '/contacts/nearby';
  static const String contactsBlocked = '/contacts/blocked';
  static const String contactsPicture = '/contacts/picture';

  /// The coach directory: above the tabs, from the Coach tab.
  static const String coaches = '/coaches';
  static const String coachesProfile = '/coaches/profile';
  static const String slugParam = 'slug';
  static String coachesProfileOf(String slug) =>
      Uri(path: coachesProfile, queryParameters: {slugParam: slug}).toString();

  /// Play: daily games between contacts, above the tabs.
  static const String play = '/play';
  static const String playGameParam = 'id';
  static String playGame(String id) => '$play/${Uri.encodeComponent(id)}';
}

/// Route names, for `context.goNamed` and for analytics screen names.
abstract final class AppRouteNames {
  // Alphabetical.
  static const String consentAi = 'consent-ai';
  static const String game = 'game';
  static const String gameAccounts = 'game-accounts';
  static const String gameAccountsAdd = 'game-accounts-add';
  static const String gameReview = 'game-review';
  static const String gameEdit = 'game-edit';
  static const String games = 'games';
  static const String insights = 'insights';
  static const String insightsMistakes = 'insights-mistakes';
  static const String learn = 'learn';
  static const String learnCoach = 'learn-coach';
  static const String learnConversations = 'learn-conversations';
  static const String learnExercises = 'learn-exercises';
  static const String analysis = 'analysis';
  static const String learnMistakes = 'learn-mistakes';
  static const String learnOpenings = 'learn-openings';
  static const String learnOpening = 'learn-opening';
  static const String learnEndgames = 'learn-endgames';
  static const String learnEndgameTrainer = 'learn-endgame-trainer';
  static const String learnEndgameTopic = 'learn-endgame-topic';
  static const String learnEndgameDrill = 'learn-endgame-drill';
  static const String learnEndgamePuzzles = 'learn-endgame-puzzles';
  static const String learnOpeningTrainer = 'learn-opening-trainer';
  static const String learnOpeningLine = 'learn-opening-line';
  static const String learnOpeningLineGames = 'learn-opening-line-games';
  static const String learnOpeningReview = 'learn-opening-review';
  static const String learnOpeningPuzzles = 'learn-opening-puzzles';
  static const String legalDocument = 'legal-document';
  static const String newGame = 'new-game';
  static const String newGameEntry = 'new-game-entry';
  static const String newGameImport = 'new-game-import';
  static const String newGameMetadata = 'new-game-metadata';
  static const String newBots = 'new-bots';
  static const String newBotEdit = 'new-bot-edit';
  static const String newBotPlay = 'new-bot-play';
  static const String rewards = 'rewards';
  static const String achievements = 'rewards-achievements';
  static const String settings = 'settings';
  static const String coach = 'coach';
  static const String settingsAbout = 'settings-about';
  static const String settingsAccount = 'settings-account';
  static const String settingsLegal = 'settings-legal';
  static const String signIn = 'sign-in';
  static const String verifyEmail = 'verify-email';
  static const String learnTactics = 'learn-tactics';
  static const String learnTacticsPlay = 'learn-tactics-play';
  static const String learnTacticsStreak = 'learn-tactics-streak';
  static const String learnTacticsRush = 'learn-tactics-rush';
  static const String learnTacticsBlind = 'learn-tactics-blind';
  static const String learnTacticsSolved = 'learn-tactics-solved';
  static const String learnTacticsVoice = 'learn-tactics-voice';
  static const String learnCourses = 'learn-courses';
  static const String learnCourse = 'learn-course';
  static const String learnLesson = 'learn-lesson';
  static const String learnPrep = 'learn-prep';
  static const String learnPrepForm = 'learn-prep-form';
  static const String learnPrepView = 'learn-prep-view';
  static const String learnPrepEditor = 'learn-prep-editor';
  static const String learnPrepDrill = 'learn-prep-drill';
  static const String learnTeaching = 'learn-teaching';
  static const String learnTeachingProfile = 'learn-teaching-profile';
  static const String learnTeachingPlayer = 'learn-teaching-player';
  static const String learnTeachingLink = 'learn-teaching-link';
  static const String learnTeachingNearby = 'learn-teaching-nearby';
  static const String learnTeachingStudent = 'learn-teaching-student';
  static const String learnTeachingStudentGame = 'learn-teaching-student-game';
  static const String learnTeachingAnnotate = 'learn-teaching-annotate';
  static const String learnTeachingStudentPrep = 'learn-teaching-student-prep';
  static const String learnTeachingThread = 'learn-teaching-thread';
  static const String learnTeachingShared = 'learn-teaching-shared';
  static const String gameTeacherComments = 'game-teacher-comments';
  static const String contacts = 'contacts';
  static const String contactsPlayer = 'contacts-player';
  static const String contactsNearby = 'contacts-nearby';
  static const String contactsBlocked = 'contacts-blocked';
  static const String contactsPicture = 'contacts-picture';
  static const String coaches = 'coaches';
  static const String coachesProfile = 'coaches-profile';
  static const String play = 'play';
  static const String playGame = 'play-game';
}

/// Locations a signed-out user may see. Everything else redirects to
/// [AppRoutes.signIn]. Alphabetical.
const Set<String> _publicLocations = {
  AppRoutes.signIn, //
};

/// The navigator that covers the whole screen, tab bar included. Routes with
/// `parentNavigatorKey: rootNavigatorKey` open above the tabs.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

const _log = Log('router');

/// Decides where a navigation really ends, given who is signed in. Pure, so
/// that it can be tested without widgets. Returns null to let it pass.
String? authRedirect({required AuthState auth, required Uri uri}) {
  final isPublic = _publicLocations.contains(uri.path);
  switch (auth) {
    case SignedOut():
      if (isPublic) {
        return null;
      }
      // Remember the target, so that a push tap or a shared link still
      // arrives after signing in.
      return Uri(
        path: AppRoutes.signIn,
        queryParameters: {AppRoutes.fromParam: uri.toString()},
      ).toString();
    case SignedIn(emailVerified: false):
      // Signed in with an e-mail address that is not confirmed yet (e-mail
      // sign-up): only the waiting screen, which moves on by itself.
      if (uri.path == AppRoutes.verifyEmail) {
        return null;
      }
      final from = uri.path == AppRoutes.signIn
          ? uri.queryParameters[AppRoutes.fromParam]
          : uri.toString();
      return Uri(
        path: AppRoutes.verifyEmail,
        queryParameters: from == null ? null : {AppRoutes.fromParam: from},
      ).toString();
    case SignedIn():
      if (uri.path != AppRoutes.signIn && uri.path != AppRoutes.verifyEmail) {
        return null;
      }
      final from = uri.queryParameters[AppRoutes.fromParam];
      // Only in-app locations: never follow an absolute URL from a link.
      final isInApp =
          from != null && from.startsWith('/') && !from.startsWith('//');
      return isInApp ? from : AppRoutes.initial;
  }
}

/// Where a URI with a scheme leads: the location from the mapping table in
/// `core/links/link_target.dart`; the start location for the OIDC redirect,
/// which is not a place; null (the not-found screen) for everything else.
String? externalLinkRedirect(Uri uri) {
  return switch (classifyUri(uri)) {
    AppLocationTarget(:final location) => location,
    IgnoredTarget(reason: IgnoredLinkReason.oauthRedirect) => AppRoutes.initial,
    _ => null,
  };
}

/// The last step of the new-game flow: the metadata form with "Save &
/// analyse" and "Save only". Composed here because a feature may not import
/// another feature's `ui/`.
Widget _newGameSaveStep(
  BuildContext context,
  NewGameFlow flow,
  NewGameSaveRequest request,
) {
  final l10n = context.l10n;
  return MetadataScreen(
    args: request.isImport
        ? MetadataScreenArgs.importedGame(
            initial: request.initial,
            defaultPlayerName: request.defaultPlayerName,
          )
        : MetadataScreenArgs(
            initial: request.initial,
            defaultPlayerName: request.defaultPlayerName,
          ),
    primaryAction: MetadataAction(
      label: l10n.newGameSaveAndAnalyse,
      onPressed: (metadata) =>
          flow.save(context, request, metadata, analyse: true),
    ),
    secondaryAction: MetadataAction(
      label: l10n.newGameSaveOnly,
      onPressed: (metadata) =>
          flow.save(context, request, metadata, analyse: false),
    ),
  );
}

/// The details of a stored game: the metadata form whose Save stores them.
/// Composed here because a feature may not import another feature's `ui/`.
Widget _editGameStep(
  BuildContext context,
  String gameId,
  EditGameRequest request,
) {
  return Consumer(
    builder: (context, ref, _) => MetadataScreen(
      args: MetadataScreenArgs.storedGame(
        initial: request.initial,
        colorLocked: request.colorLocked,
      ),
      primaryAction: MetadataAction(
        label: context.l10n.metadataSave,
        onPressed: (metadata) =>
            saveEditedGame(context, ref, gameId, request, metadata),
      ),
    ),
  );
}

/// The app's router. It re-evaluates its redirect whenever the auth state
/// changes.
final routerProvider = Provider<GoRouter>((ref) {
  final authChanged = ValueNotifier<int>(0);
  late final GoRouter router;
  ref.listen(authStateProvider, (previous, next) {
    if (previous is SignedIn && next is SignedOut) {
      // A sign-out, an account deletion or a session that ended. Straight to
      // the sign-in screen, without `from`: where this user was is not
      // where the next one to sign in should land. (A link or a
      // notification opened while signed out still gets its `from`, through
      // the redirect below.)
      router.go(AppRoutes.signIn);
      return;
    }
    authChanged.value++;
  });

  router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.initial,
    refreshListenable: authChanged,
    redirect: (context, state) {
      // A URI with a scheme is a link from outside that reached the router
      // directly. Normally IncomingLinkService normalises those first (and
      // Flutter's own deep linking is off in Info.plist); this is the net
      // below it. The result passes through this redirect again, so the
      // auth rules apply to it as to any location.
      if (state.uri.hasScheme) {
        return externalLinkRedirect(state.uri);
      }
      final target = authRedirect(
        auth: ref.read(authStateProvider),
        uri: state.uri,
      );
      if (target != null) {
        _log.debug('redirect ${state.uri.path} -> ${Uri.parse(target).path}');
      }
      return target;
    },
    errorBuilder: (context, state) =>
        NotFoundScreen(onGoHome: () => context.go(AppRoutes.initial)),
    routes: [
      // ---- Root routes: full screen, no tab bar. Alphabetical by path. ----
      GoRoute(path: '/', redirect: (context, state) => AppRoutes.initial),
      GoRoute(
        path: AppRoutes.consentAi,
        name: AppRouteNames.consentAi,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          fullscreenDialog: true,
          child: const AiConsentScreen(),
        ),
      ),
      GoRoute(
        // Above the tab bar, so that every tab can push it.
        path: AppRoutes.gameAccounts,
        name: AppRouteNames.gameAccounts,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GameAccountsScreen(),
        routes: [
          GoRoute(
            path: 'add/:${AppRoutes.siteParam}',
            name: AppRouteNames.gameAccountsAdd,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final key = state.pathParameters[AppRoutes.siteParam];
              final site = OnlineSite.values
                  .where((s) => s.key == key)
                  .firstOrNull;
              return site == null
                  ? NotFoundScreen(
                      onGoHome: () => context.go(AppRoutes.initial),
                    )
                  : AddGameAccountScreen(site: site);
            },
          ),
        ],
      ),
      GoRoute(
        // Full screen, so that it can open above a sheet or the consent
        // screen as well as from the settings: `context.push(...)`.
        path: '/legal/:${AppRoutes.legalDocParam}',
        name: AppRouteNames.legalDocument,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final page = LegalPage.ofSlug(
            state.pathParameters[AppRoutes.legalDocParam],
          );
          return page == null
              ? NotFoundScreen(onGoHome: () => context.go(AppRoutes.initial))
              : LegalDocumentScreen(page: page);
        },
      ),
      GoRoute(
        // Full screen above any tab: opened from an exercise or a review.
        path: AppRoutes.analysis,
        name: AppRouteNames.analysis,
        parentNavigatorKey: rootNavigatorKey,
        redirect: (context, state) =>
            _analysisStart(state.uri) == null ? AppRoutes.initial : null,
        builder: (context, state) =>
            AnalysisBoardScreen(start: _analysisStart(state.uri)!),
      ),
      GoRoute(
        // Full screen above the tabs: opened from the Overview's top bar.
        path: AppRoutes.rewards,
        name: AppRouteNames.rewards,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const RewardsScreen(),
      ),
      GoRoute(
        // Every badge by group: from the levels page or a new badge's sheet.
        path: AppRoutes.achievements,
        name: AppRouteNames.achievements,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        name: AppRouteNames.signIn,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        name: AppRouteNames.verifyEmail,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const VerifyEmailScreen(),
      ),
      GoRoute(
        // Full screen above the tabs: opened from the Overview's top bar.
        path: AppRoutes.contacts,
        name: AppRouteNames.contacts,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ContactsScreen(),
        routes: [
          GoRoute(
            path: 'player',
            name: AppRouteNames.contactsPlayer,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => PlayerScreen(
              handle: state.uri.queryParameters[AppRoutes.handleParam] ?? '',
            ),
          ),
          GoRoute(
            path: 'nearby',
            name: AppRouteNames.contactsNearby,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const NearbyScreen(),
          ),
          GoRoute(
            path: 'blocked',
            name: AppRouteNames.contactsBlocked,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const BlockedPlayersScreen(),
          ),
          GoRoute(
            path: 'picture',
            name: AppRouteNames.contactsPicture,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const PictureScreen(),
          ),
        ],
      ),
      GoRoute(
        // Full screen above the tabs: from the Coach tab.
        path: AppRoutes.coaches,
        name: AppRouteNames.coaches,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const CoachDirectoryScreen(),
        routes: [
          GoRoute(
            path: 'profile',
            name: AppRouteNames.coachesProfile,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => CoachProfileScreen(
              slug: state.uri.queryParameters[AppRoutes.slugParam] ?? '',
            ),
          ),
        ],
      ),
      GoRoute(
        // Full screen above the tabs: from the New game tab's Play card, a
        // profile or a push.
        path: AppRoutes.play,
        name: AppRouteNames.play,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PlayScreen(),
        routes: [
          GoRoute(
            path: ':${AppRoutes.playGameParam}',
            name: AppRouteNames.playGame,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => ContactGameScreen(
              gameId: state.pathParameters[AppRoutes.playGameParam] ?? '',
            ),
          ),
        ],
      ),

      // ---- The tab shell. Branch order is the tab order (see TabShell). ----
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => TabShell(
          navigationShell: navigationShell,
          banner: const SubmitQueueBanner(),
          newGameBadge: playTabBadgeProvider,
          coachBadge: coachBadgeProvider,
        ),
        branches: [
          // ---- Tab 0: Overview, how clean the games are. ----
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.insights,
                name: AppRouteNames.insights,
                builder: (context, state) => const OverviewScreen(),
                routes: [
                  GoRoute(
                    path: 'mistakes',
                    name: AppRouteNames.insightsMistakes,
                    builder: (context, state) => MistakesScreen(
                      pattern:
                          MistakePattern.values.asNameMap()[state
                              .uri
                              .queryParameters[AppRoutes.patternParam]],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ---- Tab 1: Games. Sub-routes alphabetical by path. ----
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.games,
                name: AppRouteNames.games,
                builder: (context, state) => const LibraryScreen(),
                routes: [
                  GoRoute(
                    path: ':${AppRoutes.gameIdParam}',
                    name: AppRouteNames.game,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => GameDetailScreen(
                      gameId: state.pathParameters[AppRoutes.gameIdParam]!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        name: AppRouteNames.gameEdit,
                        parentNavigatorKey: rootNavigatorKey,
                        // Without the request (a cold deep link) there is
                        // nothing to edit: back to the game.
                        redirect: (context, state) =>
                            state.extra is EditGameRequest
                            ? null
                            : AppRoutes.game(
                                state.pathParameters[AppRoutes.gameIdParam]!,
                              ),
                        builder: (context, state) => _editGameStep(
                          context,
                          state.pathParameters[AppRoutes.gameIdParam]!,
                          state.extra! as EditGameRequest,
                        ),
                      ),
                      GoRoute(
                        path: 'comments',
                        name: AppRouteNames.gameTeacherComments,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => TeacherCommentsScreen(
                          gameId: state.pathParameters[AppRoutes.gameIdParam]!,
                          annotationId:
                              state.uri.queryParameters[AppRoutes
                                  .annotationParam] ??
                              '',
                        ),
                      ),
                      GoRoute(
                        path: 'review',
                        name: AppRouteNames.gameReview,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => ReviewScreen(
                          gameId: state.pathParameters[AppRoutes.gameIdParam]!,
                          initialPly: int.tryParse(
                            state.uri.queryParameters[AppRoutes.plyParam] ?? '',
                          ),
                          openChat:
                              state.uri.queryParameters[AppRoutes.chatParam] ==
                              '1',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ---- Tab 2: New game. Sub-routes alphabetical by path. ----
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.newGame,
                name: AppRouteNames.newGame,
                builder: (context, state) => const NewGameScreen(),
                routes: [
                  GoRoute(
                    path: 'entry',
                    name: AppRouteNames.newGameEntry,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => EntryScreen(
                      draftId:
                          state.uri.queryParameters[AppRoutes.draftIdParam],
                      onDone: (result) => ref
                          .read(newGameFlowProvider)
                          .entryDone(context, result),
                    ),
                  ),
                  GoRoute(
                    path: 'import',
                    name: AppRouteNames.newGameImport,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => ImportScreen(
                      onContinue: (result) => ref
                          .read(newGameFlowProvider)
                          .importDone(context, result),
                    ),
                  ),
                  GoRoute(
                    path: 'metadata',
                    name: AppRouteNames.newGameMetadata,
                    parentNavigatorKey: rootNavigatorKey,
                    // Push it with `extra: MetadataScreenArgs(...)` and await
                    // the GameMetadata it pops with. A cold deep link has no
                    // extra and gets the empty form. The new-game flow pushes
                    // a NewGameSaveRequest instead and gets its two buttons.
                    builder: (context, state) => switch (state.extra) {
                      final NewGameSaveRequest request => _newGameSaveStep(
                        context,
                        ref.read(newGameFlowProvider),
                        request,
                      ),
                      final MetadataScreenArgs args => MetadataScreen(
                        args: args,
                      ),
                      _ => const MetadataScreen(),
                    },
                  ),
                  GoRoute(
                    path: 'bots',
                    name: AppRouteNames.newBots,
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const BotsScreen(),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        name: AppRouteNames.newBotEdit,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) {
                          final query = state.uri.queryParameters;
                          return BotEditorScreen(
                            botId: query[AppRoutes.botParam],
                            opening: query[AppRoutes.openingParam],
                            white: switch (query[AppRoutes.sideParam]) {
                              'white' => true,
                              'black' => false,
                              _ => null,
                            },
                          );
                        },
                      ),
                      GoRoute(
                        path: 'play',
                        name: AppRouteNames.newBotPlay,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => BotGameScreen(
                          botId:
                              state.uri.queryParameters[AppRoutes.botParam] ??
                              '',
                          onSave: ref.read(newGameFlowProvider).saveBotGame,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ---- Tab 3: Learn. ----
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.learn,
                name: AppRouteNames.learn,
                builder: (context, state) => const LearnScreen(),
                routes: [
                  GoRoute(
                    path: 'coach',
                    name: AppRouteNames.learnCoach,
                    builder: (context, state) => const CoachPlanScreen(),
                  ),
                  GoRoute(
                    path: 'exercises',
                    name: AppRouteNames.learnExercises,
                    builder: (context, state) => ExerciseScreen(
                      pattern:
                          MistakePattern.values.asNameMap()[state
                              .uri
                              .queryParameters[AppRoutes.patternParam]],
                    ),
                  ),
                  GoRoute(
                    path: 'mistakes',
                    name: AppRouteNames.learnMistakes,
                    builder: (context, state) => MistakesScreen(
                      pattern:
                          MistakePattern.values.asNameMap()[state
                              .uri
                              .queryParameters[AppRoutes.patternParam]],
                      pace:
                          TimeControlKind.values.asNameMap()[state
                              .uri
                              .queryParameters[AppRoutes.paceParam]],
                    ),
                  ),
                  GoRoute(
                    path: 'conversations',
                    name: AppRouteNames.learnConversations,
                    builder: (context, state) => const ConversationsScreen(),
                  ),
                  GoRoute(
                    path: 'prep',
                    name: AppRouteNames.learnPrep,
                    builder: (context, state) => const PrepListScreen(),
                    routes: [
                      GoRoute(
                        path: 'form',
                        name: AppRouteNames.learnPrepForm,
                        builder: (context, state) => PrepFormScreen(
                          prepId:
                              state.uri.queryParameters[AppRoutes.prepParam],
                        ),
                      ),
                      GoRoute(
                        path: 'view',
                        name: AppRouteNames.learnPrepView,
                        builder: (context, state) => PrepScreen(
                          prepId:
                              state.uri.queryParameters[AppRoutes.prepParam] ??
                              '',
                        ),
                      ),
                      GoRoute(
                        path: 'editor',
                        name: AppRouteNames.learnPrepEditor,
                        builder: (context, state) => PrepEditorScreen(
                          prepId:
                              state.uri.queryParameters[AppRoutes.prepParam] ??
                              '',
                        ),
                      ),
                      GoRoute(
                        path: 'drill',
                        name: AppRouteNames.learnPrepDrill,
                        builder: (context, state) => PrepDrillScreen(
                          prepId:
                              state.uri.queryParameters[AppRoutes.prepParam] ??
                              '',
                          mode:
                              DrillMode.values.asNameMap()[state
                                  .uri
                                  .queryParameters[AppRoutes.drillModeParam]] ??
                              DrillMode.recall,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'teaching',
                    name: AppRouteNames.learnTeaching,
                    builder: (context, state) => const TeachingScreen(),
                    routes: [
                      GoRoute(
                        path: 'profile',
                        name: AppRouteNames.learnTeachingProfile,
                        builder: (context, state) => const ProfileEditScreen(),
                      ),
                      GoRoute(
                        path: 'player',
                        name: AppRouteNames.learnTeachingPlayer,
                        builder: (context, state) => PlayerScreen(
                          handle:
                              state.uri.queryParameters[AppRoutes
                                  .handleParam] ??
                              '',
                        ),
                      ),
                      GoRoute(
                        path: 'link',
                        name: AppRouteNames.learnTeachingLink,
                        builder: (context, state) => TeacherLinkScreen(
                          linkId:
                              state.uri.queryParameters[AppRoutes
                                  .linkIdParam] ??
                              '',
                        ),
                      ),
                      GoRoute(
                        path: 'nearby',
                        name: AppRouteNames.learnTeachingNearby,
                        builder: (context, state) => const NearbyScreen(),
                      ),
                      GoRoute(
                        path: 'shared',
                        name: AppRouteNames.learnTeachingShared,
                        builder: (context, state) => SharedGamesScreen(
                          linkId:
                              state.uri.queryParameters[AppRoutes
                                  .linkIdParam] ??
                              '',
                        ),
                      ),
                      GoRoute(
                        path: 'thread',
                        name: AppRouteNames.learnTeachingThread,
                        parentNavigatorKey: rootNavigatorKey,
                        // Messages are off (kGameMessagesEnabled): an old
                        // notification or link lands on Learn.
                        redirect: (context, state) =>
                            kGameMessagesEnabled ? null : AppRoutes.learn,
                        builder: (context, state) => GameThreadScreen(
                          linkId:
                              state.uri.queryParameters[AppRoutes
                                  .linkIdParam] ??
                              '',
                          gameId:
                              state.uri.queryParameters[AppRoutes
                                  .studentGameParam] ??
                              '',
                          ply: int.tryParse(
                            state.uri.queryParameters[AppRoutes.plyParam] ?? '',
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'student',
                        name: AppRouteNames.learnTeachingStudent,
                        builder: (context, state) => StudentScreen(
                          linkId:
                              state.uri.queryParameters[AppRoutes
                                  .linkIdParam] ??
                              '',
                        ),
                        routes: [
                          GoRoute(
                            path: 'annotate',
                            name: AppRouteNames.learnTeachingAnnotate,
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => AnnotateGameScreen(
                              linkId:
                                  state.uri.queryParameters[AppRoutes
                                      .linkIdParam] ??
                                  '',
                              gameId:
                                  state.uri.queryParameters[AppRoutes
                                      .studentGameParam] ??
                                  '',
                            ),
                          ),
                          GoRoute(
                            path: 'prep',
                            name: AppRouteNames.learnTeachingStudentPrep,
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => TeacherPrepScreen(
                              linkId:
                                  state.uri.queryParameters[AppRoutes
                                      .linkIdParam] ??
                                  '',
                              prepId:
                                  state.uri.queryParameters[AppRoutes
                                      .studentPrepParam] ??
                                  '',
                            ),
                          ),
                          GoRoute(
                            path: 'game',
                            name: AppRouteNames.learnTeachingStudentGame,
                            parentNavigatorKey: rootNavigatorKey,
                            builder: (context, state) => ReviewScreen(
                              gameId:
                                  state.uri.queryParameters[AppRoutes
                                      .studentGameParam] ??
                                  '',
                              teacherLinkId:
                                  state.uri.queryParameters[AppRoutes
                                      .linkIdParam] ??
                                  '',
                              initialPly: int.tryParse(
                                state.uri.queryParameters[AppRoutes.plyParam] ??
                                    '',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'courses',
                    name: AppRouteNames.learnCourses,
                    builder: (context, state) => const CoursesScreen(),
                    routes: [
                      GoRoute(
                        path: 'course',
                        name: AppRouteNames.learnCourse,
                        builder: (context, state) => CourseScreen(
                          slug:
                              state.uri.queryParameters[AppRoutes
                                  .courseParam] ??
                              '',
                        ),
                      ),
                      GoRoute(
                        path: 'lesson',
                        name: AppRouteNames.learnLesson,
                        builder: (context, state) => LessonScreen(
                          slug:
                              state.uri.queryParameters[AppRoutes
                                  .courseParam] ??
                              '',
                          lessonKey:
                              state.uri.queryParameters[AppRoutes
                                  .lessonParam] ??
                              '',
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'tactics',
                    name: AppRouteNames.learnTactics,
                    builder: (context, state) => const TacticsScreen(),
                    routes: [
                      GoRoute(
                        path: 'rush',
                        name: AppRouteNames.learnTacticsRush,
                        builder: (context, state) => const RushScreen(),
                      ),
                      GoRoute(
                        path: 'streak',
                        name: AppRouteNames.learnTacticsStreak,
                        builder: (context, state) => const StreakScreen(),
                      ),
                      GoRoute(
                        path: 'blind',
                        name: AppRouteNames.learnTacticsBlind,
                        builder: (context, state) => const BlindScreen(),
                      ),
                      GoRoute(
                        path: 'voice',
                        name: AppRouteNames.learnTacticsVoice,
                        builder: (context, state) {
                          final query = state.uri.queryParameters;
                          return VoiceTacticsScreen(
                            query: VoiceTacticsQuery(
                              themes: [
                                for (final t
                                    in (query[AppRoutes.themesParam] ?? '')
                                        .split(','))
                                  if (t.isNotEmpty) t,
                              ],
                              minRating: int.tryParse(
                                query[AppRoutes.minRatingParam] ?? '',
                              ),
                              maxRating: int.tryParse(
                                query[AppRoutes.maxRatingParam] ?? '',
                              ),
                              adaptive: query[AppRoutes.adaptiveParam] == '1',
                            ),
                          );
                        },
                      ),
                      GoRoute(
                        path: 'solved',
                        name: AppRouteNames.learnTacticsSolved,
                        builder: (context, state) =>
                            const SolvedPuzzlesScreen(),
                      ),
                      GoRoute(
                        path: 'play',
                        name: AppRouteNames.learnTacticsPlay,
                        builder: (context, state) {
                          final query = state.uri.queryParameters;
                          return TacticsPuzzlesScreen(
                            themes: [
                              for (final t
                                  in (query[AppRoutes.themesParam] ?? '').split(
                                    ',',
                                  ))
                                if (t.isNotEmpty) t,
                            ],
                            minRating: int.tryParse(
                              query[AppRoutes.minRatingParam] ?? '',
                            ),
                            maxRating: int.tryParse(
                              query[AppRoutes.maxRatingParam] ?? '',
                            ),
                            adaptive: query[AppRoutes.adaptiveParam] == '1',
                            choice: query[AppRoutes.choiceParam] == '1',
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'endgames',
                    name: AppRouteNames.learnEndgames,
                    builder: (context, state) => const EndgamesScreen(),
                    routes: [
                      GoRoute(
                        path: 'trainer',
                        name: AppRouteNames.learnEndgameTrainer,
                        builder: (context, state) =>
                            const EndgameTrainerScreen(),
                        routes: [
                          GoRoute(
                            path: 'drill',
                            name: AppRouteNames.learnEndgameDrill,
                            builder: (context, state) => EndgameDrillScreen(
                              topic: _topicOf(state),
                              drill:
                                  state.uri.queryParameters[AppRoutes
                                      .drillParam] ??
                                  '',
                            ),
                          ),
                          GoRoute(
                            path: 'puzzles',
                            name: AppRouteNames.learnEndgamePuzzles,
                            builder: (context, state) =>
                                EndgamePuzzlesScreen(topic: _topicOf(state)),
                          ),
                          GoRoute(
                            path: 'topic',
                            name: AppRouteNames.learnEndgameTopic,
                            builder: (context, state) =>
                                EndgameTopicScreen(topic: _topicOf(state)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'openings',
                    name: AppRouteNames.learnOpenings,
                    builder: (context, state) => OpeningsScreen(
                      white: switch (state.uri.queryParameters[AppRoutes
                          .sideParam]) {
                        'white' => true,
                        'black' => false,
                        _ => null,
                      },
                      family: state.uri.queryParameters[AppRoutes.focusParam],
                    ),
                    routes: [
                      GoRoute(
                        path: 'opening',
                        name: AppRouteNames.learnOpening,
                        builder: (context, state) => OpeningScreen(
                          name:
                              state.uri.queryParameters[AppRoutes
                                  .openingParam] ??
                              '',
                          white: _whiteOf(state),
                        ),
                      ),
                      GoRoute(
                        path: 'trainer',
                        name: AppRouteNames.learnOpeningTrainer,
                        builder: (context, state) => OpeningTrainerScreen(
                          white:
                              state.uri.queryParameters[AppRoutes.sideParam] !=
                              'black',
                          family:
                              state.uri.queryParameters[AppRoutes.focusParam],
                        ),
                        routes: [
                          GoRoute(
                            path: 'line',
                            name: AppRouteNames.learnOpeningLine,
                            builder: (context, state) => LineStudyScreen(
                              white: _whiteOf(state),
                              line: _lineOf(state),
                            ),
                            routes: [
                              GoRoute(
                                path: 'games',
                                name: AppRouteNames.learnOpeningLineGames,
                                builder: (context, state) => LineRecordScreen(
                                  white: _whiteOf(state),
                                  line: _lineOf(state),
                                ),
                              ),
                            ],
                          ),
                          GoRoute(
                            path: 'review',
                            name: AppRouteNames.learnOpeningReview,
                            builder: (context, state) =>
                                OpeningReviewScreen(white: _whiteOf(state)),
                          ),
                          GoRoute(
                            path: 'puzzles',
                            name: AppRouteNames.learnOpeningPuzzles,
                            builder: (context, state) => OpeningPuzzlesScreen(
                              white: _whiteOf(state),
                              family:
                                  state.uri.queryParameters[AppRoutes
                                      .openingParam] ??
                                  '',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ---- Branch 4: Settings, opened by the Overview's gear (no tab ----
          // ---- item). Sub-routes alphabetical; the tab bar stays.      ----
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: AppRouteNames.settings,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'about',
                    name: AppRouteNames.settingsAbout,
                    builder: (context, state) => const AboutScreen(),
                  ),
                  GoRoute(
                    path: 'account',
                    name: AppRouteNames.settingsAccount,
                    builder: (context, state) => const AccountScreen(),
                  ),
                  GoRoute(
                    path: 'legal',
                    name: AppRouteNames.settingsLegal,
                    builder: (context, state) => const LegalScreen(),
                  ),
                ],
              ),
            ],
          ),

          // ---- Branch 5: Coach, the bar's fifth item for everyone      ----
          // ---- (see TabShell).                                         ----
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.coach,
                name: AppRouteNames.coach,
                builder: (context, state) => const CoachScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authChanged.dispose();
  });
  return router;
});

/// The analysis board's start from its link; null when the FEN is missing
/// or not a legal position.
AnalysisStart? _analysisStart(Uri uri) {
  final fen = uri.queryParameters[AppRoutes.fenParam];
  if (fen == null) return null;
  try {
    Chess.fromSetup(Setup.parseFen(fen));
  } on Object {
    return null;
  }
  final side = uri.queryParameters[AppRoutes.sideParam] == 'black'
      ? Side.black
      : Side.white;
  return (
    fen: fen,
    orientation: side,
    moves: uri.queryParameters[AppRoutes.movesParam] ?? '',
  );
}

/// The colour of a trainer route: white unless `side=black`.
bool _whiteOf(GoRouterState state) =>
    state.uri.queryParameters[AppRoutes.sideParam] != 'black';

/// The endgame topic of a trainer route; empty when missing.
String _topicOf(GoRouterState state) =>
    state.uri.queryParameters[AppRoutes.topicParam] ?? '';

/// The line of a trainer route; -1 when missing.
int _lineOf(GoRouterState state) =>
    int.tryParse(state.uri.queryParameters[AppRoutes.lineParam] ?? '') ?? -1;

/// The location of the screen on top. A route opened with `push` is the
/// last match, while the configuration's URI stays the location below it,
/// so "which screen is showing" is asked here and not of the URI.
String topLocationOf(GoRouter router) {
  final configuration = router.routerDelegate.currentConfiguration;
  return configuration.matches.isEmpty
      ? configuration.uri.path
      : configuration.last.matchedLocation;
}
