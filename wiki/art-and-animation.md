# Art and animation

Locked visual and animation direction for **21 Grams** (*Xì Dách — Legal Cheating*), recorded 24 Dec 2026. **21 Grams Art & Animation** owns this brief and does not rewrite rules. Vision: [vision and pillars](vision-and-pillar.md). Rules: [rules and tricks](rules-and-tricks.md). Open caveats: [open questions](open-questions-and-balance-caveats.md). Decisions: [decisions log](decisions-log.md). Team roster: [README](../README.md).

This page supersedes the earlier pit-boss / human-cast / non-waifu brief. Ink outlines, cel-shading, a warm candlelit table, and cyan Soul light stay. The theme is locked. Facial aesthetics can be polished later via drop-in PNG swaps.

## Target engine and art pipeline

**Godot** is locked as the target engine for the real Steam build. The web Canvas prototype remains the fast gameplay and rule-iteration sketch. This repository archives that Canvas module and also holds a Godot 4.8 GDScript project at [`game/project.godot`](../game/project.godot). The current Godot scene is a Demon Dealer animation demo, not the full table.

The v1 Demon Dealer bust kit lives in [`game/assets/characters/demon-dealer/`](../game/assets/characters/demon-dealer/): four brooch-aligned 512×512 RGBA stages, a checkerboard alignment preview, [`puppet-spec.json`](../game/assets/characters/demon-dealer/puppet-spec.json), and [`slice_sprites.py`](../game/assets/characters/demon-dealer/slice_sprites.py). Those four PNGs are complete busts. Separate `WingSprite` art is still unsliced. The demo scene is [`game/scenes/DemonDealerDemo.tscn`](../game/scenes/DemonDealerDemo.tscn): keys `1`–`4` switch Dealer stages; `Space` / `Enter` play *Tố! Slam*.

Drop-in table kits for a later `TableScene.tscn` live under [`game/assets/`](../game/assets/). Alignment preview: [`preview_all_kits.png`](../game/assets/preview_all_kits.png).

| Kit | Path | Contents |
| --- | --- | --- |
| **Coward** | [`characters/coward/`](../game/assets/characters/coward/) | 512×512 RGBA `neutral`, `nervous_sweat`, `flinch`; checkerboard preview; [`puppet-spec.json`](../game/assets/characters/coward/puppet-spec.json). Collar anchor `[256, 314]`. |
| **Maniac** | [`characters/maniac/`](../game/assets/characters/maniac/) | 512×512 RGBA `neutral`, `wild_grin`, `flinch`; checkerboard preview; [`puppet-spec.json`](../game/assets/characters/maniac/puppet-spec.json). Collar anchor `[256, 348]`. |
| **Environment / table layers** | [`environment/`](../game/assets/environment/) | `parlor_backdrop` 1280×720, `velvet_curtains`, `table_felt`, `dealing_shoe`, `soul_candle_lit`, `soul_candle_out`. |
| **Card kit** | [`cards/`](../game/assets/cards/) | `card_back`, `card_front_frame`, `plant_zero_overlay` at 240×336. |

These kits are art only. `main` still boots the Demon Dealer demo. Side-seat collar anchors differ from the Dealer brooch `[256, 300]`, so a table scene must read each `puppet-spec.json` rather than reuse the Dealer offset.

Art pipeline for the Steam build:

- Sliced fixed-canvas transparent PNGs.
- Animate those slices with Godot `AnimationPlayer` and `Tween`s.
- One reusable `CharacterPuppet` scene, not a character-specific animation system.
- Cards and Soul Chips animate cleanly on their own in v1.

`CharacterPuppet` composition:

| Node | Role |
| --- | --- |
| `WingSprite` | Optional / Dealer background layer **behind** `BodySprite`. Two PNGs: folded dark bat wings, and flared wide. Hidden on seats that do not use wings. |
| `BodySprite` | Torso, costume, and table-scale silhouette. |
| Collar-anchored `HeadPivot` / `FaceSprite` | Head turn and expression swap, pivoted at the collar so the body can stay still. Drop-in PNG swaps can polish facial aesthetics later without changing the scene. |
| `HandPivot` / `HandSprite` | Optional v1.5 polish. Gloved slam and soul-wisp overlays are **not** required v1 assets. |
| Separate 2D lighting layer | Glow for Soul Chips and Candles, kept off the character slices. |

