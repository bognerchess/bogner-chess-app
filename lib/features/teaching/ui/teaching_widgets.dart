// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

import 'dart:async';

import 'package:bogner_chess/core/api/api_error.dart';
import 'package:bogner_chess/core/api/models/teaching_models.dart';
import 'package:bogner_chess/core/l10n/l10n.dart';
import 'package:bogner_chess/core/ui/theme.dart';
import 'package:bogner_chess/features/teaching/domain/avatars.dart';
import 'package:bogner_chess/features/teaching/domain/handle_rules.dart';
import 'package:bogner_chess/features/teaching/domain/profile_photos.dart';
import 'package:bogner_chess/features/teaching/domain/teaching_providers.dart';
import 'package:bogner_chess/router.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Semantics identifiers for tests and the simulator.
abstract final class TeachingIds {
  static const String handle = 'teaching-handle';
  static const String displayName = 'teaching-display-name';
  static const String save = 'teaching-save';
  static const String search = 'teaching-search';
  static const String menu = 'teaching-menu';
  static const String addContact = 'teaching-add-contact';
  static const String removeContact = 'teaching-remove-contact';
  static const String confirmRemove = 'teaching-confirm-remove';
  static const String askTeacher = 'teaching-ask-teacher';
  static const String sendRequest = 'teaching-send-request';
  static const String shareProfile = 'teaching-share-profile';
  static const String sharePreps = 'teaching-share-preps';
  static const String accept = 'teaching-accept';
  static const String decline = 'teaching-decline';
  static const String confirmDecline = 'teaching-confirm-decline';
  static const String withdraw = 'teaching-withdraw';
  static const String endLink = 'teaching-end-link';
  static const String confirmEnd = 'teaching-confirm-end';
  static const String nearby = 'teaching-nearby';
  static const String nearbyAdd = 'teaching-nearby-add';
  static const String contacts = 'teaching-contacts';
  static const String contactsButton = 'contacts-button';
  static const String contactRequests = 'contact-requests';
  static const String acceptContact = 'contact-accept';
  static const String declineContact = 'contact-decline';
  static const String withdrawContactRequest = 'contact-withdraw';
  static const String shareGame = 'teaching-share-game';
  static const String shareGameSwitch = 'teaching-share-game-switch';
  static const String findCoach = 'teaching-find-coach';
  static const String endedReadOnly = 'teaching-ended-read-only';
  static const String inviteFriends = 'teaching-invite-friends';
  static const String invitedByCard = 'teaching-invited-by-card';
  static const String invitedByPaste = 'teaching-invited-by-paste';
  static const String invitedByCode = 'teaching-invited-by-code';
  static const String invitedByNoOne = 'teaching-invited-by-no-one';
  static const String invitedByConfirm = 'teaching-invited-by-confirm';
  static const String coachManageLink = 'teaching-coach-manage-link';
  static const String studentGames = 'teaching-student-games';
  static const String studentProfile = 'teaching-student-profile';
  static const String studentPreps = 'teaching-student-preps';
  static const String studentLink = 'teaching-student-link';
  static String studentGame(String gameId) => 'teaching-student-game-$gameId';
  static const String saveAnnotation = 'teaching-save-annotation';
  static const String annotationMenu = 'teaching-annotation-menu';
  static const String publishAnnotation = 'teaching-publish-annotation';
  static const String deleteAnnotation = 'teaching-delete-annotation';
  static const String confirmDeleteAnnotation =
      'teaching-confirm-delete-annotation';
  static const String createStudentPrep = 'teaching-create-student-prep';
  static const String newStudentPrep = 'teaching-new-student-prep';
  static String copyOwnPrep(String id) => 'teaching-copy-own-prep-$id';
  static const String studentPrepTitle = 'teaching-student-prep-title';
  static const String studentPrepOpponent = 'teaching-student-prep-opponent';
  static const String studentPrepNotes = 'teaching-student-prep-notes';
  static const String saveStudentPrep = 'teaching-save-student-prep';
  static const String studentPrepMenu = 'teaching-student-prep-menu';
  static const String shareStudentPrep = 'teaching-share-student-prep';
  static const String deleteStudentPrep = 'teaching-delete-student-prep';
  static const String confirmDeleteStudentPrep =
      'teaching-confirm-delete-student-prep';
  static const String messageField = 'teaching-message-field';
  static const String sendMessage = 'teaching-send-message';
  static const String teacherComments = 'teaching-teacher-comments';
  static const String sharedGames = 'teaching-shared-games';
  static const String messageMove = 'teaching-message-move';
  static const String threadGame = 'teaching-thread-game';
  static const String changePicture = 'teaching-change-picture';
  static const String ownPicture = 'teaching-own-picture';
  static const String photoLibrary = 'teaching-photo-library';
  static const String photoCamera = 'teaching-photo-camera';
  static const String photoRemove = 'teaching-photo-remove';
  static const String photoPreview = 'teaching-photo-preview';
  static const String photoUse = 'teaching-photo-use';
  static const String avatarNone = 'teaching-avatar-none';
  static String avatar(String id) => 'teaching-avatar-$id';
  static String messageMoveOf(String messageId) =>
      'teaching-message-move-$messageId';
  static String messagesOf(String gameId) => 'teaching-messages-$gameId';
  static const String unreadMessages = 'teaching-unread-messages';
  static const String coachInbox = 'teaching-coach-inbox';
  static const String currentComment = 'teaching-current-comment';
  static const String nextComment = 'teaching-next-comment';
  static const String previousComment = 'teaching-previous-comment';
  static String commentCard(int index) => 'teaching-comment-card-$index';
  static String commentsBanner(String annotationId) =>
      'teaching-comments-banner-$annotationId';
  static const String coachManage = 'teaching-coach-manage';
  static const String coachPromo = 'teaching-coach-promo';
  static const String coachPromoFind = 'teaching-coach-promo-find';
  static const String coachAiPlan = 'teaching-coach-ai-plan';
  static const String coachAiChats = 'teaching-coach-ai-chats';
  static const String settingsButton = 'teaching-settings-button';
  static const String directoryFilter = 'teaching-directory-filter';
  static String directoryCoach(String slug) => 'teaching-directory-coach-$slug';
  static const String coachApply = 'teaching-coach-apply';
  static const String coachRequest = 'teaching-coach-request';
  static const String coachVideo = 'teaching-coach-video';
  static const String coachContact = 'teaching-coach-contact';
  static const String coachFilter = 'teaching-coach-filter';
  static const String coachLoadMore = 'teaching-coach-load-more';
  static String coachItem(String id) => 'teaching-coach-item-$id';
  static String unreadThread(String linkId, String gameId) =>
      'teaching-unread-$linkId-$gameId';
  static const String report = 'teaching-report';
  static const String block = 'teaching-block';
  static const String unblock = 'teaching-unblock';
  static const String confirmBlock = 'teaching-confirm-block';
  static const String confirmUnblock = 'teaching-confirm-unblock';
  static String reportReason(String reason) => 'teaching-report-$reason';
  static const String reportDetails = 'teaching-report-details';
  static const String reportAlsoBlock = 'teaching-report-also-block';
  static const String sendReport = 'teaching-send-report';
  static const String blockedPlayers = 'teaching-blocked-players';

