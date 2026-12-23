// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/contact_games_api.dart';
import 'package:bogner_chess/core/api/live_socket.dart';
import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/app_foreground.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/push/push_hooks.dart';
import 'package:bogner_chess/core/push/push_permission.dart';
import 'package:bogner_chess/core/push/push_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The clock the deadlines are counted from; tests fix it.
final playClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The user's open games and challenges, then those that ended in the last
/// days. Loads again on a Play push and when the app comes back to the
/// foreground; there is no polling. A game that is open on its screen
/// writes what it learns (a move over the subscription, a reload) into the
/// list, so that the list under it is not left behind.
final contactGamesProvider =
    AsyncNotifierProvider.autoDispose<ContactGamesNotifier, List<ContactGame>>(
      ContactGamesNotifier.new,
    );

class ContactGamesNotifier extends AsyncNotifier<List<ContactGame>> {
  @override
  Future<List<ContactGame>> build() {
    ref
      ..watch(authStateProvider)
      ..watch(playPushTickProvider);
    final foreground = AppForeground(onResume: ref.invalidateSelf);
    ref.onDispose(foreground.dispose);
    return ref.read(contactGamesApiProvider).myGames(includeEnded: true);
  }

  /// [game] as its own screen has it now replaces its row; the sections
  /// follow from the game. Never an older state over a newer one. A game
  /// the list does not have yet is left to the next load.
  void patch(ContactGame game) {
    final games = state.value;
    if (games == null) return;
    final index = games.indexWhere((g) => g.id == game.id);
    if (index < 0) return;
    final shown = games[index];
    if (shown == game || !supersedes(game, shown)) return;
    state = AsyncData([...games]..[index] = game);
  }
}

/// Whether [next] may replace [shown], the same game: never an older ply,
/// never an open game over one that already ended.
bool supersedes(ContactGame next, ContactGame shown) {
  if (next.ply < shown.ply) return false;
  return !(shown.isEnded && !next.isEnded);
}

/// The Play badge: games where it is the user's move plus incoming
/// challenges. Zero while loading or when it cannot be loaded.
final FutureProvider<ContactGameBadge>
contactGameBadgeProvider = FutureProvider.autoDispose<ContactGameBadge>((
  ref,
) async {
  ref
    ..watch(authStateProvider)
    ..watch(playPushTickProvider)
    // A challenge that arrives, or one of the user's that is answered, while
    // the app is open: without notifications nothing else would tell.
    ..listen(contactGameEventsProvider, (_, next) {
      if (next is AsyncData) ref.invalidateSelf();
    });
  final foreground = AppForeground(onResume: ref.invalidateSelf);
  ref.onDispose(foreground.dispose);
  try {
    return await ref.read(contactGamesApiProvider).badge();
  } on Object {
    return ContactGameBadge.zero;
  }
});

/// The number on the New game tab: the badge's games where it is the
/// user's move and new challenges; 0 while it loads or fails.
final playTabBadgeProvider = Provider.autoDispose<int>(
  (ref) => ref.watch(contactGameBadgeProvider).value?.total ?? 0,
);

/// What is open with [playerRef]: a running game (the first of them) and
/// the open challenge. Both can be there at once: the server takes one open
/// challenge per pair, next to any number of running games.
final openContactGamesWithProvider = Provider.autoDispose
    .family<({ContactGame? running, ContactGame? challenge}), String>((
      ref,
      playerRef,
    ) {
      final games =
          ref
              .watch(contactGamesProvider)
              .value
              ?.where((g) => g.opponent?.playerRef == playerRef)
              .toList() ??
          const <ContactGame>[];
      return (
        running: games.where((g) => g.isActive).firstOrNull,
        challenge: games.where((g) => g.isChallenge).firstOrNull,
      );
    });

/// One game, as the server last sent it. A move or an answer replaces it
/// with what the mutation returned. A game or challenge that is still open,
/// daily or live, also listens to its subscription while it is on screen:
/// every change arrives as the whole game, and after every (re)connect of
/// the socket the game is loaded again, since nothing missed in between is
/// sent. A push is not needed for the other side's move to show.
final contactGameProvider = AsyncNotifierProvider.autoDispose
    .family<ContactGameNotifier, ContactGame?, String>(ContactGameNotifier.new);

