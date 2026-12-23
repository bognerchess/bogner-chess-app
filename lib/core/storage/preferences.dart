// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small key-value settings (not user content; that belongs in the database).
///
/// `SharedPreferencesAsync` needs no start-up await. Tests set
/// `SharedPreferencesAsyncPlatform.instance` to the in-memory implementation
/// or override this provider.
final preferencesProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);

/// Prefix of the settings that belong to one account rather than to the
/// device (a personal best, say). Another account on the same device does
/// not see them, and an account deletion removes them
/// ([clearOwnerPreferences]).
const String kOwnerPreferencePrefix = 'owner.';

/// The key of [name] for the account [ownerSub].
String ownerPreferenceKey(String ownerSub, String name) =>
    '$kOwnerPreferencePrefix$ownerSub.$name';

/// Removes every account's settings; the device's own stay.
Future<void> clearOwnerPreferences(SharedPreferencesAsync preferences) async {
  final owned = {
    for (final key in await preferences.getKeys())
      if (key.startsWith(kOwnerPreferencePrefix)) key,
  };
  if (owned.isNotEmpty) await preferences.clear(allowList: owned);
}
