// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/page.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:material_ui/material_ui.dart';

/// A list the server pages, as a sliver: the first page loads at once, the
/// next one when the end of the list scrolls into view. Give it a new [key]
/// to start over (another scope, another filter).
class PagedSliver<T> extends StatefulWidget {
  const PagedSliver({
    required this.load,
    required this.itemBuilder,
    this.empty,
    super.key,
  });

  /// One page after the cursor; null asks for the first.
  final Future<ResultPage<T>> Function(String? after) load;
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Shown when the list has no items at all.
  final Widget? empty;

  @override
  State<PagedSliver<T>> createState() => _PagedSliverState<T>();
}

class _PagedSliverState<T> extends State<PagedSliver<T>> {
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
  Widget build(BuildContext context) {
    if (_items.isEmpty && !_hasMore && _error == null) {
      return SliverToBoxAdapter(child: widget.empty ?? const SizedBox.shrink());
    }
    final trailing = _hasMore || _error != null;
    return SliverList.builder(
      itemCount: _items.length + (trailing ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < _items.length) {
          return widget.itemBuilder(context, _items[index], index);
        }
        if (_error != null) {
          return ErrorRetry(onRetry: () => unawaited(_loadMore()));
        }
        // The last row asks for the next page as it comes into view.
        if (!_loading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_loadMore());
          });
        }
        return const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
