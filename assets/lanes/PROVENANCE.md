<!--
SPDX-License-Identifier: GPL-3.0-or-later
Copyright (C) 2026 the Bogner Chess authors
Additional permission under GPL-3.0 section 7: see LICENSE-APP-STORE-PERMISSION.md.
-->

# Lane emblems — how they were made

Seventy emblems: ten tiers for each of the seven gamification lanes. Generated 29 October 2026 with
Recraft on a paid, pay-as-you-go API account, which assigns the copyright to us — that is what lets
them ship under the app's GPL-3.0-or-later.

Files are `<lane>_<tier>.png`, where `<tier>` is the first level of the tier: `01`, `10`, `20`,
`30`, `40`, `50`, `60`, `70`, `80`, `99`. Sizes 96 px (1x), 192 px (`2.0x`), 288 px (`3.0x`),
square, transparent, the emblem trimmed to its outline and centred.

| Tier | Look |
|---|---|
| 01 | wood: planks, rope binding, no metal, no circuits |
| 10 | bronze: bevelled rim with bolts, cast bronze hammer, no circuits |
| 20 | iron: gunmetal rim, rivets, two faint mint lines |
| 30 | steel: polished, engraved, more circuits |
| 40 | silver: filigree |
| 50 | gold |
| 60 | gold with mint gems |
| 70 | gold with wings |
| 80 | gold with wings and a crown |
| 99 | legendary: obsidian with mint light, wings, crown |

| Lane | Frame | Symbol |
|---|---|---|
| strength | heavy heater shield | Thor's hammer |
| vision | round buckler | eye with a gear inside |
| knowledge | arched tablet | open book |
| precision | diamond | drafting compass divider |
| wisdom | octagon | quill |
| battle | notched kite shield | crossed swords |
| discipline | teardrop | flame |

## The level is not in the art

The app draws it: a coin centred on the bottom of the emblem (centre at 90 % of the height,
radius 17 % of the width) with the level number in bold, its face in the tier's material, and a
mint `#57f2c8` ring around it that fills toward the next level. Coin colours used in the previews,
as (ring, face, number):

| Tier | Ring | Face | Number |
|---|---|---|---|
| 01 wood | `#5c3a1e` | `#c48c5a` | `#28180a` |
| 10 bronze | `#5c4414` | `#b2803c` | `#1e1405` |
| 20 iron | `#32363a` | `#787e84` | `#0f1214` |
| 30 steel | `#464c52` | `#bec6ce` | `#14181c` |
| 40 silver | `#787c82` | `#e8eaee` | `#1e2024` |
| 50–80 gold | `#775a19` | `#fed488` | `#032121` |
| 99 legendary | `#032121` | `#57f2c8` | `#032121` |

## How they were made

The generator script (`tool/emblems/emblems.py`) holds the prompts, the per-emblem settings below
and the cut and export steps. It and the 1024 px masters of the shipped emblems are kept in the
authors' development repositories and are not part of the public source; this file records
everything needed to make an emblem that matches.

