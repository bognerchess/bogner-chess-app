// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// What other features show of Play: the New game tab's card and the count
/// on its tab, the Overview's line when a contact waits, the button on a
/// contact's profile, and the app-wide banner of a live challenge.
library;

export 'domain/play_providers.dart' show playTabBadgeProvider;
export 'ui/challenge_sheet.dart' show PlayProfileButton;
export 'ui/live_challenge_notices.dart' show LiveChallengeNotices;
export 'ui/play_card.dart' show PlayCard;
export 'ui/play_hint_card.dart' show PlayHintCard;
