// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

/// Whose review the screen shows: the user's own game, or a game a student
/// shares with the user as their teacher ([teacherLinkId] set). A teacher's
/// review is read-only: no analysing, no coach chat, no ratings, nothing
/// recorded for the student.
@immutable
class ReviewTarget {
  const ReviewTarget(this.gameId, {this.teacherLinkId});

  final String gameId;
  final String? teacherLinkId;

  bool get isTeacher => teacherLinkId != null;

  @override
  bool operator ==(Object other) =>
      other is ReviewTarget &&
      other.gameId == gameId &&
      other.teacherLinkId == teacherLinkId;

  @override
  int get hashCode => Object.hash(gameId, teacherLinkId);

  @override
  String toString() => 'ReviewTarget($gameId, teacher: $teacherLinkId)';
}
