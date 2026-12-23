// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_client.dart';
import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/generated/operations/email_account.graphql.dart';
import 'package:bogner_chess/core/api/generated/schema.graphql.dart';
import 'package:bogner_chess/core/api/mappers/mutation_error.dart';
import 'package:bogner_chess/core/api/models/email_account_models.dart';

export 'package:bogner_chess/core/api/models/email_account_models.dart';

/// E-mail accounts without a browser. [signUp] and [requestPasswordReset] go
/// out without a token ([anonymousOperations]); signing in afterwards is the
/// auth repository's password grant.
class EmailAccountApi {
  EmailAccountApi(this._executor);

  final ApiExecutor _executor;

  /// Creates the account; the server has Keycloak send the verify link in
  /// [locale] (`de` or `en`). Never throws.
  Future<EmailAccountOutcome> signUp({
    required String email,
    required String password,
    required String locale,
  }) async {
    try {
      final data = await _executor.mutate(
        document: documentNodeMutationSignUpWithEmail,
        operationName: 'SignUpWithEmail',
        variables: Variables$Mutation$SignUpWithEmail(
          input: Input$SignUpWithEmailInput(
            email: email,
            password: password,
            locale: locale,
          ),
        ).toJson(),
        parse: Mutation$SignUpWithEmail.fromJson,
      );
      final payload = data.signUpWithEmail;
      return _outcome(
        payload.errors?.map((e) => e.toJson()),
        accepted: payload.emailSignUp?.accepted,
        operation: 'SignUpWithEmail',
      );
    } on ApiError catch (e) {
      return EmailAccountFailed(e);
    }
  }

  /// Has Keycloak e-mail a set-new-password link. Never throws.
  Future<EmailAccountOutcome> requestPasswordReset(String email) async {
    try {
      final data = await _executor.mutate(
        document: documentNodeMutationRequestPasswordReset,
        operationName: 'RequestPasswordReset',
        variables: Variables$Mutation$RequestPasswordReset(
          input: Input$RequestPasswordResetInput(email: email),
        ).toJson(),
        parse: Mutation$RequestPasswordReset.fromJson,
      );
      final payload = data.requestPasswordReset;
      return _outcome(
        payload.errors?.map((e) => e.toJson()),
        accepted: payload.passwordReset?.accepted,
        operation: 'RequestPasswordReset',
      );
    } on ApiError catch (e) {
      return EmailAccountFailed(e);
    }
  }

  /// Sends the verify link again to the signed-in user. Never throws.
  Future<EmailAccountOutcome> resendVerificationEmail() async {
    try {
      final data = await _executor.mutate(
        document: documentNodeMutationResendVerificationEmail,
        operationName: 'ResendVerificationEmail',
        parse: Mutation$ResendVerificationEmail.fromJson,
      );
      final payload = data.resendVerificationEmail;
      return _outcome(
        payload.errors?.map((e) => e.toJson()),
        accepted: payload.verificationEmail?.accepted,
        operation: 'ResendVerificationEmail',
      );
    } on ApiError catch (e) {
      return EmailAccountFailed(e);
    }
  }

  static EmailAccountOutcome _outcome(
    Iterable<Map<String, dynamic>>? errors, {
    required bool? accepted,
    required String operation,
  }) {
    final error = MutationError.firstOf(errors);
    if (error != null) {
      return switch (error.typename) {
        'EmailTakenError' => const EmailAccountTaken(),
        'RateLimitedError' => EmailAccountRateLimited(
          error.integer('retryAfterSeconds') ?? 60,
        ),
        'InputValidationError' => EmailAccountInvalid(
          error.string('propertyName'),
        ),
        _ => EmailAccountFailed(error.toRejected()),
      };
    }
    return accepted == true
        ? const EmailAccountAccepted()
        : EmailAccountFailed(emptyPayload(operation));
  }
}
