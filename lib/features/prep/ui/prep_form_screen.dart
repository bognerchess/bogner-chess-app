// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:bogner_chess/features/prep/ui/ai_prep_request.dart';
import 'package:bogner_chess/features/prep/ui/opponent_picker.dart';
import 'package:bogner_chess/features/prep/ui/prep_widgets.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A new prep, or the details of one (title, side, date, opponent). The
/// lines are edited in the editor.
class PrepFormScreen extends ConsumerWidget {
  const PrepFormScreen({this.prepId, super.key});

  final String? prepId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = prepId;
    if (id == null) {
      return AppScaffold(
        title: l10n.prepNew,
        body: _Form(
          initial: GamePrepDraft(title: '', color: PlayerColor.white),
        ),
      );
    }
    final prep = ref.watch(gamePrepProvider(id));
    return AppScaffold(
      title: l10n.prepDetails,
      body: switch (prep) {
        AsyncData(value: final prep?) => _Form(initial: GamePrepDraft.of(prep)),
        AsyncData() || AsyncError() => ErrorRetry(
          message: l10n.prepLoadFailed,
          onRetry: () => ref.invalidate(gamePrepProvider(id)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.initial});

  final GamePrepDraft initial;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  static const _log = Log('prep-form');

  late final TextEditingController _title = TextEditingController(
    text: widget.initial.title,
  );
  late final TextEditingController _rating = TextEditingController(
    text: widget.initial.opponentRating?.toString() ?? '',
  );
  late PlayerColor _color = widget.initial.color;
  late GameDate? _date = widget.initial.gameDate;
  late String? _opponentId = widget.initial.opponentId;
  late String? _opponentName = widget.initial.opponentName;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _rating.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date?.toLocalDateTime() ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null || !mounted) return;
    setState(() => _date = GameDate(picked.year, picked.month, picked.day));
  }

  Future<void> _pickOpponent() async {
    final choice = await pickOpponent(context);
    if (choice == null || !mounted) return;
    setState(() {
      switch (choice) {
        case OpponentChosen(:final opponent):
          _opponentId = opponent.id;
          _opponentName = opponent.name;
          if (_rating.text.isEmpty && opponent.standardRating != null) {
            _rating.text = '${opponent.standardRating}';
          }
        case OpponentCleared():
          _opponentId = null;
          _opponentName = null;
      }
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final title = _title.text.trim();
    setState(() => _busy = true);
    try {
      final prep = await ref
          .read(prepControllerProvider)
          .save(
            GamePrepDraft(
              id: widget.initial.id,
              title: title.isNotEmpty
                  ? title
                  : _opponentName ?? l10n.prepDefaultTitle,
              color: _color,
              gameDate: _date,
              opponentId: _opponentId,
              opponentName: _opponentName,
              opponentRating: int.tryParse(_rating.text.trim()),
              notes: widget.initial.notes,
              pgn: widget.initial.pgn,
            ),
          );
      if (!mounted) return;
      if (widget.initial.id == null) {
        context.pushReplacement(AppRoutes.learnPrepOf(prep.id));
      } else {
        context.pop();
      }
    } on Object catch (error, stack) {
      _log.warning('save failed', error: error, stackTrace: stack);
      messenger.showSnackBar(SnackBar(content: Text(l10n.prepSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The AI coach makes the prep from what the form says; the new prep opens
  /// at once and shows that the coach is at work.
  Future<void> _requestAi() async {
    final opponentId = _opponentId;
    if (opponentId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.prepAiNeedsOpponent)));
      return;
    }
    final title = _title.text.trim();
    setState(() => _busy = true);
    try {
      final prep = await sendAiPrepRequest(
        context,
        ref,
        (language) => ref
            .read(prepControllerProvider)
            .requestAi(
              opponentId: opponentId,
              color: _color,
              title: title.isEmpty ? null : title,
              gameDate: _date,
              language: language,
            ),
      );
      if (prep != null && mounted) {
        context.pushReplacement(AppRoutes.learnPrepOf(prep.id));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Semantics(
          identifier: PrepIds.title,
          child: TextField(
            controller: _title,
            maxLength: 120,
            decoration: InputDecoration(
              labelText: l10n.prepFieldTitle,
              hintText: l10n.prepFieldTitleHint,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.prepFieldSide, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<PlayerColor>(
          segments: [
            ButtonSegment(
              value: PlayerColor.white,
              label: Text(l10n.prepWhite),
            ),
            ButtonSegment(
              value: PlayerColor.black,
              label: Text(l10n.prepBlack),
            ),
          ],
          selected: {_color},
          onSelectionChanged: (s) => setState(() => _color = s.single),
        ),
        const SizedBox(height: AppSpacing.md),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.prepFieldDate),
          subtitle: Text(
            _date == null
                ? l10n.prepFieldDateNone
                : prepDateLabel(context, _date!),
          ),
          trailing: _date == null
              ? const Icon(Icons.calendar_today_outlined)
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: l10n.prepFieldDateNone,
                  onPressed: () => setState(() => _date = null),
                ),
          onTap: () => unawaited(_pickDate()),
        ),
        Semantics(
          identifier: PrepIds.opponent,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.prepFieldOpponent),
            subtitle: Text(_opponentName ?? l10n.prepFieldOpponentNone),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(_pickOpponent()),
          ),
        ),
        TextField(
          controller: _rating,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          decoration: InputDecoration(labelText: l10n.prepFieldRating),
        ),
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          identifier: PrepIds.save,
          child: FilledButton(
            onPressed: _busy ? null : () => unawaited(_save()),
            child: Text(
              widget.initial.id == null ? l10n.prepCreate : l10n.prepSave,
            ),
          ),
        ),
        if (widget.initial.id == null) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            identifier: PrepIds.aiCreate,
            child: OutlinedButton.icon(
              onPressed: _busy ? null : () => unawaited(_requestAi()),
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(l10n.prepAiCreate),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.prepAiCreateHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
