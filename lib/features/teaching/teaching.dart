// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// What other features use of Unterricht: sharing a game with a teacher,
/// the new messages on the Overview.
library;

export 'domain/teaching_providers.dart'
    show
        contactsProvider,
        gameAnnotationsProvider,
        gameSharesProvider,
        inviteFriendsEnabledProvider,
        myPlayerProfileProvider,
        teacherLinkEndedProvider,
        myTeachersProvider;
export 'ui/coach_inbox_card.dart' show CoachInboxCard, CoachItemSeen;
export 'ui/coach_screen.dart' show SettingsButton;
export 'ui/contacts_screen.dart' show ContactsButton;
export 'ui/invite.dart' show InviteFriendsTile, InvitedByCard;
export 'ui/share_game_sheet.dart'
    show ShareWithTeacherButton, showShareGameSheet;
export 'ui/teacher_comments_banner.dart' show TeacherCommentsBanners;
export 'ui/teaching_widgets.dart'
    show OwnPictureButton, PlayerAvatar, TeachingCard, TeachingSectionHeader;
export 'ui/unread_messages_card.dart' show UnreadMessagesCard;
