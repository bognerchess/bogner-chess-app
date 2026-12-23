// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Choosing a bot's opening: a family, then (optionally) a narrower choice,
/// either a variation with all its lines or one line pinned.
library;

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/bots/domain/opening_book.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// What the bot plays: the lines under [opening], or just that line.
@immutable
class OpeningChoice {
  const OpeningChoice(this.opening, {this.only = false});

  final String opening;
  final bool only;
}

/// A family from [book]; [yours] (from the user's games) come first.
Future<String?> pickFamily(
  BuildContext context,
  OpeningBook book, {
  List<String> yours = const [],
}) {
  final known = book.families.toSet();
  final mine = [
    for (final f in yours)
      if (known.contains(f)) f,
  ];
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      builder: (context) => _Picker<String>(
        title: context.l10n.botOpening,
        sections: [
          if (mine.isNotEmpty)
            (context.l10n.botYourOpenings, [for (final f in mine) _Item(f, f)]),
          (
            context.l10n.botAllOpenings,
            [for (final f in book.families) _Item(f, f)],
          ),
        ],
      ),
    ),
  );
}

/// A narrower choice inside [family]: all its lines, a variation with its
/// lines, or one line only.
Future<OpeningChoice?> pickLine(
  BuildContext context,
  OpeningBook book,
  String family,
) {
  final l10n = context.l10n;
  final prefix = '$family: ';
  String short(String name) =>
      name.startsWith(prefix) ? name.substring(prefix.length) : name;
  final names = book.lineNamesOf(family);
  final variations = {
    for (final v in book.variationsOf(family))
      if (names.any((n) => n.startsWith('$v,'))) v,
  };
  final items = <_Item<OpeningChoice>>[
    _Item(l10n.botLinesAll(family), OpeningChoice(family)),
    for (final name in names) ...[
      if (variations.contains(name))
        _Item(l10n.botLinesAll(short(name)), OpeningChoice(name)),
      _Item(
        short(name),
        OpeningChoice(name, only: true),
        hint: l10n.botLineOnly,
      ),
    ],
  ];
  return Navigator.of(context).push<OpeningChoice>(
    MaterialPageRoute(
      builder: (context) => _Picker<OpeningChoice>(
        title: family,
        sections: [(l10n.botLines, items)],
      ),
    ),
  );
}

class _Item<T> {
  const _Item(this.label, this.value, {this.hint});

  final String label;
  final T value;
  final String? hint;
}

class _Picker<T> extends StatefulWidget {
  const _Picker({required this.title, required this.sections});

  final String title;
  final List<(String, List<_Item<T>>)> sections;

  @override
  State<_Picker<T>> createState() => _PickerState<T>();
}

class _PickerState<T> extends State<_Picker<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _query.toLowerCase();
    final rows = <Widget>[];
    for (final (heading, items) in widget.sections) {
      final shown = [
        for (final item in items)
          if (item.label.toLowerCase().contains(query)) item,
      ];
      if (shown.isEmpty) continue;
      rows.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.xs,
          ),
          child: Text(heading, style: theme.textTheme.titleSmall),
        ),
      );
      for (final item in shown) {
        rows.add(
          ListTile(
            title: Text(item.label),
            subtitle: item.hint == null ? null : Text(item.hint!),
            onTap: () => Navigator.of(context).pop(item.value),
          ),
        );
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: TextField(
              autocorrect: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(CupertinoIcons.search),
                hintText: context.l10n.botOpeningSearch,
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Expanded(child: ListView(children: rows)),
        ],
      ),
    );
  }
}
