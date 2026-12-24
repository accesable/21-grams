# Decisions log

Chronological record of major design decisions for **21 Grams** (*Xì Dách — Legal Cheating*), 23–24 Dec 2026. Each entry names the choice and the trade-off.

Related pages: [vision](vision-and-pillar.md), [rules](rules-and-tricks.md), [algorithms](algorithms-and-game-theory.md), [open questions](open-questions-and-balance-caveats.md), [art and animation](art-and-animation.md), [prototype](../prototype/README.md).

No Monte Carlo study is attached to these decisions. Prototype probabilities are implementation facts, not measured balance results.

---

## 2026-12-23 — Authentic *Xì Dách* as the floor

**Decision.** Keep Vietnamese *Xì Dách* scoring as the base: *Xì Bàng* 2×, *Xì Dách* 1.5×, *Ngũ Linh* 1.5× with the lower five-card total winning, *đủ tuổi* at 16, Ace 11 on two cards and 10 or 1 on three or more, hidden *quắc*, both *quắc* push.

**Trade-off.** A familiar floor makes the cheating layer readable. It also constrains tricks: anything that breaks natural ranking or reveals *quắc* early would stop feeling like *Xì Dách*.

**Rejected.** A generic blackjack reskin with Western dealer-stand rules and no *Ngũ Linh*. That would be easier to explain to outsiders and worse for the intended table.

---

## 2026-12-23 — Four-seat room, solo first

**Decision.** One room, four seats: You, Coward, Maniac, *Nhà Cái*. Ship solo with algorithmic side seats. Leave a multiplayer drop-in path.

**Trade-off.** Side seats make tells and a lived-in table possible before netcode. They also add rules surface that does not change the human's payout, because settlement is against the House.

**Rejected.** Heads-up only. Cleaner math, thinner room.

Blueprint checkpoint: `acf5bda6645942c6a4`.

---

## 2026-12-23 — Hidden *quắc* as the core bluff

**Decision.** A bust stays hidden until the *Xét*. Two *quắc* hands push.

**Trade-off.** Hidden busts create bluffs and slow reveals. They also demand a cash-out tool; without *Tố*, a hidden *quắc* is only a hope that the House also busts or stands lower.

**Rejected.** Immediate bust reveal, as in many blackjack UIs. Clearer, and it deletes the bluff.

---

## 2026-12-23 — Five Player Tricks, two per round, hand 1 Peek-only

**Decision.** The player kit is Peek (*Soi Nọc*), Swap (*Tráo Bài*), Plant 0 (*Cài Lá 0*), Open 2nd Cửa + Swap Bets (*Mở Cửa Phụ* + *Đổi Cược*), and Raise or Fold (*Tố*). Two trick uses per round. Hand 1 is Peek-only unless unlocked.

**Trade-off.** A small budget forces choice. Hand 1 Peek-only lowers cognitive load. The cost is a first round that cannot yet show the full cheating fantasy.

**Rejected.** All tricks from hand 1, and an unlimited trick hand. Both raise skill ceiling and bury the first-run teach.

**Superseded 2026-12-24.** 2nd Door is cut. The v1 kit is four Player Tricks. Short Duel trick economy replaces two uses per round. See the 24 Dec entries below.

---

## 2026-12-23 — Raise fold rate: not 100%

**Decision.** Do not make the House fold 100% of the time when raised. Keep a fold rate that preserves trap-vs-raise. Design discussion centered on **50% fold** vs **100% fold**.

**Trade-off.** 100% fold creates a dominant "always raise on 20–21" strategy and deletes trap-quietly (+10) vs raise-greedily (+5 / +20). 50% fold keeps that mind game. Fold itself ends the hand immediately; the House does not reconsider after a fold.

**Prototype follow-through (24 Dec).** The canvas uses a strength-based call curve, not a flat 50% fold. Naturals always call; a House *quắc* rarely calls. Whether that curve avoids the 20–21 leak is unmeasured.

