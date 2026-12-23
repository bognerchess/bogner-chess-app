// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The named openings a bot can play, from the lichess chess-openings list
/// (CC0, see NOTICE): about 3,700 lines, each a name like "Sicilian Defense:
/// Najdorf Variation, English Attack" and its moves.
library;

import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookLine {
  const BookLine({required this.eco, required this.name, required this.san});

  final String eco;
  final String name;
  final List<String> san;
}

/// The family of an opening name: the part before ':'.
String familyOfOpening(String name) => name.split(':').first.trim();

/// The variation of an opening name, "Family: Variation", without the
/// sub-variations after ','.
String variationOfOpening(String name) => name.split(',').first.trim();

class OpeningBook {
  OpeningBook(this.lines);

  /// The asset's format: a header, then `eco<TAB>name<TAB>1. e4 e5 2. Nf3`.
  factory OpeningBook.parse(String tsv) => OpeningBook([
    for (final row in tsv.split('\n').skip(1))
      if (row.split('\t') case [final eco, final name, final pgn])
        BookLine(
          eco: eco,
          name: name.trim(),
          san: [
            for (final token in pgn.trim().split(RegExp(r'\s+')))
              if (!token.endsWith('.')) token,
          ],
        ),
  ]);

  final List<BookLine> lines;

  /// Every family, alphabetically.
  late final List<String> families = {
    for (final line in lines) familyOfOpening(line.name),
  }.toList()..sort();

  /// The variations of [family], alphabetically.
  List<String> variationsOf(String family) => {
    for (final line in lines)
      if (familyOfOpening(line.name) == family &&
          variationOfOpening(line.name) != family)
        variationOfOpening(line.name),
  }.toList()..sort();

  /// The lines of [opening]: a family, a variation or a full name, and
  /// everything below it; with [only], just the line of that name.
  List<BookLine> linesOf(String opening, {bool only = false}) => [
    for (final line in lines)
      if (line.name == opening ||
          (!only &&
              (line.name.startsWith('$opening:') ||
                  line.name.startsWith('$opening,'))))
        line,
  ];

  /// The moves that make [family]: its own line ("Italian Game" is 1. e4 e5
  /// 2. Nf3 Nc6 3. Bc4), or, when the list has none under that bare name,
  /// the moves all its lines share. Empty for a family the list lacks.
  List<String> familyMoves(String family) {
    final own = linesOf(family, only: true);
    if (own.isNotEmpty) {
      return own.reduce((a, b) => a.san.length <= b.san.length ? a : b).san;
    }
    final all = [
      for (final line in lines)
        if (familyOfOpening(line.name) == family) line.san,
    ];
    if (all.isEmpty) return const [];
    var shared = all.first;
    for (final san in all.skip(1)) {
      var i = 0;
      while (i < shared.length && i < san.length && shared[i] == san[i]) {
        i++;
      }
      shared = shared.sublist(0, i);
    }
    return shared;
  }

  /// Every full line name of [family], alphabetically.
  List<String> lineNamesOf(String family) => {
    for (final line in lines)
      if (familyOfOpening(line.name) == family) line.name,
  }.toList()..sort();

  /// The next move of one of [lines] after [played] (SAN), picked at random
  /// with each line counting once, so a common continuation with many named
  /// sub-lines comes up more often. Null when the game has left all of them.
  static String? nextMove(
    List<BookLine> lines,
    List<String> played,
    Random random,
  ) {
    final next = <String>[
      for (final line in lines)
        if (line.san.length > played.length && _follows(line.san, played))
          line.san[played.length],
    ];
    return next.isEmpty ? null : next[random.nextInt(next.length)];
  }

  static bool _follows(List<String> line, List<String> played) {
    for (var i = 0; i < played.length; i++) {
      if (line[i] != played[i]) return false;
    }
    return true;
  }
}

final openingBookProvider = FutureProvider<OpeningBook>((ref) async {
  return OpeningBook.parse(
    await rootBundle.loadString('assets/openings/openings.tsv'),
  );
});
