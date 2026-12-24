# Decisions log

Chronological record of major design decisions for **21 Grams** (*Xì Dách — Legal Cheating*), 23–24 Dec 2026. Each entry names the choice and the trade-off.

Related pages: [vision](vision-and-pillar.md), [rules](rules-and-tricks.md), [algorithms](algorithms-and-game-theory.md), [art and animation](art-and-animation.md), [prototype](../prototype/README.md).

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

---

## 2026-12-23 — Raise fold rate: not 100%

**Decision.** Do not make the House fold 100% of the time when raised. Keep a fold rate that preserves trap-vs-raise. Design discussion centered on **50% fold** vs **100% fold**.

**Trade-off.** 100% fold creates a dominant "always raise on 20–21" strategy. 50% fold keeps the choice and gives busted hands a 50% bailout when the House folds to their raise.

**Prototype follow-through (24 Dec).** The canvas uses a strength-based call curve, not a flat 50% fold. Naturals always call; a House *quắc* rarely calls. Whether that curve avoids the 20–21 leak is unmeasured.

---

## 2026-12-23 — Candles, 50 → 150, three tables

**Decision.** 3 candles. Start at 50 chips. Broke burns a candle and refills to 40. Target 150. Table 1 under 70 (min 5), Table 2 at 70+ (min 10), Table 3 at 100+ (min 20).

**Trade-off.** Visible stakes and a short climb. Refill-to-40 after a burn is kinder than a full 50 restart, and it can drop the player back to Table 1. That rubber band is intentional and still unmeasured for run length.

**Rejected.** A single table with one stack and no lives. Simpler, weaker session shape.

---

## 2026-12-24 — House Counter-Tricks, face-up

**Decision.** Add four *Chiêu Nhà Cái*: Burn Top (*Đốt Bài*), House Spy (*Soi 1 Lá*), House Swap (*Tráo Nọc*), and Lock-In (*Khóa Cửa*, Tables 2–3 only). Show them face-up. One on Table 1, two on Tables 2–3.

**Trade-off.** Player tricks without House answers become dominant. Face-up counters keep cheating legal and readable. The cost is more rules on later tables, and Lock-In specifically taxes a slow Swap Bets.

**Rejected.** Hidden House cheating. Stronger paranoia, worse fairness and teachability.

---

## 2026-12-24 — Post-raise House draw pressure

**Decision.** When the player raises and the House calls, the House draws more aggressively: 80% on 16, 55% on 17, 20% on 18 vs a 2-card raise, unless House Spy saw a weak card in the raised hand.

**Trade-off.** Bold raises can bait a House bust, which gives *Tố* a second payoff besides the fold. The risk is over-farming House busts with raises on made hands. Unmeasured.

**Rejected.** House draw policy independent of raises. Cleaner dealer AI, weaker raise fantasy.

---

## 2026-12-24 — Plant 0 stays, with watch-items

**Decision.** Keep Plant 0 as a visible 0 on the shoe. Allow early plants and 5th-card fake *Ngũ Linh* bluffs. Do not remove the trick in v1.

**Trade-off.** Plant 0 is the loudest cheat and the best *Ngũ Linh* setup. Watch-items: guaranteed 1.5× *Ngũ Linh* when Burn Top is absent; AI dealer does not yet specifically fear a 5th-card 0.

**Rejected.** Hidden planted cards, or Plant 0 only on cards 3–4. Hidden plants are stronger and less fair. A timing ban would cut the best bluff.

---

## 2026-12-24 — Force Draw (*Ép Rút*) left out of v1

**Decision.** Do not add Force Draw to the v1 kit.

**Trade-off.** Four caveats: only the House is a meaningful target; turn-order and reaction windows bloat; trick hoarding; overlap with *Tố*. Possible later shapes: Peek + Force Draw, or a House-only anti-*dằn-dơ* trigger.

**Rejected for now.** Adding Force Draw as a sixth player trick. Revisit only with evidence that *Tố* plus raise pressure cannot make the House draw.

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

---

## 2026-12-24 — Official title: 21 Grams

**Decision.** The official game and repository name is **21 Grams** (`21-grams`). The subtitle remains ***Xì Dách — Legal Cheating***. Chips and candles read as soul: a soul-as-chips gambling theme inspired by D'Arby the Gambler.

**Trade-off.** A short title travels better on a store page than the rules subtitle alone. The subtitle still tells a *Xì Dách* player what the hand is. The soul theme raises the stakes of the 50 → 150 climb; it must not bury the card rules.

**Rejected.** Shipping under the subtitle alone, or renaming the card game away from *Xì Dách*.

---

## 2026-12-24 — Initial art and animation direction

**Decision.** Adopt a bold, approachable cartoon look inspired by *Drunken Goddess Reflux*: ink outlines, cel-shading, warm candlelit table, cyan/gold Soul Chips and Soul Candles. Animate with low-scope 2D puppet / expression-swap rigs, squash-and-stretch, hit-stop, camera punch-ins, and comic flashes. Full brief: [art and animation](art-and-animation.md).

**Trade-off.** A readable Steam-facing cartoon sells the table to a broad audience and stays cheap to produce. The cost is less painterly atmosphere, and juice that must wait on rules that are still moving.

**Rejected.** A niche illustration style that would narrow the audience, and a high-scope frame-animation pipeline before the core rules stabilize. Art specs stay lightweight until then.