class ContactGameNotifier extends AsyncNotifier<ContactGame?> {
  ContactGameNotifier(this.id);

  final String id;

  ContactGamesApi get _api => ref.read(contactGamesApiProvider);

  @override
  Future<ContactGame?> build() async {
    ref
      ..watch(authStateProvider)
      // A Play push loads the game again without dropping the subscription.
      ..listen(playPushTickProvider, (_, _) => unawaited(reload()));
    final foreground = AppForeground(onResume: reload);
    ref.onDispose(foreground.dispose);
    ref.onDispose(() {
      unawaited(_updates?.cancel());
      unawaited(_reconnects?.cancel());
      _updates = null;
      _reconnects = null;
    });
    final game = await _api.game(id);
    if (ref.mounted && game != null && _wantsUpdates(game)) {
      // Subscribed after the read: a move made in between is only seen by
      // loading once more.
      _watchUpdates(game);
      unawaited(reload());
    }
    return game;
  }

  StreamSubscription<ContactGame?>? _updates;
  StreamSubscription<void>? _reconnects;

  static bool _wantsUpdates(ContactGame game) => !game.isEnded;

  /// Subscribes to [game]; a live one keeps the socket under a close watch.
  void _watchUpdates(ContactGame game) {
    _reconnects ??= _api.liveConnected.listen((_) => unawaited(reload()));
    if (_updates != null) return;
    _updates = _api
        .gameUpdates(id, urgent: game.isLive)
        .listen(
          _onUpdate,
          // Refused or ended by the server: subscribe again on the next
          // reload (a reconnect, a resume, a push).
          onError: (Object _) => _dropUpdates(),
          onDone: _dropUpdates,
        );
  }

  void _dropUpdates() {
    unawaited(_updates?.cancel());
    _updates = null;
  }

  /// Whether [next] may replace what is shown: never an older ply, never an
  /// open game over one that already ended.
  bool _isCurrent(ContactGame? next) {
    final shown = state.value;
    if (next == null || shown == null || next.id != shown.id) return true;
    return supersedes(next, shown);
  }

  void _onUpdate(ContactGame? game) {
    if (!ref.mounted || !_isCurrent(game)) return;
    state = AsyncData(game);
    _share(game);
  }

  /// Tells the Play list and the badge what this game looks like now: the
  /// list under the game's screen has no subscription of its own.
  void _share(ContactGame? game) {
    if (game == null) return;
    if (!ref.exists(contactGamesProvider)) return;
    final before = ref
        .read(contactGamesProvider)
        .value
        ?.where((g) => g.id == game.id)
        .firstOrNull;
    ref.read(contactGamesProvider.notifier).patch(game);
    // The badge counts the user's moves and the challenges: only a change
    // of those is worth asking the server again.
    if (before != null &&
        (before.isMyTurn != game.isMyTurn || before.status != game.status)) {
      ref.invalidate(contactGameBadgeProvider);
    }
  }

  /// Loads the game again and keeps what is shown when that fails or when
  /// the subscription already brought something later.
  Future<void> reload() async {
    final next = await AsyncValue.guard(() => _api.game(id));
    if (!ref.mounted) return;
    if (next.hasValue) {
      final game = next.value;
      if (_isCurrent(game)) {
        state = next;
        _share(game);
      }
      if (game != null && _wantsUpdates(game)) _watchUpdates(game);
    } else if (!state.hasValue) {
      state = next;
    }
  }

  /// What a mutation returned.
  void replace(ContactGame game) {
    // A subscription update may already have brought a later ply.
    if (!_isCurrent(game)) return;
    state = AsyncData(game);
    if (_wantsUpdates(game)) _watchUpdates(game);
  }
}

/// The live socket's state while a live game is on screen, for the
/// reconnect line.
final liveConnectionProvider = StreamProvider.autoDispose<LiveSocketState>((
  ref,
) async* {
  final api = ref.watch(contactGamesApiProvider);
  yield api.liveState;
  yield* api.liveStates;
});