  /// Report on the teacher's comments a student reads.
  static const String reportComments = 'teaching-report-comments';

  static String reportMessage(String messageId) =>
      'teaching-report-message-$messageId';
}

/// What a username field lets through: capitals become small letters,
/// anything but a–z, 0–9 and _ is dropped (also when pasted), at most
/// [HandleRules.maxLength] characters.
final List<TextInputFormatter> handleInputFormatters = [
  const _LowerCase(),
  FilteringTextInputFormatter.allow(RegExp('[a-z0-9_]')),
  LengthLimitingTextInputFormatter(HandleRules.maxLength),
];

class _LowerCase extends TextInputFormatter {
  const _LowerCase();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toLowerCase());
}

/// The words for a username rule that is broken.
String handleReasonText(BuildContext context, HandleInvalidReason? reason) {
  final l10n = context.l10n;
  return switch (reason) {
    HandleInvalidReason.tooShort => l10n.teachingHandleTooShort,
    HandleInvalidReason.tooLong => l10n.teachingHandleTooLong,
    HandleInvalidReason.characters => l10n.teachingHandleCharacters,
    HandleInvalidReason.start => l10n.teachingHandleStart,
    HandleInvalidReason.reserved => l10n.teachingHandleReserved,
    null => l10n.teachingHandleHelp,
  };
}

