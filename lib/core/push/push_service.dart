// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/analytics/analytics.dart';
import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/devices_api.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/app_info.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/auth/sign_out_hooks.dart';
import 'package:bogner_chess/core/device/device_id.dart';
import 'package:bogner_chess/core/l10n/app_language.dart';
import 'package:bogner_chess/core/links/incoming_link_service.dart';
import 'package:bogner_chess/core/links/link_target.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/push/push_hooks.dart';
import 'package:bogner_chess/core/push/push_message.dart';
import 'package:bogner_chess/core/push/push_permission.dart';
import 'package:bogner_chess/core/push/push_platform.dart';
import 'package:bogner_chess/core/push/ui/push_explainer_sheet.dart';
import 'package:bogner_chess/core/storage/storage_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final pushServiceProvider = Provider<PushService>((ref) {
  final service = PushService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// The clock of [PushService]; tests move it.
final pushClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Shows the explainer for [reason] and returns whether the user wants
/// notifications. Tests override it to answer without a sheet.
typedef PushExplainer = Future<bool> Function(
  BuildContext context,
  PushAskReason reason,
);

final pushExplainerProvider = Provider<PushExplainer>(
  (ref) => showPushExplainerSheet,
);

/// What iOS says right now; for the hints that offer "Turn on"
/// ([PushService.turnOn]). Read again when the app resumes, which is when a
/// change in the Settings app shows.
final pushPermissionStatusProvider =
    FutureProvider.autoDispose<PushPermissionStatus>((ref) {
      final foreground = AppForeground(onResume: ref.invalidateSelf);
      ref.onDispose(foreground.dispose);
      return ref.watch(pushPlatformProvider).permissionStatus();
    });

/// A registration is sent again after this long even when nothing changed,
/// so that the server's "last seen" stays meaningful.
const Duration kPushRegistrationMaxAge = Duration(days: 7);

/// Push notifications, the Dart half.
///
/// **Permission.** [maybeAskForPermission] is called by the feature that
/// just sent the first analysis request. It shows the explainer sheet and
/// only then the system prompt, which iOS shows once per installation. After
/// a "no" to iOS it never asks again (the settings screen offers the way
/// into the Settings app); after "Not now" in the explainer it asks once
/// more, two weeks later at the earliest. The native side registers with
/// APNs only after the user allowed notifications.
///
/// **Token.** The device is registered with the server at app start, after a
/// sign-in and when APNs reports a token, unless the same registration
/// (account, token, environment, app version, language) was sent within
/// [kPushRegistrationMaxAge]. A language picked in the settings registers
/// again right away. Before an explicit sign-out the device is
/// unregistered, while the access token still works
/// (`beforeSignOutHooksProvider`). A session that merely expired cannot
/// unregister; the next sign-in on this installation re-registers the device
/// for whoever signs in.
///
/// **Notifications.** "Analysis ready" in the foreground refreshes the job
/// tracker ([analysisReadyListenerProvider]); iOS shows the banner unless
/// that game's review is on screen. A tap opens the review through
/// `IncomingLinkService.openLocation` (so the payload cannot open anything a
/// link could not), refreshes, and records `analysis_ready_opened`. Signed
/// out, the router keeps the location until after sign-in. The contact and
/// Play notifications open a stack above the Overview; signed out, that
/// waits for the sign-in as well. A notification of
/// an unknown type just opens the app.
///
/// `main.dart` calls [start] once. Nothing here throws into a caller.
class PushService {
  PushService(this._ref);

  final Ref _ref;
  StreamSubscription<PushEvent>? _subscription;
  ProviderSubscription<AuthState>? _authSubscription;
  ProviderSubscription<AppLanguage>? _languageSubscription;
  void Function()? _removeSignOutHook;
  GoRouterListenable? _routerListenable;
  AppForeground? _foreground;
  Timer? _tokenWait;

  String? _token;
  ApnsEnvironment? _environment;
  String? _visibleGame;
  bool _asking = false;
  bool _registrationRequested = false;

  /// What a tapped notification wanted to open while nobody was signed in.
  void Function()? _afterSignIn;

