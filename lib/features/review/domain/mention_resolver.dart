// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Which line a move named in a coach text belongs to.
library;

/// Where a mentioned move was found: line [line] (an index into the lines
/// passed in), after its [index]-th move (1-based).
typedef LineHit = ({int line, int index});

/// For every move of [mentioned] that occurs in one of [lines] (each a list
/// of SAN, in order), the place in the line the text means.
///
/// A SAN often occurs in several lines (a recapture, castling, a move that
/// the best line plays later and a refutation plays at once). The text tells
/// which one is meant, so the moves are read in the order they appear in
/// [text], and each one is placed by these rules, in order:
///
/// 1. in [preferLine], when given (the explanation of one line);
/// 2. as the next move, or the same side's next move, in the line the
///    previous move of the same sentence was placed in: "after Rxa7, White
///    castles with O-O" continues that line;
/// 3. in the line where it comes earliest: a line is introduced by its first
///    moves, so "Qe4" in a sentence about the reply means the line that
///    starts with it, not a line that reaches it after two other moves;
///    on a tie, the line that comes first in [lines].
///
/// Moves are compared without check, mate and annotation marks.
Map<String, LineHit> resolveMentions({
  required String text,
  required List<String> mentioned,
  required List<List<String>> lines,
  int? preferLine,
}) {
  final cores = [
    for (final line in lines) [for (final san in line) sanCore(san)],
  ];
  final ordered = [...mentioned.toSet()]
    ..sort((a, b) => _position(text, a).compareTo(_position(text, b)));

  final result = <String, LineHit>{};
  LineHit? previous;
  var previousAt = 0;
  for (final san in ordered) {
    final core = sanCore(san);
    final textAt = _position(text, san);
    // A new sentence is a new thought: no line carries over into it.
    if (previous != null &&
        textAt < text.length &&
        RegExp(r'[.!?]\s').hasMatch(text.substring(previousAt, textAt))) {
      previous = null;
    }
    LineHit? hit;
    if (preferLine != null && preferLine < cores.length) {
      final at = cores[preferLine].indexOf(core);
      if (at >= 0) hit = (line: preferLine, index: at + 1);
    }
    if (hit == null && previous != null) {
      // The next move, or the same side's next move ("after Qxe4, Qd5 and
      // Bf5"). Further on is a new thought, not the same line.
      final line = cores[previous.line];
      for (final at in [previous.index, previous.index + 1]) {
        if (at < line.length && line[at] == core) {
          hit = (line: previous.line, index: at + 1);
          break;
        }
      }
    }
    if (hit == null) {
      for (final (number, line) in cores.indexed) {
        final at = line.indexOf(core);
        if (at >= 0 && (hit == null || at + 1 < hit.index)) {
          hit = (line: number, index: at + 1);
        }
      }
    }
    if (hit != null) {
      result[san] = hit;
      previous = hit;
      previousAt = textAt;
    }
  }
  return result;
}

/// SAN without check, mate and annotation marks.
String sanCore(String san) => san.replaceAll(RegExp('[+#!?]'), '');

/// Where [san] first stands in [text] as a word; unknown moves go last.
int _position(String text, String san) {
  final match = RegExp('(?<![A-Za-z0-9])${RegExp.escape(san)}(?![A-Za-z0-9])')
      .firstMatch(text);
  return match?.start ?? text.length;
}
