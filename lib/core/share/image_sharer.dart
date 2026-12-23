// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the system share sheet with one PNG and, if given, a text. Completes
/// when the sheet closes. [origin] is the tapped button in global
/// coordinates: the iPad anchors its popover there.
typedef ImageSharer = Future<void> Function({
  required Uint8List png,
  String? text,
  Rect? origin,
});

/// The method channel served by `ios/Runner/ShareSheet.swift`. It hands iOS
/// the picture as an image, not as a file, so "Save Image" stays in the
/// sheet next to the text.
const shareChannelName = 'com.bognerchess.mobile/share';

/// Widgets read this provider, so tests override it and never reach the
/// platform.
final imageSharerProvider = Provider<ImageSharer>((ref) {
  const channel = MethodChannel(shareChannelName);
  return ({required png, text, origin}) =>
      channel.invokeMethod<void>('shareImage', {
        'png': png,
        'text': ?text,
        if (origin != null)
          'origin': [origin.left, origin.top, origin.width, origin.height],
      });
});
