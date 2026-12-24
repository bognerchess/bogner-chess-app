// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// The scaffold every screen uses. Keeps titles, back buttons and insets the
/// same everywhere.
///
/// Two kinds of screen, as on iOS: a pushed screen has a small centred title
/// in the bar and a back chevron; a tab's root screen ([largeTitle]) has an
/// empty bar (only its actions) and the title large in Newsreader at the top
/// of the content, like the headlines of bognerchess.com.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomBar,
    this.largeTitle = false,
    this.eyebrow,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  /// Pinned below the body, for example a primary action within thumb reach.
  final Widget? bottomBar;

  /// The title large above the content instead of small in the bar.
  final bool largeTitle;

  /// Small gold capitals above a large title.
  final String? eyebrow;

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (largeTitle) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            // The dots of a capital umlaut ("Übersicht") reach above the line
            // box; without the gap the bar, painted on top, cuts them off.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page + 4,
              AppSpacing.xs,
              AppSpacing.page,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow case final eyebrow?)
                  Text(eyebrow.toUpperCase(), style: AppText.eyebrow(context)),
                Semantics(
                  header: true,
                  child: Text(title, style: AppText.serif(context, 34)),
                ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      );
    } else {
      content = body;
    }
    return Scaffold(
      appBar: AppBar(
        title: largeTitle ? null : Text(title),
        toolbarHeight: largeTitle && (actions?.isEmpty ?? true) ? 8 : null,
        actions: actions,
      ),
      body: SafeArea(child: content),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomBar == null
          ? null
          : SafeArea(child: bottomBar!),
    );
  }
}
