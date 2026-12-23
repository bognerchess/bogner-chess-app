// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:math' as math;

import 'package:bogner_chess/core/api/models/contact_game_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:flutter/foundation.dart';

/// The clocks of a live game at one moment.
@immutable
class ClockReading {
  const ClockReading({
    required this.white,
    required this.black,
    required this.running,
    required this.firstMoveLeft,
  });

  final Duration white;
  final Duration black;
  final PlayerColor? running;

  /// Before the clocks start: what the side to move has left for its first
  /// move.
  final Duration? firstMoveLeft;

  Duration of(PlayerColor side) => side == PlayerColor.white ? white : black;
}

/// The clocks at the monotonic time [now]. The server's values are as of
/// the arrival ([LiveClock.receivedAt]); only the running side has lost the
/// time since, and the first-move countdown runs down the same way. Nothing
/// goes below zero: the server decides the loss on time.
ClockReading readLiveClock(LiveClock clock, Duration now) {
  final elapsed = now > clock.receivedAt
      ? now - clock.receivedAt
      : Duration.zero;
  Duration left(int ms, bool running) {
    final value =
        Duration(milliseconds: ms) - (running ? elapsed : Duration.zero);
    return value.isNegative ? Duration.zero : value;
  }

  return ClockReading(
    white: left(clock.whiteRemainingMs, clock.runningSide == PlayerColor.white),
    black: left(clock.blackRemainingMs, clock.runningSide == PlayerColor.black),
    running: clock.runningSide,
    firstMoveLeft: switch (clock.firstMoveMsLeft) {
      final ms? => left(ms, true),
      null => null,
    },
  );
}

/// "3:00", "1:05:00", and with tenths under ten seconds: "0:09.4".
String formatClock(Duration left) {
  final ms = math.max(0, left.inMilliseconds);
  if (ms < 10000) {
    return '0:0${ms ~/ 1000}.${ms % 1000 ~/ 100}';
  }
  final seconds = ms ~/ 1000;
  final h = seconds ~/ 3600;
  final m = seconds % 3600 ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// Whether [left] is low enough to be shown as a warning: under a tenth of
/// the starting time, at least 10 s and at most a minute.
bool isLowTime(Duration left, int initialMs) {
  final threshold = (initialMs ~/ 10).clamp(10000, 60000);
  return left.inMilliseconds < threshold;
}

/// The whole seconds of a countdown, rounded up: "30" until it reaches 29.
int countdownSeconds(Duration left) =>
    left <= Duration.zero ? 0 : (left.inMilliseconds + 999) ~/ 1000;

/// "3 + 2": minutes each and seconds added per move.
String timeControlLabel(ContactTimeControl control) =>
    '${control.minutes} + ${control.incrementSeconds}';
