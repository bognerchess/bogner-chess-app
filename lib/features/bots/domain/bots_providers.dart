// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:convert';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/models/bot_models.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/storage/storage_providers.dart';
import 'package:bogner_chess/features/bots/domain/opening_book.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _log = Log('bots');

/// The user's bots, the same whatever account is selected. The last list is
/// kept on the device, so the bots can be played offline.
final botsProvider = FutureProvider.autoDispose<List<Bot>>((ref) async {
  ref.watch(authStateProvider);
  final cache = _BotsCache(ref);
  try {
    final bots = await ref.read(botsApiProvider).list();
    await cache.write(bots);
    return bots;
  } on Object catch (error) {
    final cached = await cache.read();
    if (cached == null) rethrow;
    _log.info('bots from the device (${error.runtimeType})');
    return cached;
  }
});

/// The bot with [id]; null when gone.
final botProvider = FutureProvider.autoDispose.family<Bot?, String>((
  ref,
  id,
) async {
  final bots = await ref.watch(botsProvider.future);
  return bots.where((bot) => bot.id == id).firstOrNull;
});

final botsControllerProvider = Provider<BotsController>(BotsController.new);

class BotsController {
  BotsController(this._ref);

  final Ref _ref;

  /// Stores [draft] and returns the bot.
  Future<Bot> save(BotDraft draft) async {
    final bot = await _ref.read(botsApiProvider).save(draft);
    _ref.invalidate(botsProvider);
    return bot;
  }

  Future<void> remove(String id) async {
    await _ref.read(botsApiProvider).remove(id);
    _ref.invalidate(botsProvider);
  }
}

/// The name a new bot gets until the user writes one: the opening's last
/// part and the rating, "Najdorf Variation 1500", or "Maia 1500".
String defaultBotName({required int elo, String? opening}) {
  if (opening == null) return 'Maia $elo';
  final variation = variationOfOpening(opening);
  final short = opening.contains(',')
      ? opening.split(',').last.trim()
      : variation.contains(':')
      ? variation.split(':').last.trim()
      : familyOfOpening(opening);
  return '$short $elo';
}

class _BotsCache {
  _BotsCache(this._ref);

  final Ref _ref;

  String? get _sub => switch (_ref.read(authStateProvider)) {
    SignedIn(:final sub) => sub,
    SignedOut() => null,
  };

  static const String _key = 'bots';

  Future<List<Bot>?> read() async {
    final sub = _sub;
    if (sub == null) return null;
    final raw = await _ref
        .read(appDatabaseProvider)
        .kvDao
        .get(_key, ownerSub: sub);
    if (raw == null) return null;
    try {
      return [
        for (final json in jsonDecode(raw) as List<dynamic>)
          ?Bot.fromJson(json),
      ];
    } on FormatException {
      return null;
    }
  }

  Future<void> write(List<Bot> bots) async {
    final sub = _sub;
    if (sub == null) return;
    await _ref
        .read(appDatabaseProvider)
        .kvDao
        .set(
          _key,
          jsonEncode([for (final bot in bots) bot.toJson()]),
          ownerSub: sub,
        );
  }
}