**Open follow-through (24 Dec).** When the House raises a player who has already finished drawing, a busted player fold still pays only half the stake. Options still open: keep symmetric 50%, tighten that fold penalty to ~75%, or move to 100% fold with *Tố* costing 1 Trick. See [open questions](open-questions-and-balance-caveats.md).

---

## 2026-12-23 — Candles, 50 → 150, three tables

**Decision.** 3 candles. Start at 50 chips. Broke burns a candle and refills to 40. Target 150. Table 1 under 70 (min 5), Table 2 at 70+ (min 10), Table 3 at 100+ (min 20).

**Trade-off.** Visible stakes and a short climb. Refill-to-40 after a burn is kinder than a full 50 restart, and it can drop the player back to Table 1. That rubber band is intentional and still unmeasured for run length.

**Rejected.** A single table with one stack and no lives. Simpler, weaker session shape.

**Superseded 2026-12-24.** Short Duel Mode replaces candles, the 50 → 150 climb, and the three chip-band tables. See the 24 Dec Short Duel entry below.

---

## 2026-12-24 — House Counter-Tricks, face-up

**Decision.** Add four *Chiêu Nhà Cái*: Burn Top (*Đốt Bài*), House Spy (*Soi 1 Lá*), House Swap (*Tráo Nọc*), and Lock-In (*Khóa Cửa*, Tables 2–3 only). Show them face-up. One on Table 1, two on Tables 2–3.

**Trade-off.** Player tricks without House answers become dominant. Face-up counters keep cheating legal and readable. The cost is more rules on later tables, and Lock-In specifically taxes a slow Swap Bets.

**Rejected.** Hidden House cheating. Stronger paranoia, worse fairness and teachability.

**Superseded 2026-12-24.** Lock-In is cut with 2nd Door. The fourth House trick is now *Ép Rút*. Face-up House cheating stays. See the 24 Dec *Ép Rút* entry below.

---

## 2026-12-24 — Post-raise House draw pressure

**Decision.** When the player raises and the House calls, the House draws more aggressively: 80% on 16, 55% on 17, 20% on 18 vs a 2-card raise, unless House Spy saw a weak card in the raised hand.

**Trade-off.** Bold raises can bait a House bust, which gives *Tố* a second payoff besides the fold. The House draws after the raise window, so a called player raise is a 3-way House choice: fold, call and stand, or call and draw. That pressure is one-way: it does not apply when the House raises a player who has already finished drawing. The risk is over-farming House busts with raises on made hands. Unmeasured.

**Rejected.** House draw policy independent of raises. Cleaner dealer AI, weaker raise fantasy.

---

## 2026-12-24 — Plant 0 stays, with watch-items

**Decision.** Keep Plant 0 as a visible 0 on the shoe. Allow early plants and 5th-card fake *Ngũ Linh* bluffs. Do not remove the trick in v1.

**Trade-off.** Plant 0 is the loudest cheat and the best *Ngũ Linh* setup. A planted 0 scores 0, so it cannot rescue a *quắc* total. A visible 5th-card 0 telegraphs 1.5× *Ngũ Linh*, so a smart House should fold; on a busted 4-card hand that same picture is a fake *Ngũ Linh* bluff that wants the fold without a flip. Early plants (3rd/4th card) keep later real draws unreadable. Watch-items: without Burn Top, Plant 0 on any 4-card hand ≤ 21 is a guaranteed 1.5× *Ngũ Linh*. Possible later fixes, not chosen: planted 0 does not count toward *Ngũ Linh*, or Plant 0 once per run. The 5th-card 0 AI fear was later specified on 24 Dec 2026. See [open questions](open-questions-and-balance-caveats.md).

**Rejected.** Hidden planted cards, or Plant 0 only on cards 3–4. Hidden plants are stronger and less fair. A timing ban would cut the best bluff.

