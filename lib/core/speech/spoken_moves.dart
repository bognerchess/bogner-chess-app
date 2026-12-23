// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:dartchess/dartchess.dart';
import 'package:flutter/foundation.dart';

/// The languages a move can be spoken in.
enum SpokenLanguage {
  de,
  en;

  /// German for German, English for everything else.
  static SpokenLanguage of(String languageCode) =>
      languageCode.toLowerCase().startsWith('de') ? de : en;

  String get localeId => this == de ? 'de-DE' : 'en-US';
}

/// A legal move as the recogniser's text was read.
@immutable
class SpokenCandidate {
  const SpokenCandidate({
    required this.move,
    required this.san,
    required this.score,
  });

  /// Castling is king onto rook (`e1h1`), as `Position.normalizeMove` has it.
  final NormalMove move;
  final String san;

  /// 0..1; how well the text fits.
  final double score;

  @override
  String toString() => 'SpokenCandidate($san, $score)';
}

/// What was said.
sealed class SpokenMatch {
  const SpokenMatch();
}

/// One or more legal moves fit, best first.
final class SpokenMoveMatch extends SpokenMatch {
  const SpokenMoveMatch(this.candidates);

  final List<SpokenCandidate> candidates;

  SpokenCandidate get best => candidates.first;

  /// True when the best move fits well and no other move fits as well, so it
  /// can be played without asking.
  bool get certain =>
      best.score >= 0.75 &&
      (candidates.length == 1 || candidates[1].score < best.score * 0.8);
}

/// "zurück", "undo": take back the last move.
final class SpokenUndo extends SpokenMatch {
  const SpokenUndo();
}

/// Nothing that fits a legal move.
final class SpokenNothing extends SpokenMatch {
  const SpokenNothing();
}

/// Reads chess moves out of a recogniser's text, for one position.
///
/// The recogniser never has to be perfect: only legal moves are candidates,
/// so "Springer eff drei" or "S f 3" still find Nf3 when it is the knight
/// move to f3. What is read: the piece (a word or a SAN letter), the target
/// square (letter and number, as letters or words), an origin file, rank or
/// square before it, a capture word, castling, a promotion piece after the
/// square, and the undo command. Check and mate words are ignored.
class SpokenMoves {
  SpokenMoves(this.position, this.language);

  final Position position;
  final SpokenLanguage language;

  late final _Vocabulary _words = language == SpokenLanguage.de
      ? _german
      : _english;

  late final List<NormalMove> _legal = [
    for (final MapEntry(key: from, value: targets)
        in position.legalMoves.entries)
      for (final to in targets.squares)
        if (_promotes(from, to))
          for (final role in const [
            Role.queen,
            Role.rook,
            Role.bishop,
            Role.knight,
          ])
            NormalMove(from: from, to: to, promotion: role)
        else
          NormalMove(from: from, to: to),
  ];

  bool _promotes(Square from, Square to) =>
      position.board.roleAt(from) == Role.pawn && SquareSet.backranks.has(to);

  /// How each legal move is said, in words: `springer f drei`,
  /// `e schlägt d fünf`, `kurze rochade`. For the recogniser: hints for a
  /// free one, the grammar for one that takes a grammar.
  List<String> get phrases {
    final out = <String>{};
    for (final move in _legal) {
      if (move.promotion != null && move.promotion != Role.queen) continue;
      out.add(_say(move));
    }
    out.addAll(_words.undo.take(1));
    return out.toList();
  }

  late final Map<String, NormalMove> _spoken = {
    for (final move in _legal)
      if (move.promotion == null || move.promotion == Role.queen)
        _say(move): move,
  };

  /// The move when [text] is exactly how one legal move is said and no other
  /// move is said with more words after it: what a grammar recogniser has
  /// already heard completely, so it can be played before the speaker's pause.
  /// "turm d eins" waits while "turm d e eins" is legal too.
  SpokenCandidate? complete(String text) {
    final said = text.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
    final move = _spoken[said];
    if (move == null) return null;
    final longer = '$said ';
    if (_spoken.keys.any((p) => p.startsWith(longer))) return null;
    return SpokenCandidate(
      move: move,
      san: position.makeSan(move).$2,
      score: 1,
    );
  }