/// The waits before the events are subscribed again after the server ended
/// the subscription; the last one repeats.
const List<Duration> kContactEventsBackoff = [
  Duration(seconds: 1),
  Duration(seconds: 2),
  Duration(seconds: 5),
  Duration(seconds: 10),
  Duration(seconds: 30),
];

/// The user's challenge events while the app runs (the socket itself closes
/// in the background). Signed out: none.
///
/// The socket keeps a subscription across its own reconnects, but when the
/// server ends this one (an `error` or a `complete` message) nothing would
/// bring it back, and live challenges would arrive by push only: it is
/// subscribed again after the next step of [kContactEventsBackoff], and the
/// list and the badge load again for what was missed.
final contactGameEventsProvider = StreamProvider.autoDispose<ContactGameEvent>((
  ref,
) {
  if (ref.watch(authStateProvider) is! SignedIn) return const Stream.empty();
  final api = ref.watch(contactGamesApiProvider);
  // Closed in onDispose.
  // ignore: close_sinks
  final events = StreamController<ContactGameEvent>();
  StreamSubscription<ContactGameEvent>? subscription;
  Timer? retry;
  var attempt = 0;
  var disposed = false;

  late final void Function() subscribe;
  void ended() {
    if (disposed) return;
    unawaited(subscription?.cancel());
    subscription = null;
    final wait =
        kContactEventsBackoff[attempt.clamp(
          0,
          kContactEventsBackoff.length - 1,
        )];
    attempt++;
    retry?.cancel();
    retry = Timer(wait, () {
      if (disposed) return;
      subscribe();
      ref
        ..invalidate(contactGamesProvider)
        ..invalidate(contactGameBadgeProvider);
    });
  }

  subscribe = () {
    subscription = api.events().listen(
      (event) {
        attempt = 0;
        events.add(event);
      },
      onError: (Object _) => ended(),
      onDone: ended,
      cancelOnError: true,
    );
  };
  subscribe();
  ref.onDispose(() {
    disposed = true;
    retry?.cancel();
    unawaited(subscription?.cancel());
    unawaited(events.close());
  });
  return events.stream;
});

/// The Play actions. Each one returns the game as the server sent it back
/// and makes the list and the badge load again. Kept alive: widgets read it
/// in callbacks, after their build.
final playControllerProvider = Provider<PlayController>(PlayController.new);

class PlayController {
  PlayController(this._ref);

  final Ref _ref;

  ContactGamesApi get _api => _ref.read(contactGamesApiProvider);

  /// A daily game ([daysPerMove]) or a live game ([timeControl]).
  Future<ContactGame> challenge(
    Player player, {
    int? daysPerMove,
    ContactTimeControl? timeControl,
    required ContactGameColor color,
  }) => _done(
    _api.challenge(
      playerRef: player.playerRef,
      daysPerMove: daysPerMove,
      timeControl: timeControl,
      color: color,
    ),
  );

  Future<ContactGame> respondChallenge(
    ContactGame game, {
    required bool accept,
  }) => _done(_api.respondChallenge(game.id, accept: accept));

  /// After a challenge was sent or a daily one accepted, "tell me when it
  /// is my move" is a wish the user has: the explainer, unless
  /// notifications are allowed or were declined (see
  /// [PushService.maybeAskForPermission]). The screens call it once their
  /// own sheet is closed. Never over a live game that has started: its
  /// clock runs.
  void askForPushAfter(ContactGame game) {
    if (game.isLive && !game.isChallenge) return;
    unawaited(
      _ref
          .read(pushServiceProvider)
          .maybeAskForPermission(reason: PushAskReason.play),
    );
  }

  Future<ContactGame> cancelChallenge(ContactGame game) =>
      _done(_api.cancelChallenge(game.id));

  /// How long a live move waits for its answer before it is sent again.
  static const Duration liveMoveTimeout = Duration(seconds: 4);

  /// How often a live move is sent before it is given up.
  static const int liveMoveAttempts = 4;

  /// The least time between two sends, when the failure came at once
  /// (offline).
  static const Duration liveMoveRetryPause = Duration(seconds: 1);

