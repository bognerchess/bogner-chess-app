// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/coach_usage_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tokens and cost of the coach for one game; null when the server does not
/// show them to this user, and also when it cannot be reached (the numbers
/// are a nice-to-have, never an error on screen).
final coachUsageProvider = FutureProvider.autoDispose
    .family<CoachUsage?, String>((ref, gameId) async {
      try {
        final usage = await ref.watch(coachUsageApiProvider).usage(gameId);
        return usage == null || usage.isEmpty ? null : usage;
      } on ApiError {
        return null;
      }
    });
