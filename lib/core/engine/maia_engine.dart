// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Maia 3, the network that plays like a human of a given rating, on the
/// device. The only importer of `flutter_onnxruntime`
/// (`tool/check_layers.dart`). It powers the bots; nothing is sent anywhere.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:bogner_chess/core/engine/maia_encoding.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Move probabilities of a human player.
abstract interface class MaiaEngine {
  /// How likely a player of [elo] is to play each legal move of [position],
  /// keyed by UCI (castling as e1g1). Sums to 1; empty without legal moves.
  Future<Map<String, double>> policy(Position position, {required int elo});

  Future<void> dispose();
}

/// The bundled network, exported from Maia 3 (5M) by
/// chess-ai/scripts/export_maia_onnx.py.
class OnnxMaiaEngine implements MaiaEngine {
  static const asset = 'assets/maia/maia3-5m.onnx';

  OrtSession? _session;
  Future<OrtSession>? _opening;

  Future<OrtSession> _open() => _opening ??= () async {
    final session = await OnnxRuntime().createSessionFromAsset(asset);
    _session = session;
    return session;
  }();

  @override
  Future<Map<String, double>> policy(
    Position position, {
    required int elo,
  }) async {
    final moves = legalMoveIndices(position);
    if (moves.isEmpty) return const {};
    final OrtSession session;
    try {
      session = await _open();
    } on Object {
      _opening = null;
      rethrow;
    }
    final rating = Int64List.fromList([elo]);
    final inputs = {
      'board': await OrtValue.fromList(encodeBoard(position), [1, 64, 12]),
      'elo_self': await OrtValue.fromList(rating, [1]),
      'elo_oppo': await OrtValue.fromList(rating, [1]),
    };
    final outputs = await session.run(inputs);
    try {
      final logits = (await outputs['logits_move']!.asFlattenedList())
          .cast<num>();
      return softmaxOver(moves, (index) => logits[index].toDouble());
    } finally {
      for (final value in [...inputs.values, ...outputs.values]) {
        await value.dispose();
      }
    }
  }

  @override
  Future<void> dispose() async {
    await _session?.close();
    _session = null;
    _opening = null;
  }
}

/// The legal moves' share of the network's output.
Map<String, double> softmaxOver(
  Map<String, int> moves,
  double Function(int index) logit,
) {
  final raw = {for (final e in moves.entries) e.key: logit(e.value)};
  final top = raw.values.reduce(math.max);
  final exp = {for (final e in raw.entries) e.key: math.exp(e.value - top)};
  final sum = exp.values.fold<double>(0, (a, b) => a + b);
  return {for (final e in exp.entries) e.key: e.value / sum};
}

/// One per app while a bot game is open.
final maiaEngineProvider = Provider.autoDispose<MaiaEngine>((ref) {
  final engine = OnnxMaiaEngine();
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
});
