// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/api/coach_usage_api.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'coach_usage_provider.dart';

/// Tokens and estimated cost of the coach for one game: the analysis and the
/// chat. Self-contained: it loads its own numbers, and it is invisible (an
/// empty box) unless the server shows usage to this user. Place it anywhere a
/// game id is known; remove it by deleting the one line that places it.
class CoachUsageCard extends ConsumerWidget {
  const CoachUsageCard({super.key, required this.gameId});

  final String gameId;

  static const String identifier = 'coach-usage';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usage = ref.watch(coachUsageProvider(gameId)).value;
    if (usage == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final tokens = NumberFormat.decimalPattern(locale);
    String cost(double? usd) => usd == null
        ? l10n.coachUsageCostUnknown
        : NumberFormat.currency(
            locale: locale,
            symbol: r'$',
            decimalDigits: usd < 0.01 ? 4 : 2,
          ).format(usd);
    String line(CoachUsagePart part) => l10n.coachUsageLine(
      tokens.format(part.tokensIn),
      tokens.format(part.tokensOut),
      cost(part.costUsd),
    );

    final analysis = usage.analysis;
    final chat = usage.chat;
    final costs = [analysis?.costUsd, chat?.costUsd].whereType<double>();
    final total = costs.isEmpty ? null : costs.reduce((a, b) => a + b);
    final model = analysis?.modelId ?? chat?.modelId;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Semantics(
      identifier: identifier,
      container: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.coachUsageTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              if (analysis != null)
                Text('${l10n.coachUsageAnalysis}: ${line(analysis)}'),
              if (chat != null)
                Text(
                  '${l10n.coachUsageChat(usage.chatAnswers)}: ${line(chat)}',
                ),
              if (analysis != null && chat != null && total != null)
                Text(
                  l10n.coachUsageTotal(cost(total)),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              if (model != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(l10n.coachUsageModel(model), style: muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