  /// Registrations and the unregistration happen one after the other.
  Future<void> _tail = Future<void>.value();

  static const _log = Log('push');
  static const _registrationKey = 'push.registration';

  /// How long the first registration of a start waits for the APNs token, so
  /// that one call carries it instead of two calls a moment apart.
  /// Tests shorten it.
  @visibleForTesting
  static Duration tokenWait = const Duration(seconds: 8);

  DateTime _now() => _ref.read(pushClockProvider)();

  /// Completes when every registration call requested so far is done.
  @visibleForTesting
  Future<void> get idle => _tail;

  void start() {
    if (_subscription != null) return;
    _subscription = _ref
        .read(pushPlatformProvider)
        .events
        .listen(
          _onEvent,
          onError: (Object error, StackTrace stack) {
            _log.warning('push events failed: ${error.runtimeType}');
          },
        );
    _authSubscription = _ref.listen(authStateProvider, (previous, next) {
      if (previous is SignedOut && next is SignedIn) {
        syncRegistration();
      }
    });
    // The server writes the notification in the registered language. Before
    // the first registration of this start there is nothing to redo: that
    // one reads the language when it runs.
    _languageSubscription = _ref.listen(appLanguageProvider, (previous, next) {
      if (previous != next && _registrationRequested) syncRegistration();
    });
    _removeSignOutHook = _ref
        .read(beforeSignOutHooksProvider)
        .add(unregisterBeforeSignOut);
    _watchVisibleGame();
    // Notifications turned on in the Settings app: register with APNs now,
    // not at the next start.
    _foreground = AppForeground(
      onResume: () {
        if (_token == null) unawaited(_registerOnResume());
      },
    );
    unawaited(_registerAtStart());
  }

  Future<void> _registerOnResume() async {
    try {
      await _ref.read(pushPlatformProvider).registerIfAuthorized();
    } on Object catch (error) {
      _log.warning('could not check the permission (${error.runtimeType})');
    }
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _authSubscription?.close();
    _authSubscription = null;
    _languageSubscription?.close();
    _languageSubscription = null;
    _removeSignOutHook?.call();
    _removeSignOutHook = null;
    _routerListenable?.dispose();
    _routerListenable = null;
    _foreground?.dispose();
    _foreground = null;
    _tokenWait?.cancel();
    _tokenWait = null;
  }

  // ---- Permission ---------------------------------------------------------

  /// Asks for the notification permission if this is a good moment and the
  /// user has not been asked before (see the class comment). [context] is
  /// where the explainer sheet opens; without one the root navigator is used.
  Future<PushAskOutcome> maybeAskForPermission({
    PushAskReason reason = PushAskReason.afterFirstSubmit,
    BuildContext? context,
  }) async {
    if (_asking || _ref.read(authStateProvider) is! SignedIn) {
      return PushAskOutcome.notAsked;
    }
    _asking = true;
    try {
      final platform = _ref.read(pushPlatformProvider);
      final store = PushAskStore(_ref.read(appDatabaseProvider).kvDao);
      final decision = decidePushAsk(
        status: await platform.permissionStatus(),
        record: await store.read(reason),
        now: _now(),
      );
      if (decision != PushAskDecision.ask) {
        _log.info('not asking for push: ${decision.name}');
        return PushAskOutcome.notAsked;
      }
      final sheetContext = context ?? rootNavigatorKey.currentContext;
      if (sheetContext == null || !sheetContext.mounted) {
        return PushAskOutcome.notAsked;
      }
      final wanted = await _ref.read(pushExplainerProvider)(
        sheetContext,
        reason,
      );
      if (!wanted) {
        await store.recordNotNow(reason, _now());
        _trackPermission('not_now', reason);
        return PushAskOutcome.notNow;
      }
      final granted = await platform.requestPermission();
      await store.recordSystemAnswer(granted: granted);
      _trackPermission(granted ? 'granted' : 'denied', reason);
      _ref.invalidate(pushPermissionStatusProvider);
      // Granted: the native side registers with APNs, the token arrives as
      // an event and is sent to the server from there.
      return granted ? PushAskOutcome.granted : PushAskOutcome.denied;
    } on Object catch (error) {
      _log.warning('asking for push failed (${error.runtimeType})');
      return PushAskOutcome.notAsked;
    } finally {
      _asking = false;
    }
  }

