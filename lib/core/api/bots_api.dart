// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/generated/operations/bots.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/enum_mappers.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/bot_models.dart';

/// The user's bots, kept on the server per person, whatever account is
/// selected. They play on the
/// device; the server only stores their settings.
class BotsApi {
  BotsApi(this._executor);

  final ApiExecutor _executor;

  /// The bots, the most recently changed first.
  Future<List<Bot>> list() async {
    final data = await _executor.query(
      document: documentNodeQueryMyBots,
      operationName: 'MyBots',
      variables: const {},
      parse: Query$MyBots.fromJson,
    );
    return [for (final bot in data.myBots) _botOf(bot)];
  }

  /// Creates [draft], or changes the bot with `draft.id`. Throws an
  /// `ApiError`.
  Future<Bot> save(BotDraft draft) async {
    final data = await _executor.mutate(
      document: documentNodeMutationSaveBot,
      operationName: 'SaveBot',
      variables: Variables$Mutation$SaveBot(
        input: Input$SaveBotInput(
          id: draft.id,
          name: draft.name,
          elo: draft.elo,
          playerColor: switch (draft.playerColor) {
            final color? => playerColorToWire(color),
            null => null,
          },
          opening: draft.opening,
          openingLineOnly: draft.openingLineOnly,
        ),
      ).toJson(),
      parse: Mutation$SaveBot.fromJson,
    );
    final payload = data.saveBot;
    final error = MutationError.firstOf(payload.errors?.map((e) => e.toJson()));
    if (error != null) throw error.toRejected();
    final bot = payload.mobileBot;
    if (bot == null) throw emptyPayload('SaveBot');
    return _botOf(bot);
  }

  /// Deletes the bot with [id]. Throws an `ApiError`.
  Future<void> remove(String id) async {
    final data = await _executor.mutate(
      document: documentNodeMutationRemoveBot,
      operationName: 'RemoveBot',
      variables: Variables$Mutation$RemoveBot(
        input: Input$RemoveBotInput(id: id),
      ).toJson(),
      parse: Mutation$RemoveBot.fromJson,
    );
    final error = MutationError.firstOf(
      data.removeBot.errors?.map((e) => e.toJson()),
    );
    if (error != null) throw error.toRejected();
  }

  static Bot _botOf(Fragment$BotFields bot) => Bot(
    id: bot.id,
    name: bot.name,
    elo: bot.elo,
    playerColor: switch (bot.playerColor) {
      final color? => playerColorOf(color),
      null => null,
    },
    opening: bot.opening,
    openingLineOnly: bot.openingLineOnly,
  );
}