---

## 2026-12-24 — Force Draw (*Ép Rút*) left out of v1

**Decision.** Do not add Force Draw to the v1 kit.

**Trade-off.** Reactive counterplay (Plant 0, Peek, Swap) could turn Force Draw into a resource fight. Four caveats still block a v1 add: target problem (you only compete against the *Nhà Cái*); turn-order / reaction-window bloat; defensive trick hoarding; overlap with *Tố*. Possible later shapes: a Peek + Force Draw 2-trick combo against the House (already countered by Burn Top / House Swap, no new reaction phase), or a House-only anti-*dằn-dơ* trigger on 2-card stands.

**Rejected for now.** Adding Force Draw as a sixth player trick. Revisit only with evidence that *Tố* plus raise pressure cannot make the House draw. See [open questions](open-questions-and-balance-caveats.md).

**Superseded in part 2026-12-24.** The House-only anti-*dằn-dơ* shape is now adopted as *Ép Rút*. Player-to-player and general Force Draw stay out. See the later 24 Dec *Ép Rút* entry.

---

## 2026-12-24 — Algorithmic seats, not LLM bots

**Decision.** Coward and Maniac stay deterministic / probabilistic algorithms with imperfect tells. Multiplayer can later replace a seat without changing the rules.

**Trade-off.** Algorithms are readable, cheap, and compatible with hidden information. They will not improvise like a human. That is acceptable for v1.

**Rejected.** LLM seat bots. Richer table talk, worse reproducibility, and a hidden-information hazard.

---

## 2026-12-24 — Language-agnostic repo; Canvas prototype archived

**Decision.** This repository stores wiki specs, agent setup, and the current prototype artifact. It does not lock a production language or engine, and it does not publish a web app. The playable reference is the Canvas prototype; source is archived at [`prototype/canvas/source.canvas.tsx`](../prototype/canvas/source.canvas.tsx).

**Trade-off.** Design can move without a stack fight. The cost is that "the game" currently lives in a canvas sketch plus these pages, not in a production client.

**Rejected.** Scaffolding a React, Unity, Godot, or Rust app in this first repository.

**Superseded in part 2026-12-24.** Godot is now locked as the Steam-build target engine. This repository still does not publish a web app, and the Canvas prototype remains the fast gameplay / rule-iteration sketch. See the later 24 Dec Godot pipeline entry.

---

## 2026-12-24 — Official title: 21 Grams

**Decision.** The official game and repository name is **21 Grams** (`21-grams`). The subtitle remains ***Xì Dách — Legal Cheating***. Chips read as soul: a soul-as-chips gambling theme inspired by D'Arby the Gambler.

**Trade-off.** A short title travels better on a store page than the rules subtitle alone. The subtitle still tells a *Xì Dách* player what the hand is. The soul theme raises the stakes of the run; it must not bury the card rules. Short Duel Mode later restated those stakes as 21g vs 63g.

**Rejected.** Shipping under the subtitle alone, or renaming the card game away from *Xì Dách*.

---

## 2026-12-24 — Initial art and animation direction

**Decision.** Adopt a bold, approachable cartoon look inspired by *Drunken Goddess Reflux*: ink outlines, cel-shading, warm candlelit table, cyan/gold Soul grams. Animate with low-scope 2D puppet / expression-swap rigs, squash-and-stretch, hit-stop, camera punch-ins, and comic flashes. Full brief: [art and animation](art-and-animation.md). Soul Candles as lives were later retired with Short Duel Mode; the candlelit room remains atmosphere.

**Trade-off.** A readable Steam-facing cartoon sells the table to a broad audience and stays cheap to produce. The cost is less painterly atmosphere, and juice that must wait on rules that are still moving.

**Rejected.** A niche illustration style that would narrow the audience, and a high-scope frame-animation pipeline before the core rules stabilize. Art specs stay lightweight until then.

