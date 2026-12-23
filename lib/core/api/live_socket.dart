// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:gql/ast.dart';
import 'package:gql/language.dart' show printNode;

const _log = Log('api.live');

/// The sub-protocol of the server's subscriptions.
const String kGraphqlTransportWs = 'graphql-transport-ws';

/// Where the socket stands.
enum LiveSocketState {
  /// Nothing subscribed, or the app is in the background: no socket.
  idle,

  /// Opening the socket or waiting for `connection_ack`.
  connecting,

  /// Acknowledged; subscriptions are live.
  connected,

  /// The socket dropped; the next attempt is scheduled.
  waiting,
}

/// The subscriptions of the app, over one WebSocket. The features see this
/// through the repositories (`ContactGamesApi`), never directly.
abstract interface class LiveSubscriptions {
  LiveSocketState get state;

  /// Every change of [state].
  Stream<LiveSocketState> get states;

  /// After every `connection_ack`, the first one included, once the open
  /// subscriptions have been sent again. The server sends nothing on
  /// subscribe and nothing that was missed while the socket was down: load
  /// what is shown again on each event.
  Stream<void> get connected;

  /// The `data` of every `next` message of the operation. Stays subscribed
  /// across reconnects; a GraphQL error from the server ends the stream with
  /// an [ApiGraphQLError]. Cancelling the subscription completes the
  /// operation; with the last one gone the socket closes. While an [urgent]
  /// one is open (a live game on screen) a lost connection is noticed within
  /// seconds rather than within half a minute.
  Stream<Map<String, dynamic>> subscribe({
    required DocumentNode document,
    required String operationName,
    Map<String, dynamic> variables = const {},
    bool urgent = false,
  });

  /// Closes the socket and opens it again at once: something else (a request
  /// that got no answer) says the connection is gone.
  void reconnectNow();

  /// The app came to the foreground (true) or left it (false). In the
  /// background the socket is closed and not reopened.
  void setForeground({required bool foreground});
}

/// A text WebSocket as the client needs it.
abstract interface class LiveTransport {
  /// The server's text frames; done when the socket is closed.
  Stream<String> get messages;

  void send(String text);

  Future<void> close();
}

/// Opens a [LiveTransport] with the sub-protocol [protocol].
typedef LiveTransportConnect = Future<LiveTransport> Function(
  Uri url,
  String protocol,
);

/// `dart:io`'s WebSocket.
Future<LiveTransport> ioLiveTransport(Uri url, String protocol) async {
  // Closed by _IoTransport.close.
  // ignore: close_sinks
  final socket = await WebSocket.connect(
    url.toString(),
    protocols: [protocol],
  ).timeout(const Duration(seconds: 10));
  return _IoTransport(socket);
}

class _IoTransport implements LiveTransport {
  _IoTransport(this._socket);

  final WebSocket _socket;

  @override
  Stream<String> get messages => _socket.where((m) => m is String).cast();

  @override
  void send(String text) => _socket.add(text);

  @override
  Future<void> close() => _socket.close(WebSocketStatus.normalClosure);
}

/// The WebSocket URL for the HTTP GraphQL endpoint: https → wss, http → ws.
Uri liveUrlOf(Uri httpUrl) =>
    httpUrl.replace(scheme: httpUrl.scheme == 'https' ? 'wss' : 'ws');

