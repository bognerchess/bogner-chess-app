// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import AuthenticationServices
import Flutter
import UIKit

/// Sign in with Apple through the system sheet, without a browser
/// (`lib/core/auth/apple_sign_in.dart`).
///
/// `signIn` answers with `authorizationCode` and, when Apple sends them (only
/// on the very first authorization of this Apple ID for the app),
/// `givenName`, `familyName` and `email`. The code is good for five minutes
/// and for one use; the app hands it straight to Keycloak. Errors carry a
/// code only: `canceled` (the user closed the sheet), `notSignedIn` (no
/// Apple ID on the device, also the simulator's usual answer), `failed`.
final class AppleSignInHandler: NSObject {
  static let channelName = "com.bognerchess.mobile/apple_sign_in"

  /// The request in flight. iOS shows one sheet at a time; a second call
  /// while the first is open fails with `busy`.
  private static var current: AppleSignInHandler?

  private let result: FlutterResult

  private init(result: @escaping FlutterResult) {
    self.result = result
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: channelName, binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "signIn" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard current == nil else {
        result(FlutterError(code: "busy", message: nil, details: nil))
        return
      }
      let handler = AppleSignInHandler(result: result)
      current = handler
      handler.start()
    }
  }

  private func start() {
    let request = ASAuthorizationAppleIDProvider().createRequest()
    request.requestedScopes = [.fullName, .email]
    let controller = ASAuthorizationController(authorizationRequests: [request])
    controller.delegate = self
    controller.presentationContextProvider = self
    controller.performRequests()
  }

  private func finish(_ value: Any?) {
    result(value)
    AppleSignInHandler.current = nil
  }

  /// `detail` is iOS's error code and its underlying error (domain and
  /// number only), shown in the banner so a failure can be told apart.
  private func fail(_ code: String, detail: String? = nil) {
    finish(FlutterError(code: code, message: detail, details: nil))
  }
}

extension AppleSignInHandler: ASAuthorizationControllerDelegate {
  func authorizationController(
    controller: ASAuthorizationController,
    didCompleteWithAuthorization authorization: ASAuthorization
  ) {
    guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
      let codeData = credential.authorizationCode,
      let code = String(data: codeData, encoding: .utf8)
    else {
      fail("failed")
      return
    }
    var answer: [String: Any] = ["authorizationCode": code]
    if let given = credential.fullName?.givenName, !given.isEmpty {
      answer["givenName"] = given
    }
    if let family = credential.fullName?.familyName, !family.isEmpty {
      answer["familyName"] = family
    }
    if let email = credential.email, !email.isEmpty {
      answer["email"] = email
    }
    finish(answer)
  }

  func authorizationController(
    controller: ASAuthorizationController, didCompleteWithError error: Error
  ) {
    let ns = error as NSError
    var detail = "\(ns.code)"
    if let underlying = ns.userInfo[NSUnderlyingErrorKey] as? NSError {
      detail += " \(underlying.domain) \(underlying.code)"
    }
    switch (error as? ASAuthorizationError)?.code {
    case .canceled?:
      fail("canceled")
    case .unknown?:
      // What iOS answers when no Apple ID is signed in on the device, but
      // also for other failures after the sheet; the detail tells them apart.
      fail("notSignedIn", detail: detail)
    default:
      fail("failed", detail: detail)
    }
  }
}

extension AppleSignInHandler: ASAuthorizationControllerPresentationContextProviding {
  func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    return scenes.flatMap(\.windows).first { $0.isKeyWindow } ?? ASPresentationAnchor()
  }
}