**Superseded in part 2026-12-24.** Ink outlines, cel-shading, the candlelit table, cyan Soul light, puppet parts, squash-and-stretch, hit-stop, camera punch-ins, and comic flashes stay. The pit-boss / human-cast / non-waifu / *Drunken Goddess Reflux* audience line is retired. See the later 24 Dec masquerade visual-direction entry.

---

## 2026-12-24 — Open questions page for unresolved caveats

**Decision.** Keep unresolved *Tố* fold asymmetry, Plant 0 *Ngũ Linh* gaps, and Force Draw caveats on a dedicated [open questions and balance caveats](open-questions-and-balance-caveats.md) page, cross-linked from [the wiki index](INDEX.md). Do not treat those watch-items as settled v1 rules.

**Trade-off.** A separate page keeps one topic per file and stops open leaks from being buried in the ruleset. The cost is one more page to keep in sync when a caveat is later closed.

**Rejected.** Folding every unresolved trade-off into [rules and tricks](rules-and-tricks.md), which would mix settled rules with open options.

---

## 2026-12-24 — Four-agent workflow, including Art & Animation

**Decision.** The project roster is four named agents: **Game ideas** (orchestrator), **21 Grams Coding & Tech** (dual-mode: local Mac clone on desktop, CloudAgent on phone), **21 Grams Wiki Keeper** (owns [`wiki/`](INDEX.md)), and **21 Grams Art & Animation** (owns the visual brief on [art and animation](art-and-animation.md)). Roster: [README](../README.md).

**Trade-off.** Naming Coding & Tech and Art & Animation matches how the work actually splits, including phone vs desktop prototype access. The cost is a fourth lane to keep from drifting, and art still cannot rewrite rules.

**Rejected.** Keeping the older three-agent names (*Xi Dach Prototype Builder*, *Xi Dach Wiki Keeper*) and leaving art as an unowned page.

---

## 2026-12-24 — 2nd Door cut for v1

**Decision.** Cut 2nd Door (*Mở Cửa Phụ* + *Đổi Cược*) from v1. The soul-gambling duel is strictly 1 hand vs the Dealer's 1 hand. The player core kit is four tricks: *Soi Nọc* (Peek), *Tráo Bài* (Swap), *Cài Lá 0* (Plant 0), and *Tố* (Raise).

**Trade-off.** Cutting the second hand removes dual-hand UI and state complexity, and it keeps hidden information on one *cửa*. The cost is a smaller cheating fantasy: no second bet to open, and no Swap Bets puzzle. 2nd Door may return later as an optional boss or high-stakes table modifier.

**Rejected.** Keeping 2nd Door in the v1 kit. Richer table play, heavier dual-hand state.

---

## 2026-12-24 — *Khóa Cửa* replaced by House-only *Ép Rút*

**Decision.** Replace Lock-In (*Khóa Cửa*) with House-only Force Draw (*Ép Rút*). The face-up *Chiêu Nhà Cái* set is *Đốt Bài* (Burn Top), *Soi 1 Lá* (House Spy), *Tráo Nọc* (House Swap), and *Ép Rút*. Natural *Xì Dách* and *Xì Bàng* are immune. If *Ép Rút* is active and a player stands on exactly 2 cards, it triggers automatically and forces 1 draw from the top of the shoe. There is no reaction prompt. The player pre-counters on their turn with *Soi Nọc*, *Cài Lá 0*, or a voluntary 3rd card.

**Trade-off.** Lock-In had nothing left to tax after 2nd Door was cut. The narrow House-only anti-*dằn-dơ* trigger gives the House a fourth face-up answer without adding a player Force Draw. The cost is a wider trigger than a low-total stall: the locked wording fires on any 2-card stand that is not a natural, including a made 20. Player-to-player and general Force Draw stay out because the four caveats still apply: target problem, reaction-window bloat, defensive trick hoarding, and overlap with *Tố*.

