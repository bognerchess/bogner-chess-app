// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_providers.dart';
import 'package:bogner_chess/core/api/email_account_api.dart';
import 'package:bogner_chess/core/auth/auth_providers.dart';
import 'package:bogner_chess/core/auth/auth_repository.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Semantics identifiers of the e-mail screen, for UI tests and the
/// simulator tool.
abstract final class EmailAuthIds {
  static const String email = 'email-auth-email';
  static const String password = 'email-auth-password';
  static const String submit = 'email-auth-submit';
  static const String forgot = 'email-auth-forgot';
  static const String switchMode = 'email-auth-switch';
  static const String message = 'email-auth-message';
}

enum EmailAuthMode { signIn, signUp }

/// E-mail sign-in and sign-up inside the app, no browser. Sign-in is the
/// password grant of `AuthRepository.signInWithPassword`; sign-up creates the
/// account on the server (`EmailAccountApi.signUp`) and then signs in with
/// the same password. Once signed in, the router leaves `/sign-in` and this
/// page goes with it.
class EmailAuthScreen extends ConsumerStatefulWidget {
  const EmailAuthScreen({super.key, required this.mode});

  final EmailAuthMode mode;

  @override
  ConsumerState<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

/// What the banner above the form says.
enum _Notice {
  wrongCredentials,
  notSetUp,
  disabled,
  taken,
  rateLimited,
  failed,
  resetSent,
}

class _EmailAuthScreenState extends ConsumerState<EmailAuthScreen> {
  static const int _minPassword = 8;

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late EmailAuthMode _mode = widget.mode;
  bool _busy = false;
  bool _obscure = true;
  _Notice? _notice;

  bool get _signUp => _mode == EmailAuthMode.signUp;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  static bool _looksLikeEmail(String value) =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);

