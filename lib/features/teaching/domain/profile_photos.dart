// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Whether players can upload a photo as their profile picture (seen by
/// their contacts). Off since 2026-11-28, to keep user photos out of the
/// first release: the picture screen offers the bundled avatars only, and
/// no photo is shown anywhere, also not one another client uploaded through
/// the API. The upload code stays. Turning it on again also means adding
/// NSPrivacyCollectedDataTypePhotosorVideos back to
/// ios/Runner/PrivacyInfo.xcprivacy and "Photos or Videos" to the App Store
/// privacy label.
const bool kPhotoUploadEnabled = false;
