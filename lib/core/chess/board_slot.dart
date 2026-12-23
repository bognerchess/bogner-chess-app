// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A centred square for a board in a scrolling page.
///
/// As wide as the page, but never more than [heightShare] of the screen
/// height, so on an iPad (and in landscape) the controls under the board stay
/// on screen. On a phone in portrait the width is always the smaller value.
class BoardSlot extends StatelessWidget {
  const BoardSlot({super.key, required this.child});

  static const heightShare = 0.6;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cap = MediaQuery.sizeOf(context).height * heightShare;
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: SizedBox.square(
          dimension: math.min(constraints.maxWidth, cap),
          child: child,
        ),
      ),
    );
  }
}