  /// The user's own tap on "Turn on" (settings, Play): the system prompt
  /// right away while iOS has not asked yet, otherwise the Settings app,
  /// where a "no" to iOS can be undone.
  Future<void> turnOn() async {
    try {
      final platform = _ref.read(pushPlatformProvider);
      if (await platform.permissionStatus() !=
          PushPermissionStatus.notDetermined) {
        await platform.openSettings();
        return;
      }
      final granted = await platform.requestPermission();
      await PushAskStore(_ref.read(appDatabaseProvider).kvDao)
          .recordSystemAnswer(granted: granted);
      _trackPermission(granted ? 'granted' : 'denied', PushAskReason.settings);
    } on Object catch (error) {
      _log.warning('turning push on failed (${error.runtimeType})');
    } finally {
      _ref.invalidate(pushPermissionStatusProvider);
    }
  }

  /// For the settings screen, when iOS says "denied".
  Future<void> openSystemSettings() async {
    try {
      await _ref.read(pushPlatformProvider).openSettings();
    } on Object catch (error) {
      _log.warning('could not open the settings (${error.runtimeType})');
    }
  }

  void _trackPermission(String result, PushAskReason reason) {
    _ref.read(analyticsProvider).track(AnalyticsEvents.pushPermissionResult, {
      'result': result,
      'reason': reason.wireName,
    });
  }

  // ---- Token and registration --------------------------------------------

  Future<void> _registerAtStart() async {
    var status = PushPermissionStatus.denied;
    try {
      status = await _ref.read(pushPlatformProvider).registerIfAuthorized();
    } on Object catch (error) {
      _log.warning('could not check the permission (${error.runtimeType})');
    }
    if (_subscription == null) return;
    if (status != PushPermissionStatus.authorized) {
      syncRegistration();
    } else if (_token == null) {
      // The token event triggers the registration; this is the net below it
      // (no network, a simulator without APNs).
      _tokenWait = Timer(tokenWait, syncRegistration);
    }
    // Otherwise the token was quicker than this method and has registered.
  }

  /// Registers this installation for the signed-in account unless the same
  /// registration was sent recently. Never throws; completes with [idle].
  void syncRegistration() {
    _registrationRequested = true;
    _tokenWait?.cancel();
    _tokenWait = null;
    _tail = _tail.then((_) => _register());
  }

  Future<void> _register() async {
    try {
      final auth = _ref.read(authStateProvider);
      if (auth is! SignedIn) return;
      final platform = _ref.read(pushPlatformProvider);
      final environment = _environment ?? await platform.environment();
      final deviceId = await _ref.read(deviceIdProvider.future);
      final appVersion = await _appVersion();
      final locale = _ref.read(apiLanguageTagProvider)();
      final token = _token;

      final kv = _ref.read(appDatabaseProvider).kvDao;
      final fingerprint = [
        token ?? '-',
        environment.name,
        appVersion ?? '-',
        locale,
      ].join('|');
      final now = _now().toUtc();
      final last = await kv.get(_registrationKey, ownerSub: auth.sub);
      if (last != null) {
        final separator = last.indexOf(' ');
        final sentAt = DateTime.tryParse(
          separator < 0 ? '' : last.substring(0, separator),
        );
        if (sentAt != null &&
            last.substring(separator + 1) == fingerprint &&
            now.difference(sentAt) < kPushRegistrationMaxAge) {
          return;
        }
      }
      await _ref
          .read(devicesApiProvider)
          .register(
            deviceId: deviceId,
            environment: environment,
            apnsToken: token,
            appVersion: appVersion,
            locale: locale,
          );
      // Owner-scoped: a sign-out wipes it, so the next sign-in registers.
      if (_ref.read(authStateProvider) == auth) {
        await kv.set(
          _registrationKey,
          '${now.toIso8601String()} $fingerprint',
          ownerSub: auth.sub,
        );
      }
      _log.info('device registered (token: ${token != null})');
    } on ApiError catch (error) {
      // The next start, sign-in or token tries again.
      _log.warning('device registration failed: $error');
    } on Object catch (error) {
      _log.warning('device registration failed (${error.runtimeType})');
    }
  }