  /// Throws `IllegalContactMove`, `StaleContactMove` or an `ApiError`.
  ///
  /// A live move that gets no answer within [liveMoveTimeout] is sent again,
  /// up to [liveMoveAttempts] times, and the live socket is opened anew: the
  /// clock runs on the server meanwhile, and the server takes the same move
  /// on the same ply only once. [onUnconfirmed] is called before each resend.
  Future<ContactGame> move(
    ContactGame game,
    String uci, {
    void Function()? onUnconfirmed,
  }) => _done(
    game.isLive
        ? _liveMove(game, uci, onUnconfirmed)
        : _api.move(game.id, uci: uci, ply: game.ply),
  );

  Future<ContactGame> _liveMove(
    ContactGame game,
    String uci,
    void Function()? onUnconfirmed,
  ) async {
    for (var attempt = 1; ; attempt++) {
      try {
        // Not the request's own time limit: the HTTP client reports an
        // answer that comes after it as an unhandled error. This one just
        // stops waiting; a late answer is dropped.
        return await _api
            .move(game.id, uci: uci, ply: game.ply)
            .timeout(liveMoveTimeout);
      } on Object catch (error) {
        final timedOut = error is TimeoutException;
        if (!timedOut && error is! ApiNetworkError) {
          // After a resend "the game has moved on" may be the answer to the
          // move that did get through, whose own answer was lost.
          final made = attempt > 1 ? await _madeMove(game, uci) : null;
          if (made != null) return made;
          rethrow;
        }
        if (attempt >= liveMoveAttempts) rethrow;
        onUnconfirmed?.call();
        _api.reconnectLive();
        // A time-out has waited already; "offline" comes back at once.
        if (!timedOut) {
          await Future<void>.delayed(liveMoveRetryPause);
        }
      }
    }
  }

  /// The game when [uci] is its move on [game]'s ply, else null.
  Future<ContactGame?> _madeMove(ContactGame game, String uci) async {
    try {
      final now = await _api.game(game.id);
      final made =
          now != null &&
          now.movesUci.length > game.ply &&
          now.movesUci[game.ply] == uci;
      return made ? now : null;
    } on Object {
      return null;
    }
  }

  Future<ContactGame> offerDraw(ContactGame game) =>
      _done(_api.offerDraw(game.id));

  Future<ContactGame> respondDrawOffer(
    ContactGame game, {
    required bool accept,
  }) => _done(_api.respondDrawOffer(game.id, accept: accept));

  Future<ContactGame> resign(ContactGame game) => _done(_api.resign(game.id));

  Future<ContactGame> abort(ContactGame game) => _done(_api.abort(game.id));

  Future<ContactGame> _done(Future<ContactGame> call) async {
    try {
      final game = await call;
      _publish(game);
      return game;
    } finally {
      _ref
        ..invalidate(contactGamesProvider)
        ..invalidate(contactGameBadgeProvider);
    }
  }

  void _publish(ContactGame game) {
    if (_ref.exists(contactGameProvider(game.id))) {
      _ref.read(contactGameProvider(game.id).notifier).replace(game);
    }
  }
}

/// The Play list in its sections, each in the server's order.
@immutable
class PlaySections {
  const PlaySections({
    required this.yourMove,
    required this.theirMove,
    required this.incoming,
    required this.outgoing,
    required this.ended,
  });

  factory PlaySections.of(List<ContactGame> games) {
    final yourMove = <ContactGame>[];
    final theirMove = <ContactGame>[];
    final incoming = <ContactGame>[];
    final outgoing = <ContactGame>[];
    final ended = <ContactGame>[];
    for (final game in games) {
      if (game.isActive) {
        (game.isMyTurn ? yourMove : theirMove).add(game);
      } else if (game.isChallenge) {
        (game.challengedByMe ? outgoing : incoming).add(game);
      } else {
        ended.add(game);
      }
    }
    return PlaySections(
      yourMove: yourMove,
      theirMove: theirMove,
      incoming: incoming,
      outgoing: outgoing,
      ended: ended,
    );
  }

  final List<ContactGame> yourMove;
  final List<ContactGame> theirMove;
  final List<ContactGame> incoming;
  final List<ContactGame> outgoing;
  final List<ContactGame> ended;

  bool get isEmpty =>
      yourMove.isEmpty &&
      theirMove.isEmpty &&
      incoming.isEmpty &&
      outgoing.isEmpty &&
      ended.isEmpty;
}
