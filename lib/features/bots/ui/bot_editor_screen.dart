// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/bot_models.dart';
import 'package:bogner_chess/core/game/game_metadata.dart' show PlayerColor;
import 'package:bogner_chess/core/game_scope/game_accounts.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_dialogs.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/bots/domain/bots_providers.dart';
import 'package:bogner_chess/features/bots/domain/opening_book.dart';
import 'package:bogner_chess/features/bots/ui/bots_ids.dart';
import 'package:bogner_chess/features/bots/ui/opening_picker.dart';
import 'package:bogner_chess/features/openings/domain/openings_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Makes a bot, or changes the one with [botId]. [opening] and [white]
/// fill in a new bot (from the openings page).
class BotEditorScreen extends ConsumerWidget {
  const BotEditorScreen({this.botId, this.opening, this.white, super.key});

  final String? botId;
  final String? opening;
  final bool? white;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = botId;
    final title = id == null ? l10n.botEditorNew : l10n.botEditorEdit;
    if (id == null) {
      return AppScaffold(
        title: title,
        body: _Form(
          initial: BotDraft(
            name: defaultBotName(elo: _defaultElo, opening: opening),
            elo: _defaultElo,
            opening: opening,
            playerColor: switch (white) {
              true => PlayerColor.white,
              false => PlayerColor.black,
              null => null,
            },
          ),
          nameEdited: false,
        ),
      );
    }
    final bot = ref.watch(botProvider(id));
    return AppScaffold(
      title: title,
      body: switch (bot) {
        AsyncData(value: final bot?) => _Form(
          initial: BotDraft(
            id: bot.id,
            name: bot.name,
            elo: bot.elo,
            playerColor: bot.playerColor,
            opening: bot.opening,
            openingLineOnly: bot.openingLineOnly,
          ),
          nameEdited:
              bot.name != defaultBotName(elo: bot.elo, opening: bot.opening),
        ),
        AsyncData() || AsyncError() => ErrorRetry(
          message: l10n.botsLoadFailed,
          onRetry: () => ref.invalidate(botsProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

const _defaultElo = 1500;

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.initial, required this.nameEdited});

  final BotDraft initial;

  /// The user wrote the name; it no longer follows rating and opening.
  final bool nameEdited;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  static const _log = Log('bot-editor');

  late final TextEditingController _name = TextEditingController(
    text: widget.initial.name,
  );
  late bool _nameEdited = widget.nameEdited;
  late int _elo = widget.initial.elo;
  late PlayerColor? _side = widget.initial.playerColor;
  late String? _opening = widget.initial.opening;
  late bool _only = widget.initial.openingLineOnly;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _changed(VoidCallback change) {
    setState(() {
      change();
      if (!_nameEdited) {
        _name.text = defaultBotName(elo: _elo, opening: _opening);
      }
    });
  }

  List<String> _yourFamilies() {
    final scope = ref.read(gameAccountsProvider).scope;
    final summary = ref.read(openingsProvider(scope)).value;
    return [
      for (final o in summary?.openings ?? const <OpeningSummary>[])
        familyOfOpening(o.name),
    ];
  }

  Future<void> _pickOpening(OpeningBook book) async {
    final family = await pickFamily(context, book, yours: _yourFamilies());
    if (family == null) return;
    _changed(() {
      _opening = family;
      _only = false;
    });
  }

  Future<void> _pickLine(OpeningBook book) async {
    final family = familyOfOpening(_opening!);
    final choice = await pickLine(context, book, family);
    if (choice == null) return;
    _changed(() {
      _opening = choice.opening;
      _only = choice.only;
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    setState(() => _busy = true);
    try {
      final bot = await ref
          .read(botsControllerProvider)
          .save(
            BotDraft(
              id: widget.initial.id,
              name: name.isEmpty
                  ? defaultBotName(elo: _elo, opening: _opening)
                  : name,
              elo: _elo,
              playerColor: _side,
              opening: _opening,
              openingLineOnly: _opening != null && _only,
            ),
          );
      if (!mounted) return;
      if (widget.initial.id == null) {
        context.pushReplacement(AppRoutes.newBotPlayOf(bot.id));
      } else {
        context.pop();
      }
    } on Object catch (error, stack) {
      _log.warning('save failed', error: error, stackTrace: stack);
      messenger.showSnackBar(SnackBar(content: Text(l10n.botSaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final id = widget.initial.id!;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.botDeleteConfirm(_name.text.trim()),
      message: l10n.botDeleteMessage,
      confirm: l10n.botDelete,
      cancel: l10n.botCancel,
      destructive: true,
      confirmKey: const ValueKey(BotsIds.confirmDelete),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(botsControllerProvider).remove(id);
      if (mounted) context.pop();
    } on Object catch (error, stack) {
      _log.warning('delete failed', error: error, stackTrace: stack);
      messenger.showSnackBar(SnackBar(content: Text(l10n.botSaveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final book = ref.watch(openingBookProvider).value;
    final opening = _opening;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Semantics(
          identifier: BotsIds.name,
          child: TextField(
            controller: _name,
            maxLength: 60,
            decoration: InputDecoration(labelText: l10n.botName),
            onChanged: (_) => _nameEdited = true,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.botStrength, style: theme.textTheme.titleSmall),
        Row(
          children: [
            Expanded(
              child: Semantics(
                identifier: BotsIds.elo,
                child: Slider(
                  value: _elo.toDouble(),
                  min: Bot.minElo.toDouble(),
                  max: Bot.maxElo.toDouble(),
                  divisions: (Bot.maxElo - Bot.minElo) ~/ 50,
                  label: '$_elo',
                  onChanged: (v) => _changed(() => _elo = v.round()),
                ),
              ),
            ),
            SizedBox(
              width: 96,
              child: Text(
                l10n.botRating(_elo),
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.botSide, style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 0, label: Text(l10n.botWhite)),
            ButtonSegment(value: 1, label: Text(l10n.botRandom)),
            ButtonSegment(value: 2, label: Text(l10n.botBlack)),
          ],
          selected: {
            switch (_side) {
              PlayerColor.white => 0,
              null => 1,
              PlayerColor.black => 2,
            },
          },
          onSelectionChanged: (s) => setState(
            () => _side = switch (s.single) {
              0 => PlayerColor.white,
              2 => PlayerColor.black,
              _ => null,
            },
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Semantics(
          identifier: BotsIds.opening,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.botOpening),
            subtitle: Text(
              opening == null ? l10n.botOpeningNone : familyOfOpening(opening),
            ),
            trailing: opening == null
                ? const Icon(Icons.chevron_right)
                : IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: l10n.botOpeningNone,
                    onPressed: () => _changed(() {
                      _opening = null;
                      _only = false;
                    }),
                  ),
            onTap: book == null ? null : () => unawaited(_pickOpening(book)),
          ),
        ),
        if (opening != null)
          Semantics(
            identifier: BotsIds.lines,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.botLines),
              subtitle: Text(
                _only
                    ? '$opening\n${l10n.botLineOnly}'
                    : l10n.botLinesAll(opening),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: book == null ? null : () => unawaited(_pickLine(book)),
            ),
          ),
        if (opening != null)
          Text(
            l10n.botLinesHint,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          identifier: BotsIds.save,
          child: FilledButton(
            onPressed: _busy ? null : () => unawaited(_save()),
            child: Text(
              widget.initial.id == null ? l10n.botPlay : l10n.botSave,
            ),
          ),
        ),
        if (widget.initial.id != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            identifier: BotsIds.delete,
            child: TextButton(
              onPressed: _busy ? null : () => unawaited(_delete()),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              child: Text(l10n.botDelete),
            ),
          ),
        ],
      ],
    );
  }
}
