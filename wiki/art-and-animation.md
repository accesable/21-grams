# Art and animation

Initial Art & Animation Direction for **21 Grams** (*Xì Dách — Legal Cheating*). This page is a lightweight brief, not a locked art bible. **21 Grams Art & Animation** owns this brief. Vision: [vision and pillars](vision-and-pillar.md). Rules: [rules and tricks](rules-and-tricks.md). Open caveats: [open questions](open-questions-and-balance-caveats.md). Decisions: [decisions log](decisions-log.md). Team roster: [README](../README.md).

## Visual pillars

- **Bold ink outlines.** Silhouettes must read at table scale: dealer, two side seats, shoe, Soul grams.
- **Clean cel-shading.** Flat color masses, one shadow step, no painterly noise.
- **Warm candlelit table vs. glowing Soul grams.** The room is warm wood, felt, and flame. The wager reads as cyan/gold soul light: the 21g player stacks and the Dealer's 63g.
- **Broad Steam appeal.** Approachable cartoon, in the spirit of *Drunken Goddess Reflux*: bold, readable, a little wicked, non-anime and non-waifu. Keep the cast human and table-first, without niche anime or waifu tropes.

The soul-as-chips theme is inspired by D'Arby the Gambler: the pot feels personal. The picture should sell that without turning the game into a lore cinematic.

## Low-scope animation pipeline

Keep production cheap until the rules settle.

**2D puppet / expression-swap rigs**, per character:

- 1 body
- 4–5 swappable faces
- 2–3 hand poses

Animate those parts with:

- squash-and-stretch on deals, slams, and flinches
- hit-stop freezes on *Tố*, *Xét*, and *quắc* reveals
- camera punch-ins on the shoe, the raised stack, and the flip
- comic text flashes: *"TỐ!"*, *"XÉT!"*, *"QUẮC!"*

No full-body frame animation for v1. If a beat cannot be sold with a face swap, a hand pose, and a camera punch, cut the beat.

## Character roster and expression states

| Character | Role | Face set (4–5) | Hand poses (2–3) |
| --- | --- | --- | --- |
| ***Nhà Cái*** | Pit-boss dealer | Calm watch, thin smile, called-raise stare, caught-bluff crack, Soul-Claimed finish | Deal, rake chips, raise slam |
| **Coward** | Jittery side seat | Neutral, side-eye, sweat, fidget panic, fake calm | Hold cards close, tap the felt, flinch |
| **Maniac** | Wild-eyed side seat | Idle grin, hungry chase, wide laugh, cheated scowl, busted shock | Slap a hit, lean in, throw hands up |

The player seat can stay first-person hands plus chip stack for v1. Side-seat faces carry the tells already specified in [algorithms](algorithms-and-game-theory.md): Coward fidgets when weak; Maniac grins when chasing *Ngũ Linh*.

Expression swaps should stay imperfect, matching the prototype tell rates. A face is a hint, not a reveal of hidden *quắc*.

## Gameplay-tied juice moments

Juice exists to make a rules beat readable.

| Moment | Picture | Motion |
| --- | --- | --- |
| **Deal** | Cards fly Coward → You → Maniac → *Nhà Cái* | Short squash on landing; shoe punch |
| **Peek** | Top card lifts toward the player only | Brief camera dip to the shoe; House Burn Top can snuff it |
| **Plant 0** | Visible cyan-ink 0 sits on the shoe | Soft glow; everyone can see the plant |
| ***Tố* raise slam** | Chip stack hits the felt | Hit-stop, *"TỐ!"* flash, camera punch-in |
| ***Xét* flip** | Hidden hands peel one by one | Slow flip, heartbeat pause, *"XÉT!"* then *"QUẮC!"* if needed |
| **Soul Claimed** | A seat hits 0g | Warm room dips; remaining Soul light holds |
| **Soul Burn** | 1g leaves the stack for +1 Trick | Small chip flare; trick pip lights |
| ***Ép Rút*** | Forced third card slides from the shoe | Short hit-stop on the 2-card stand |

Other tricks (Swap, House Spy) can reuse the same kit: a hand pose, a face, a small flash. Do not invent a unique cinematic for every button. 2nd Door and *Khóa Cửa* are cut from v1.

## Scope discipline

Keep art specs lightweight until core rules stabilize.

- Do not expand the roster, add costume sets, or commission full animation until *Tố*, Plant 0, and House Counter-Tricks stop moving.
- Prefer one reusable puppet kit over character-specific animation systems.
- Wiki rules are the v1 source of truth. The archived Canvas prototype still runs the previous loop. Art notes follow the rules; they do not rewrite them.
- When a juice moment depends on a rule that is still a watch-item, mark the juice as provisional in [the decisions log](decisions-log.md).
