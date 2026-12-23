// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/models/game_prep_models.dart';
import 'package:bogner_chess/core/fide/fide_search.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/log.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/prep/domain/prep_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the user chose in [pickOpponent].
sealed class OpponentChoice {
  const OpponentChoice();
}

final class OpponentChosen extends OpponentChoice {
  const OpponentChosen(this.opponent);
  final Opponent opponent;
}

/// No opponent record for this prep.
final class OpponentCleared extends OpponentChoice {
  const OpponentCleared();
}

/// One of the user's opponents, a new one (from FIDE or typed in), or none.
/// Null when the sheet was closed.
Future<OpponentChoice?> pickOpponent(BuildContext context) =>
    showModalBottomSheet<OpponentChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const _OpponentSheet(),
    );

class _OpponentSheet extends ConsumerWidget {
  const _OpponentSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final opponents = ref.watch(opponentsProvider);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          Text(l10n.prepFieldOpponent, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_add_alt),
            title: Text(l10n.prepOpponentNew),
            onTap: () async {
              final created = await showDialog<Opponent>(
                context: context,
                builder: (_) => const _NewOpponentDialog(),
              );
              if (created != null && context.mounted) {
                Navigator.of(context).pop(OpponentChosen(created));
              }
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.block),
            title: Text(l10n.prepFieldOpponentNone),
            onTap: () => Navigator.of(context).pop(const OpponentCleared()),
          ),
          const Divider(),
          ...switch (opponents) {
            AsyncData(value: final list) when list.isEmpty => [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text(l10n.prepOpponentsEmpty),
              ),
            ],
            AsyncData(value: final list) => [
              for (final opponent in list)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text([?opponent.title, opponent.name].join(' ')),
                  subtitle: switch ([
                    if (opponent.standardRating case final rating?) '$rating',
                    ?opponent.federation,
                    if (opponent.fideId case final id?) 'FIDE $id',
                  ]) {
                    final List<String> parts when parts.isNotEmpty => Text(
                      parts.join(' · '),
                    ),
                    _ => null,
                  },
                  onTap: () =>
                      Navigator.of(context).pop(OpponentChosen(opponent)),
                ),
            ],
            AsyncError() => [Text(l10n.prepLoadFailed)],
            _ => [const Center(child: CircularProgressIndicator())],
          },
        ],
      ),
    );
  }
}

/// A new opponent from the FIDE rating list, found by name or id; a tap on
/// a match adds it.
class _NewOpponentDialog extends ConsumerStatefulWidget {
  const _NewOpponentDialog();

  @override
  ConsumerState<_NewOpponentDialog> createState() => _NewOpponentDialogState();
}

class _NewOpponentDialogState extends ConsumerState<_NewOpponentDialog> {
  static const _log = Log('prep-opponent');

  /// Typing pauses this long before FIDE is asked.
  static const searchDelay = Duration(milliseconds: 600);

  final _query = TextEditingController();
  Timer? _debounce;

  /// The text the shown results are for; a newer search replaces them.
  String? _searched;
  List<FidePlayer> _results = const [];
  bool _searching = false;

  /// The match being added.
  int? _adding;
  String? _error;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onQueryChanged(String text) {
    _debounce?.cancel();
    if (text.trim().length < FideSearch.minLength) {
      setState(() {
        _searched = null;
        _results = const [];
        _error = null;
      });
      return;
    }
    _debounce = Timer(searchDelay, () => unawaited(_search()));
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final text = _query.text.trim();
    if (text.length < FideSearch.minLength || text == _searched) return;
    final l10n = context.l10n;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final players = await ref.read(fideSearchProvider).search(text);
      // Only the answer to what is in the field now.
      if (!mounted || _query.text.trim() != text) return;
      setState(() {
        _searched = text;
        _results = players;
      });
    } on Object catch (error, stack) {
      _log.warning('FIDE search failed', error: error, stackTrace: stack);
      if (mounted) setState(() => _error = l10n.prepOpponentFideFailed);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _add(FidePlayer player) async {
    if (_adding != null) return;
    final l10n = context.l10n;
    setState(() {
      _adding = player.fideId;
      _error = null;
    });
    try {
      final opponent = await ref
          .read(prepControllerProvider)
          .createOpponent(
            firstName: player.firstName,
            lastName: player.lastName,
            fide: player,
          );
      if (mounted) Navigator.of(context).pop(opponent);
    } on Object catch (error, stack) {
      _log.warning('create failed', error: error, stackTrace: stack);
      if (mounted) setState(() => _error = l10n.prepSaveFailed);
    } finally {
      if (mounted) setState(() => _adding = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return AlertDialog(
      title: Text(l10n.prepOpponentNew),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _query,
                autofocus: true,
                textInputAction: TextInputAction.search,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.prepOpponentFideSearch,
                  hintText: l10n.prepOpponentFideSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searching
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
                onChanged: _onQueryChanged,
                onSubmitted: (_) => unawaited(_search()),
              ),
              if (_searched != null && _results.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    l10n.prepOpponentFideNone,
                    style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                  ),
                ),
              if (_results.isNotEmpty) const SizedBox(height: AppSpacing.xs),
              for (final player in _results)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  enabled: _adding == null,
                  title: Text(
                    [
                      ?player.title,
                      '${player.lastName}, ${player.firstName}',
                    ].join(' '),
                  ),
                  subtitle: Text(_details(l10n, player)),
                  trailing: _adding == player.fideId
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.add_circle_outline, color: muted),
                  onTap: () => unawaited(_add(player)),
                ),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    error,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.prepCancel),
        ),
      ],
    );
  }

  /// "ARM · 1622 · born 2016 · FIDE 13329618".
  static String _details(AppLocalizations l10n, FidePlayer player) => [
    ?player.federation,
    if (player.standardRating case final rating?) '$rating',
    if (player.birthYear case final year?) l10n.prepOpponentFideBorn(year),
    'FIDE ${player.fideId}',
  ].join(' · ');
}
