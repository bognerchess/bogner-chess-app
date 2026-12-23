// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/push/push_platform.dart';
import 'package:bogner_chess/core/push/push_service.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Says that notifications are off and turns them on ([PushService.turnOn]):
/// the system prompt while iOS has not asked yet (a "Not now" in the
/// explainer leaves it unasked), the Settings app after a "no" to iOS.
/// Takes no space while notifications are allowed or the status is unknown.
class PushOffHint extends ConsumerWidget {
  const PushOffHint({super.key, this.message, this.padding});

  /// What the user misses without notifications; the settings screen's
  /// general sentence when null.
  final String? message;

  final EdgeInsetsGeometry? padding;

  static const Key turnOnKey = Key('pushOffHint.turnOn');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(pushPermissionStatusProvider).value;
    if (status == null || status == PushPermissionStatus.authorized) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final denied = status == PushPermissionStatus.denied;
    return Padding(
      padding:
          padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message ??
                (denied
                    ? l10n.pushSettingsDeniedHint
                    : l10n.pushSettingsOffHint),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          TextButton(
            key: turnOnKey,
            onPressed: () => ref.read(pushServiceProvider).turnOn(),
            child: Text(
              denied ? l10n.pushSettingsOpenSettings : l10n.pushSettingsTurnOn,
            ),
          ),
        ],
      ),
    );
  }
}
