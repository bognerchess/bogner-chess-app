// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/coach_chat_api.dart';
import 'package:bogner_chess/core/chess/san_localizer.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/coach_chat_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/chat_moves.dart';
import '../domain/coach_chat_controller.dart';
import '../domain/review_controller.dart';
import 'coach_tab.dart' show MoveLinkText;
import 'review_ids.dart';

/// Opens the chat about the move at [ply]. With [explain] the sheet asks the
/// standard question about the move by itself, if the thread is empty. The sheet leaves the top of the
/// screen free, so a move tapped in an answer is visible on the board; the
/// board goes back to the game when the sheet closes.
Future<void> showCoachChat(
  BuildContext context, {
  required String gameId,
  required int ply,
  required String moveLabel,
  bool explain = false,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    barrierColor: Colors.black12,
    builder: (_) => CoachChatSheet(
      gameId: gameId,
      ply: ply,
      moveLabel: moveLabel,
      explain: explain,
    ),
  );
  container
      .read(reviewControllerProvider(ReviewTarget(gameId)).notifier)
      .clearPreview();
}

class CoachChatSheet extends ConsumerStatefulWidget {
  const CoachChatSheet({
    super.key,
    required this.gameId,
    required this.ply,
    required this.moveLabel,
    this.explain = false,
  });

  final String gameId;
  final int ply;
  final String moveLabel;

  /// Ask the standard question about the move when the thread is empty.
  final bool explain;

  /// Share of the screen height the sheet takes while the keyboard is closed.
  static const double heightFactor = 0.44;

  @override
  ConsumerState<CoachChatSheet> createState() => _CoachChatSheetState();
}

class _CoachChatSheetState extends ConsumerState<CoachChatSheet> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  CoachChatKey get _key => GameMoveChat(gameId: widget.gameId, ply: widget.ply);

  @override
  void initState() {
    super.initState();
    if (widget.explain) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          ref
              .read(coachChatControllerProvider(_key).notifier)
              .explain(
                context.l10n.coachChatExplainQuestion,
                languageCode: Localizations.localeOf(context).languageCode,
              ),
        );
      });
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final question = _input.text;
    if (question.trim().isEmpty) return;
    // The field keeps the question until the answer is in, so a failed send
    // can be sent again without typing it anew.
    FocusScope.of(context).unfocus();
    unawaited(
      ref
          .read(coachChatControllerProvider(_key).notifier)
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
    final chat = ref.watch(coachChatControllerProvider(_key));
    final review = reviewControllerProvider(ReviewTarget(widget.gameId));
    ref
      ..watch(review)
      ..listen(coachChatControllerProvider(_key), (previous, next) {
        if (previous?.messages.length != next.messages.length ||
            previous?.sending != next.sending) {
          _scrollToEnd();
        }
        if ((previous?.messages.length ?? 0) < next.messages.length &&
            previous?.sending == true) {
          _input.clear();
        }
      });
    final controller = ref.read(review.notifier);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final height =
        MediaQuery.sizeOf(context).height * CoachChatSheet.heightFactor;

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
                        if (chat.messages.isEmpty && !chat.sending)
                          Text(
                            l10n.coachChatEmpty,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        for (final message in chat.messages)
                          CoachChatBubble(
                            fromCoach: message.fromCoach,
                            child: message.fromCoach
                                ? _Answer(
                                    message: message,
                                    showsMove: controller.showsMove,
                                    onShowMove: controller.showMove,
                                  )
                                : Text(message.text),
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
                  onSend: _send,
                  inputIdentifier: ReviewIds.chatInput,
                  sendIdentifier: ReviewIds.chatSend,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A coach answer with the moves it names tappable: a tap shows the position
/// on the board above the sheet.
class _Answer extends StatelessWidget {
  const _Answer({
    required this.message,
    required this.showsMove,
    required this.onShowMove,
  });

  final CoachChatMessage message;
  final bool Function(MoveTarget target) showsMove;
  final ValueChanged<MoveTarget> onShowMove;

  @override
  Widget build(BuildContext context) {
    final facts = message.facts;
    return MoveLinkText(
      text: message.text,
      movesMentioned: facts?.movesMentioned ?? const [],
      moveTargets: facts == null
          ? const {}
          : chatMoveTargets(facts, text: message.text),
      showsMove: showsMove,
      identifierSuffix: '-chat-${message.id}',
      onShowMove: onShowMove,
    );
  }
}