No full-body frame animation for v1. If a beat cannot be sold with a face swap, a card or chip `Tween`, and a camera punch, cut the beat.

### Optional v1.5 hand overlays

These modular black-gloved poses move out of the v1 required kit:

| Pose | Beat |
| --- | --- |
| Card draw / flick | Deal, hit, Peek, Swap, Plant 0. |
| Fist slam onto a glowing cyan Soul Chip | Raise (*Tố*) / heavy bet impact. |
| Fingers conjuring or pinching a cyan soul wisp | Soul Burn / trick cast. |

Until those overlays land, cards and Soul Chips carry the motion themselves.

## Visual direction

Classy-dark masquerade soul-gambling parlor. Bold ink outlines and clean cel-shading: flat color masses, one shadow step, no painterly noise. Avoid fanservice framing.

- Warm candlelit Victorian / baroque room.
- Dark velvet curtains.
- Deep emerald felt table with gold filigree.
- Glowing cyan Soul Chip stacks.
- Black-gloved hands as costume, even when v1 does not animate separate hand poses.

Silhouettes must still read at table scale: Dealer, two side seats, shoe, Soul grams. The soul-as-chips theme stays personal, in the D'Arby sense. The picture sells that without turning the game into a lore cinematic.

The earlier "broad Steam appeal, non-anime and non-waifu, human pit-boss cast" line is retired. The locked cast is a masquerade table with the **Demon Dealer** and readable eye, mouth, and jaw tells.

## Masks

Side-seat players and the Demon Dealer, in Stages 1 and 2, wear Phantom-of-the-Opera-style **asymmetrical vertical side half-masks**:

- Cracked black-and-white porcelain with silver filigree.
- The mask covers **one vertical side** of the face.
- The other eye and the **full mouth** stay exposed, so both eye and mouth/jaw tells remain readable.

The theme is locked. Exact porcelain cracks, filigree, and facial drawing can be polished later via drop-in PNG swaps.

## Character roster

Side-seat tells stay imperfect, matching [algorithms](algorithms-and-game-theory.md): Coward fidgets when weak; Maniac grins when chasing *Ngũ Linh* (five cards totaling 21 or less). A face is a hint, not a reveal of a hidden *quắc* (bust).

| Character | Seat | Look | Readable tells |
| --- | --- | --- | --- |
| **Coward** | Left | Nervous man in a dark suit. Asymmetrical vertical side half-mask: cracked black-and-white porcelain and silver filigree. Visibly sweating and grimacing. | Sweat, grimace, fidget. One eye and the full mouth stay visible. |
| **Maniac** | Right | Intense woman in a gentle emerald-green long evening dress with gold chains. Same asymmetrical vertical side half-mask language. Grinning wildly. | Wild grin, lean-in, chase energy. One eye and the full mouth stay visible. |
| ***Nhà Cái*** (Demon Dealer) | Center | Classy-dark masquerade Dealer: crimson-and-black velvet vest, white ruffled blouse, asymmetrical porcelain side half-mask, curved horns, black gloves, dark bat wings. She despises other players' souls and obsesses exclusively over the player's soul. | Four discrete sprite states tied to soul balance. See below. |

The player seat can stay first-person black-gloved hands plus Soul Chip stack for v1. Those first-person hands are costume framing, not the optional v1.5 slam / wisp overlay kit.

### Four Demon Dealer sprite states

These states are tied to soul balance. Exact gram breakpoints are **not** locked; see [open questions](open-questions-and-balance-caveats.md).

