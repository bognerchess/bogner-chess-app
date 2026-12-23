// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import XCTest

@testable import Runner

/// The pure parts of `PushHandler`: what of a payload reaches Dart, and which
/// APNs environment a build reports.
class PushHandlerTests: XCTestCase {
  func testOnlyTheThreeKnownStringKeysAreForwarded() {
    let userInfo: [AnyHashable: Any] = [
      "aps": ["alert": ["title-loc-key": "PUSH_ANALYSIS_READY_TITLE"], "sound": "default"],
      "type": "analysis_ready",
      "gameId": "game-1",
      "jobId": "job-1",
      "note": "free text",
    ]
    XCTAssertEqual(
      PushHandler.payload(from: userInfo),
      ["type": "analysis_ready", "gameId": "game-1", "jobId": "job-1"])
  }

  func testValuesThatAreNotShortStringsAreLeftOut() {
    let userInfo: [AnyHashable: Any] = [
      "type": 7,
      "gameId": String(repeating: "x", count: 257),
      "jobId": ["nested": true],
    ]
    XCTAssertEqual(PushHandler.payload(from: userInfo), [:])
  }

  func testNoBannerForWhatIsOnScreen() {
    func shown(_ payload: [String: String], game: String? = nil, contactGame: String? = nil)
      -> Bool
    {
      return PushHandler.showsBanner(
        payload: payload, visibleGameId: game, visibleContactGameId: contactGame)
    }
    // The analysis of the game under review.
    XCTAssertFalse(shown(["type": "analysis_ready", "gameId": "g1"], game: "g1"))
    XCTAssertTrue(shown(["type": "analysis_ready", "gameId": "g1"], game: "g2"))
    XCTAssertTrue(shown(["type": "analysis_ready", "gameId": "g1"]))
    XCTAssertTrue(shown(["type": "analysis_ready"]))
    // Anything about the contact game that is open.
    for type in ["contact_game_move", "contact_draw_offer", "contact_game_ended",
      "contact_challenge_accepted", "contact_challenge"]
    {
      XCTAssertFalse(shown(["type": type, "id": "c1"], contactGame: "c1"), type)
      XCTAssertTrue(shown(["type": type, "id": "c1"], contactGame: "c2"), type)
      XCTAssertTrue(shown(["type": type, "id": "c1"]), type)
      XCTAssertTrue(shown(["type": type], contactGame: "c1"), type)
    }
    // A live challenge has the app's own banner, whatever is on screen.
    XCTAssertFalse(shown(["type": "contact_live_challenge", "id": "c1"]))
    // The ids are of different kinds: a review does not hide a contact game.
    XCTAssertTrue(shown(["type": "contact_game_move", "id": "g1"], game: "g1"))
    // Contacts themselves, and everything else, are shown.
    XCTAssertTrue(shown(["type": "contact_request", "id": "c1"], contactGame: "c1"))
    XCTAssertTrue(shown(["type": "game_message", "gameId": "g1"], game: "g1"))
    XCTAssertTrue(shown([:]))
  }

  func testTheProfileWinsOverTheConfiguredEnvironment() {
    XCTAssertEqual(
      PushHandler.environmentName(profile: "development", configured: "production"), "SANDBOX")
    XCTAssertEqual(
      PushHandler.environmentName(profile: "production", configured: "development"),
      "PRODUCTION")
    XCTAssertEqual(PushHandler.environmentName(profile: nil, configured: "production"), "PRODUCTION")
    XCTAssertEqual(PushHandler.environmentName(profile: nil, configured: "development"), "SANDBOX")
  }

  func testApsEnvironmentIsReadFromAProfile() {
    let profile = """
      garbage<?xml version="1.0"?><plist><dict>
      <key>Entitlements</key><dict>
      <key>application-identifier</key><string>TEAM.com.bognerchess.mobile</string>
      <key>aps-environment</key>
      <string>development</string>
      </dict></dict></plist>garbage
      """
    XCTAssertEqual(PushHandler.apsEnvironment(inProfile: profile), "development")
    XCTAssertNil(PushHandler.apsEnvironment(inProfile: "<key>get-task-allow</key><true/>"))
    XCTAssertNil(
      PushHandler.apsEnvironment(
        inProfile: "<key>aps-environment</key><true/><key>x</key><string>production</string>"))
  }

  func testTheBuildDeclaresItsEnvironment() {
    // $(APS_ENVIRONMENT) from the xcconfig files, expanded into Info.plist.
    let configured =
      Bundle.main.object(forInfoDictionaryKey: PushHandler.environmentInfoKey) as? String
    XCTAssertTrue(["development", "production"].contains(configured ?? ""))
  }
}
