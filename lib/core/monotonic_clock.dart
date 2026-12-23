// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Time since an arbitrary start that never jumps: what the live clocks of
/// Play count with. The device's wall clock may be wrong or be set while a
/// game runs; this one only moves forward. Tests replace it.
typedef MonotonicClock = Duration Function();

final monotonicClockProvider = Provider<MonotonicClock>((ref) {
  final stopwatch = Stopwatch()..start();
  return () => stopwatch.elapsed;
});
