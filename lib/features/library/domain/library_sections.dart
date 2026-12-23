// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

import 'library_models.dart';

/// The rows of one calendar month of the library.
@immutable
class LibrarySection {
  const LibrarySection({this.year, this.month, required this.rows});

  /// Null for the games without a date.
  final int? year;
  final int? month;
  final List<LibraryRow> rows;

  bool get undated => year == null;
}

/// [rows] by the month they were played in, newest month first, games
/// without a date last. Inside a month the rows keep their order (drafts
/// before games, then as the server sorted them).
List<LibrarySection> librarySections(List<LibraryRow> rows) {
  final byMonth = <(int, int)?, List<LibraryRow>>{};
  for (final row in rows) {
    final date = row.playedDate;
    final key = date == null ? null : (date.year, date.month);
    (byMonth[key] ??= []).add(row);
  }
  final keys = byMonth.keys.toList()
    ..sort((a, b) {
      if (a == null) return b == null ? 0 : 1;
      if (b == null) return -1;
      final year = b.$1.compareTo(a.$1);
      return year != 0 ? year : b.$2.compareTo(a.$2);
    });
  return [
    for (final key in keys)
      LibrarySection(
        year: key?.$1,
        month: key?.$2,
        rows: List.unmodifiable(byMonth[key]!),
      ),
  ];
}
