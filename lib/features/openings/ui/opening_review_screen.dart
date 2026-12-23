// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/chess/board_theme_preference.dart';
import 'package:bogner_chess/core/chess/board_view.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/board_labels.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/openings/domain/opening_trainer_session.dart';
import 'package:bogner_chess/features/openings/ui/opening_trainer_screen.dart';
import 'package:bogner_chess/features/openings/ui/trainer_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The repetition: the due moves of one colour, played from memory without
/// the coach. A right move goes on by itself; a wrong one shows the move and
/// comes back at the end.
class OpeningReviewScreen extends ConsumerWidget {
  const OpeningReviewScreen({required this.white, super.key});

  final bool white;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = trainerKeyOf(context, white: white);
    return AppScaffold(
      title: context.l10n.openingTrainerReviewTitle,
      body: switch (ref.watch(openingReviewProvider(key))) {
        AsyncValue(value: final review?) => _Review(
          trainerKey: key,
          review: review,
        ),
        AsyncError() => ErrorRetry(
          onRetry: () => ref.invalidate(openingReviewProvider(key)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Review extends ConsumerWidget {
  const _Review({required this.trainerKey, required this.review});

  final TrainerKey trainerKey;
  final OpeningReview review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final state = ref.watch(openingTrainerSessionProvider(trainerKey));
    final session = ref.read(
      openingTrainerSessionProvider(trainerKey).notifier,
    );
    final item = state.item;

    if (item == null) {
      final firsts = state.items.where((i) => !i.again).length;
      // The review was loaded before the session; its own results come
      // from the session.
      final upcoming = [?review.nextDueAt, ?state.nextDueAt]..sort();
      final next = upcoming.where((at) => at.isAfter(DateTime.now()));
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          const SizedBox(height: AppSpacing.xl),
          Icon(
            CupertinoIcons.checkmark_seal,
            size: 48,
            color: AppColors.of(context).success,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.openingTrainerDoneTitle,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            firsts > 0
                ? l10n.openingTrainerReviewDone(state.recalled, firsts)
                : l10n.openingTrainerDoneNothing,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            textAlign: TextAlign.center,
          ),
          if (next.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.openingTrainerNextDue(whenText(l10n, next.first)),
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      );
    }

    final san = context.displaySan(item.card.moveSan);
    final (String prompt, Color? color) = switch (state.status) {
      TrainerStatus.playing => (l10n.openingTrainerRepeatPrompt, null),
      TrainerStatus.wrong => (
        l10n.openingTrainerWrong(san),
        theme.colorScheme.error,
      ),
      TrainerStatus.otherLine => (
        switch (item.lineName) {
          final name? => l10n.openingTrainerOtherLineOf(name),
          null => l10n.openingTrainerOtherLine,
        },
        null,
      ),
      TrainerStatus.done when state.missed => (
        l10n.openingTrainerAgainLater(san),
        null,
      ),
      TrainerStatus.done => (
        l10n.openingTrainerRight(san),
        AppColors.of(context).success,
      ),
    };
    final arrows = <BoardArrow>[
      if (state.showsMove && state.status != TrainerStatus.done)
        ?BoardArrow.ofMove(item.move),
    ];
    final left = state.items.length - state.index;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.openingTrainerReviewLeft(left),
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          LineTitle(item.lineName ?? l10n.openingTrainerUnnamed),
          const SizedBox(height: AppSpacing.xs),
          MovesStrip(movesText(context, item.movesBefore, tail: '?')),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: BoardView(
                  position: state.position ?? item.position,
                  orientation: trainerKey.white ? Side.white : Side.black,
                  interaction: state.status == TrainerStatus.done
                      ? BoardInteraction.readOnly
                      : BoardInteraction.entry,
                  lastMove: state.lastMove,
                  arrows: arrows,
                  theme: ref.watch(boardThemeProvider),
                  semanticsLabels: boardLabelsOf(l10n),
                  onMove: session.play,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    prompt,
                    style: theme.textTheme.titleMedium?.copyWith(color: color),
                    maxLines: 2,
                  ),
                ),
                if (state.status == TrainerStatus.playing)
                  Semantics(
                    identifier: OpeningTrainerIds.show,
                    child: TextButton(
                      onPressed: session.show,
                      child: Text(l10n.openingTrainerShow),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
