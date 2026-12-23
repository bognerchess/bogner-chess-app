<!--
SPDX-License-Identifier: GPL-3.0-or-later
Copyright (C) 2026 the Bogner Chess authors
Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.
-->

# Achievement badges — how they were made

A hundred badges, one per achievement.
Generated 4 November 2026 with Recraft on the same paid, pay-as-you-go API account as the lane
emblems, which assigns the copyright to us — that is what lets them ship under the app's
GPL-3.0-or-later.

Files are `<achievement id>.png`, the ids of the backend's catalogue. Sizes 128 px (1x), 256 px
(`2.0x`), 384 px (`3.0x`), square, transparent, saved as 256-colour palette PNGs.

## A badge is a frame plus a symbol

The rarity is the frame, made once, so every badge of a rarity has the identical frame. The symbol
is made alone and composited into the frame's face at 0.56 of its width. Numbers are never in the
art: steps of a ladder differ by their symbol, and the app writes any number.

| Rarity | Frame |
|---|---|
| common | machined bronze rim, one engraved ring, four rivets set into the rim |
| rare | polished silver rim, engraved ring, four mint gems at the quarter points |
| epic | gold rim in a gold laurel wreath with small mint gems |
| legendary | gold rim, laurel wreath, a crown at the top, mint rays behind the rim |

## Recipe

The generator script (`tool/emblems/badges.py`) holds the prompts (`FRAMES`, `BADGES`), the cut,
the compositing and the export. It and the 1024 px masters (`frames/<rarity>.png`,
`symbols/<id>.png`) are kept in the authors' development repositories and are not part of the
public source.

Model `recraftv4_1`, `POST https://external.api.recraft.ai/v1/images/generations`, 1024x1024, no
`style_id`. Backgrounds are removed with rembg (`uvx --from "rembg[cpu,cli]" rembg p`, one run for
all images) and each cut is trimmed to its outline.

Frame prompt, `{rim}` from `FRAMES`:

> Sci-fi fantasy game UI achievement medal, clean sharp flat vector render, bold readable
> silhouette. A perfectly round medallion seen flat-on, centred, filling the image: {rim}. The
> centre is a large plain smooth deep teal-black obsidian disc (#032121 to #1a3636), completely
> EMPTY: no symbol, no picture, no pattern, nothing in it. NO drop shadow, NO glow behind the medal
> except what is described. Background: plain flat warm off-white (#faf9f5), completely even.
> Absolutely no text, no letters, no numerals, no banner, no ribbon.

Symbol prompt, `{subject}` from `BADGES`:

> Sci-fi fantasy game UI icon, clean sharp flat vector render, bold readable silhouette, thick
> clean outlines. Subject: {subject}. One compact subject, centred, seen flat-on, filling the image.
> Rendered in warm pale gold (#fed488) with bronze (#775a19) shading and a few small mint (#57f2c8)
> accents; chess pieces are Staunton pieces in the same gold. Strict palette, no other hues. NO
> frame, NO circle, NO medal, NO shield, NO background shape. NO drop shadow. Background: plain
> flat warm off-white (#faf9f5), completely even. Absolutely no text, no letters, no numerals.

## Retakes

Every badge shipped from its first image except these, whose subject was changed (`BADGES` holds
the new one):

| Badge | First subject | Why | Shipped |
|---|---|---|---|
| common frame | four small round rivets | the rivets floated outside the rim | 4th image, rivets set into the rim |
| `account_linked` | two chain links | read as a squiggle | thick interlocking chain links |
| `fixed_missed_punishment` | a judge's gavel | looked like a toilet, then a gavel on a block | a knight striking a toppling pawn |
| `missed_then_solved` | a climbing rope with a grappling hook | looked like a noose | a pawn on top of a short ladder |
| `stamina` | a running shoe | weak at small size | a mountain path with a flag on the summit |
| `streak_3` | a small candle flame | odd shape | three candle flames |

## Cost

120 images at $0.035 each (35 units; $1 is 1,000 units), $4.20: a style test of 10, the main run of 97
(94 symbols, 3 common frames) and 13 retakes.
