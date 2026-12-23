// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What Apple's sign-in sheet hands over. The code is good for five minutes
/// and one use. Name and e-mail come only with the very first authorization
/// of an Apple ID for this app, so they travel with that one exchange.
@immutable
class AppleCredential {
  const AppleCredential({
    required this.authorizationCode,
    this.givenName,
    this.familyName,
    this.email,
  });

  final String authorizationCode;
  final String? givenName;
  final String? familyName;
  final String? email;

  /// The `user_profile` of the token exchange (the Keycloak Apple extension's
  /// format), or null when Apple sent nothing to pass on.
  String? get userProfile {
    if (givenName == null && familyName == null && email == null) return null;
    return jsonEncode({
      'name': {'firstName': ?givenName, 'lastName': ?familyName},
      'email': ?email,
    });
  }

  // Never print the code, a name or an address.
  @override
  String toString() => 'AppleCredential(***)';
}

enum AppleSignInFailure {
  /// No Apple ID is signed in on the device.
  notSignedIn,

  /// Anything else the system reported.
  failed,
}

class AppleSignInException implements Exception {
  const AppleSignInException(this.failure, [this.detail]);

  final AppleSignInFailure failure;

  /// iOS's error number and underlying error, for the banner and logs.
  final String? detail;

  @override
  String toString() => 'AppleSignInException(${failure.name}, $detail)';
}

/// Apple's own sign-in sheet (`AuthenticationServices`), no browser.
abstract interface class AppleSignIn {
  /// Null when the user closed the sheet. Throws [AppleSignInException].
  Future<AppleCredential?> signIn();
}

/// [AppleSignIn] over the method channel of `ios/Runner/AppleSignInHandler.swift`.
class ChannelAppleSignIn implements AppleSignIn {
  const ChannelAppleSignIn();

  static const _channel = MethodChannel('com.bognerchess.mobile/apple_sign_in');

  @override
  Future<AppleCredential?> signIn() async {
    final Map<Object?, Object?>? answer;
    try {
      answer = await _channel.invokeMapMethod<Object?, Object?>('signIn');
    } on PlatformException catch (e) {
      if (e.code == 'canceled') return null;
      throw AppleSignInException(
        e.code == 'notSignedIn'
            ? AppleSignInFailure.notSignedIn
            : AppleSignInFailure.failed,
        e.message,
      );
    }
    final code = answer?['authorizationCode'];
    if (code is! String || code.isEmpty) {
      throw const AppleSignInException(AppleSignInFailure.failed);
    }
    return AppleCredential(
      authorizationCode: code,
      givenName: answer!['givenName'] as String?,
      familyName: answer['familyName'] as String?,
      email: answer['email'] as String?,
    );
  }
}