**Rejected.** Keeping *Khóa Cửa* after 2nd Door was cut. Adding Force Draw as a player trick. Both were the losing options.

---

## 2026-12-24 — Short Duel Mode locked for v1

**Decision.** Single-player v1 uses Break the House with a fixed *Nhà Cái*. You, Coward, and Maniac start with **21g** Soul each. The Dealer starts with **63g**. Hit 0g: Soul Claimed, eliminated, Game Over for the player. Drain the Dealer to 0g while alive: Victory. Antes escalate: hands 1–3 **2g** (raise **4g**, fold **1g**); hands 4–6 **4g** (raise **8g**, fold **2g**); hand 7+ Sudden Death **6g** (raise **12g**, fold **3g**). Trick economy: start with **2 Tricks**, **+1 Trick per hand**, cap **3**. Soul Burn on your turn, while Soul > 1g and Tricks < 3: **−1g** Soul for **+1 Trick**.

**Trade-off.** A fixed House stack and even antes make the run a short soul duel with integer 50% folds. Slow trick recharge plus Soul Burn keeps cheating scarce and lets Soul buy tempo. The cost is a harsher late run, and several edges still unnamed: Soul below the ante, side-seat drain of the Dealer, recharge timing, and whether *Tố* spends a Trick. Rotating *Nhà Cái* is saved for later multiplayer. The previous candle / 50 → 150 / three-table climb is retired for v1.

**Rejected.** Keeping 3 candles, 50 chips, refill to 40, target 150, and chip-band tables. That climb is a longer session with extra lives. Also rejected for v1: rotating *Nhà Cái*.

---

## 2026-12-24 — Dealer AI fears a visible 5th-card 0

**Decision.** `dealerAnswersRaise` specifically fears a visible 5th-card **0**, the telegraphed 1.5× *Ngũ Linh* picture. Fake-*Ngũ Linh* bluffs are then viable against the AI Dealer, because the intended answer is a fold without a flip.

**Trade-off.** The AI now matches the Plant 0 bluff the rules already allow. The cost is a sharper fold on a loud picture, which can make a real 5th-card 0 *Ngũ Linh* collect the fold payout more often. That EV is unmeasured. The archived canvas read on 24 Dec 2026 still lacks this special case and only applies −10% for any 4–5 card hand. Wiki v1 records the fear as specified. Prototype sync remains open.

**Rejected.** Leaving the −10% any-4–5-card adjustment as the only *Ngũ Linh* read. That under-reads the loudest Plant 0 bluff.

---

## 2026-12-24 — Godot target engine and CharacterPuppet sliced-PNG pipeline

**Decision.** Lock **Godot** as the target engine for the real Steam build. Keep the web Canvas prototype for fast gameplay and rule iteration. Steam art pipeline: sliced fixed-canvas transparent PNGs animated with Godot `AnimationPlayer` and `Tween`s. One reusable `CharacterPuppet` scene: `BodySprite`; collar-anchored `HeadPivot` / `FaceSprite`; `HandPivot` / `HandSprite`; and a separate 2D lighting layer for glowing Soul Chips and Candles. Modular black-gloved hand-pose sprites cover card draw / flick, fist slam onto a glowing cyan Soul Chip (Raise / *Tố* / heavy bet impact), and fingers conjuring or pinching a cyan soul wisp (Soul Burn / trick cast). Full brief: [art and animation](art-and-animation.md).

**Superseded in part 2026-12-24.** Godot, sliced PNGs, `AnimationPlayer` / `Tween`s, and the reusable `CharacterPuppet` stay. Required v1 `HandPivot` / `HandSprite` poses are retired. Cards and Soul Chips animate on their own in v1. The Dealer `WingSprite` layer is added behind `BodySprite`. See the later 24 Dec refinement entry.

