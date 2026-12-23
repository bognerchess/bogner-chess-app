// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Invite codes: 6 characters of A-Z and 2-9 without I and O, made by the
/// server. The website copies the invite link to the clipboard before it
/// opens the App Store, so the app finds the code there after installing.
abstract final class InviteCodes {
  static const int length = 6;

  static final RegExp _code = RegExp(r'^[A-HJ-NP-Z2-9]{6}$');
  static final RegExp _inLink = RegExp(
    r'[?&]i=([A-Za-z0-9]{6})(?![A-Za-z0-9])',
  );

  /// The code in [text]: an invite link (`…/app?i=K7QX2M`) or the bare code,
  /// any case. Null when there is none.
  static String? find(String? text) {
    if (text == null) return null;
    final candidate = (_inLink.firstMatch(text)?.group(1) ?? text.trim())
        .toUpperCase();
    return _code.hasMatch(candidate) ? candidate : null;
  }
}
