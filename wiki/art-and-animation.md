# Art and animation

Locked visual and animation direction for **21 Grams** (*Xì Dách — Legal Cheating*), recorded 24 Dec 2026. **21 Grams Art & Animation** owns this brief and does not rewrite rules. Vision: [vision and pillars](vision-and-pillar.md). Rules: [rules and tricks](rules-and-tricks.md). Open caveats: [open questions](open-questions-and-balance-caveats.md). Decisions: [decisions log](decisions-log.md). Team roster: [README](../README.md).

This page supersedes the earlier pit-boss / human-cast / non-waifu brief. Ink outlines, cel-shading, a warm candlelit table, and cyan Soul light stay. The cast, room, Dealer, and Steam pipeline are now locked as below.

## Target engine and art pipeline

**Godot** is locked as the target engine for the real Steam build. The web Canvas prototype remains the fast gameplay and rule-iteration sketch. This repository still archives that Canvas module; it does not yet contain the Godot project.

Art pipeline for the Steam build:

- Sliced fixed-canvas transparent PNGs.
- Animate those slices with Godot `AnimationPlayer` and `Tween`s.
- One reusable `CharacterPuppet` scene, not a character-specific animation system.

`CharacterPuppet` composition:

| Node | Role |
| --- | --- |
| `BodySprite` | Torso, costume, and table-scale silhouette. |
| Collar-anchored `HeadPivot` / `FaceSprite` | Head turn and expression swap, pivoted at the collar so the body can stay still. |
| `HandPivot` / `HandSprite` | Modular gloved hand-pose swaps. |
| Separate 2D lighting layer | Glow for Soul Chips and Candles, kept off the character slices. |

Modular black-gloved hand-pose sprites:

| Pose | Beat |
| --- | --- |
| Card draw / flick | Deal, hit, Peek, Swap, Plant 0. |
| Fist slam onto a glowing cyan Soul Chip | Raise (*Tố*) / heavy bet impact. |
| Fingers conjuring or pinching a cyan soul wisp | Soul Burn / trick cast. |

No full-body frame animation for v1. If a beat cannot be sold with a face swap, a hand pose, a `Tween`, and a camera punch, cut the beat.

## Visual direction

Classy-dark masquerade soul-gambling parlor. Bold ink outlines and clean cel-shading: flat color masses, one shadow step, no painterly noise.

- Warm candlelit Victorian / baroque room.
- Dark velvet curtains.
- Deep emerald felt table with gold filigree.
- Glowing cyan Soul Chip stacks.
- Black-gloved hands.

Silhouettes must still read at table scale: Dealer, two side seats, shoe, Soul grams. The soul-as-chips theme stays personal, in the D'Arby sense. The picture sells that without turning the game into a lore cinematic.

The earlier "broad Steam appeal, non-anime and non-waifu, human pit-boss cast" line is retired. The locked cast is a masquerade table with a demon Dealer and readable mouth/jaw tells.

## Character roster

Side-seat players both wear masquerade half-masks so mouth and jaw tells remain readable. Those tells stay imperfect, matching [algorithms](algorithms-and-game-theory.md): Coward fidgets when weak; Maniac grins when chasing *Ngũ Linh* (five cards totaling 21 or less). A face is a hint, not a reveal of a hidden *quắc* (bust).

| Character | Seat | Look | Readable tells |
| --- | --- | --- | --- |
| **Coward** | Left | Nervous man in a dark suit, white cracked / branch-etched half-mask, visibly sweating and grimacing. | Sweat, grimace, fidget. Mouth and jaw stay visible under the half-mask. |
| **Maniac** | Right | Intense woman in a gentle emerald-green long evening dress with gold chains and an ornate filigree half-mask, grinning wildly. | Wild grin, lean-in, chase energy. Mouth and jaw stay visible under the half-mask. |
| ***Nhà Cái*** (Dealer) | Center | Masked succubus / demon woman: crimson-and-black velvet vest, white ruffled blouse, gold-filigree masquerade mask, curved horns, black gloves. She despises other players' souls and obsesses exclusively over the player's soul. | Four discrete sprite states tied to soul balance. See below. |