/// A `graphql-transport-ws` client.
///
/// The socket is open only while something is subscribed and the app is in
/// the foreground. `connection_init` carries the headers the HTTP link sends
/// (`Authorization` and `X-Tenant-Slug`); the server checks the token there
/// only and never closes the socket when it expires, so the client checks
/// for a new token every [tokenCheck] and reconnects with it. A ping every
/// [keepAlive] keeps proxies from closing an idle socket (nginx: 300 s); a
/// missing pong or a lost socket reconnects after the next step of
/// [backoff], with a fresh token, and [connected] fires again so that the
/// screens reload. While an urgent subscription is open the ping goes out
/// every [urgentKeepAlive] and its pong is due within [urgentPongTimeout]:
/// a dead socket under a live game must not go unnoticed while a clock runs.
///
/// Its own small client rather than `graphql`'s `WebSocketLink`: that one
/// waits for the ack without a time-out, never notices a missing pong and
/// logs with print, and a fake socket for its tests would need
/// `web_socket_channel` as a direct dependency.
class LiveSocket implements LiveSubscriptions {
  LiveSocket({
    required this.url,
    required this.token,
    required this.tenantSlug,
    LiveTransportConnect? connect,
    this.keepAlive = const Duration(seconds: 25),
    this.pongTimeout = const Duration(seconds: 10),
    this.urgentKeepAlive = const Duration(seconds: 5),
    this.urgentPongTimeout = const Duration(seconds: 4),
    this.ackTimeout = const Duration(seconds: 10),
    this.tokenCheck = const Duration(seconds: 30),
    this.linger = const Duration(seconds: 5),
    this.backoff = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 5),
      Duration(seconds: 10),
      Duration(seconds: 20),
      Duration(seconds: 30),
    ],
  }) : _connect = connect ?? ioLiveTransport;

  final Uri url;

  /// The access token for `connection_init`; null when nobody is signed in.
  /// May throw (offline refresh): that counts as a failed attempt.
  final Future<String?> Function() token;
  final String tenantSlug;
  final LiveTransportConnect _connect;
  final Duration keepAlive;
  final Duration pongTimeout;
  final Duration urgentKeepAlive;
  final Duration urgentPongTimeout;
  final Duration ackTimeout;
  final Duration tokenCheck;

  /// How long the socket stays open after the last subscription ended, so
  /// that going from one screen to the next does not reconnect.
  final Duration linger;

  /// The waits before the 1st, 2nd, … attempt after a loss; the last one
  /// repeats.
  final List<Duration> backoff;

  final Map<String, _Subscription> _subscriptions = {};
  final StreamController<LiveSocketState> _states = StreamController.broadcast(
    sync: true,
  );
  final StreamController<void> _connected = StreamController.broadcast();

  LiveSocketState _state = LiveSocketState.idle;
  bool _foreground = true;
  bool _disposed = false;
  int _nextId = 1;
  int _attempt = 0;

  /// Counts connection attempts, so that a late answer of an old one is
  /// ignored.
  int _generation = 0;
  LiveTransport? _transport;
  StreamSubscription<String>? _incoming;
  String? _token;
  Timer? _retry;
  Timer? _ack;
  Timer? _ping;
  Timer? _pong;
  Timer? _tokenTimer;
  Timer? _lingerTimer;

  @override
  LiveSocketState get state => _state;

  @override
  Stream<LiveSocketState> get states => _states.stream;

  @override
  Stream<void> get connected => _connected.stream;

  @override
  Stream<Map<String, dynamic>> subscribe({
    required DocumentNode document,
    required String operationName,
    Map<String, dynamic> variables = const {},
    bool urgent = false,
  }) {
    final id = '${_nextId++}';
    late final _Subscription subscription;
    // Closed on complete, on error and in dispose.
    // ignore: close_sinks
    final controller = StreamController<Map<String, dynamic>>(
      onListen: () {
        _subscriptions[id] = subscription;
        _lingerTimer?.cancel();
        if (_state == LiveSocketState.connected) {
          _sendSubscribe(id, subscription);
          if (urgent) _schedulePing(_generation);
        } else {
          _ensureOpen();
        }
      },
      onCancel: () {
        if (_subscriptions.remove(id) != null &&
            _state == LiveSocketState.connected) {
          _send({'id': id, 'type': 'complete'});
          if (urgent) _schedulePing(_generation);
        }
        _closeWhenUnused();
      },
    );
    subscription = _Subscription(controller, {
      'query': printNode(document),
      'operationName': operationName,
      'variables': variables,
    }, urgent: urgent);
    return controller.stream;
  }

  @override
  void setForeground({required bool foreground}) {
    if (foreground == _foreground) return;
    _foreground = foreground;
    if (foreground) {
      _attempt = 0;
      _ensureOpen();
    } else {
      _drop(reconnect: false);
    }
  }

  /// Closes the socket and opens it again at once, with a fresh token.
  @override
  void reconnectNow() {
    _drop(reconnect: false);
    _attempt = 0;
    _ensureOpen();
  }

  Future<void> dispose() async {
    _disposed = true;
    _drop(reconnect: false);
    _lingerTimer?.cancel();
    for (final subscription in [..._subscriptions.values]) {
      await subscription.controller.close();
    }
    _subscriptions.clear();
    await _states.close();
    await _connected.close();
  }

  void _setState(LiveSocketState next) {
    if (next == _state || _disposed) return;
    _state = next;
    _states.add(next);
  }

  bool get _wanted => !_disposed && _foreground && _subscriptions.isNotEmpty;

  void _ensureOpen() {
    if (!_wanted) return;
    if (_state == LiveSocketState.connecting ||
        _state == LiveSocketState.connected) {
      return;
    }
    if (_state == LiveSocketState.waiting && _retry != null) {
      // A retry is scheduled; a new subscription need not wait for it.
      _retry!.cancel();
      _retry = null;
    }
    unawaited(_open());
  }

  Future<void> _open() async {
    final generation = ++_generation;
    _setState(LiveSocketState.connecting);
    try {
      final token = await this.token();
      if (generation != _generation || !_wanted) {
        // Not left at "connecting": that state makes _ensureOpen skip the
        // next subscription.
        if (generation == _generation) _setState(LiveSocketState.idle);
        return;
      }
      if (token == null) {
        // Signed out: nothing to connect with until somebody signs in.
        _setState(LiveSocketState.idle);
        return;
      }
      final transport = await _connect(url, kGraphqlTransportWs);
      if (generation != _generation || !_wanted) {
        unawaited(transport.close());
        if (generation == _generation) _setState(LiveSocketState.idle);
        return;
      }
      _transport = transport;
      _token = token;
      _incoming = transport.messages.listen(
        (text) => _onMessage(generation, text),
        onError: (Object error) => _lost(generation, 'socket error'),
        onDone: () => _lost(generation, 'socket closed'),
        cancelOnError: true,
      );
      _send({
        'type': 'connection_init',
        'payload': {
          'Authorization': 'Bearer $token',
          'X-Tenant-Slug': tenantSlug,
        },
      });
      _ack = Timer(ackTimeout, () => _lost(generation, 'no connection_ack'));
    } on Object catch (error) {
      if (generation == _generation) {
        _lost(generation, 'connect failed (${error.runtimeType})');
      }
    }
  }

  void _onMessage(int generation, String text) {
    if (generation != _generation) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException {
      _log.warning('a message that is not JSON');
      return;
    }
    if (decoded is! Map<String, dynamic>) return;
    final id = decoded['id'];
    switch (decoded['type']) {
      case 'connection_ack':
        _ack?.cancel();
        _attempt = 0;
        _setState(LiveSocketState.connected);
        for (final MapEntry(key: id, value: subscription)
            in _subscriptions.entries) {
          _sendSubscribe(id, subscription);
        }
        _schedulePing(generation);
        _tokenTimer = Timer.periodic(
          tokenCheck,
          (_) => unawaited(_checkToken(generation)),
        );
        _connected.add(null);
      case 'ping':
        _send({'type': 'pong'});
      case 'pong':
        _pong?.cancel();
        _pong = null;
      case 'next':
        final subscription = _subscriptions[id];
        if (subscription == null) return;
        final payload = decoded['payload'];
        final data = payload is Map ? payload['data'] : null;
        final errors = payload is Map ? payload['errors'] : null;
        if (data is Map<String, dynamic>) {
          subscription.controller.add(data);
        } else if (errors is List && errors.isNotEmpty) {
          subscription.controller.addError(_errorOf(errors));
        }
      case 'error':
        final subscription = _subscriptions.remove(id);
        if (subscription == null) return;
        final errors = decoded['payload'];
        subscription.controller
          ..addError(_errorOf(errors is List ? errors : const []))
          ..close().ignore();
        _closeWhenUnused();
      case 'complete':
        final subscription = _subscriptions.remove(id);
        subscription?.controller.close().ignore();
        _closeWhenUnused();
    }
  }

  static ApiGraphQLError _errorOf(List<Object?> errors) {
    final messages = <String>[];
    final codes = <String>[];
    for (final error in errors) {
      if (error is! Map) continue;
      if (error['message'] case final String message) messages.add(message);
      if (error['extensions'] case {'code': final String code}) {
        codes.add(code);
      }
    }
    _log.warning('subscription error, codes $codes');
    return ApiGraphQLError(messages, codes: codes);
  }

  void _sendSubscribe(String id, _Subscription subscription) =>
      _send({'id': id, 'type': 'subscribe', 'payload': subscription.payload});

  bool get _urgent => _subscriptions.values.any((s) => s.urgent);

  /// The next ping, as soon as the subscriptions ask for: called again when
  /// an urgent one comes or goes.
  void _schedulePing(int generation) {
    if (generation != _generation) return;
    _ping?.cancel();
    _ping = Timer(_urgent ? urgentKeepAlive : keepAlive, () {
      _sendPing(generation);
      _schedulePing(generation);
    });
  }

  void _sendPing(int generation) {
    if (generation != _generation || _pong != null) return;
    _send({'type': 'ping'});
    _pong = Timer(
      _urgent ? urgentPongTimeout : pongTimeout,
      () => _lost(generation, 'no pong'),
    );
  }

  Future<void> _checkToken(int generation) async {
    final String? token;
    try {
      token = await this.token();
    } on Object {
      // Offline: the socket will notice on its own.
      return;
    }
    if (generation != _generation || _state != LiveSocketState.connected) {
      return;
    }
    if (token == null) {
      _drop(reconnect: false);
    } else if (token != _token) {
      _log.info('new access token: reconnecting');
      reconnectNow();
    }
  }

  void _send(Map<String, Object?> message) {
    try {
      _transport?.send(jsonEncode(message));
    } on Object catch (error) {
      _log.warning('send failed (${error.runtimeType})');
    }
  }

  void _closeWhenUnused() {
    if (_subscriptions.isNotEmpty || _disposed) return;
    _lingerTimer?.cancel();
    _lingerTimer = Timer(linger, () {
      if (_subscriptions.isEmpty) _drop(reconnect: false);
    });
  }

  /// The socket is gone (or never came): try again after the next step of
  /// [backoff] while something is subscribed.
  void _lost(int generation, String why) {
    if (generation != _generation || _disposed) return;
    _log.info('live socket lost: $why');
    _drop(reconnect: true);
  }

  void _drop({required bool reconnect}) {
    _generation++;
    for (final timer in [_retry, _ack, _ping, _pong, _tokenTimer]) {
      timer?.cancel();
    }
    _retry = _ack = _ping = _pong = _tokenTimer = null;
    unawaited(_incoming?.cancel());
    _incoming = null;
    final transport = _transport;
    _transport = null;
    _token = null;
    if (transport != null) {
      unawaited(transport.close().catchError((Object _) {}));
    }
    if (reconnect && _wanted) {
      final wait = backoff.isEmpty
          ? Duration.zero
          : backoff[_attempt.clamp(0, backoff.length - 1)];
      _attempt++;
      _setState(LiveSocketState.waiting);
      _retry = Timer(wait, () {
        _retry = null;
        if (_wanted) unawaited(_open());
      });
    } else {
      _setState(LiveSocketState.idle);
    }
  }
}

class _Subscription {
  _Subscription(this.controller, this.payload, {required this.urgent});

  final StreamController<Map<String, dynamic>> controller;
  final Map<String, Object?> payload;
  final bool urgent;
}
