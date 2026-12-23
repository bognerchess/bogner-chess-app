// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/domain/handle_rules.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Username and display name, checked while typing; the server's "taken"
/// and "invalid" show under the field. [initial] is null on first setup,
/// where an empty display name means the server's default.
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({this.initial, this.onSaved, super.key});

  final Player? initial;
  final ValueChanged<Player>? onSaved;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late final TextEditingController _handle = TextEditingController(
    text: widget.initial?.handle ?? '',
  );
  late final TextEditingController _displayName = TextEditingController(
    text: widget.initial?.displayName ?? '',
  );

  /// Set by the server's answer; cleared when the username changes.
  String? _serverError;
  bool _touched = false;
  bool _saving = false;

  @override
  void dispose() {
    _handle.dispose();
    _displayName.dispose();
    super.dispose();
  }

  String get _normalized => HandleRules.normalize(_handle.text);

  bool get _displayNameTooLong =>
      _displayName.text.trim().length > HandleRules.displayNameMaxLength;

  bool get _valid =>
      HandleRules.check(_normalized) == null && !_displayNameTooLong;

  Future<void> _save() async {
    if (!_valid || _saving) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final displayName = _displayName.text.trim();
      final player = await ref
          .read(teachingControllerProvider)
          .setProfile(
            handle: _normalized,
            displayName: displayName.isEmpty ? null : displayName,
          );
      if (!mounted) return;
      widget.onSaved?.call(player);
    } on HandleTaken {
      if (mounted) setState(() => _serverError = l10n.teachingHandleTaken);
    } on HandleChangeTooSoon catch (error) {
      if (mounted) {
        final next = error.nextChangeAt;
        setState(
          () => _serverError = next == null
              ? l10n.teachingHandleChangeTooSoonLater
              : l10n.teachingHandleChangeTooSoon(
                  DateFormat.yMMMd(l10n.localeName).format(next.toLocal()),
                ),
        );
      }
    } on HandleInvalid catch (error) {
      if (mounted) {
        setState(() => _serverError = handleReasonText(context, error.reason));
      }
    } on ContentNotAllowed {
      if (mounted) setState(() => _serverError = l10n.contentNotAllowedName);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.teachingSaveFailed)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reason = HandleRules.check(_normalized);
    final handleError =
        _serverError ??
        (_touched && reason != null ? handleReasonText(context, reason) : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          identifier: TeachingIds.handle,
          child: TextField(
            controller: _handle,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.none,
            inputFormatters: handleInputFormatters,
            decoration: InputDecoration(
              labelText: l10n.teachingHandleLabel,
              prefixText: '@',
              helperText: widget.initial == null
                  ? l10n.teachingHandleHelp
                  : '${l10n.teachingHandleHelp}\n${l10n.teachingHandleChangeRule}',
              helperMaxLines: 4,
              errorText: handleError,
              errorMaxLines: 2,
            ),
            onChanged: (_) => setState(() {
              _touched = true;
              _serverError = null;
            }),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          identifier: TeachingIds.displayName,
          child: TextField(
            controller: _displayName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.teachingDisplayNameLabel,
              helperText: widget.initial == null
                  ? l10n.teachingDisplayNameDefault
                  : null,
              helperMaxLines: 2,
              errorText: _displayNameTooLong
                  ? l10n.teachingDisplayNameTooLong
                  : null,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => unawaited(_save()),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          identifier: TeachingIds.save,
          child: FilledButton(
            onPressed: _valid && !_saving ? () => unawaited(_save()) : null,
            child: _saving
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.teachingSave),
          ),
        ),
      ],
    );
  }
}

/// The user's own profile, from the teaching home's menu.
class ProfileEditScreen extends ConsumerWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(myPlayerProfileProvider);
    return AppScaffold(
      title: l10n.teachingProfileTitle,
      body: switch (profile) {
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            ProfileForm(initial: value, onSaved: (_) => context.pop()),
          ],
        ),
        AsyncError() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(myPlayerProfileProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// The first visit to Unterricht or the contacts: the username form.
class ProfileSetup extends StatelessWidget {
  const ProfileSetup({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text(l10n.profileSetupTitle, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.profileSetupIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        const ProfileForm(),
      ],
    );
  }
}
