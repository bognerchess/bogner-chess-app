// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// A game against a bot, played on the device. The bot follows its opening
/// book while the game stays in it, then plays Maia 3's moves for its rating:
/// sampled, not the most likely one, so it plays like a person of that
/// strength and not the same game every time.
library;

import 'dart:async';
import 'dart:math';

import 'package:bogner_chess/core/api/models/bot_models.dart';
import 'package:bogner_chess/core/engine/maia_engine.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/features/bots/domain/opening_book.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum BotGameEnd {
  checkmate,
  stalemate,
  insufficientMaterial,
  repetition,
  fiftyMoves,
  resigned,
}

@immutable
class BotGameState {
  const BotGameState({
    required this.userSide,
    required this.position,
    this.san = const [],
    this.history = const [],
    this.moves = const [],
    this.lastMove,
    this.thinking = false,
    this.result = GameResult.unknown,
    this.end,
    this.engineFailed = false,
  });

  final Side userSide;
  final Position position;

  /// The moves so far.
  final List<String> san;

  /// The position before each move: `history[i]` is the board before
  /// `san[i]`. With [position], every board of the game.
  final List<Position> history;

  /// The moves as played, for highlighting them when stepping back.
  final List<NormalMove> moves;
  final NormalMove? lastMove;

  /// The bot is choosing its move.
  final bool thinking;
  final GameResult result;
  final BotGameEnd? end;

  /// The network could not run; the game cannot go on.
  final bool engineFailed;

  bool get over => end != null;

  /// The board after [ply] moves (0: the start).
  Position positionAt(int ply) => ply >= san.length ? position : history[ply];
  bool get userToMove => !over && !thinking && position.turn == userSide;
  PlayerColor get playerColor =>
      userSide == Side.white ? PlayerColor.white : PlayerColor.black;

  /// "1. e4 e5 2. Nf3", without the result.
  String get movetext => [
    for (var i = 0; i < san.length; i++)
      i.isEven ? '${i ~/ 2 + 1}. ${san[i]}' : san[i],
  ].join(' ');

  BotGameState copyWith({
    Position? position,
    List<String>? san,
    List<Position>? history,
    List<NormalMove>? moves,
    NormalMove? lastMove,
    bool? thinking,
    GameResult? result,
    BotGameEnd? end,
    bool? engineFailed,
  }) => BotGameState(
    userSide: userSide,
    position: position ?? this.position,
    san: san ?? this.san,
    history: history ?? this.history,
    moves: moves ?? this.moves,
    lastMove: lastMove ?? this.lastMove,
    thinking: thinking ?? this.thinking,
    result: result ?? this.result,
    end: end ?? this.end,
    engineFailed: engineFailed ?? this.engineFailed,
  );
}

/// Who is ahead in material on [position], as on Lichess: the pieces one
/// side has more of than the other, and the difference in points (pawn 1,
/// knight and bishop 3, rook 5, queen 9).
@immutable
class MaterialBalance {
  const MaterialBalance({
    required this.white,
    required this.black,
    required this.points,
  });

  factory MaterialBalance.of(Position position) {
    final board = position.board;
    final white = <Role>[];
    final black = <Role>[];
    var points = 0;
    for (final (role, value) in _values) {
      final diff =
          board.piecesOf(Side.white, role).size -
          board.piecesOf(Side.black, role).size;
      points += diff * value;
      for (var i = 0; i < diff.abs(); i++) {
        (diff > 0 ? white : black).add(role);
      }
    }
    return MaterialBalance(white: white, black: black, points: points);
  }

  static const _values = [
    (Role.queen, 9),
    (Role.rook, 5),
    (Role.bishop, 3),
    (Role.knight, 3),
    (Role.pawn, 1),
  ];

  /// The pieces White has more of, the most valuable first.
  final List<Role> white;
  final List<Role> black;

  /// White's lead in points; negative when Black is ahead.
  final int points;

  List<Role> of(Side side) => side == Side.white ? white : black;

  /// [side]'s lead in points, or 0 when it is not ahead.
  int leadOf(Side side) =>
      side == Side.white ? max(points, 0) : max(-points, 0);
}

/// A finished bot game, ready for the submit queue.
@immutable
class BotGameRecord {
  const BotGameRecord({
    required this.botId,
    required this.movetext,
    required this.metadata,
    required this.plyCount,
  });

  final String botId;
  final String movetext;
  final GameMetadata metadata;
  final int plyCount;
}

/// [state] of a game against [bot] as a record; [playerName] is the user's.
BotGameRecord botGameRecord(
  Bot bot,
  BotGameState state, {
  String? playerName,
  required String eventName,
  GameDate? playedDate,
}) => BotGameRecord(
  botId: bot.id,
  movetext: state.movetext,
  plyCount: state.san.length,
  metadata: GameMetadata.forPlayer(
    playerColor: state.playerColor,
    playerName: playerName,
    opponentName: bot.name,
    opponentRating: bot.elo,
    result: state.result,
    playedDate: playedDate ?? GameDate.today(),
    eventName: eventName,
  ),
);

