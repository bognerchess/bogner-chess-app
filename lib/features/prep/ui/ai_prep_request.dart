// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/features/analysis_status/domain/mobile_config_provider.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const _log = Log('prep-ai');

/// The coach language for the app's language, as the server offers it.
String? prepCoachLanguage(BuildContext context, WidgetRef ref) =>
    coachLanguageOf(
      ref.read(mobileConfigProvider).value,
      Localizations.localeOf(context).languageCode,
    );

/// Sends a request to the AI coach ([request] gets the coach language).
/// When the server wants AI consent it asks once and sends again on a yes.
/// A refusal is shown in a snack bar. Returns the prep, or null.
Future<GamePrep?> sendAiPrepRequest(
  BuildContext context,
  WidgetRef ref,
  Future<GamePrep> Function(String? language) request,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final language = prepCoachLanguage(context, ref);
  try {
    for (var attempt = 0; ; attempt++) {
      try {
        return await request(language);
      } on ApiRejected catch (error) {
        if (error.typename != 'AiConsentRequiredError' || attempt > 0) {
          rethrow;
        }
        final accepted = context.mounted
            ? await context.push<bool>(AppRoutes.consentAi)
            : null;
        if (accepted != true) return null;
      }
    }
  } on ApiRejected catch (error) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (error.typename) {
          'RateLimitedError' => l10n.prepAiLimit(
            ((error.retryAfter ?? const Duration(hours: 1)).inMinutes / 60)
                .ceil(),
          ),
          'EmailNotVerifiedError' => l10n.coachChatNeedsEmail,
          'AiConsentRequiredError' => l10n.coachChatNeedsConsent,
          _ => l10n.prepSaveFailed,
        }),
      ),
    );
  } on Object catch (error, stack) {
    _log.warning('ai prep request failed', error: error, stackTrace: stack);
    messenger.showSnackBar(SnackBar(content: Text(l10n.prepSaveFailed)));
  }
  return null;
}
