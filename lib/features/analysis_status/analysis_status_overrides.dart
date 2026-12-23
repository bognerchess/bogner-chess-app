// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/push/push_hooks.dart';
import 'package:bogner_chess/features/analysis_status/domain/workflow_tracker_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// What `main.dart` puts into the root `ProviderContainer`: an "analysis
/// ready" push fetches the result at once, so the review shows the coach when
/// the notification arrives, not at the tracker's next poll.
final List<Override> analysisStatusOverrides = [
  analysisReadyListenerProvider.overrideWith(TrackerAnalysisReadyListener.new),
];

class TrackerAnalysisReadyListener implements AnalysisReadyListener {
  TrackerAnalysisReadyListener(this._ref);

  final Ref _ref;

  @override
  void refreshNow({String? gameId, String? jobId}) {
    final tracker = _ref.read(workflowTrackerProvider);
    // A game this device is watching is polled with the others. Any other
    // (started on another device, or already let go of) is fetched once.
    if (gameId == null || tracker.isTracking(gameId)) {
      unawaited(tracker.refreshNow());
    } else {
      unawaited(tracker.syncArtifacts(gameId));
    }
  }
}