/// Where the bot's randomness comes from; tests seed it.
final botRandomProvider = Provider<Random>((ref) => Random());

final botGameProvider = NotifierProvider.autoDispose
    .family<BotGame, BotGameState, Bot>(BotGame.new);

class BotGame extends Notifier<BotGameState> {
  BotGame(this.bot);

  final Bot bot;

  static const _log = Log('bot-game');

  /// The bot never answers faster than this, so its move can be seen.
  static const Duration minThinking = Duration(milliseconds: 500);

  /// Only moves inside this share of the probability are played: the rare
  /// slips a network gives every move a little weight are left out.
  static const double topP = 0.95;

  final Map<String, int> _seen = {};

  @override
  BotGameState build() {
    // "Play again" reuses this notifier: the last game's positions go.
    _seen.clear();
    final random = ref.read(botRandomProvider);
    final side = switch (bot.playerColor) {
      PlayerColor.white => Side.white,
      PlayerColor.black => Side.black,
      null => random.nextBool() ? Side.white : Side.black,
    };
    final start = BotGameState(userSide: side, position: Chess.initial);
    _seen[_key(start.position)] = 1;
    // After build: the first move reads the state this returns.
    if (side == Side.black) unawaited(Future(_botMove));
    return start.copyWith(thinking: side == Side.black);
  }

  /// A move of the user's; ignored unless it is the user's turn and legal.
  void play(NormalMove move) {
    if (!state.userToMove) return;
    final normal = state.position.normalizeMove(move);
    if (!state.position.isLegal(normal)) return;
    _apply(normal as NormalMove, move);
    if (!state.over) {
      state = state.copyWith(thinking: true);
      unawaited(_botMove());
    }
  }

  void resign() {
    if (state.over) return;
    state = state.copyWith(
      thinking: false,
      end: BotGameEnd.resigned,
      result: state.userSide == Side.white
          ? GameResult.blackWins
          : GameResult.whiteWins,
    );
  }

  Future<void> _botMove() async {
    final started = DateTime.now();
    final position = state.position;
    String? uci;
    try {
      uci = await _bookMove() ?? await _maiaMove(position);
    } on Object catch (error, stack) {
      _log.warning('bot move failed', error: error, stackTrace: stack);
      if (ref.mounted) {
        state = state.copyWith(thinking: false, engineFailed: true);
      }
      return;
    }
    final wait = minThinking - DateTime.now().difference(started);
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (!ref.mounted || state.over || state.position != position) return;
    final move = NormalMove.fromUci(uci);
    _apply(position.normalizeMove(move) as NormalMove, move);
    state = state.copyWith(thinking: false);
  }

  Future<String?> _bookMove() async {
    final opening = bot.opening;
    if (opening == null) return null;
    final book = await ref.read(openingBookProvider.future);
    final san = OpeningBook.nextMove(
      book.linesOf(opening, only: bot.openingLineOnly),
      state.san,
      ref.read(botRandomProvider),
    );
    if (san == null) return null;
    final move = state.position.parseSan(san);
    return move is NormalMove ? move.uci : null;
  }

  Future<String> _maiaMove(Position position) async {
    final policy = await ref
        .read(maiaEngineProvider)
        .policy(position, elo: bot.elo);
    return pickMove(policy, ref.read(botRandomProvider), topP: topP);
  }

  /// [normal] is played; [shown] is how the board highlights it.
  void _apply(NormalMove normal, NormalMove shown) {
    final before = state.position;
    final (after, san) = before.makeSan(normal);
    final key = _key(after);
    _seen[key] = (_seen[key] ?? 0) + 1;
    final end = after.isCheckmate
        ? BotGameEnd.checkmate
        : after.isStalemate
        ? BotGameEnd.stalemate
        : after.isInsufficientMaterial
        ? BotGameEnd.insufficientMaterial
        : _seen[key]! >= 3
        ? BotGameEnd.repetition
        : after.halfmoves >= 100
        ? BotGameEnd.fiftyMoves
        : null;
    state = state.copyWith(
      position: after,
      san: [...state.san, san],
      history: [...state.history, before],
      moves: [...state.moves, shown],
      lastMove: shown,
      end: end,
      result: switch (end) {
        null => null,
        BotGameEnd.checkmate =>
          before.turn == Side.white
              ? GameResult.whiteWins
              : GameResult.blackWins,
        _ => GameResult.draw,
      },
    );
  }

  /// The position for repetition: board, side, castling, en passant.
  static String _key(Position position) =>
      position.fen.split(' ').take(4).join(' ');
}

/// A move from [policy], drawn by probability among the most likely moves
/// that together make up [topP].
String pickMove(Map<String, double> policy, Random random, {double topP = 1}) {
  if (policy.isEmpty) throw StateError('no legal move');
  final ranked = policy.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final kept = <MapEntry<String, double>>[];
  var mass = 0.0;
  for (final entry in ranked) {
    kept.add(entry);
    mass += entry.value;
    if (mass >= topP) break;
  }
  var draw = random.nextDouble() * mass;
  for (final entry in kept) {
    draw -= entry.value;
    if (draw <= 0) return entry.key;
  }
  return kept.last.key;
}
