// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The pieces of a chat with the coach: a message bubble, the question
/// field with its send button, and why a request failed.
library;

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

/// Why loading the thread or asking failed, for the user.
String coachChatErrorText(
  AppLocalizations l10n,
  ApiError error, {
  required bool loaded,
}) => switch (error) {
  ApiRejected(typename: 'RateLimitedError') => l10n.coachChatRateLimited,
  ApiRejected(typename: 'AiConsentRequiredError') => l10n.coachChatNeedsConsent,
  ApiRejected(typename: 'EmailNotVerifiedError') => l10n.coachChatNeedsEmail,
  _ => loaded ? l10n.coachChatSendFailed : l10n.coachChatLoadFailed,
};

/// The question field and the send button.
class CoachChatInput extends StatelessWidget {
  const CoachChatInput({
    required this.controller,
    required this.enabled,
    required this.maxLength,
    required this.onSend,
    this.inputIdentifier,
    this.sendIdentifier,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;
  final int maxLength;
  final VoidCallback onSend;
  final String? inputIdentifier;
  final String? sendIdentifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            identifier: inputIdentifier,
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 4,
              maxLength: maxLength,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: l10n.coachChatHint,
                counterText: '',
                isDense: true,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ),
        Semantics(
          identifier: sendIdentifier,
          child: IconButton(
            tooltip: l10n.coachChatSend,
            onPressed: enabled ? onSend : null,
            icon: const Icon(Icons.send),
          ),
        ),
      ],
    );
  }
}

/// One message: the coach's on the left, the student's on the right.
class CoachChatBubble extends StatelessWidget {
  const CoachChatBubble({
    required this.fromCoach,
    required this.child,
    super.key,
  });

  final bool fromCoach;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: fromCoach ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.85,
        ),
        decoration: BoxDecoration(
          color: fromCoach
              ? scheme.surfaceContainerHighest
              : scheme.primaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(
            color: fromCoach ? scheme.onSurface : scheme.onPrimaryContainer,
          ),
          child: child,
        ),
      ),
    );
  }
}
