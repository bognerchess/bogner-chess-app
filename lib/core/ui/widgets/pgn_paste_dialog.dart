// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A dialog to paste PGN text, filled from the clipboard when it holds some.
Future<String?> askForPastedPgn(BuildContext context) async {
  final l10n = context.l10n;
  final clipboard = await Clipboard.getData(Clipboard.kTextPlain);
  if (!context.mounted) return null;
  final controller = TextEditingController(text: clipboard?.text ?? '');
  final text = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.prepPgnPaste),
      content: TextField(
        controller: controller,
        minLines: 6,
        maxLines: 14,
        style: const TextStyle(fontFamily: 'Courier', fontSize: 13),
        decoration: InputDecoration(hintText: l10n.prepPgnPasteHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.prepCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(controller.text),
          child: Text(l10n.prepPgnUse),
        ),
      ],
    ),
  );
  controller.dispose();
  return text == null || text.trim().isEmpty ? null : text;
}
