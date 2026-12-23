// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.
import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/email_account_api.dart';
import 'package:bogner_chess/core/auth/auth_providers.dart';
import 'package:bogner_chess/core/auth/auth_repository.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Semantics identifiers of the verify-email screen, for UI tests and the
/// simulator tool.
abstract final class VerifyEmailIds {
  static const String resend = 'verify-email-resend';
  static const String check = 'verify-email-check';
  static const String signOut = 'verify-email-sign-out';
}

/// Where a signed-in user with an unconfirmed e-mail address waits (the
/// router sends them here, see `authRedirect`). It refreshes the token every
/// few seconds and whenever the app comes back to the foreground; once the
/// token says the address is confirmed, the router moves on by itself.
/// The server refuses everything but account housekeeping until then.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  /// How often the token is refreshed while the screen is open.
  static const Duration pollInterval = Duration(seconds: 4);

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen>
    with WidgetsBindingObserver {
  Timer? _timer;
  bool _checking = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(
      VerifyEmailScreen.pollInterval,
      (_) => unawaited(_check()),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_check());
    }
  }

  /// A fresh token carries the current `email_verified`; the auth state, and
  /// with it the router, follows.
  Future<void> _check({bool tapped = false}) async {
    if (_checking) {
      return;
    }
    _checking = true;
    if (tapped) setState(() {});
    try {
      await ref.read(authRepositoryProvider).forceRefresh();
    } on AuthException {
      // Offline or Keycloak busy: the next tick tries again.
    } finally {
      _checking = false;
    }
    if (!mounted || !tapped) {
      return;
    }
    setState(() {});
    if (ref.read(authStateProvider) case SignedIn(emailVerified: false)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.verifyEmailNotYet)));
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    final outcome = await ref
        .read(emailAccountApiProvider)
        .resendVerificationEmail();
    if (!mounted) {
      return;
    }
    setState(() => _resending = false);
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (outcome) {
          EmailAccountAccepted() => l10n.accountVerificationSent,
          EmailAccountRateLimited() => l10n.verifyEmailWait,
          _ => l10n.accountVerificationFailed,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final email = switch (ref.watch(authStateProvider)) {
      SignedIn(:final email) => email,
      SignedOut() => null,
    };
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.mark_email_unread_outlined,
                    size: 56,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.verifyEmailTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    email == null
                        ? l10n.verifyEmailBodyNoAddress
                        : l10n.verifyEmailBody(email),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.verifyEmailAutomatic,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Semantics(
                    identifier: VerifyEmailIds.check,
                    child: FilledButton(
                      onPressed: _checking
                          ? null
                          : () => unawaited(_check(tapped: true)),
                      child: Text(l10n.verifyEmailCheck),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    identifier: VerifyEmailIds.resend,
                    child: OutlinedButton(
                      onPressed: _resending ? null : () => unawaited(_resend()),
                      child: Text(l10n.accountResendVerification),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Semantics(
                    identifier: VerifyEmailIds.signOut,
                    child: TextButton(
                      onPressed: () =>
                          unawaited(ref.read(authRepositoryProvider).signOut()),
                      child: Text(l10n.verifyEmailOtherAccount),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
