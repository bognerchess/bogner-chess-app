// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import Flutter
import MultipeerConnectivity

/// "In der Nähe" (`lib/core/nearby/native_nearby_discovery.dart`): phones
/// that both show the screen see each other's username, over Bluetooth and
/// Wi-Fi, without the internet.
///
/// - Listening on the event channel with `{handle, displayName}` advertises
///   them as the discovery info and browses for others; cancelling stops
///   both. No session is opened and nothing else is sent.
/// - Events: `{type: found, id, handle, displayName}`, `{type: lost, id}`,
///   `{type: error}`. `id` names one advertiser for this run; the same
///   person can show up under more than one (a second phone, a restart).
final class NearbyHandler: NSObject, FlutterStreamHandler {
  static let eventsChannelName = "com.bognerchess.mobile/nearby"
  static let shared = NearbyHandler()

  /// Also in Info.plist (`NSBonjourServices`).
  private static let serviceType = "bogner-teach"

  private var sink: FlutterEventSink?
  private var me: MCPeerID?
  private var advertiser: MCNearbyServiceAdvertiser?
  private var browser: MCNearbyServiceBrowser?
  private var ids: [MCPeerID: Int] = [:]
  private var nextId = 0

  static func register(with registrar: FlutterPluginRegistrar) {
    let events = FlutterEventChannel(name: eventsChannelName, binaryMessenger: registrar.messenger())
    events.setStreamHandler(shared)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink)
    -> FlutterError?
  {
    stop()
    let args = arguments as? [String: Any] ?? [:]
    guard let handle = args["handle"] as? String, !handle.isEmpty,
      let displayName = args["displayName"] as? String
    else {
      return FlutterError(code: "arguments", message: "handle and displayName", details: nil)
    }
    sink = events
    // The handle is short ASCII, well inside the 63 bytes a peer name may have.
    let me = MCPeerID(displayName: handle)
    self.me = me
    let advertiser = MCNearbyServiceAdvertiser(
      peer: me, discoveryInfo: ["h": handle, "n": displayName], serviceType: Self.serviceType)
    advertiser.delegate = self
    advertiser.startAdvertisingPeer()
    self.advertiser = advertiser
    let browser = MCNearbyServiceBrowser(peer: me, serviceType: Self.serviceType)
    browser.delegate = self
    browser.startBrowsingForPeers()
    self.browser = browser
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    stop()
    return nil
  }

  private func stop() {
    advertiser?.stopAdvertisingPeer()
    advertiser?.delegate = nil
    advertiser = nil
    browser?.stopBrowsingForPeers()
    browser?.delegate = nil
    browser = nil
    me = nil
    ids = [:]
    sink = nil
  }

  private func send(_ event: [String: Any]) {
    DispatchQueue.main.async { [weak self] in self?.sink?(event) }
  }
}

extension NearbyHandler: MCNearbyServiceBrowserDelegate {
  func browser(
    _ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID,
    withDiscoveryInfo info: [String: String]?
  ) {
    DispatchQueue.main.async { [self] in
      guard browser === self.browser, peerID != me,
        let handle = info?["h"], !handle.isEmpty
      else { return }
      let id = ids[peerID] ?? {
        nextId += 1
        ids[peerID] = nextId
        return nextId
      }()
      sink?(["type": "found", "id": id, "handle": handle, "displayName": info?["n"] ?? ""])
    }
  }

  func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
    DispatchQueue.main.async { [self] in
      guard browser === self.browser, let id = ids.removeValue(forKey: peerID) else { return }
      sink?(["type": "lost", "id": id])
    }
  }

  func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
    send(["type": "error"])
  }
}

extension NearbyHandler: MCNearbyServiceAdvertiserDelegate {
  /// Nobody is ever invited: nothing but the discovery info is exchanged.
  func advertiser(
    _ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID,
    withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void
  ) {
    invitationHandler(false, nil)
  }

  func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error)
  {
    send(["type": "error"])
  }
}