/// A section heading on the teaching home.
class TeachingSectionHeader extends StatelessWidget {
  const TeachingSectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// A rounded card the size of a list row.
class TeachingCard extends StatelessWidget {
  const TeachingCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.of(context).groupCard,
    borderRadius: BorderRadius.circular(AppRadii.md),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

/// The two things a student shares with a teacher, as switches; a null
/// callback disables its switch.
class SharingSwitches extends StatelessWidget {
  const SharingSwitches({
    required this.shareProfile,
    required this.sharePreps,
    required this.onProfile,
    required this.onPreps,
    super.key,
  });

  final bool shareProfile;
  final bool sharePreps;
  final ValueChanged<bool>? onProfile;
  final ValueChanged<bool>? onPreps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TeachingCard(
      child: Column(
        children: [
          Semantics(
            identifier: TeachingIds.shareProfile,
            child: SwitchListTile.adaptive(
              value: shareProfile,
              onChanged: onProfile,
              title: Text(l10n.teachingShareProfile),
              subtitle: Text(l10n.teachingShareProfileHint),
            ),
          ),
          const Divider(height: 1),
          Semantics(
            identifier: TeachingIds.sharePreps,
            child: SwitchListTile.adaptive(
              value: sharePreps,
              onChanged: onPreps,
              title: Text(l10n.teachingSharePreps),
              subtitle: Text(l10n.teachingSharePrepsHint),
            ),
          ),
        ],
      ),
    );
  }
}

/// The other person's display name, or "deleted profile".
String linkName(BuildContext context, TeacherLink link) =>
    link.other?.displayName ?? context.l10n.teachingProfileGone;

/// A person's round picture: their photo where the user may see it, else
/// their avatar, else the first letter of their name.
class PlayerAvatar extends ConsumerWidget {
  PlayerAvatar({required Player player, this.radius = 20, super.key})
    : displayName = player.displayName,
      handle = player.handle,
      avatar = player.avatar,
      // Photos are off (kPhotoUploadEnabled): the avatar or initial instead.
      photoId = kPhotoUploadEnabled ? player.photoId : null;

  /// Someone known only by name, e.g. found nearby.
  const PlayerAvatar.named({
    required this.displayName,
    required this.handle,
    this.radius = 20,
    super.key,
  }) : avatar = null,
       photoId = null;

