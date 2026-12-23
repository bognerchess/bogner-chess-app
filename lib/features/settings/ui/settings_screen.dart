// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/app_info.dart';
import 'package:bogner_chess/core/auth/auth_state.dart';
import 'package:bogner_chess/core/consent/consent_state.dart';
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/game_scope/ui/game_scope_button.dart';
import 'package:bogner_chess/core/l10n/app_language.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/push/ui/push_off_hint.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/features/entry/domain/entry_settings.dart';
import 'package:bogner_chess/features/legal/domain/legal_documents.dart';
import 'package:bogner_chess/features/teaching/teaching.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_board.dart';
import 'settings_usage.dart';

/// The "Settings" tab: account, analysis quota, language, board, entry,
/// privacy, legal texts and the version.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static const Key scrollKey = Key('settings-scroll');
  static const Key accountKey = Key('settings-account');
  static const Key autoQueenKey = Key('settings-auto-queen');
  static const Key analyticsKey = Key('settings-analytics');
  static const Key aiConsentKey = Key('settings-ai-consent');
  static const Key privacyPolicyKey = Key('settings-privacy-policy');
  static const Key termsKey = Key('settings-terms');
  static const Key aboutKey = Key('settings-about');
  static Key languageKey(AppLanguage language) =>
      Key('settings-language-${language.name}');

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final GoRouter _router = ref.read(routerProvider);
  String? _lastPath;

  @override
  void initState() {
    super.initState();
    _lastPath = _path;
    _router.routerDelegate.addListener(_onNavigation);
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_onNavigation);
    super.dispose();
  }

  String get _path => _router.routerDelegate.currentConfiguration.uri.path;

  /// The tab stays alive while the user is elsewhere (submitting games, for
  /// one). Coming back to it asks for the numbers again.
  void _onNavigation() {
    final path = _path;
    if (path == AppRoutes.settings && _lastPath != AppRoutes.settings) {
      ref.invalidate(settingsUsageProvider);
    }
    _lastPath = path;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final appInfo = ref.watch(appInfoProvider).value;
    final auth = ref.watch(authStateProvider);
    final autoQueen = ref.watch(entryAutoQueenProvider);
    final analytics = ref.watch(analyticsConsentProvider);

    final (String? name, String? email) = switch (auth) {
      SignedIn(:final name, :final email) => (name, email),
      SignedOut() => (null, null),
    };

    return AppScaffold(
      largeTitle: true,
      title: l10n.settingsTitle,
      // Not a lazy list: the screen is short, and a row that exists can be
      // found by a screen reader's rotor and by a test without scrolling.
      body: SingleChildScrollView(
        key: SettingsScreen.scrollKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Group(
              title: l10n.settingsAccount,
              children: [
                ListTile(
                  key: SettingsScreen.accountKey,
                  leading: const Icon(CupertinoIcons.person_crop_circle),
                  title: Text(name ?? email ?? l10n.settingsAccountSignedIn),
                  subtitle: name != null && email != null ? Text(email) : null,
                  trailing: const _Chevron(),
                  onTap: () => context.go(AppRoutes.settingsAccount),
                ),
                ListTile(
                  leading: const Icon(CupertinoIcons.person_2),
                  title: Text(l10n.gameAccountsTitle),
                  subtitle: Text(
                    scopeName(l10n, ref.watch(gameAccountsProvider).scope),
                  ),
                  trailing: const _Chevron(),
                  onTap: () => context.push(AppRoutes.gameAccounts),
                ),
                if (ref.watch(inviteFriendsEnabledProvider))
                  const InviteFriendsTile(),
              ],
            ),
            _Group(
              title: l10n.settingsSectionAnalyses,
              // One row: the hint is empty while notifications are allowed,
              // and an empty row would still get a hairline.
              children: const [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SettingsUsage(),
                    // "Your analysis is ready" is the notification most
                    // people get, so the way to turn them on sits here
                    // rather than in a section of its own.
                    PushOffHint(),
                  ],
                ),
              ],
            ),
            _Group(
              title: l10n.settingsSectionLanguage,
              children: [
                for (final language in AppLanguage.values)
                  _LanguageTile(language: language),
              ],
            ),
            _Group(
              title: l10n.settingsSectionBoard,
              children: const [SettingsBoard()],
            ),
            _Group(
              title: l10n.settingsSectionEntry,
              children: [
                SwitchListTile.adaptive(
                  key: SettingsScreen.autoQueenKey,
                  secondary: const Icon(CupertinoIcons.arrow_up_circle),
                  title: Text(l10n.entryAutoQueen),
                  subtitle: Text(l10n.settingsAutoQueenHint),
                  value: autoQueen,
                  onChanged: (value) => unawaited(
                    ref
                        .read(entryAutoQueenProvider.notifier)
                        .set(enabled: value),
                  ),
                ),
              ],
            ),
            _Group(
              title: l10n.settingsSectionPrivacy,
              children: [
                SwitchListTile.adaptive(
                  key: SettingsScreen.analyticsKey,
                  secondary: const Icon(CupertinoIcons.chart_bar),
                  title: Text(l10n.settingsAnalytics),
                  subtitle: Text(l10n.settingsAnalyticsHint),
                  value: analytics == AnalyticsConsent.granted,
                  onChanged: (value) => unawaited(
                    ref
                        .read(analyticsConsentProvider.notifier)
                        .set(granted: value),
                  ),
                ),
                const _AiConsentTile(),
              ],
            ),
            _Group(
              title: l10n.settingsLegal,
              children: [
                ListTile(
                  key: SettingsScreen.privacyPolicyKey,
                  leading: const Icon(CupertinoIcons.lock_shield),
                  title: Text(l10n.legalPrivacyPolicy),
                  trailing: const _Chevron(),
                  onTap: () => context.push(
                    AppRoutes.legalDocument(LegalPage.privacy.slug),
                  ),
                ),
                ListTile(
                  key: SettingsScreen.termsKey,
                  leading: const Icon(CupertinoIcons.doc_text),
                  title: Text(l10n.legalTerms),
                  trailing: const _Chevron(),
                  onTap: () => context.push(
                    AppRoutes.legalDocument(LegalPage.terms.slug),
                  ),
                ),
                ListTile(
                  key: SettingsScreen.aboutKey,
                  leading: const Icon(CupertinoIcons.info_circle),
                  title: Text(l10n.settingsAbout),
                  trailing: const _Chevron(),
                  onTap: () => context.go(AppRoutes.settingsAbout),
                ),
              ],
            ),
            if (appInfo != null)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  l10n.settingsVersion(appInfo.version, appInfo.buildNumber),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Whether the AI consent is given, with a way to read the text again (and
/// to withdraw on that screen).
class _AiConsentTile extends ConsumerWidget {
  const _AiConsentTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(aiConsentStatusProvider);
    final subtitle = switch (status) {
      AsyncData(:final value) when !value.required =>
        l10n.settingsAiConsentAgreed(
          value.acceptedVersion ?? value.currentVersion,
        ),
      AsyncData(:final value) when value.acceptedVersion != null =>
        l10n.settingsAiConsentNewVersion,
      AsyncData() => l10n.settingsAiConsentNotYet,
      AsyncError() => l10n.settingsAiConsentUnknown,
      _ => l10n.settingsAiConsentLoading,
    };
    return ListTile(
      key: SettingsScreen.aiConsentKey,
      leading: const Icon(Icons.auto_awesome_outlined),
      title: Text(l10n.settingsAiConsent),
      subtitle: Text(subtitle),
      trailing: TextButton(
        onPressed: () async {
          await context.push<bool>(AppRoutes.consentAi);
          // The screen updates the status itself; after a failed load, ask
          // again.
          if (context.mounted && status.hasError) {
            ref.invalidate(aiConsentStatusProvider);
          }
        },
        child: Text(l10n.settingsAiConsentReview),
      ),
    );
  }
}

/// An iOS inset group: small capitals above a rounded card whose rows are
/// separated by hairlines.
/// One choice of the app language, ticked when it is the current one.
class _LanguageTile extends ConsumerWidget {
  const _LanguageTile({required this.language});

  final AppLanguage language;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(appLanguageProvider) == language;
    final name = language.nativeName;
    return ListTile(
      key: SettingsScreen.languageKey(language),
      leading: language == AppLanguage.system
          ? const Icon(CupertinoIcons.device_phone_portrait)
          : const Icon(CupertinoIcons.globe),
      title: Text(name ?? context.l10n.settingsLanguageSystem),
      trailing: selected ? const Icon(CupertinoIcons.check_mark) : null,
      selected: selected,
      onTap: () =>
          unawaited(ref.read(appLanguageProvider.notifier).select(language)),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <Widget>[];
    for (final child in children) {
      if (rows.isNotEmpty) {
        rows.add(const Divider(height: 1, thickness: 0.5, indent: 56));
      }
      rows.add(child);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md, bottom: 6),
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                semanticsLabel: title,
                style: AppText.eyebrow(context),
              ),
            ),
          ),
          Material(
            color: AppColors.of(context).groupCard,
            borderRadius: BorderRadius.circular(AppRadii.md),
            clipBehavior: Clip.antiAlias,
            child: ListTileTheme.merge(
              iconColor: theme.colorScheme.secondary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Icon(
    CupertinoIcons.chevron_forward,
    size: 18,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}