| State | When it reads | Mask, horns, wings | Picture |
| --- | --- | --- | --- |
| **1. Masked Neutral** | Default / composed table. | Asymmetrical vertical side half-mask. Small curved horns. Folded dark bat wings. | Subtle confident smirk. One eye and the full mouth stay readable. |
| **2. Cold Disgust** | Draining the side seats (Coward / Maniac). | Same side half-mask and small curved horns. Folded dark bat wings. | Half-lidded disdainful gaze, flat mouth, bored contempt. |
| **3. Obsessed Monstrous Yandere** | As the player loses souls. | Side half-mask **expands into a full cracked demonic mask**. Enlarged horns. Wings **flared wide**. | Glowing red eyes, sharp-toothed grin, cyan soul aura. |
| **4. Unmasked Human** | As the player wins. | Mask and horns drop completely. Wings **hidden**. | Flushed cheeks, wide vulnerable / shocked human expression. |

Watch-item: Cold Disgust and Obsessed Monstrous Yandere are public pictures of who is currently losing Soul. If those states fire before the Soul stacks already show the drain, they become a tell. Keep them as juice on public Soul, not as a hidden-information leak. Whether Coward and Maniac Soul wins drain the 63g Dealer is still an open Short Duel edge, so Cold Disgust may have no legal trigger until that edge is closed.

Stage 3 is the one Dealer state that covers the full face. Side-seat tells stay readable because those seats keep the asymmetrical half-mask. Dealer mouth/jaw tells in Stage 3 are weaker by design; do not treat that full mask as a hidden-*quắc* reveal.

## Gameplay-tied juice moments

Juice exists to make a rules beat readable. In v1, map each beat onto card and Soul Chip motion, a face swap, `Tween` / `AnimationPlayer`, and lighting-layer glow. Optional v1.5 hand overlays can sit on top later.

| Moment | Picture | Motion |
| --- | --- | --- |
| **Deal** | Cards fly Coward → You → Maniac → *Nhà Cái* | Cards animate on their own; short squash on landing; shoe punch. |
| **Peek** | Top card lifts toward the player only | Brief camera dip to the shoe; House Burn Top can snuff it. |
| **Plant 0** | Visible cyan-ink 0 sits on the shoe | Soft glow on the lighting layer; everyone can see the plant. |
| ***Tố* raise slam** | Soul Chip stack hits the felt | Chip motion, hit-stop, *"TỐ!"* flash, camera punch-in. Optional v1.5 fist-slam overlay. |
| ***Xét* (showdown) flip** | Hidden hands peel one by one | Slow flip, heartbeat pause, *"XÉT!"* then *"QUẮC!"* if needed. |
| **Soul Claimed** | A seat hits 0g | Warm room dips; remaining Soul light holds. |
| **Soul Burn** | 1g leaves the stack for +1 Trick | Chip flare on the lighting layer; trick pip lights. Optional v1.5 soul-wisp overlay. |
| ***Ép Rút* (Force Draw)** | Forced third card slides from the shoe | Short hit-stop on the 2-card stand. |

Keep squash-and-stretch on deals, slams, and flinches; hit-stop freezes on *Tố*, *Xét*, and *quắc* reveals; camera punch-ins on the shoe, the raised stack, and the flip; comic text flashes: *"TỐ!"*, *"XÉT!"*, *"QUẮC!"*.

Other tricks (Swap, House Spy) reuse the same kit: a face, a small flash, card or chip motion. Do not invent a unique cinematic for every button. 2nd Door and *Khóa Cửa* are cut from v1.

## Scope discipline

- Godot is the Steam target. The Godot 4.8 project lives in [`game/`](../game/project.godot). Keep iterating rules on the Canvas prototype. Do not treat the Demon Dealer animation demo as the playable table.
- Prefer the one reusable `CharacterPuppet` kit over character-specific animation systems.
- Theme is locked. Facial aesthetics can change later by swapping PNGs; do not reopen the masquerade direction to polish a face.
- Wiki rules are the v1 source of truth. The archived Canvas prototype still runs the previous loop and does not implement this art lock. Art notes follow the rules; they do not rewrite them.
- When a juice moment or Dealer state depends on a rule that is still a watch-item, mark it provisional in [the decisions log](decisions-log.md) and keep the open breakpoint on [open questions](open-questions-and-balance-caveats.md).
- Exact soul-balance breakpoints among Masked Neutral, Obsessed Monstrous Yandere, and Unmasked Human are still open. Do not invent gram thresholds.