  final String displayName;
  final String handle;
  final String? avatar;
  final String? photoId;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final name = displayName.trim();
    // The user's own upload is there already; it is not square yet, so it
    // is decoded as it is.
    final uploaded = switch (photoId) {
      final id? => ref.watch(uploadedPhotosProvider)[id],
      null => null,
    };
    final photo = switch (photoId) {
      final id? when uploaded == null =>
        ref.watch(playerPhotoProvider(id)).value,
      _ => null,
    };
    final asset = avatarAssetOf(avatar);
    // A photo is [kPhotoSide] px; a row's avatar needs a fraction of that,
    // so it is decoded at the size it is drawn.
    final pixels = (2 * radius * MediaQuery.devicePixelRatioOf(context)).ceil();
    final ImageProvider? image = uploaded != null
        ? MemoryImage(uploaded)
        : photo != null
        ? pixels < kPhotoSide
              ? ResizeImage(
                  MemoryImage(photo),
                  width: pixels,
                  height: pixels,
                  policy: ResizeImagePolicy.fit,
                )
              : MemoryImage(photo)
        : asset != null
        ? AssetImage(asset)
        : null;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      backgroundImage: image,
      child: image != null
          ? null
          : Text(
              (name.isEmpty ? handle : name).characters.first.toUpperCase(),
              style: TextStyle(
                fontSize: radius * 0.9,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}

/// The user's own picture with a pencil badge: a tap opens the picture
/// screen. On their profile and in the account settings.
class OwnPictureButton extends StatelessWidget {
  const OwnPictureButton({required this.me, this.radius = 20, super.key});

  final Player me;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final badge = (radius * 0.36).clamp(10.0, 16.0);
    return Semantics(
      identifier: TeachingIds.ownPicture,
      button: true,
      label: context.l10n.teachingPictureChange,
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => unawaited(context.push(AppRoutes.contactsPicture)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PlayerAvatar(player: me, radius: radius),
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: 2 * badge,
                height: 2 * badge,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 2),
                ),
                child: Icon(
                  CupertinoIcons.pencil,
                  size: badge * 1.1,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The words for a failed contact change.
String contactErrorText(AppLocalizations l10n, Object error) => switch (error) {
  PlayerSearchRateLimited() => l10n.teachingSearchRateLimited,
  ApiRejected(messageKey: 'web_api_errors.contact_limit_reached') =>
    l10n.teachingContactLimit,
  ApiRejected(messageKey: 'web_api_errors.contact_request_too_soon') =>
    l10n.teachingContactRequestTooSoon,
  ApiRejected(messageKey: 'web_api_errors.player_blocked') =>
    l10n.teachingPlayerBlocked,
  _ => l10n.teachingContactFailed,
};

/// "3 Nachrichten · 2 neu" on a game's row: the thread about it, the unread
/// part stressed.
class MessageCountLabel extends StatelessWidget {
  const MessageCountLabel({required this.thread, super.key});

  final GameMessageThread thread;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unread = thread.unreadCount;
    final color = unread > 0 ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      identifier: TeachingIds.messagesOf(thread.gameId),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unread > 0
                ? CupertinoIcons.chat_bubble_2_fill
                : CupertinoIcons.chat_bubble_2,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            [
              l10n.teachingMessageCount(thread.messageCount),
              if (unread > 0) l10n.teachingMessageUnread(unread),
            ].join(' · '),
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: unread > 0 ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Fills the screen with [child] (an empty state) and lets it be pulled
/// down: content that fits the screen does not scroll on its own, so a
/// `RefreshIndicator` around it would never fire.
class PullableFill extends StatelessWidget {
  const PullableFill({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(height: constraints.maxHeight, child: child),
    ),
  );
}

/// A grey line where a list has nothing to show.
class TeachingEmptyRow extends StatelessWidget {
  const TeachingEmptyRow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// A teacher or a student; opens the link screen.
class TeacherLinkRow extends StatelessWidget {
  const TeacherLinkRow({required this.link, super.key});

  final TeacherLink link;

  @override
  Widget build(BuildContext context) {
    final other = link.other;
    return TeachingCard(
      child: ListTile(
        leading: other == null ? null : PlayerAvatar(player: other),
        title: Text(linkName(context, link)),
        subtitle: other == null ? null : Text('@${other.handle}'),
        trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
        // A student opens their page; a teacher the link itself.
        onTap: () => unawaited(
          context.push(
            link.role == TeacherLinkRole.teacher
                ? AppRoutes.learnTeachingStudentOf(link.id)
                : AppRoutes.learnTeachingLinkOf(link.id),
          ),
        ),
      ),
    );
  }
}

/// The way into the coach directory for someone who has a coach already: a
/// student may have several, and a shared game goes to all of them.
class FindCoachTile extends StatelessWidget {
  const FindCoachTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      identifier: TeachingIds.findCoach,
      child: TeachingCard(
        child: ListTile(
          leading: const Icon(CupertinoIcons.search),
          title: Text(l10n.coachFindMore),
          subtitle: Text(l10n.coachFindMoreHint),
          trailing: const Icon(CupertinoIcons.chevron_forward, size: 18),
          onTap: () => unawaited(context.push(AppRoutes.coaches)),
        ),
      ),
    );
  }
}