**Trade-off.** A named Steam engine plus one puppet scene keeps production aimed at a shippable client without throwing away the Canvas sketch that still iterates rules. The cost is two artifacts to keep honest: wiki rules, Canvas loop, and later Godot presentation can drift. Exact Soul-Chip lighting values and Tween timings are unspecified.

**Superseded in part 2026-12-24.** The Godot 4.8 project now lives under [`game/`](../game/project.godot). See the later 24 Dec Godot project entry.

**Rejected.** Leaving the production engine open. Scaffolding Unity, React, or Rust as the Steam client. Replacing the Canvas prototype as the fast rule-iteration tool. Full-body frame animation as the v1 pipeline.

---

## 2026-12-24 — Classy-dark masquerade visual direction and 4-stage Dealer

**Decision.** Pivot the locked look to a classy-dark masquerade soul-gambling parlor: bold ink outlines, clean cel-shading, warm candlelit Victorian / baroque room, dark velvet curtains, deep emerald felt with gold filigree, glowing cyan Soul Chip stacks, black-gloved hands. Side seats wear masquerade half-masks so mouth and jaw tells stay readable. **Coward** (left): nervous man in a dark suit, white cracked / branch-etched half-mask, sweating and grimacing. **Maniac** (right): intense woman in a gentle emerald-green long evening dress with gold chains and an ornate filigree half-mask, grinning wildly. **Dealer (*Nhà Cái*)**: masked demon woman in a crimson-and-black velvet vest, white ruffled blouse, gold-filigree masquerade mask, curved horns, and black gloves, who despises other players' souls and obsesses exclusively over the player's soul. Four discrete Dealer sprite states tied to soul balance: **Masked Neutral**, **Cold Disgust** (draining side seats), **Obsessed Monstrous Yandere** (draining the player), and **Unmasked Human** (when the player is winning). Full brief: [art and animation](art-and-animation.md).

**Superseded in part 2026-12-24.** The masquerade parlor, four Dealer states, and readable tells stay. Call her the **Demon Dealer**. Masks become asymmetrical vertical porcelain side half-masks. Stage 3 expands to a full cracked demonic mask. Wings follow the four stages. See the later 24 Dec refinement entry.

**Trade-off.** A specific parlor and a four-state Dealer sell the soul-duel fantasy harder than a generic pit-boss table. Half-masks keep algorithmic tells readable. The cost is a narrower cast fantasy than the earlier broad non-waifu brief, more Dealer art than a single pit-boss sheet, and a public picture of who is losing Soul. Exact gram breakpoints among Masked Neutral, Obsessed Monstrous Yandere, and Unmasked Human are still open. Cold Disgust also depends on the unresolved Short Duel edge of whether side-seat wins drain the 63g Dealer. See [open questions](open-questions-and-balance-caveats.md).

**Rejected.** Keeping the pit-boss / skeleton / non-waifu / human-cast brief. Full-face masks on the side seats that hide mouth and jaw tells. A single Dealer expression set with no soul-balance states. Stage 3 later allows a full Demon Dealer mask; see the refinement entry below.

---

## 2026-12-24 — Demon Dealer, asymmetrical masks, wings, and optional v1.5 hands

**Decision.** Refine the locked masquerade brief. Call the *Nhà Cái* the **Demon Dealer**; drop fanservice framing. Side-seat players and the Demon Dealer in Stages 1–2 wear Phantom-of-the-Opera-style asymmetrical vertical side half-masks: cracked black-and-white porcelain and silver filigree covering one vertical side of the face, leaving the other eye and the full mouth exposed. Stage 3 (*Obsessed Monstrous Yandere*, as the player loses souls) expands that side half-mask into a full cracked demonic mask, with glowing red eyes, a sharp-toothed grin, enlarged horns, and a cyan soul aura. Stage 4 (*Unmasked Human*, as the player wins) drops mask and horns completely. Add an optional / Dealer `WingSprite` behind `BodySprite`: folded dark bat wings in Stages 1–2, flared wide in Stage 3, hidden in Stage 4. Cards and Soul Chips animate on their own in v1. Gloved slam and soul-wisp overlays (`HandPivot` / `HandSprite`) move to optional v1.5 polish. Theme is locked; facial aesthetics can be polished later via drop-in PNG swaps. Full brief: [art and animation](art-and-animation.md).