  /// The before-sign-out hook: the server stops sending to this installation
  /// before the tokens are gone. Waits for a registration in flight, so that
  /// it cannot overtake the unregistration.
  Future<void> unregisterBeforeSignOut(String sub) {
    final done = _tail.then((_) async {
      try {
        final deviceId = await _ref.read(deviceIdProvider.future);
        await _ref.read(devicesApiProvider).unregister(deviceId);
        _log.info('device unregistered');
      } on ApiError catch (error) {
        // Offline sign-out: the device stays registered until somebody signs
        // in here again or the server sees APNs refuse the token.
        _log.warning('device unregistration failed: $error');
      } finally {
        await _ref
            .read(appDatabaseProvider)
            .kvDao
            .remove(_registrationKey, ownerSub: sub);
      }
    });
    _tail = done.then((_) {}, onError: (Object _) {});
    return done;
  }

  Future<String?> _appVersion() async {
    try {
      final info = await _ref.read(appInfoProvider.future);
      return '${info.version}+${info.buildNumber}';
    } on Object {
      return null;
    }
  }

  // ---- Notifications -------------------------------------------------------

  void _onEvent(PushEvent event) {
    try {
      switch (event) {
        case PushTokenEvent(:final token, :final environment):
          _token = token;
          _environment = environment;
          syncRegistration();
        case PushTokenErrorEvent(:final code):
          _log.warning('no APNs token: $code');
          syncRegistration();
        case PushReceivedEvent(:final message):
          _log.info('push received in the foreground: $message');
          switch (message) {
            case AnalysisReadyMessage():
              _refresh(message);
            case TeacherRequestMessage() ||
                TeacherAcceptedMessage() ||
                ContactRequestMessage() ||
                ContactAcceptedMessage() ||
                GameAnnotatedMessage() ||
                PrepSharedMessage() ||
                GameThreadMessage():
              _ref.read(teachingPushTickProvider.notifier).bump();
            case ContactGameMessage():
              _ref.read(playPushTickProvider.notifier).bump();
            case _:
              break;
          }
        case PushOpenedEvent(:final message, :final coldStart):
          _log.info('push opened: $message');
          switch (message) {
            case AnalysisReadyMessage():
              _open(message, coldStart: coldStart);
            case TrainingPlanReadyMessage():
              _ref
                  .read(incomingLinkServiceProvider)
                  .openLocation(AppRoutes.learnCoach);
            case PrepReadyMessage():
              _ref
                  .read(incomingLinkServiceProvider)
                  .openLocation(AppRoutes.learnPrep);
            case PrepSharedMessage(:final prepId):
              _ref.read(teachingPushTickProvider.notifier).bump();
              // Straight to the prep, through the link table in its path
              // form.
              _ref
                  .read(incomingLinkServiceProvider)
                  .openLocation(
                    prepId == null
                        ? AppRoutes.learnPrep
                        : '${AppRoutes.learnPrepView}/$prepId',
                  );
            case TeacherRequestMessage() || TeacherAcceptedMessage():
              _ref.read(teachingPushTickProvider.notifier).bump();
              _ref
                  .read(incomingLinkServiceProvider)
                  .openLocation(AppRoutes.learnTeaching);
            case ContactRequestMessage() || ContactAcceptedMessage():
              _ref.read(teachingPushTickProvider.notifier).bump();
              // The contacts open above the tabs: from the Overview, so
              // back leads somewhere. Fixed locations, nothing from the
              // payload, so no link-table check (which refuses the bare
              // Overview path).
              _openAboveOverview([AppRoutes.contacts]);
            case GameSharedMessage(:final linkId, :final gameId):
              // Through the link table, in its path form.
              _ref
                  .read(incomingLinkServiceProvider)
                  .openLocation('/learn/teaching/student/$linkId/game/$gameId');
            case GameAnnotatedMessage(:final gameId):
              _ref.read(teachingPushTickProvider.notifier).bump();
              // Straight to the comments, through the link table.
              _ref
                  .read(incomingLinkServiceProvider)
                  .openLocation(AppRoutes.gameComments(gameId));
            case GameThreadMessage(:final linkId, :final gameId):
              _ref.read(teachingPushTickProvider.notifier).bump();
              _ref
                  .read(incomingLinkServiceProvider)
                  .openLocation('/learn/teaching/thread/$linkId/game/$gameId');
            case ContactGameMessage(:final gameId):
              _ref.read(playPushTickProvider.notifier).bump();
              // Above the tabs, from the Overview through the Play list, so
              // back leads to the list and then home. The game's location is
              // checked by the link table like any other.
              final game = AppRoutes.playGame(gameId);
              if (classifyLink(game) is AppLocationTarget) {
                _openAboveOverview([AppRoutes.play, game]);
              }
            case UnknownPushMessage():
              break;
          }
      }
    } on Object catch (error) {
      // Input from outside must not be able to take the app down.
      _log.warning('could not handle a push event (${error.runtimeType})');
    }
  }