  String _say(NormalMove move) {
    final san = position.makeSan(move).$2;
    if (san.startsWith('O-O-O')) return _words.castleLong.first;
    if (san.startsWith('O-O')) return _words.castleShort.first;
    final role = position.board.roleAt(move.from)!;
    final dest = '${move.to.file.name} ${_words.rankWords[move.to.rank.value]}';
    final capture = san.contains('x');
    final buffer = StringBuffer();
    if (role == Role.pawn) {
      if (capture) {
        buffer.write('${move.from.file.name} ${_words.capture.first} ');
      }
    } else {
      buffer.write('${_words.pieceName(role)} ');
      // SAN's disambiguation: the letters and digits between piece and square.
      final core = san
          .replaceAll(RegExp('[+#x]'), '')
          .replaceAll(RegExp('=.*'), '');
      final between = core.substring(1, core.length - 2);
      for (final c in between.split('')) {
        final digit = int.tryParse(c);
        buffer.write(digit == null ? '$c ' : '${_words.rankWords[digit - 1]} ');
      }
      if (capture) buffer.write('${_words.capture.first} ');
    }
    buffer.write(dest);
    if (move.promotion case final promo?) {
      buffer.write(' ${_words.pieceName(promo)}');
    }
    return buffer.toString();
  }

  /// Reads [alternatives] (the recogniser's guesses, most likely first).
  SpokenMatch match(List<String> alternatives) {
    final scores = <NormalMove, double>{};
    for (final (index, text) in alternatives.indexed) {
      final weight = 1 / (1 + index * 0.5);
      final read = _read(text);
      if (read == null) continue;
      if (read is _Undo) {
        // Only the recogniser's first guess may undo a move.
        if (index == 0) return const SpokenUndo();
        continue;
      }
      for (final (move, score) in _score(read as _Description)) {
        final weighted = score * weight;
        if (weighted > (scores[move] ?? 0)) scores[move] = weighted;
      }
    }
    if (scores.isEmpty) return const SpokenNothing();
    final ranked = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return SpokenMoveMatch([
      for (final entry in ranked.take(4))
        SpokenCandidate(
          move: entry.key,
          san: position.makeSan(entry.key).$2,
          score: entry.value,
        ),
    ]);
  }

  // ---- Reading ---------------------------------------------------------