  Future<void> _submit() async {
    if (_busy || !(_form.currentState?.validate() ?? false)) {
      return;
    }
    final email = _email.text.trim();
    final password = _password.text;
    final locale = Localizations.localeOf(context).languageCode;
    setState(() {
      _busy = true;
      _notice = null;
    });
    final notice = _signUp
        ? await _doSignUp(email, password, locale)
        : await _doSignIn(email, password);
    if (notice == null) {
      TextInput.finishAutofillContext();
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _notice = notice;
      });
    }
  }

  Future<_Notice?> _doSignUp(
    String email,
    String password,
    String locale,
  ) async {
    final outcome = await ref
        .read(emailAccountApiProvider)
        .signUp(email: email, password: password, locale: locale);
    return switch (outcome) {
      EmailAccountAccepted() => _doSignIn(email, password),
      EmailAccountTaken() => _Notice.taken,
      EmailAccountRateLimited() => _Notice.rateLimited,
      EmailAccountInvalid() || EmailAccountFailed() => _Notice.failed,
    };
  }

  Future<_Notice?> _doSignIn(String email, String password) async {
    try {
      await ref
          .read(authRepositoryProvider)
          .signInWithPassword(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      return switch (e.code) {
        'invalid_credentials' => _Notice.wrongCredentials,
        'account_not_set_up' => _Notice.notSetUp,
        'account_disabled' => _Notice.disabled,
        _ => _Notice.failed,
      };
    }
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (!_looksLikeEmail(email)) {
      _form.currentState?.validate();
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    final outcome = await ref
        .read(emailAccountApiProvider)
        .requestPasswordReset(email);
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _notice = switch (outcome) {
        EmailAccountAccepted() => _Notice.resetSent,
        EmailAccountRateLimited() => _Notice.rateLimited,
        _ => _Notice.failed,
      };
    });
  }

  void _switchMode() {
    setState(() {
      _mode = _signUp ? EmailAuthMode.signIn : EmailAuthMode.signUp;
      _notice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_signUp ? l10n.emailAuthSignUpTitle : l10n.signInPrimary),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_notice case final notice?) ...[
                        _NoticeBanner(
                          notice: notice,
                          email: _email.text.trim(),
                          onSignIn: notice == _Notice.taken
                              ? _switchMode
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Semantics(
                        identifier: EmailAuthIds.email,
                        child: TextFormField(
                          controller: _email,
                          enabled: !_busy,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          decoration: InputDecoration(
                            labelText: l10n.emailAuthEmailLabel,
                          ),
                          validator: (value) =>
                              _looksLikeEmail(value?.trim() ?? '')
                              ? null
                              : l10n.emailAuthInvalidEmail,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        identifier: EmailAuthIds.password,
                        child: TextFormField(
                          controller: _password,
                          enabled: !_busy,
                          obscureText: _obscure,
                          autocorrect: false,
                          enableSuggestions: false,
                          textInputAction: TextInputAction.done,
                          autofillHints: [
                            _signUp
                                ? AutofillHints.newPassword
                                : AutofillHints.password,
                          ],
                          onFieldSubmitted: (_) => unawaited(_submit()),
                          decoration: InputDecoration(
                            labelText: l10n.emailAuthPasswordLabel,
                            helperText: _signUp
                                ? l10n.emailAuthPasswordHint
                                : null,
                            suffixIcon: IconButton(
                              tooltip: _obscure
                                  ? l10n.emailAuthShowPassword
                                  : l10n.emailAuthHidePassword,
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (value) {
                            final length = value?.length ?? 0;
                            if (length == 0) {
                              return l10n.emailAuthPasswordMissing;
                            }
                            return _signUp && length < _minPassword
                                ? l10n.emailAuthPasswordTooShort
                                : null;
                          },
                        ),
                      ),
                      if (!_signUp)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: MergeSemantics(
                            child: Semantics(
                              identifier: EmailAuthIds.forgot,
                              child: TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => unawaited(_forgot()),
                                child: Text(l10n.emailAuthForgotPassword),
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: AppSpacing.md),
                      const SizedBox(height: AppSpacing.sm),
                      MergeSemantics(
                        child: Semantics(
                          identifier: EmailAuthIds.submit,
                          child: FilledButton(
                            onPressed: _busy
                                ? null
                                : () => unawaited(_submit()),
                            child: Text(
                              _signUp
                                  ? l10n.emailAuthSignUpButton
                                  : l10n.emailAuthSignInButton,
                            ),
                          ),
                        ),
                      ),
                      if (_busy) ...[
                        const SizedBox(height: AppSpacing.md),
                        const LinearProgressIndicator(),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      MergeSemantics(
                        child: Semantics(
                          identifier: EmailAuthIds.switchMode,
                          child: TextButton(
                            onPressed: _busy ? null : _switchMode,
                            child: Text(
                              _signUp
                                  ? l10n.emailAuthToSignIn
                                  : l10n.emailAuthToSignUp,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      if (_signUp) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.signInLegal,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.notice,
    required this.email,
    required this.onSignIn,
  });

  final _Notice notice;
  final String email;
  final VoidCallback? onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final good = notice == _Notice.resetSent;
    final text = switch (notice) {
      _Notice.wrongCredentials => l10n.emailAuthWrongCredentials,
      _Notice.notSetUp => l10n.emailAuthNotSetUp,
      _Notice.disabled => l10n.emailAuthDisabled,
      _Notice.taken => l10n.emailAuthTaken,
      _Notice.rateLimited => l10n.emailAuthRateLimited,
      _Notice.failed => l10n.emailAuthFailed,
      _Notice.resetSent => l10n.emailAuthResetSent(email),
    };
    final background = good ? scheme.secondaryContainer : scheme.errorContainer;
    final foreground = good
        ? scheme.onSecondaryContainer
        : scheme.onErrorContainer;
    return Semantics(
      identifier: EmailAuthIds.message,
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
              ),
              if (onSignIn != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: onSignIn,
                    child: Text(
                      l10n.emailAuthSignInButton,
                      style: TextStyle(color: foreground),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
