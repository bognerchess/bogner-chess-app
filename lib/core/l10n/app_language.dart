// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/storage/preferences.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The language the app is shown in: the device's, or one picked in the
/// settings.
enum AppLanguage {
  system(null),
  de(Locale('de')),
  en(Locale('en')),
  fr(Locale('fr'));

  const AppLanguage(this.locale);

  /// The locale for `MaterialApp.locale`; null follows the device.
  final Locale? locale;

  /// The language's name in that language: a reader looking for their own
  /// language finds it whatever the app is set to now. `system` has none.
  String? get nativeName => switch (this) {
    system => null,
    de => 'Deutsch',
    en => 'English',
    fr => 'Français',
  };
}

/// Preferences key of [appLanguageProvider]; the value is an enum name.
const String kAppLanguageKey = 'app.language';

const _log = Log('app.language');

/// The language picked in the settings, for `MaterialApp.locale`. Every text
/// that follows the app's locale follows it, the language sent to the server
/// with it (`Localizations.localeOf`). iOS still shows its own texts (push
/// notifications, permission prompts) in the device's language for the app.
///
/// A device setting, kept in the preferences. The value is
/// [AppLanguage.system] until the stored one has been read; a preferences
/// failure only costs persistence.
final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

class AppLanguageNotifier extends Notifier<AppLanguage> {
  bool _changedByUser = false;

  @override
  AppLanguage build() {
    unawaited(_load());
    return AppLanguage.system;
  }

  Future<void> _load() async {
    try {
      final name = await ref
          .read(preferencesProvider)
          .getString(kAppLanguageKey);
      // A name this build does not know follows the device.
      final stored = AppLanguage.values.asNameMap()[name] ?? AppLanguage.system;
      if (_changedByUser || !ref.mounted || stored == state) return;
      state = stored;
    } on Object catch (error) {
      _log.warning('could not read the app language: $error');
    }
  }

  Future<void> select(AppLanguage language) async {
    if (language == state) return;
    _changedByUser = true;
    state = language;
    try {
      await ref
          .read(preferencesProvider)
          .setString(kAppLanguageKey, language.name);
    } on Object catch (error) {
      _log.warning('could not store the app language: $error');
    }
  }
}
