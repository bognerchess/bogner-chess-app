// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/speech/speech_providers.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/entry/domain/voice_entry.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Keys for tests and the simulator tool.
abstract final class VoiceIds {
  static const String mic = 'entry-voice';
  static const String bar = 'entry-voice-bar';
  static String choice(String san) => 'entry-voice-choice-$san';
}

/// Under the board while voice entry is on: what was heard, what it became,
/// and the other moves it could have been, one tap away.
class EntryVoiceBar extends ConsumerWidget {
  const EntryVoiceBar({required this.draftId, super.key});

  final String? draftId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final voice = ref.watch(voiceEntryProvider(draftId));
    final controller = ref.read(voiceEntryProvider(draftId).notifier);
    final listening = voice.phase == VoicePhase.listening;

    final (String title, IconData? icon, Color? color) = switch (voice) {
      VoiceEntryState(phase: VoicePhase.starting) => (
        l10n.voiceStarting,
        null,
        null,
      ),
      VoiceEntryState(needsChoice: true) => (
        l10n.voiceWhich,
        Icons.help_outline,
        theme.colorScheme.primary,
      ),
      VoiceEntryState(problem: final problem?) => (
        _problemText(l10n, problem),
        problem == VoiceProblem.notUnderstood
            ? Icons.hearing_disabled_outlined
            : Icons.mic_off_outlined,
        theme.colorScheme.error,
      ),
      VoiceEntryState(playedSan: final san?) => (
        l10n.voicePlayed(context.displaySan(san)),
        Icons.check_circle_outline,
        theme.colorScheme.primary,
      ),
      VoiceEntryState(undone: true) => (
        l10n.voiceUndone,
        Icons.undo,
        theme.colorScheme.primary,
      ),
      _ => (l10n.voicePrompt, null, null),
    };

    final heard = voice.heard.isNotEmpty ? l10n.voiceHeard(voice.heard) : null;
    final latency = voice.latency;
    // For comparing the recognisers: how fast, and which one.
    final details = [
      ?heard,
      if (latency != null && heard != null)
        l10n.voiceSeconds(
          NumberFormat.decimalPatternDigits(
            locale: l10n.localeName,
            decimalDigits: 1,
          ).format(latency.inMilliseconds / 1000),
        ),
      if (heard != null) ref.watch(speechUseAppleProvider) ? 'Apple' : 'Vosk',
    ].join(' · ');
    final subtitle = details.isNotEmpty
        ? details
        : (voice.playedSan != null && listening ? l10n.voiceListeningOn : null);

    return Semantics(
      identifier: VoiceIds.bar,
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          0,
        ),
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 24,
                  child: listening && icon == null
                      ? const _ListeningDot()
                      : voice.phase == VoicePhase.starting
                      ? const Padding(
                          padding: EdgeInsets.all(3),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(icon ?? Icons.mic_none, color: color, size: 22),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (listening && icon != null) const _ListeningDot(),
              ],
            ),
            if (voice.choices.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (!voice.needsChoice)
                    Text(l10n.voiceInstead, style: theme.textTheme.bodySmall),
                  for (final choice in voice.choices)
                    Semantics(
                      identifier: VoiceIds.choice(choice.san),
                      child: ActionChip(
                        label: Text(context.displaySan(choice.san)),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => controller.choose(choice),
                      ),
                    ),
                ],
              ),
            ],
            if (voice.problem == VoiceProblem.permission)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () =>
                      unawaited(launchUrl(Uri.parse('app-settings:'))),
                  child: Text(l10n.voiceOpenSettings),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _problemText(AppLocalizations l10n, VoiceProblem problem) =>
      switch (problem) {
        VoiceProblem.notUnderstood => l10n.voiceNotUnderstood,
        VoiceProblem.noSpeech => l10n.voiceNoSpeech,
        VoiceProblem.permission => l10n.voicePermission,
        VoiceProblem.unavailable => l10n.voiceUnavailable,
        VoiceProblem.audio => l10n.voiceAudio,
        VoiceProblem.failed => l10n.voiceFailed,
      };
}

/// A red dot that breathes while the microphone is open.
class _ListeningDot extends StatefulWidget {
  const _ListeningDot();

  @override
  State<_ListeningDot> createState() => _ListeningDotState();
}

class _ListeningDotState extends State<_ListeningDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    // No endless animation for people who asked for less motion.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!MediaQuery.of(context).disableAnimations) {
        unawaited(_pulse.repeat(reverse: true));
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Center(
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.35, end: 1).animate(_pulse),
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