The player seat can stay first-person black-gloved hands plus Soul Chip stack for v1.

### Four Dealer sprite states

These states are tied to soul balance. Exact gram breakpoints are **not** locked; see [open questions](open-questions-and-balance-caveats.md).

| State | When it reads | Picture |
| --- | --- | --- |
| **1. Masked Neutral** | Default / composed table. | Ornate gold-white filigree half-mask, subtle confident smirk, small curved horns. |
| **2. Cold Disgust** | Draining the side seats (Coward / Maniac). | Half-lidded disdainful gaze, flat mouth, bored contempt. |
| **3. Obsessed Monstrous Yandere** | Draining the player. | Cracked demonic mask, glowing red eyes, sharp-toothed manic grin, enlarged dark-red horns, flaring cyan soul flames / aura. |
| **4. Unmasked Human** | When the player is winning. | Mask and horns completely gone, flushed cheeks, wide vulnerable / shocked human expression. |

Watch-item: Cold Disgust and Obsessed Monstrous Yandere are public pictures of who is currently losing Soul. If those states fire before the Soul stacks already show the drain, they become a tell. Keep them as juice on public Soul, not as a hidden-information leak. Whether Coward and Maniac Soul wins drain the 63g Dealer is still an open Short Duel edge, so Cold Disgust may have no legal trigger until that edge is closed.

## Gameplay-tied juice moments

Juice exists to make a rules beat readable. Map each beat onto the `CharacterPuppet` kit: face swap, gloved hand pose, `Tween` / `AnimationPlayer`, lighting-layer glow.

| Moment | Picture | Motion |
| --- | --- | --- |
| **Deal** | Cards fly Coward → You → Maniac → *Nhà Cái* | Card draw / flick pose; short squash on landing; shoe punch. |
| **Peek** | Top card lifts toward the player only | Brief camera dip to the shoe; House Burn Top can snuff it. |
| **Plant 0** | Visible cyan-ink 0 sits on the shoe | Soft glow on the lighting layer; everyone can see the plant. |
| ***Tố* raise slam** | Fist slams a glowing cyan Soul Chip onto the felt | Hit-stop, *"TỐ!"* flash, camera punch-in. |
| ***Xét* (showdown) flip** | Hidden hands peel one by one | Slow flip, heartbeat pause, *"XÉT!"* then *"QUẮC!"* if needed. |
| **Soul Claimed** | A seat hits 0g | Warm room dips; remaining Soul light holds. |
| **Soul Burn** | 1g leaves the stack for +1 Trick | Soul-wisp pinch pose; small chip flare on the lighting layer; trick pip lights. |
| ***Ép Rút* (Force Draw)** | Forced third card slides from the shoe | Short hit-stop on the 2-card stand. |

Keep squash-and-stretch on deals, slams, and flinches; hit-stop freezes on *Tố*, *Xét*, and *quắc* reveals; camera punch-ins on the shoe, the raised stack, and the flip; comic text flashes: *"TỐ!"*, *"XÉT!"*, *"QUẮC!"*.

Other tricks (Swap, House Spy) reuse the same kit: a hand pose, a face, a small flash. Do not invent a unique cinematic for every button. 2nd Door and *Khóa Cửa* are cut from v1.

## Scope discipline

- Godot is the Steam target. Do not scaffold the Godot project in this repository unless a later task asks for it. Keep iterating rules on the Canvas prototype.
- Prefer the one reusable `CharacterPuppet` kit over character-specific animation systems.
- Wiki rules are the v1 source of truth. The archived Canvas prototype still runs the previous loop and does not implement this art lock. Art notes follow the rules; they do not rewrite them.
- When a juice moment or Dealer state depends on a rule that is still a watch-item, mark it provisional in [the decisions log](decisions-log.md) and keep the open breakpoint on [open questions](open-questions-and-balance-caveats.md).
- Exact soul-balance breakpoints among Masked Neutral, Obsessed Monstrous Yandere, and Unmasked Human are still open. Do not invent gram thresholds.
