// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/auth/auth_providers.dart';
import 'package:bogner_chess/core/auth/auth_repository.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/links/link_launcher.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/auth/domain/sign_in_idp.dart';
import 'package:bogner_chess/features/auth/ui/email_auth_screen.dart';
import 'package:bogner_chess/features/legal/domain/legal_documents.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Semantics identifiers of the sign-in screen, for UI tests and the
/// simulator tool.
abstract final class SignInIds {
  static const String primary = 'signin-primary';
  static const String register = 'signin-register';
  static const String apple = 'signin-apple';
  static const String google = 'signin-google';
  static const String lichess = 'signin-lichess';
  static const String terms = 'signin-terms';
  static const String privacy = 'signin-privacy';
  static const String error = 'signin-error';
}

/// `/sign-in`: the only screen a signed-out user sees.
///
/// Apple opens Apple's own sheet (`AuthRepository.signInWithApple`), Google
/// and Lichess the system browser sheet through `AuthRepository.signIn`, and
/// the e-mail
/// buttons the app's own form ([EmailAuthScreen]), without a browser. Once
/// the state is `SignedIn`, the router's redirect leaves for the `from`
/// location.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _busy = false;
  AuthException? _error;

  void _openEmail(EmailAuthMode mode) {
    setState(() => _error = null);
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => EmailAuthScreen(mode: mode)),
      ),
    );
  }

  Future<void> _signIn({required SignInIdp idp}) async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final repository = ref.read(authRepositoryProvider);
    // The router leaves this screen as soon as the state is SignedIn, so what
    // runs after the sign-in goes through the container, not through `ref`.
    final container = ProviderScope.containerOf(context, listen: false);
    AuthException? error;
    try {
      // Completes normally when the user closes the sheet: cancelling is not
      // an error and shows nothing.
      if (idp == SignInIdp.apple) {
        await repository.signInWithApple();
      } else {
        await repository.signIn(idpHint: idp.alias);
      }
      if (idp == SignInIdp.lichess &&
          container.read(authStateProvider) is SignedIn) {
        // The Lichess account that just signed in becomes a game account,
        // so its games load without typing the name again.
        unawaited(
          container.read(gameAccountsProvider.notifier).connectFromSignIn(),
        );
      }
    } on AuthException catch (e) {
      error = e;
    } on Object catch (e) {
      // Anything else (a plugin error, say) must not leave the buttons
      // disabled for good.
      error = AuthException(AuthErrorKind.server, e.runtimeType.toString());
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final idps = ref.watch(signInIdpsProvider);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.appTitle,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.signInTagline,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (_error != null) ...[
                    _ErrorBanner(error: _error!),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  // Apple first: its guidelines want Sign in with Apple at
                  // least as prominent as any other provider.
                  for (final idp in idps) ...[
                    _IdpButton(
                      idp: idp,
                      onPressed: _busy
                          ? null
                          : () => unawaited(_signIn(idp: idp)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (idps.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    _OrDivider(label: l10n.signInOr),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _Identified(
                    identifier: SignInIds.primary,
                    child: FilledButton(
                      onPressed: _busy
                          ? null
                          : () => _openEmail(EmailAuthMode.signIn),
                      child: Text(l10n.signInPrimary),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _Identified(
                    identifier: SignInIds.register,
                    child: TextButton(
                      onPressed: _busy
                          ? null
                          : () => _openEmail(EmailAuthMode.signUp),
                      child: Text(
                        l10n.signInRegister,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_busy)
                    Semantics(
                      liveRegion: true,
                      child: Column(
                        children: [
                          const LinearProgressIndicator(),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.signInBusy,
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      l10n.signInSameAccount,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  const _LegalLinks(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Signing in accepts the terms: the sentence, and both texts on the website
/// (the in-app pages need an account).
class _LegalLinks extends ConsumerWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final launch = ref.watch(linkLauncherProvider);
    Widget link(String id, LegalPage page, String label) => _Identified(
      identifier: id,
      child: TextButton(
        style: TextButton.styleFrom(textStyle: theme.textTheme.bodySmall),
        onPressed: () => unawaited(launch(page.webUri)),
        child: Text(label),
      ),
    );
    return Column(
      children: [
        Text(
          l10n.signInLegal,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            link(SignInIds.terms, LegalPage.terms, l10n.legalTerms),
            link(SignInIds.privacy, LegalPage.privacy, l10n.legalPrivacyPolicy),
          ],
        ),
      ],
    );
  }
}

/// Puts [identifier] on the same semantics node as the button below it. A
/// plain `Semantics(identifier:)` around a button makes a parent node of its
/// own, and UI tests would find an element that is not the button.
class _Identified extends StatelessWidget {
  const _Identified({required this.identifier, required this.child});

  final String identifier;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(identifier: identifier, child: child),
    );
  }
}

class _IdpButton extends StatelessWidget {
  const _IdpButton({required this.idp, required this.onPressed});

  final SignInIdp idp;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    switch (idp) {
      case SignInIdp.apple:
        // Apple's button colours: black on light backgrounds, white on dark
        // ones. inverseSurface is exactly that pair in both themes.
        return _Identified(
          identifier: SignInIds.apple,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
              foregroundColor: scheme.brightness == Brightness.dark
                  ? Colors.black
                  : Colors.white,
            ),
            onPressed: onPressed,
            icon: const Icon(Icons.apple),
            label: Text(l10n.signInApple),
          ),
        );
      case SignInIdp.google:
        // Google's branding guidelines for a custom button: the "G" in its
        // standard colours at the size of Google's own assets, on a white
        // button with a grey line, or on a near-black one in the dark theme.
        // The logo files carry that fill, so they must sit on exactly it;
        // the logo must not appear anywhere else in the app (NOTICE).
        final dark = scheme.brightness == Brightness.dark;
        return _Identified(
          identifier: SignInIds.google,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: dark ? const Color(0xFF131314) : Colors.white,
              foregroundColor: dark
                  ? const Color(0xFFE3E3E3)
                  : const Color(0xFF1F1F1F),
              side: BorderSide(
                color: dark ? const Color(0xFF8E918F) : const Color(0xFF747775),
              ),
            ),
            onPressed: onPressed,
            icon: ExcludeSemantics(
              child: Image.asset(
                dark ? 'assets/google/g_dark.png' : 'assets/google/g_light.png',
                width: 20,
                height: 20,
              ),
            ),
            label: Text(l10n.signInGoogle),
          ),
        );
      case SignInIdp.lichess:
        return _Identified(
          identifier: SignInIds.lichess,
          child: OutlinedButton.icon(
            onPressed: onPressed,
            // The Lichess logo, tinted like the label. Its licence allows it
            // only to refer to lichess.org, which this button does; it must
            // not appear anywhere else in the app (NOTICE, CLAUDE.md).
            icon: const ExcludeSemantics(
              child: ImageIcon(AssetImage('assets/lichess/logo.png')),
            ),
            label: Text(l10n.signInLichess),
          ),
        );
    }
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.error});

  final AuthException error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, title, message) = switch ((error.kind, error.code)) {
      (_, 'account_exists') => (
        Icons.person_outline,
        l10n.signInErrorTitle,
        l10n.signInAppleExistsMessage,
      ),
      (_, 'apple_not_signed_in') => (
        Icons.apple,
        l10n.signInErrorTitle,
        l10n.signInAppleNoAccountMessage,
      ),
      (AuthErrorKind.network, _) => (
        Icons.wifi_off,
        l10n.signInErrorOfflineTitle,
        l10n.signInErrorOfflineMessage,
      ),
      (AuthErrorKind.server, _) => (
        Icons.error_outline,
        l10n.signInErrorTitle,
        l10n.signInErrorMessage,
      ),
    };
    return Semantics(
      identifier: SignInIds.error,
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(icon, color: scheme.onErrorContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    if (error.detail case final detail?) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.signInErrorCode(detail),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