  /// Opens [locations] one above the other, above the Overview. Signed out,
  /// that waits until somebody has signed in and the router has left the
  /// sign-in screen: the router's own "continue where the link pointed" only
  /// knows one location, not a stack with a way back.
  void _openAboveOverview(List<String> locations) {
    void open() {
      final router = _ref.read(routerProvider)..go(AppRoutes.insights);
      for (final location in locations) {
        unawaited(router.push(location));
      }
    }

    if (_ref.read(authStateProvider) is SignedIn) {
      _afterSignIn = null;
      open();
    } else {
      _afterSignIn = open;
    }
  }

  void _onRouterChanged(Uri top) {
    _updateVisibleGame(top);
    final open = _afterSignIn;
    if (open == null ||
        top.path == AppRoutes.signIn ||
        _ref.read(authStateProvider) is! SignedIn) {
      return;
    }
    _afterSignIn = null;
    // Not from inside the router's own notification.
    scheduleMicrotask(() {
      if (_subscription != null) open();
    });
  }

  void _open(AnalysisReadyMessage message, {required bool coldStart}) {
    final opened = _ref
        .read(incomingLinkServiceProvider)
        .openLocation(AppRoutes.gameReview(message.gameId));
    _refresh(message);
    if (opened) {
      _ref.read(analyticsProvider).track(AnalyticsEvents.analysisReadyOpened, {
        'source': 'push',
        'cold_start': coldStart,
      });
    }
  }

  void _refresh(AnalysisReadyMessage message) {
    try {
      _ref
          .read(analysisReadyListenerProvider)
          .refreshNow(gameId: message.gameId, jobId: message.jobId);
    } on Object catch (error) {
      _log.warning('the analysis-ready listener failed (${error.runtimeType})');
    }
  }

  // ---- Which review is on screen -----------------------------------------

  void _watchVisibleGame() {
    final router = _ref.read(routerProvider);
    final listenable = GoRouterListenable(router, _onRouterChanged);
    _routerListenable = listenable;
    _updateVisibleGame(listenable.currentUri);
  }

  void _updateVisibleGame(Uri uri) {
    final segments = uri.pathSegments;
    final gameId =
        segments.length == 3 &&
            segments[0] == 'games' &&
            segments[2] == 'review'
        ? segments[1]
        : null;
    if (gameId == _visibleGame) return;
    _visibleGame = gameId;
    unawaited(
      _ref.read(pushPlatformProvider).setVisibleGame(gameId).catchError((
        Object error,
      ) {
        _log.warning('could not set the visible game (${error.runtimeType})');
      }),
    );
  }
}

/// Reports the router's location whenever it changes.
class GoRouterListenable {
  GoRouterListenable(this._router, this._onChanged) {
    _router.routerDelegate.addListener(_changed);
  }

  final GoRouter _router;
  final void Function(Uri uri) _onChanged;

  /// The location of the screen on top, pushed routes included.
  Uri get currentUri => Uri.parse(topLocationOf(_router));

  void _changed() => _onChanged(currentUri);

  void dispose() => _router.routerDelegate.removeListener(_changed);
}