1. **Base per lane** (text to image): model `recraftv4_1`,
   `POST https://external.api.recraft.ai/v1/images/generations`, 1024x1024, no `style_id`:

   > Sci-fi fantasy game UI achievement emblem, clean sharp flat vector render, bold readable
   > silhouette. Seen flat-on, centred, filling the frame. Frame: {frame}. Strict limited palette,
   > only these colours: deep teal-black obsidian #032121 and #1a3636 for the face, machined bronze
   > #775a19 for the border, warm pale gold #fed488 for the symbol, a few thin mint #57f2c8 circuit
   > lines. No other hues: no orange, no red, no blue, no purple. Border: machined bronze with bevels
   > and small hex bolts. Symbol: {symbol}, rendered in pale gold #fed488 with bronze shading, LARGE
   > and bold, placed in the UPPER TWO THIRDS of the face. The LOWER THIRD of the face is plain
   > smooth obsidian, completely empty, nothing there. NO drop shadow, NO cast shadow, NO glow behind
   > the emblem. Background: plain flat warm off-white (#faf9f5), completely even. Absolutely no
   > text, no letters, no numerals, no banner, no ribbon, no empty circle.

2. **Tiers** (image to image): `POST https://external.api.recraft.ai/v1/images/imageToImage`,
   multipart with `image`, `prompt`, `strength`, `model=recraftv4_1`. Input is the lane's base,
   except where noted below. The prompt is a fixed preamble ("Same composition as the input:
   {frame}, … with {symbol} in the UPPER TWO THIRDS, LARGE. The LOWER THIRD of the face is plain
   and empty. Keep the exact rendering style of the input: clean sharp flat vector game UI emblem,
   bold solid colour fills, crisp shapes, thick clean outlines. NOT a sketch, NO pencil or ink
   hatching. NO drop shadow … no text …") plus one tier sentence:

   | Tier | Strength | Tier sentence (abridged) |
   |---|---|---|
   | 01 | 0.75 | WOOD tier: rough planks, rope-bound rim, no metal, no bolts, no circuits; symbol carved wood |
   | 10 | 0.35 | BRONZE tier: machined bronze rim with bevels, a chamfered inner edge and small bolts; faceted cast bronze hammer, leather handle; obsidian face, no circuits |
   | 20 | 0.55, from tier 10 | IRON tier: gunmetal rim `#4a4f52`/`#8a9094`, heavy rivets, two faint mint lines; symbol forged iron, well lit, never a dark blob |
   | 30 | 0.7 | STEEL tier: polished steel rim, hex bolts, engraving, several mint lines |
   | 40 | 0.7 | SILVER tier: silver rim with filigree, network of mint lines |
   | 50 | 0.7 | GOLD tier: gold `#fed488`/`#e9c176` rim, glowing mint circuits |
   | 60 | 0.7 | GOLD WITH GEMS: mint gemstones in the rim and the symbol |
   | 70 | 0.75 | GOLD WITH WINGS: golden wings at both sides |
   | 80 | 0.75 | GOLD WITH CROWN: wings and a crown on top |
   | 99 | 0.8 | LEGENDARY: obsidian with mint light from every channel, gold edges, wings, crown |

   Objects (hammer, book, compass, quill, swords) take the tier's material; the eye takes it as
   outlines and highlights; the flame stays a living gold and amber fire in every tier.

   The strength bronze was redone on 31 October 2026, from the lane base at 0.35 rather than 0.7:
   at 0.7 the model threw the base's bevels away and returned flat two-tone line art, which read as
   clip art next to the wood below it and the iron above it. The low strength keeps the base's
   rendering and only changes the material. Six candidates, about 300 units. The tiers that were
   generated out of tier 10 — iron, and the retakes listed below — came from the old bronze and
   were left as they are.

   Redone again the same day for more ornament, from the lane base at 0.45 with an extra sentence:
   double rim with engraved knotwork bands, corner caps, domed rivets, a boss at the top, knotwork
   panels on the hammer head, a leather handle with bronze bands, still no circuits, gems, wings or
   crown. Four candidates; the second shipped.

   Retakes with a different input or strength, because the first pass lost the symbol or frame:
   knowledge 20/30/40 and precision 40, discipline 20/30/40, wisdom 40, battle 40 from tier 10 at
   0.5–0.55; knowledge 99 from tier 80 at 0.45; precision 01 from tier 10 at 0.6; wisdom 70/80/99
   from tier 60 at 0.55 ("the octagon stays complete, wings only at its sides").

3. **Post-processing:** backgrounds stripped with `uvx --from "rembg[cpu,cli]" rembg p raw/ cut/`,
   trimmed to the alpha outline, padded to a square, resized with Pillow (Lanczos). `discipline_01`
   and `knowledge_01` had an off-white inner face that the cut removed; it was filled back and
   recoloured to dark wood `#3b2614`. Small gaps left in some (the hanging loops of `strength_10`,
   between the swords and the rim of `battle_*`) are in the drawing.

Colours are the brand tokens from `academy/src/styles/global.css` (`--color-primary`,
`--color-primary-container`, `--color-secondary`, `--color-secondary-container`,
`--color-tertiary-container`, `--color-surface`); wood, iron, steel and silver are the only colours
outside them.

Total generation cost on 29 October 2026, including every rejected variant: about 140 images at
about 50 Recraft units each, roughly 7,000 units (about USD 7). The generator scripts are not part of the build; the committed PNGs are the
source of truth.
