// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/page.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:material_ui/material_ui.dart';

/// A list the server pages, inside a card or another list (where a sliver
/// does not fit): the first page loads at once, the next one on "Show
/// more". Give it a new [key] to start over.
class PagedColumn<T> extends StatefulWidget {
  const PagedColumn({required this.load, required this.itemBuilder, super.key});

  /// One page after the cursor; null asks for the first.
  final Future<ResultPage<T>> Function(String? after) load;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  State<PagedColumn<T>> createState() => _PagedColumnState<T>();
}

class _PagedColumnState<T> extends State<PagedColumn<T>> {
  final List<T> _items = [];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_loadMore());
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.load(_cursor);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _cursor = page.endCursor;
        _hasMore = page.hasNextPage && page.endCursor != null;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final item in _items) widget.itemBuilder(context, item),
      if (_error != null)
        ErrorRetry(onRetry: () => unawaited(_loadMore()))
      else if (_loading)
        const Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (_hasMore)
        Center(
          child: TextButton(
            onPressed: () => unawaited(_loadMore()),
            child: Text(context.l10n.listShowMore),
          ),
        ),
    ],
  );
}
