// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/coach_chat_widgets.dart';
import 'package:bogner_chess/features/review/domain/coach_chat_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility identifiers of the sheet.
abstract final class OpeningCoachIds {
  static const String input = 'opening-coach-input';
  static const String send = 'opening-coach-send';
  static const String why = 'opening-coach-why';
}

/// Questions to the coach about the last of [moves] (SAN from the start) of
/// [white]'s line; [moveLabel] is that move numbered, e.g. "3. Bc4".
Future<void> showOpeningCoach(
  BuildContext context, {
  required bool white,
  required List<String> moves,
  required String moveLabel,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  // Above the tab bar, not under it.
  useRootNavigator: true,
  builder: (_) => OpeningCoachSheet(
    chat: OpeningMoveChat(white: white, moves: moves),
    moveLabel: moveLabel,
  ),
);

class OpeningCoachSheet extends ConsumerStatefulWidget {
  const OpeningCoachSheet({
    required this.chat,
    required this.moveLabel,
    super.key,
  });

  final OpeningMoveChat chat;
  final String moveLabel;

  /// Share of the screen height the sheet takes while the keyboard is closed.
  static const double heightFactor = 0.6;

  @override
  ConsumerState<OpeningCoachSheet> createState() => _OpeningCoachSheetState();
}

class _OpeningCoachSheetState extends ConsumerState<OpeningCoachSheet> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _ask(String question) {
    if (question.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    unawaited(
      ref
          .read(coachChatControllerProvider(widget.chat).notifier)
          .ask(
            question,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      unawaited(
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final provider = coachChatControllerProvider(widget.chat);
    final chat = ref.watch(provider);
    ref.listen(provider, (previous, next) {
      if (previous?.messages.length != next.messages.length ||
          previous?.sending != next.sending) {
        _scrollToEnd();
      }
      // The field keeps the question until the answer is in.
      if ((previous?.messages.length ?? 0) < next.messages.length &&
          previous?.sending == true) {
        _input.clear();
      }
    });
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final height =
        MediaQuery.sizeOf(context).height * OpeningCoachSheet.heightFactor;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Text(
                l10n.coachChatTitle(context.displaySanInText(widget.moveLabel)),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: chat.loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      controller: _scroll,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.page,
                        vertical: AppSpacing.xs,
                      ),
                      children: [
                        if (chat.messages.isEmpty && !chat.sending) ...[
                          Text(
                            l10n.openingCoachEmpty,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: muted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Semantics(
                              identifier: OpeningCoachIds.why,
                              child: ActionChip(
                                label: Text(l10n.openingCoachWhy),
                                onPressed: () => _ask(l10n.openingCoachWhy),
                              ),
                            ),
                          ),
                        ],
                        for (final message in chat.messages)
                          CoachChatBubble(
                            fromCoach: message.fromCoach,
                            child: Text(
                              message.fromCoach
                                  ? context.displaySanInText(message.text)
                                  : message.text,
                            ),
                          ),
                        if (chat.pendingQuestion case final question?) ...[
                          CoachChatBubble(
                            fromCoach: false,
                            child: Text(question),
                          ),
                          CoachChatBubble(
                            fromCoach: true,
                            child: Text(
                              l10n.coachChatThinking,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                        if (chat.error case final error?)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Text(
                              coachChatErrorText(
                                l10n,
                                error,
                                loaded: !chat.loading,
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.xs,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: CoachChatInput(
                  controller: _input,
                  enabled: !chat.sending,
                  maxLength: CoachChatController.maxQuestionLength,
                  onSend: () => _ask(_input.text),
                  inputIdentifier: OpeningCoachIds.input,
                  sendIdentifier: OpeningCoachIds.send,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
