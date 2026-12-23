// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:ui' show ImageByteFormat;

import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/share/image_sharer.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Where a shared card sends people: the website's app page.
const appLinkHost = 'bognerchess.com/app';
const appLink = 'https://$appLinkHost';

/// Shows [card] as it will be sent, with a button that shares it: the image,
/// plus [text] with the link for apps that take text.
Future<void> showShareCardSheet(
  BuildContext context, {
  required Widget card,
  required String text,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (context) => ShareCardSheet(card: card, text: text),
);

class ShareCardSheet extends ConsumerStatefulWidget {
  const ShareCardSheet({required this.card, required this.text, super.key});

  /// A [ShareCardFrame], drawn at its own size.
  final Widget card;
  final String text;

  @override
  ConsumerState<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends ConsumerState<ShareCardSheet> {
  final _card = GlobalKey();
  final _button = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final boundary =
        _card.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    final button = _button.currentContext?.findRenderObject() as RenderBox?;
    final origin = button == null
        ? null
        : button.localToGlobal(Offset.zero) & button.size;
    setState(() => _sharing = true);
    try {
      // The card is drawn at its own 360 points wide whatever the preview's
      // scale, so this is always 1080 by 1350 pixels.
      final image = await boundary!.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ImageByteFormat.png);
      image.dispose();
      await ref.read(imageSharerProvider)(
        png: data!.buffer.asUint8List(),
        text: widget.text,
        origin: origin,
      );
    } on Object {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.rewardsShareFailed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final height = MediaQuery.sizeOf(context).height;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              // Room for the button on short screens.
              constraints: BoxConstraints(maxHeight: height * 0.62),
              child: FittedBox(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  child: RepaintBoundary(key: _card, child: widget.card),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              key: _button,
              onPressed: _sharing ? null : _share,
              icon: const Icon(CupertinoIcons.share),
              label: Text(l10n.rewardsShareSend),
            ),
          ],
        ),
      ),
    );
  }
}

/// The frame of every picture that gets shared: the brand's dark colours
/// whatever the app's theme, the logo in its light on-dark colours, a title,
/// [child] in the middle and where to get the app. 360 by 450 points, 4:5,
/// the portrait size feeds and chats show uncropped.
class ShareCardFrame extends StatelessWidget {
  const ShareCardFrame({required this.title, required this.child, super.key});

  static const Size size = Size(360, 450);

  final String title;

  /// Drawn in the dark theme, centred in the space between title and link.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Theme(
      data: AppTheme.dark(),
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final colors = AppColors.of(context);
          return SizedBox.fromSize(
            size: size,
            child: ColoredBox(
              color: AppPalette.darkBackground,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/brand/logo_on_dark.png',
                          width: 44,
                          height: 44,
                        ),
                        const SizedBox(width: AppSpacing.sm + 4),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'BOGNER CHESS',
                                style: AppText.eyebrow(context),
                              ),
                              Text(title, style: AppText.serif(context, 26)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Expanded(child: Center(child: child)),
                    Divider(color: theme.colorScheme.outlineVariant),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.rewardsShareCardCta,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      appLinkHost,
                      style: AppText.eyebrow(context)
                          .copyWith(fontSize: 15, color: colors.eyebrow),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