  Object? _read(String raw) {
    final text = raw.toLowerCase().trim();
    if (text.isEmpty) return null;
    final words = text
        .replaceAll(RegExp(r'[.,!?;:"“”„()]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final joined = words.join(' ');
    if (_words.undo.any((u) => _hasPhrase(joined, u))) return const _Undo();

    // Castling: words or 0-0 / O-O.
    final dashed = joined.replaceAll(RegExp(r'\s*[-–]\s*'), '-');
    if (RegExp(r'\b[0o]-[0o]-[0o]\b').hasMatch(dashed) ||
        _words.castleLong.any((p) => _hasPhrase(joined, p))) {
      return const _Description(castle: CastlingSide.queen);
    }
    if (RegExp(r'\b[0o]-[0o]\b').hasMatch(dashed) ||
        _words.castleShort.any((p) => _hasPhrase(joined, p))) {
      return const _Description(castle: CastlingSide.king);
    }
    if (_words.castleAny.any((p) => _hasPhrase(joined, p))) {
      return const _Description(castleEither: true);
    }

    final elements = <_El>[];
    for (final word in words) {
      _readWord(word, elements);
    }
    return _describe(elements);
  }

  static bool _hasPhrase(String text, String phrase) =>
      RegExp('(^| )${RegExp.escape(phrase)}( |\$)').hasMatch(text);

  void _readWord(String word, List<_El> out) {
    final w = word.replaceAll(RegExp(r'[+#!?]+$'), '');
    if (w.isEmpty) return;
    if (_words.ignore.contains(w)) return;
    if (_words.pawn.contains(w)) {
      out.add(const _El.pawn());
      return;
    }
    if (_words.pieces[w] case final role?) {
      out.add(_El.piece(role));
      return;
    }
    if (_words.capture.contains(w) || w == 'x' || w == ':') {
      out.add(const _El.capture());
      return;
    }
    if (_words.rankOf(w) case final rank?) {
      // "to", "for", "ate" are numbers only right after a letter.
      final weak = _words.weakRanks.contains(w);
      if (!weak || (out.isNotEmpty && out.last.kind == _Kind.file)) {
        out.add(_El.rank(rank));
        return;
      }
    }
    if (_words.promotion.contains(w) || _words.weakRanks.contains(w)) return;
    if (_words.fileOf(w) case final file?) {
      out.add(_El.file(file));
      return;
    }
    // A piece letter on its own: "S f3", "N f3".
    if (_words.sanLetters[w] case final role?) {
      out.add(_El.piece(role));
      return;
    }
    // SAN-like tokens: "sf3", "nf3", "exd5", "e4", "lxc4", "e8d", "f3".
    final san = RegExp(
      r'^([a-z])?([a-h])?([1-8])?[x:]?([a-h])([1-8])(?:=?([a-z]))?$',
    ).firstMatch(w);
    if (san != null) {
      final lead = san[1];
      if (lead != null) {
        final role = _words.sanLetters[lead];
        if (role != null) {
          // English "bxc4" is a b-pawn or a bishop once the case is gone.
          out.add(
            _words.fileOf(lead) != null
                ? _El.pieceOrFile(role, File.values[lead.codeUnitAt(0) - 97])
                : _El.piece(role),
          );
        } else if (_words.fileOf(lead) case final file?) {
          out.add(_El.file(file));
        } else {
          return;
        }
      }
      if (san[2] case final f?) {
        out.add(_El.file(File.values[f.codeUnitAt(0) - 97]));
      }
      if (san[3] case final r?) out.add(_El.rank(int.parse(r) - 1));
      if (w.contains('x') || w.contains(':')) out.add(const _El.capture());
      out
        ..add(_El.file(File.values[san[4]!.codeUnitAt(0) - 97]))
        ..add(_El.rank(int.parse(san[5]!) - 1));
      if (san[6] case final p?) {
        if (_words.sanLetters[p] case final role?) out.add(_El.piece(role));
      }
      return;
    }
    // A letter glued to a number word part, e.g. "e4" written "e-4".
    final glued = RegExp(r'^([a-h])-?([1-8])$').firstMatch(w);
    if (glued != null) {
      out
        ..add(_El.file(File.values[glued[1]!.codeUnitAt(0) - 97]))
        ..add(_El.rank(int.parse(glued[2]!) - 1));
      return;
    }
    out.add(const _El.unknown());
  }

  _Description? _describe(List<_El> elements) {
    // The target is the last letter followed by a number.
    var destIndex = -1;
    for (var i = elements.length - 2; i >= 0; i--) {
      if (elements[i].kind == _Kind.file &&
          elements[i + 1].kind == _Kind.rank) {
        destIndex = i;
        break;
      }
    }
    if (destIndex < 0) return null;
    final dest = Square.fromCoords(
      elements[destIndex].file!,
      Rank(elements[destIndex + 1].rank!),
    );
    Role? piece;
    File? orFile;
    var pawnSaid = false;
    var capture = false;
    File? fromFile;
    int? fromRank;
    final before = elements.sublist(0, destIndex);
    for (var i = 0; i < before.length; i++) {
      final e = before[i];
      switch (e.kind) {
        case _Kind.piece:
          piece = e.role;
          orFile = e.file;
        case _Kind.pawn:
          pawnSaid = true;
        case _Kind.capture:
          capture = true;
        case _Kind.file:
          fromFile = e.file;
        case _Kind.rank:
          fromRank = e.rank;
        case _Kind.unknown:
          break;
      }
    }
    Role? promotion;
    for (final e in elements.sublist(destIndex + 2)) {
      if (e.kind == _Kind.piece) promotion = e.role;
    }
    final unknown = elements.where((e) => e.kind == _Kind.unknown).length;
    return _Description(
      dest: dest,
      piece: pawnSaid ? Role.pawn : piece,
      capture: capture,
      fromFile: fromFile,
      fromRank: fromRank,
      promotion: promotion,
      pieceOrFile: orFile,
      noise: unknown,
    );
  }

  // ---- Scoring ---------------------------------------------------------

  Iterable<(NormalMove, double)> _score(_Description d) sync* {
    for (final move in _legal) {
      final role = position.board.roleAt(move.from)!;
      final castling =
          role == Role.king &&
          position.board.rookOf(position.turn).has(move.to);
      if (d.castle != null || d.castleEither) {
        if (!castling) continue;
        final side = move.to.file.value > move.from.file.value
            ? CastlingSide.king
            : CastlingSide.queen;
        if (d.castleEither || side == d.castle) yield (move, 1.0);
        continue;
      }
      if (castling || move.to != d.dest) continue;
      var score = 1.0;
      if (d.piece != null) {
        if (role != d.piece) {
          final pawnOfFile =
              d.pieceOrFile != null &&
              role == Role.pawn &&
              move.from.file == d.pieceOrFile;
          if (!pawnOfFile) continue;
          score *= 0.9;
        }
      } else if (role != Role.pawn) {
        // Nothing said about the piece: the recogniser may have lost the
        // word; a pawn move to the square is the plain reading.
        score *= 0.6;
      }
      if (d.fromFile != null && move.from.file != d.fromFile) {
        // A pawn capture names its file; anything else that names the wrong
        // file is another move.
        continue;
      }
      if (d.fromRank != null && move.from.rank.value != d.fromRank) continue;
      final captures =
          position.board.occupied.has(move.to) ||
          (role == Role.pawn && move.from.file != move.to.file);
      if (d.capture && !captures) score *= 0.7;
      if (move.promotion != null) {
        final wanted = d.promotion ?? Role.queen;
        if (move.promotion != wanted) score *= d.promotion == null ? 0.5 : 0.3;
      }
      score *= 1 - (d.noise * 0.05).clamp(0, 0.3);
      yield (move, score);
    }
  }
}

extension on Board {
  SquareSet rookOf(Side side) => rooks & bySide(side);
}

class _Undo {
  const _Undo();
}

class _Description {
  const _Description({
    this.dest = Square.a1,
    this.piece,
    this.capture = false,
    this.fromFile,
    this.fromRank,
    this.promotion,
    this.castle,
    this.castleEither = false,
    this.pieceOrFile,
    this.noise = 0,
  });

  final Square dest;
  final Role? piece;
  final bool capture;
  final File? fromFile;
  final int? fromRank;
  final Role? promotion;
  final CastlingSide? castle;
  final bool castleEither;

  /// The piece letter could also have been this file (English `b`).
  final File? pieceOrFile;
  final int noise;
}

enum _Kind { piece, pawn, capture, file, rank, unknown }

class _El {
  const _El.piece(Role this.role)
    : kind = _Kind.piece,
      file = null,
      rank = null;
  const _El.pawn() : kind = _Kind.pawn, role = null, file = null, rank = null;
  const _El.pieceOrFile(Role this.role, File this.file)
    : kind = _Kind.piece,
      rank = null;
  const _El.capture()
    : kind = _Kind.capture,
      role = null,
      file = null,
      rank = null;
  const _El.file(File this.file) : kind = _Kind.file, role = null, rank = null;
  const _El.rank(int this.rank) : kind = _Kind.rank, role = null, file = null;
  const _El.unknown()
    : kind = _Kind.unknown,
      role = null,
      file = null,
      rank = null;

  final _Kind kind;
  final Role? role;
  final File? file;
  final int? rank;
}

class _Vocabulary {
  const _Vocabulary({
    required this.pieces,
    required this.sanLetters,
    required this.names,
    required this.pawn,
    required this.files,
    required this.ranks,
    required this.rankWords,
    required this.weakRanks,
    required this.capture,
    required this.promotion,
    required this.castleShort,
    required this.castleLong,
    required this.castleAny,
    required this.undo,
    required this.ignore,
  });

  /// Spoken piece names.
  final Map<String, Role> pieces;

  /// One-letter piece names in this language's notation.
  final Map<String, Role> sanLetters;

  /// The name used when saying a move.
  final Map<Role, String> names;
  final Set<String> pawn;

  /// How each file letter may come back from the recogniser.
  final Map<String, File> files;
  final Map<String, int> ranks;

  /// The rank numbers as words, index 0 = rank 1.
  final List<String> rankWords;

  /// Rank words that are also everyday words ("to", "for").
  final Set<String> weakRanks;
  final List<String> capture;
  final Set<String> promotion;
  final List<String> castleShort;
  final List<String> castleLong;
  final List<String> castleAny;
  final List<String> undo;
  final Set<String> ignore;

  String pieceName(Role role) => names[role]!;

  File? fileOf(String w) => files[w];

  int? rankOf(String w) {
    if (ranks[w] case final r?) return r;
    final digit = int.tryParse(w);
    return digit != null && digit >= 1 && digit <= 8 ? digit - 1 : null;
  }
}

const _fileLetters = {
  'a': File.a,
  'b': File.b,
  'c': File.c,
  'd': File.d,
  'e': File.e,
  'f': File.f,
  'g': File.g,
  'h': File.h,
};

const _german = _Vocabulary(
  pieces: {
    'springer': Role.knight,
    'pferd': Role.knight,
    'läufer': Role.bishop,
    'laeufer': Role.bishop,
    'laufer': Role.bishop,
    'turm': Role.rook,
    'dame': Role.queen,
    'damen': Role.queen,
    'könig': Role.king,
    'koenig': Role.king,
    'konig': Role.king,
  },
  sanLetters: {
    's': Role.knight,
    'l': Role.bishop,
    't': Role.rook,
    'd': Role.queen,
    'k': Role.king,
  },
  names: {
    Role.knight: 'springer',
    Role.bishop: 'läufer',
    Role.rook: 'turm',
    Role.queen: 'dame',
    Role.king: 'könig',
  },
  pawn: {'bauer', 'bauern'},
  files: {
    ..._fileLetters,
    'ah': File.a,
    'aa': File.a,
    'be': File.b,
    'bee': File.b,
    'ce': File.c,
    'cee': File.c,
    'zeh': File.c,
    'tse': File.c,
    'de': File.d,
    'dee': File.d,
    'eh': File.e,
    'ee': File.e,
    'ef': File.f,
    'eff': File.f,
    'ge': File.g,
    'geh': File.g,
    'gee': File.g,
    'ha': File.h,
    'hah': File.h,
  },
  ranks: {
    'eins': 0,
    'ein': 0,
    'zwei': 1,
    'zwo': 1,
    'drei': 2,
    'vier': 3,
    'fünf': 4,
    'fuenf': 4,
    'sechs': 5,
    'sieben': 6,
    'acht': 7,
  },
  rankWords: [
    'eins',
    'zwei',
    'drei',
    'vier',
    'fünf',
    'sechs',
    'sieben',
    'acht',
  ],
  weakRanks: {'ein'},
  capture: ['schlägt', 'schlaegt', 'nimmt', 'schlagen', 'mal'],
  promotion: {'umwandlung', 'wandelt', 'verwandelt', 'in', 'zur', 'zu'},
  castleShort: [
    'kurze rochade',
    'kleine rochade',
    'rochade kurz',
    'kurz rochiert',
    'rochiert kurz',
  ],
  castleLong: [
    'lange rochade',
    'große rochade',
    'grosse rochade',
    'rochade lang',
    'lang rochiert',
    'rochiert lang',
  ],
  castleAny: ['rochade', 'rochiert'],
  undo: ['zurück', 'zurueck', 'rückgängig', 'rueckgaengig'],
  ignore: {
    'auf',
    'nach',
    'zieht',
    'spielt',
    'schach',
    'matt',
    'schachmatt',
    'und',
    'plus',
  },
);

const _english = _Vocabulary(
  pieces: {
    'knight': Role.knight,
    'night': Role.knight,
    'bishop': Role.bishop,
    'rook': Role.rook,
    'castle': Role.rook,
    'queen': Role.queen,
    'king': Role.king,
  },
  sanLetters: {
    'n': Role.knight,
    'b': Role.bishop,
    'r': Role.rook,
    'q': Role.queen,
    'k': Role.king,
  },
  names: {
    Role.knight: 'knight',
    Role.bishop: 'bishop',
    Role.rook: 'rook',
    Role.queen: 'queen',
    Role.king: 'king',
  },
  pawn: {'pawn', 'pawns'},
  files: {
    ..._fileLetters,
    'ay': File.a,
    'bee': File.b,
    'be': File.b,
    'see': File.c,
    'sea': File.c,
    'cee': File.c,
    'dee': File.d,
    'ee': File.e,
    'ef': File.f,
    'eff': File.f,
    'gee': File.g,
    'jee': File.g,
    'aitch': File.h,
    'haitch': File.h,
  },
  ranks: {
    'one': 0,
    'won': 0,
    'two': 1,
    'to': 1,
    'too': 1,
    'three': 2,
    'tree': 2,
    'four': 3,
    'for': 3,
    'fore': 3,
    'five': 4,
    'six': 5,
    'seven': 6,
    'eight': 7,
    'ate': 7,
  },
  rankWords: ['one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight'],
  weakRanks: {'to', 'too', 'for', 'fore', 'won', 'ate', 'tree'},
  capture: ['takes', 'captures', 'take', 'by'],
  promotion: {'promotes', 'promotion', 'equals', 'to', 'into', 'becomes'},
  castleShort: [
    'castles kingside',
    'castle kingside',
    'castles king side',
    'castle king side',
    'short castle',
    'short castles',
    'castles short',
    'kingside castle',
  ],
  castleLong: [
    'castles queenside',
    'castle queenside',
    'castles queen side',
    'castle queen side',
    'long castle',
    'long castles',
    'castles long',
    'queenside castle',
  ],
  castleAny: ['castles', 'castling'],
  undo: ['undo', 'take back', 'go back'],
  ignore: {'on', 'at', 'moves', 'plays', 'check', 'mate', 'checkmate', 'and'},
);
