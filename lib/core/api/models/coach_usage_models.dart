// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter/foundation.dart';

/// Model tokens and estimated cost of one part of the coach's work.
@immutable
class CoachUsagePart {
  const CoachUsagePart({
    required this.tokensIn,
    required this.tokensOut,
    this.costUsd,
    this.modelId,
  });

  final int tokensIn;
  final int tokensOut;

  /// Estimated USD at the model's list price; null when not known.
  final double? costUsd;
  final String? modelId;
}

/// What the coach's work on one game used: the analysis and the chat.
@immutable
class CoachUsage {
  const CoachUsage({this.analysis, this.chat, this.chatAnswers = 0});

  final CoachUsagePart? analysis;
  final CoachUsagePart? chat;
  final int chatAnswers;

  bool get isEmpty => analysis == null && chat == null;
}
