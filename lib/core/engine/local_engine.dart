// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Stockfish on the device, for the free analysis board. The only importer
/// of `multistockfish` (`tool/check_layers.dart`).
library;

import 'dart:async';

import 'package:bogner_chess/core/engine/uci_session.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multistockfish/multistockfish.dart';

export 'package:bogner_chess/core/engine/uci_session.dart'
    show EngineAnalysis, EngineLine;

/// An engine that analyses one position at a time.
abstract interface class LocalEngine {
  /// The best [lines] lines in [fen] as the search deepens, until [depth]
  /// or [time]. A new call ends the stream of the one before.
  Stream<EngineAnalysis> analyse(
    String fen, {
    int lines = 3,
    int depth = 22,
    Duration time = const Duration(seconds: 8),
  });

  /// Ends the current search.
  void stop();

  Future<void> dispose();
}

/// The native engine as [StockfishEngine] drives it. Tests start a fake.
@visibleForTesting
abstract interface class EngineProcess {
  Stream<String> get stdout;

  void send(String command);

  Future<void> dispose();
}

class _StockfishProcess implements EngineProcess {
  _StockfishProcess(this._stockfish);

  static Future<EngineProcess> create() async =>
      _StockfishProcess(await Stockfish.create());

  final Stockfish _stockfish;

  @override
  Stream<String> get stdout => _stockfish.stdout;

  @override
  void send(String command) => _stockfish.stdin = command;

  @override
  Future<void> dispose() => _stockfish.dispose();
}

/// Stockfish 19 with its small built-in net, started on first use.
class StockfishEngine implements LocalEngine {
  StockfishEngine({@visibleForTesting Future<EngineProcess> Function()? start})
    : _create = start ?? _StockfishProcess.create;

  static const _log = Log('engine');

  final Future<EngineProcess> Function() _create;
  EngineProcess? _engine;
  Future<EngineProcess>? _starting;
  bool _disposed = false;
  late final UciSession _session = UciSession(_send);

  void _send(String command) => _engine?.send(command);

  Future<EngineProcess> _start() => _starting ??= () async {
    final engine = await _create();
    // Disposed while it started: [dispose] frees it, nothing may use it.
    if (_disposed) return engine;
    engine.stdout.listen(_session.onLine);
    _engine = engine;
    return engine;
  }();

  @override
  Stream<EngineAnalysis> analyse(
    String fen, {
    int lines = 3,
    int depth = 22,
    Duration time = const Duration(seconds: 8),
  }) async* {
    if (_disposed) return;
    try {
      await _start();
    } on Object catch (error, stack) {
      _log.warning('engine did not start', error: error, stackTrace: stack);
      _starting = null;
      rethrow;
    }
    // A cancelled generator still runs up to its next yield, so without
    // this a search would go to an engine nobody disposes.
    if (_disposed) return;
    yield* _session.analyse(fen, lines: lines, depth: depth, time: time);
  }

  @override
  void stop() => _session.stop();

  @override
  Future<void> dispose() async {
    _disposed = true;
    _session.stop();
    var engine = _engine;
    final starting = _starting;
    _engine = null;
    _starting = null;
    if (engine == null && starting != null) {
      // Still starting. Left alone, the engine would stay live in
      // multistockfish and block every later `Stockfish.create()`.
      try {
        engine = await starting;
      } on Object {
        // [analyse] reports a failed start; there is nothing to free.
      }
    }
    await engine?.dispose();
  }
}

/// The device's engine; one per app, freed when nothing watches it.
final localEngineProvider = Provider.autoDispose<LocalEngine>((ref) {
  final engine = StockfishEngine();
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
});
