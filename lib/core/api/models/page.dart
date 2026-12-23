// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// One page of a list the server pages: the items, whether more follow and
/// the cursor to ask for them with.
class ResultPage<T> {
  const ResultPage({
    required this.items,
    required this.hasNextPage,
    this.endCursor,
    this.totalCount,
  });

  final List<T> items;
  final bool hasNextPage;
  final String? endCursor;

  /// All items of the list; null when the server does not say.
  final int? totalCount;
}
