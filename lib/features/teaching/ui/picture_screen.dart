// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/links/link_launcher.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/core/ui/widgets/app_scaffold.dart';
import 'package:bogner_chess/core/ui/widgets/error_retry.dart';
import 'package:bogner_chess/features/teaching/data/photo_source.dart';
import 'package:bogner_chess/features/teaching/domain/avatars.dart';
import 'package:bogner_chess/features/teaching/domain/profile_photos.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/features/teaching/ui/teaching_widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The user's profile picture: a photo for contacts, an avatar for everyone.
class PictureScreen extends ConsumerWidget {
  const PictureScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final me = ref.watch(myPlayerProfileProvider);
    return AppScaffold(
      title: l10n.teachingPictureTitle,
      body: switch (me) {
        // The value first: the reload after a change keeps the screen, its
        // scroll position included, instead of a spinner.
        AsyncValue(value: final player?) => _Picture(me: player),
        AsyncError() || AsyncData() => ErrorRetry(
          message: l10n.teachingLoadFailed,
          onRetry: () => ref.invalidate(myPlayerProfileProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Picture extends ConsumerStatefulWidget {
  const _Picture({required this.me});

  final Player me;

  @override
  ConsumerState<_Picture> createState() => _PictureState();
}

class _PictureState extends ConsumerState<_Picture> {
  static const double _previewRadius = 56;

  bool _busy = false;

  /// The profile as the last change returned it, shown until the reloaded
  /// one arrives: the ring and the preview follow the tap, not the reload.
  Player? _changed;

  @override
  void didUpdateWidget(_Picture old) {
    super.didUpdateWidget(old);
    if (old.me != widget.me) _changed = null;
  }

  Future<void> _change(Future<Player> Function() change) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      final changed = await change();
      if (mounted) setState(() => _changed = changed);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (error) {
            ApiRejected(messageKey: 'web_api_errors.photo_invalid') =>
              l10n.teachingPhotoInvalid,
            ApiRejected(typename: 'RateLimitedError') =>
              l10n.teachingPictureRateLimited,
            _ => l10n.teachingPictureFailed,
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick(PhotoOrigin origin) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final openSettings = ref.read(linkLauncherProvider);
    final Uint8List? image;
    try {
      image = await ref.read(photoSourceProvider).pick(origin);
    } on Object catch (error) {
      // iOS asks only once: after a refusal the picker fails without a word,
      // and only the Settings app can change it.
      final code = error is PlatformException ? error.code : null;
      final refused = switch (code) {
        'camera_access_denied' ||
        'camera_access_restricted' => l10n.teachingPhotoCameraDenied,
        'photo_access_denied' ||
        'photo_access_restricted' => l10n.teachingPhotoLibraryDenied,
        _ => null,
      };
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(refused ?? l10n.teachingPhotoPickFailed),
            action: code != null && code.endsWith('_access_denied')
                ? SnackBarAction(
                    label: l10n.teachingPhotoOpenSettings,
                    onPressed: () => unawaited(
                      openSettings(Uri.parse('app-settings:'))
                          .catchError((Object _) => false),
                    ),
                  )
                : null,
          ),
        );
      return;
    }
    if (image == null || !mounted) return;
    final picked = image;
    final use = await showCupertinoDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _PhotoConfirm(image: picked),
    );
    if (use != true || !mounted) return;
    await _change(() => ref.read(teachingControllerProvider).setPhoto(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final me = _changed ?? widget.me;
    final controller = ref.read(teachingControllerProvider);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    void choose(String? avatar) {
      if (_busy || avatar == me.avatar) return;
      unawaited(_change(() => controller.setAvatar(avatar)));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      children: [
        SizedBox(
          height: 2 * _previewRadius,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // A bundled avatar is drawn for 80 pt: larger it turns soft.
              PlayerAvatar(
                player: me,
                radius:
                    (!kPhotoUploadEnabled || me.photoId == null) &&
                        avatarAssetOf(me.avatar) != null
                    ? kAvatarAssetRadius
                    : _previewRadius,
              ),
              if (_busy) const CircularProgressIndicator(),
            ],
          ),
        ),
        if (kPhotoUploadEnabled) ...[
          TeachingSectionHeader(l10n.teachingPhotoSection),
          Text(l10n.teachingPhotoHint, style: muted),
          const SizedBox(height: AppSpacing.sm),
          TeachingCard(
            child: Column(
              children: [
                _Action(
                  id: TeachingIds.photoLibrary,
                  icon: CupertinoIcons.photo_on_rectangle,
                  label: l10n.teachingPhotoChoose,
                  onTap: _busy
                      ? null
                      : () => unawaited(_pick(PhotoOrigin.library)),
                ),
                _Action(
                  id: TeachingIds.photoCamera,
                  icon: CupertinoIcons.camera,
                  label: l10n.teachingPhotoTake,
                  onTap: _busy
                      ? null
                      : () => unawaited(_pick(PhotoOrigin.camera)),
                ),
                if (me.photoId != null)
                  _Action(
                    id: TeachingIds.photoRemove,
                    icon: CupertinoIcons.delete,
                    label: l10n.teachingPhotoRemove,
                    destructive: true,
                    onTap: _busy
                        ? null
                        : () => unawaited(
                            _change(() => controller.setPhoto(null)),
                          ),
                  ),
              ],
            ),
          ),
        ],
        TeachingSectionHeader(l10n.teachingAvatarSection),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          children: [
            _AvatarChoice(
              id: TeachingIds.avatarNone,
              label: l10n.teachingAvatarNone,
              selected: me.avatar == null,
              onTap: () => choose(null),
              child: PlayerAvatar.named(
                displayName: me.displayName,
                handle: me.handle,
                radius: 40,
              ),
            ),
            for (final (i, id) in kAvatarIds.indexed)
              _AvatarChoice(
                id: TeachingIds.avatar(id),
                label: l10n.teachingAvatarLabel(i + 1),
                selected: me.avatar == id,
                onTap: () => choose(id),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  backgroundImage: AssetImage(avatarAssetOf(id)!),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Asks before a picked photo is uploaded, with the picture as the contacts
/// will see it: round, the middle square of it (the server crops the same).
class _PhotoConfirm extends StatelessWidget {
  const _PhotoConfirm({required this.image});

  final Uint8List image;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CupertinoAlertDialog(
      title: Text(l10n.teachingPhotoConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.md),
          Semantics(
            identifier: TeachingIds.photoPreview,
            image: true,
            child: ClipOval(
              child: Image.memory(
                image,
                width: 176,
                height: 176,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (context, _, _) => const SizedBox.square(
                  dimension: 176,
                  child: Icon(CupertinoIcons.photo, size: 48),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.teachingPhotoConfirmMessage),
        ],
      ),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.teachingCancel),
        ),
        CupertinoDialogAction(
          key: const ValueKey(TeachingIds.photoUse),
          isDefaultAction: true,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.teachingPhotoUse),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.id,
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final String id;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? Theme.of(context).colorScheme.error : null;
    return Semantics(
      identifier: id,
      button: true,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label, style: TextStyle(color: color)),
        enabled: onTap != null,
        onTap: onTap,
      ),
    );
  }
}

class _AvatarChoice extends StatelessWidget {
  const _AvatarChoice({
    required this.id,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String id;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      identifier: id,
      label: label,
      button: true,
      selected: selected,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 3,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: FittedBox(child: child),
          ),
        ),
      ),
    );
  }
}