**Trade-off.** The rename and porcelain side-masks keep the parlor classy and keep eye plus mouth/jaw tells readable on the seats that bluff. Stage 3's full mask sells the obsession beat and weakens Dealer mouth tells in that state only. Dropping mandatory hand poses cuts v1 asset count; chip and card motion must carry *Tố* and Soul Burn until v1.5. Wings add two Dealer PNGs and a background layer. Exact gram breakpoints stay open.

**Rejected.** Keeping fanservice Dealer framing. Symmetric half-masks that hide both eyes or the mouth. Required v1 hand-pose sheets. Leaving wings off the Demon Dealer puppet.

---

## 2026-12-24 — Godot 4.8 project and Demon Dealer animation demo

**Decision.** Scaffold a Godot 4.8 GDScript (non-.NET) project under [`game/`](../game/project.godot). Move the Demon Dealer sprite kit from `assets/characters/demon-dealer/` to [`game/assets/characters/demon-dealer/`](../game/assets/characters/demon-dealer/). Main scene: [`DemonDealerDemo.tscn`](../game/scenes/DemonDealerDemo.tscn), driven by the reusable [`CharacterPuppet`](../game/scenes/CharacterPuppet.tscn). Demo controls: keys `1`–`4` switch the four Dealer stages; `Space` / `Enter` play *Tố! Slam*. Keep the Canvas prototype as the fast rule-iteration sketch.

**Trade-off.** A real Godot project lets the locked `CharacterPuppet` pipeline run against the v1 busts without waiting for the full table. The cost is a third artifact to keep honest: wiki rules, Canvas loop, and Godot presentation can drift. The demo does not implement deals, tricks, hidden *quắc*, or Short Duel Soul. Exact Dealer soul-balance breakpoints stay open.

**Rejected.** Leaving the sprite kit at the repository root after the Godot project landed. Scaffolding a .NET / C# Godot project. Replacing the Canvas prototype as the rule-iteration tool. Treating the animation demo as the Steam client.

---

## 2026-12-24 — Godot table sandbox and 2.5D card motion

**Decision.** Make [`TableScene.tscn`](../game/scenes/TableScene.tscn) the Godot main scene. Keep [`DemonDealerDemo.tscn`](../game/scenes/DemonDealerDemo.tscn) intact. The table uses three reusable `CharacterPuppet` seats, a Victorian parlor, emerald felt, cyan Soul Chip stacks, and a reusable 2.5D card kit (`Card.tscn`, `CardHand.gd`, `TableController.gd`). Missing environment, side-seat, and card PNGs fall back to procedural cel-shaded art so later drop-in files need no code rewrite. Sandbox hotkeys cover Deal, Hit, *Xét*, Peek, Plant 0, *Ép Rút*, Swap, *Tố!*, Dealer stages, and Reset.

**Trade-off.** A dressed table lets card, chip, and camera juice be judged at 1280×720 before the rules engine lands in Godot. The cost is a fourth artifact: wiki rules, Canvas loop, Dealer demo, and table sandbox can drift. The sandbox does not settle Soul, run Coward/Maniac AI, or switch Dealer stages from gram breakpoints, which stay open on [open questions](open-questions-and-balance-caveats.md). Procedural side-seat busts are placeholders, not locked faces.

**Rejected.** Replacing the Canvas prototype as the rule-iteration tool. Deleting the Demon Dealer demo. Waiting for final parlor, Coward, Maniac, and card PNGs before a table scene exists. Treating the sandbox as a balance certificate.
