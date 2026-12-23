// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/nearby/nearby_discovery.dart';
import 'package:flutter/services.dart';

/// MultipeerConnectivity in the iOS app (`ios/Runner/NearbyHandler.swift`):
/// listening starts announcing and searching, cancelling stops both.
class NativeNearbyDiscovery implements NearbyDiscovery {
  const NativeNearbyDiscovery({
    this.events = const EventChannel('com.bognerchess.mobile/nearby'),
  });

  final EventChannel events;

  @override
  Stream<NearbyEvent> discover({
    required String handle,
    required String displayName,
  }) => events
      .receiveBroadcastStream({'handle': handle, 'displayName': displayName})
      .transform(
        StreamTransformer<Object?, NearbyEvent>.fromHandlers(
          handleData: (event, sink) {
            if (eventOf(event) case final known?) sink.add(known);
          },
          // A platform error (e.g. bad arguments) is a failure like any other.
          handleError: (_, _, sink) => sink.add(const NearbyFailed()),
        ),
      );

  /// One native event, or null for anything unknown.
  static NearbyEvent? eventOf(Object? event) {
    if (event is! Map) return null;
    final id = event['id'];
    return switch (event['type']) {
      'found' when id is int && event['handle'] is String => NearbyFound(
        id: id,
        handle: event['handle'] as String,
        displayName: event['displayName'] is String
            ? event['displayName'] as String
            : '',
      ),
      'lost' when id is int => NearbyLost(id),
      'error' => const NearbyFailed(),
      _ => null,
    };
  }
}
