// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/nearby/native_nearby_discovery.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Phones close by that show the same screen: each one announces a username
/// and display name and hears the others'. Nothing else is exchanged.
abstract interface class NearbyDiscovery {
  /// Announces [handle] and [displayName] and reports the others until the
  /// subscription is cancelled. A failure arrives as [NearbyFailed].
  Stream<NearbyEvent> discover({
    required String handle,
    required String displayName,
  });
}

sealed class NearbyEvent {
  const NearbyEvent();
}

/// Someone announcing [handle]; [id] names this announcement until
/// [NearbyLost]. The same person can be found under more than one id.
@immutable
class NearbyFound extends NearbyEvent {
  const NearbyFound({
    required this.id,
    required this.handle,
    required this.displayName,
  });

  final int id;
  final String handle;
  final String displayName;
}

@immutable
class NearbyLost extends NearbyEvent {
  const NearbyLost(this.id);

  final int id;
}

/// Announcing or listening could not start, e.g. local network not allowed.
class NearbyFailed extends NearbyEvent {
  const NearbyFailed({this.unsupported = false});

  /// No nearby search on this platform.
  final bool unsupported;
}

/// Every platform without an implementation.
class UnsupportedNearbyDiscovery implements NearbyDiscovery {
  const UnsupportedNearbyDiscovery();

  @override
  Stream<NearbyEvent> discover({
    required String handle,
    required String displayName,
  }) => Stream.value(const NearbyFailed(unsupported: true));
}

final nearbyDiscoveryProvider = Provider<NearbyDiscovery>(
  (ref) => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
      ? const NativeNearbyDiscovery()
      : const UnsupportedNearbyDiscovery(),
);
