// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// Whether teacher and student can write to each other about a shared game
/// (the thread). Off since 2026-11-28: feedback from teachers is to come
/// from a game review tool instead, and without messages the app has less
/// user content to moderate. Off, the app shows no thread, no unread card
/// and no message counts; the server refuses new messages as well
/// (`GameMessages:Enabled`). The thread code stays, so turning it on again
/// is this constant and the server setting.
const bool kGameMessagesEnabled = false;
