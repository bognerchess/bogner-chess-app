// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// FIDE did not answer: offline, a timeout, or an error page.
class FideUnavailable implements Exception {
  const FideUnavailable(this.reason);

  final String reason;

  @override
  String toString() => 'FideUnavailable: $reason';
}

/// Players on the FIDE rating list, asked from the phone. FIDE has no API;
/// its ratings site answers its own search box with an HTML table, by name
/// ("Mangasaryan", "Mangasaryan Arsen", "Mangasaryan, Arsen") or by FIDE id.
/// The site does not answer our server, so the app asks it directly. Only
/// the typed text goes to FIDE.
class FideSearch {
  FideSearch(this._client);

  final http.Client _client;

  static final Uri _endpoint = Uri.https(
    'ratings.fide.com',
    '/incl_search_l.php',
  );

  static const Duration timeout = Duration(seconds: 15);

  /// FIDE finds nothing for less.
  static const int minLength = 3;

  /// Rows kept from one search.
  static const int maxResults = 30;

  /// Matches for [query]; empty below [minLength]. Throws [FideUnavailable].
  Future<List<FidePlayer>> search(String query) async {
    final text = query.trim();
    if (text.length < minLength) return const [];
    final http.Response response;
    try {
      response = await _client
          .get(
            _endpoint.replace(queryParameters: {'search': text, 'simple': '1'}),
            // The site answers only requests that look like its own page's.
            headers: const {'X-Requested-With': 'XMLHttpRequest'},
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const FideUnavailable('timeout');
    } on http.ClientException catch (error) {
      throw FideUnavailable(error.message);
    }
    if (response.statusCode != 200) {
      throw FideUnavailable('HTTP ${response.statusCode}');
    }
    return parseFideSearch(response.body);
  }
}

final fideSearchProvider = Provider<FideSearch>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return FideSearch(client);
});

final _rows = RegExp(r'<tr>(.*?)</tr>', dotAll: true, caseSensitive: false);
final _cells = RegExp(
  r'<td[^>]*>(.*?)</td>',
  dotAll: true,
  caseSensitive: false,
);
final _tags = RegExp('<[^>]+>');
final _spaces = RegExp(r'\s+');
final _entities = RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);');
const _named = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
};

/// The entities FIDE's table uses: numeric ones and the few named ones.
String _unescape(String text) => text.replaceAllMapped(_entities, (m) {
  final entity = m.group(1)!;
  final code = entity.startsWith('#x')
      ? int.tryParse(entity.substring(2), radix: 16)
      : entity.startsWith('#')
      ? int.tryParse(entity.substring(1))
      : null;
  if (code != null) return String.fromCharCode(code);
  return _named[entity] ?? m.group(0)!;
});

/// The rows of FIDE's results table, at most [FideSearch.maxResults]. The
/// columns: FIDE id, name ("Last, First"), title, trainer title, federation,
/// standard, rapid and blitz rating, birth year.
List<FidePlayer> parseFideSearch(String html) {
  String text(String cell) =>
      _unescape(cell.replaceAll(_tags, ' ')).replaceAll(_spaces, ' ').trim();
  int? number(String cell) => switch (int.tryParse(text(cell))) {
    final n? when n > 0 => n,
    _ => null,
  };
  String? orNull(String value) => value.isEmpty ? null : value;

  final players = <FidePlayer>[];
  for (final row in _rows.allMatches(html)) {
    final cells = [
      for (final cell in _cells.allMatches(row.group(1)!)) cell.group(1)!,
    ];
    if (cells.length < 9) continue;
    final fideId = int.tryParse(text(cells[0]));
    final name = text(cells[1]);
    if (fideId == null || name.isEmpty) continue;
    final comma = name.indexOf(',');
    final last = comma < 0 ? name : name.substring(0, comma).trim();
    players.add(
      FidePlayer(
        fideId: fideId,
        firstName: comma < 0 ? '' : name.substring(comma + 1).trim(),
        lastName: last.isEmpty ? name : last,
        title: orNull(text(cells[2])),
        federation: orNull(text(cells[4])),
        standardRating: number(cells[5]),
        rapidRating: number(cells[6]),
        blitzRating: number(cells[7]),
        birthYear: number(cells[8]),
      ),
    );
    if (players.length == FideSearch.maxResults) break;
  }
  return players;
}
