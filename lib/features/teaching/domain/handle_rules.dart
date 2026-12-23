// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/models/teaching_models.dart';

/// The username rules the server applies, checked while typing so the form
/// can say what is wrong before saving. The server stays the judge: it also
/// knows the reserved names and who has a name already.
abstract final class HandleRules {
  static const int minLength = 3;
  static const int maxLength = 20;
  static const int displayNameMaxLength = 40;

  static final RegExp _allowed = RegExp(r'^[a-z0-9_]+$');
  static final RegExp _letter = RegExp('^[a-z]');

  /// What the server stores: trimmed, lower case.
  static String normalize(String input) => input.trim().toLowerCase();

  /// Why [handle] (already normalized) breaks a rule; null when it keeps
  /// them all.
  static HandleInvalidReason? check(String handle) {
    if (handle.length < minLength) return HandleInvalidReason.tooShort;
    if (handle.length > maxLength) return HandleInvalidReason.tooLong;
    if (!_allowed.hasMatch(handle)) return HandleInvalidReason.characters;
    if (!_letter.hasMatch(handle)) return HandleInvalidReason.start;
    return null;
  }
}
