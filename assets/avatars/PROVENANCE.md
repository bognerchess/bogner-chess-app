<!--
SPDX-License-Identifier: GPL-3.0-or-later
Copyright (C) 2026 the Bogner Chess authors
Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.
-->

# Profile avatars — how they were made

Chess pieces as characters, one per avatar id. Generated 22 November 2026 with Recraft
(`recraftv4_1`, text to image, 1024 px) on the same paid, pay-as-you-go API account as the lane
emblems, which assigns the copyright to us — that is what lets them ship under the app's
GPL-3.0-or-later.

Files are `<avatar id>.png`; the server stores the id (`Player.avatar`), so an id never changes
once it shipped. Sizes 80 px (1x), 160 px (`2.0x`), 240 px (`3.0x`), square and opaque (the app
crops them round), saved as 256-colour palette PNGs. The 1024 px masters are kept in the
authors' development repositories, not in the public source.

## Recipe

The generator script (`tool/avatars/avatars.py`, not part of the public source) holds the prompt
and the list of avatars (piece, character, background). Each avatar has a flat background in one of
four brand colours (obsidian, dark teal, bronze, pale gold) so a grid of them is not one colour;
on the gold background the piece is obsidian instead of gold.

## Retakes

- `pawn_eager`: the first take was cropped to the head; the prompt now asks for the whole piece
  with a margin (second take shipped).
- `king_bold`, `bishop_sly`: the first takes had a blue background; the teal background now says
  "green, never blue" (second takes shipped).
- `queen_mystic`: the first take read as a chef; the character now names a tall pointed crown with a
  ball on top (second take shipped).
- `knight_wild`: the first take was small in its circle (second take shipped).
