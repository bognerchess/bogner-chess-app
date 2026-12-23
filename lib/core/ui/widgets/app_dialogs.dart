// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'package:cupertino_ui/cupertino_ui.dart';

/// An iOS alert that explains something, with one button to close it.
Future<void> showInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String close,
}) => showCupertinoDialog<void>(
  context: context,
  barrierDismissible: true,
  builder: (context) => CupertinoAlertDialog(
    title: Text(title),
    content: Text(message),
    actions: [
      CupertinoDialogAction(
        isDefaultAction: true,
        onPressed: () => Navigator.of(context).pop(),
        child: Text(close),
      ),
    ],
  ),
);

/// An iOS alert that asks for one decision. True when [confirm] was chosen,
/// false or null otherwise. A [destructive] confirmation is red, with cancel
/// as the bold default, as iOS shows a delete.
Future<bool?> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
  required String cancel,
  bool destructive = false,
  Key? confirmKey,
}) => showCupertinoDialog<bool>(
  context: context,
  barrierDismissible: true,
  builder: (context) => CupertinoAlertDialog(
    title: Text(title),
    content: Text(message),
    actions: [
      CupertinoDialogAction(
        // A destructive confirm leaves the bold default to cancel.
        isDefaultAction: destructive,
        onPressed: () => Navigator.of(context).pop(false),
        child: Text(cancel),
      ),
      CupertinoDialogAction(
        key: confirmKey,
        isDefaultAction: !destructive,
        isDestructiveAction: destructive,
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(confirm),
      ),
    ],
  ),
);
