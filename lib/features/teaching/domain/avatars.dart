// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 the Bogner Chess authors
// Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.

/// The avatars bundled in `assets/avatars` (`tool/avatars/avatars.py`), in
/// the picker's order. The server stores the id; an id missing here (from a
/// newer version of the app) shows the initial.
const List<String> kAvatarIds = [
  'king_sage',
  'king_bold',
  'king_scholar',
  'king_jolly',
  'queen_regal',
  'queen_fierce',
  'queen_star',
  'queen_mystic',
  'rook_guard',
  'rook_friendly',
  'rook_sleepy',
  'rook_brave',
  'bishop_wise',
  'bishop_curious',
  'bishop_sly',
  'bishop_cheer',
  'knight_brave',
  'knight_wild',
  'knight_cool',
  'knight_young',
  'pawn_eager',
  'pawn_tough',
  'pawn_happy',
  'pawn_dreamer',
];

/// The asset of avatar [id]; null for none or one this version lacks.
String? avatarAssetOf(String? id) =>
    id != null && kAvatarIds.contains(id) ? 'assets/avatars/$id.png' : null;

/// The radius the bundled avatars are drawn for (80 pt across, 240 px at
/// 3x); beyond it they are scaled up.
const double kAvatarAssetRadius = 40;

/// The side of a profile photo as the server keeps it, in pixels.
const int kPhotoSide = 512;
