// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_error.dart';

/// How a sign-up, password reset or new verify link went.
sealed class EmailAccountOutcome {
  const EmailAccountOutcome();
}

/// Done. For a reset also when the address has no account (the server does
/// not tell).
final class EmailAccountAccepted extends EmailAccountOutcome {
  const EmailAccountAccepted();
}

/// Sign-up only: the address already has an account.
final class EmailAccountTaken extends EmailAccountOutcome {
  const EmailAccountTaken();
}

/// Too many requests from here; try again after [retryAfterSeconds].
final class EmailAccountRateLimited extends EmailAccountOutcome {
  const EmailAccountRateLimited(this.retryAfterSeconds);

  final int retryAfterSeconds;
}

/// The server refused a field: `Email` or `Password`.
final class EmailAccountInvalid extends EmailAccountOutcome {
  const EmailAccountInvalid(this.propertyName);

  final String? propertyName;
}

final class EmailAccountFailed extends EmailAccountOutcome {
  const EmailAccountFailed(this.error);

  final ApiError error;
}
