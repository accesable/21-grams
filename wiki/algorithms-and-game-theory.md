# Algorithms and game theory

Current AI and math notes for **Xì Dách — Legal Cheating**. Rules: [rules and tricks](rules-and-tricks.md). Unresolved trade-offs: [open questions and balance caveats](open-questions-and-balance-caveats.md). Decisions: [decisions log](decisions-log.md).

**Status of numbers.** Probabilities on this page that appear in the archived Canvas prototype are **prototype behavior**, verified by reading [`prototype/canvas/source.canvas.tsx`](../prototype/canvas/source.canvas.tsx) on 24 Dec 2026. They are not Monte Carlo results. This repository has **no recorded simulation study** yet. EV claims that have not been measured are **hypotheses**.

The archived canvas still implements the previous loop: 2nd Door, Lock-In, candles, and the old `dealerAnswersRaise` curve. Locked-in v1 rules live on [rules and tricks](rules-and-tricks.md).

## Algorithmic AI seats

Coward and Maniac are seat personalities built as deterministic or probabilistic algorithms. They are not LLM bots. A later multiplayer drop-in can replace a seat with a human without changing the rules, because the seat only needs hit/stand (and, later, the same trick and raise interface).

### Coward

- Hits below 16.
- Stands at 16–17 and above. Does not chase *Ngũ Linh*.
- Tell: fidgets when the hand is *quắc* or a point total ≤ 17. Prototype rates: 85% fidget when weak, 12% fidget when not weak. The tell is readable, not perfect.

Design intent: the Coward is the cautious baseline. A fidget is a hint, not a reveal of hidden *quắc*.

### Maniac

- Hits below 16.
- Chases *Ngũ Linh* when the hand already has 3+ cards, 3+ low cards, and a total ≤ 18. Low cards in the prototype: 0, A, or 2–6.
- Otherwise stands above 16.
- Tell: grins when holding *Ngũ Linh* or chasing with 3+ lows on 3+ cards. Prototype rates: 80% grin when excited, 20% grin otherwise.

Design intent: the Maniac makes *Ngũ Linh* visible as a table story. A grin is a hint that a five-card chase is live.

### Shared seat rules

- A seat with 5 cards, *quắc*, *Xì Bàng*, or *Xì Dách* stands.
- After a bust or a fifth card, the prototype may sit poker-faced for a beat (50%) unless the hand already has 5 cards, then stands.
- In Short Duel Mode, Coward and Maniac each start with **21g** Soul, same as the human. The archived prototype still has AI seats bet the table minimum, and their results do not move the human stack.

### Multiplayer drop-in

Keep seat AI behind a small interface: observe public state, choose hit or stand, emit an optional tell. Do not bake LLM calls into the seat. Hidden information (*quắc*, Peek, House Spy) must stay hidden from any seat that should not see it.

## Raise (*Tố*) game theory

*Tố* is the bluff cash-out for hidden *quắc* and the pressure tool for a strong hand. Open fold-policy questions: [open questions and balance caveats](open-questions-and-balance-caveats.md).

### Fold ends the hand

**Fold** means refuse the raise and end that hand immediately. There is no post-fold "reconsideration" by the House. A House fold to a player raise pays half the original ante and skips the *Xét*. A player fold to a House raise loses half the original ante and skips the *Xét*. **Verified** in the archived prototype: `dealerFold` and `youFold` settle at once. Short Duel fold amounts are 1g, 2g, and 3g on the 2g / 4g / 6g antes.

### 50% fold vs 100% fold

Two House fold policies were compared as design options:

| Policy | What it does | Cost |
| --- | --- | --- |
| **100% fold** when raised | Every raise collects the fold payout if the House always lays down. | Creates a strictly dominant **"always raise on 20–21"** strategy. Trap-quietly vs raise-greedily stops being a mind game. |
| **50% fold** | Half the time a raise is called and goes to the *Xét*. | Preserves the trap-vs-raise choice. Cost: a busted hand that raises can still cash a House fold, and a busted player facing a House raise can exit for half the stake. |

The v1 choice is **not** 100% fold. A 100% fold rate makes raising 20–21 automatic and deletes the trap. A 50% fold rate keeps the choice alive: raise as a bluff or as value, and sometimes get called. Short Duel antes stay even so that 50% fold is an integer gram amount.

**Archived prototype behavior (verified in source, not a sim):** the House does not use a flat 50% or 100% fold. `dealerAnswersRaise` calls with a strength-based probability:

- Natural or *Ngũ Linh*: call 100%.
- *Quắc*: call 10% (the House usually folds a busted hand, and can still bluff-call rarely).
- 19+: call 90%. 17–18: call 60%. Else: call 30%.
- A 4–5 card player hand lowers call chance by 10 points (*Ngũ Linh* chase read).
- House Spy adjusts the call if the seen card is still in that hand.

**Locked-in v1 AI (24 Dec 2026):** `dealerAnswersRaise` specifically fears a visible 5th-card **0**, the telegraphed 1.5× *Ngũ Linh* picture. That fear is what makes a fake-*Ngũ Linh* bluff viable against the AI Dealer: the player wants the fold without a flip. The archived source read on 24 Dec 2026 does **not** yet contain that special case. It still only applies the −10% adjustment for any 4–5 card hand. Treat the 5th-card 0 fear as the v1 spec. Treat the archived function as lagging until the canvas is updated.

So the prototype is closer to a **variable call rate** than to a flat 50% fold. The 50% vs 100% discussion remains the design frame: never make fold automatic, and never make raise automatic on 20–21. Whether the prototype curve actually avoids "always raise 20–21" is a **hypothesis** until someone measures raise EV by hand strength.

### Player response when the House raises

Prototype: call for double, or fold and lose half the original bet. The House raises more often with a strong hand (natural, *Ngũ Linh*, or 19+), rarely with 17 or less, and sometimes bluff-raises a *quắc* (50% of the time it considers the bluff, then raises). House Spy prefers to raise the hand where it saw a weak card.

A player who always folds to a House raise loses half and never catches a House *quắc* bluff. A player who always calls pays the full double when the House is strong. That is the intended mix, still unmeasured.

### Missed / asymmetric caveat

Post-raise draw pressure only works one way. When the **player** raises and the House calls, the House still draws, so a raise can bait a House *quắc*. When the **House** raises the **player**, the player has already finished drawing. A busted player who folds for half the ante still gets a 50% bailout instead of losing the full ante at the *Xét*.

Open options, none chosen: keep symmetric 50%; tighten the player-fold penalty to about 75%; or move to 100% fold where *Tố* costs 1 Trick. Full write-up: [open questions](open-questions-and-balance-caveats.md).

## Post-raise House draw pressure (implemented in the archived prototype)

When the player raises and the House calls, the House draws more aggressively. The House draws **after** the raise window, so a called player raise gives the House a 3-way choice: fold, call and stand, or call and draw aggressively and risk *quắc*. Implemented in the prototype `runDealerStep`:

| House total | Draw chance after a called player raise |
| --- | --- |
| 16 | 80% |
| 17 | 55% |
| 18 | 20%, and only vs a **2-card** raise |
| other | no extra pressure from this rule |

The extra draw does **not** fire if House Spy saw a **weak** card still sitting in the raised hand. A weak seen card means the House is less afraid and can stand on a modest total.

Intent: a bold raise can bait the House into busting. Standing pat on 16–17 after a call would make raises on made hands too safe for the House.

This pressure is **one-way**. It does not apply when the House raises the player, because the player has already finished drawing. See the asymmetry caveat above and on [open questions](open-questions-and-balance-caveats.md).

Without a raise, the prototype House must hit below 16. On the archived Tables 2–3 it also draws on 16 with 35% chance ("greedy"). That greedy 16 is separate from raise pressure. Short Duel Mode has no chip-band tables. Whether greedy 16 stays is unmeasured.

**Watch-item (hypothesis):** 80% on 16 after a call may be correct pressure, or it may make raising 20 a way to farm House busts. Needs a sim: House bust rate and player EV on raise-and-called, split by player total.

## Plant 0 (*Cài Lá 0*) and fake *Ngũ Linh* bluffing

Plant 0 puts a visible 0 on top of the shoe. Everyone can see it. The next draw takes it, unless Burn Top removes it. A planted 0 scores **0**. It cannot pull a *quắc* total back to ≤ 21. Open gaps: [open questions](open-questions-and-balance-caveats.md).

### Early plant vs 5th-card visibility

- **Early (3rd or 4th card):** taking 0 early and then drawing unknown real cards hides whether the hand later hit *Ngũ Linh*, stopped on 19, or busted. The 0 is visible, so everyone knows a 0 arrived; the later cards stay unread. That preserves unreadable bluffs.
- **5th card, subtle flip:** taking a visible 0 as the **5th card** telegraphs "1.5× *Ngũ Linh*." On a raise, a smart House should **fold**, not call. Taking that visible 5th-card 0 on a **busted 4-card (*quắc*) hand** is a **fake *Ngũ Linh* bluff**: the player wants the dealer to fold so the chips are stolen **without flipping**.

The bluff works because *Ngũ Linh* beats a normal 21 and pays 1.5×. A 5th-card 0 is the loudest version of that story. The *Xét* still scores the real total: five cards over 21 remain *quắc*.

v1 Dealer AI is specified to fear that visible 5th-card 0. Until the archived `dealerAnswersRaise` implements the fear, fake-*Ngũ Linh* bluffs against the canvas Dealer remain under-read. That lag is **verified** in source. The EV of the bluff after the AI update is a **hypothesis**.

### Balance watch-items

- **Guaranteed 1.5× *Ngũ Linh* when Burn Top is absent.** Without Burn Top, Plant 0 on any 4-card hand that is still ≤ 21 is a guaranteed *Ngũ Linh*, because the 0 adds a fifth card and 0 points. Watch for a dominant strategy in playtests. Possible fixes, none chosen: a planted 0 does not count toward *Ngũ Linh*, or Plant 0 is limited to once per table or run. Frequency and EV are **hypotheses** until measured.
- **5th-card 0 fear is specified, canvas lag remains.** The locked-in v1 rule is that `dealerAnswersRaise` specifically fears a visible 5th-card 0. The archived function still only applies −10% for any 4–5 card hand. **Verified** canvas lag. Fake-*Ngũ Linh* EV after the fear lands is a **hypothesis**.

Burn Top always answers Plant 0 in the prototype when Burn Top is live. That is the intended hard counter. The leak is the rounds where Burn Top is absent.

## Force Draw (*Ép Rút*)

v1 adopts the **narrow House-only anti-*dằn-dơ*** version as the fourth *Chiêu Nhà Cái*. Player-to-player Force Draw and a general Force Draw trick stay out of v1. Full caveat list: [open questions](open-questions-and-balance-caveats.md). Rules: [rules and tricks](rules-and-tricks.md).

### Adopted v1 shape

- House-only counter-trick, face-up with the rest of *Chiêu Nhà Cái*.
- Natural *Xì Dách* and *Xì Bàng* are immune.
- If *Ép Rút* is active and a player stands on exactly 2 cards, it triggers automatically and forces 1 draw from the top of the shoe.
- No reaction prompt. The player pre-counters on their turn with *Soi Nọc*, *Cài Lá 0*, or a voluntary 3rd card.

This shape answers caveat 2 for the adopted rule: there is no extra reaction window. Caveats 1, 3, and 4 still apply to any later player-to-player or general Force Draw.

### Four caveats that still block a general Force Draw

1. **Target problem.** In *Xì Dách* you only compete against the *Nhà Cái*, not other players. Forcing the Coward or the Maniac to hit rarely changes the human's payout. A trick that mostly hits side seats is noise.
2. **Turn-order and reaction-window bloat.** A general force needs a timing window, a target, and a response. Extra `if/else` windows slow the one-room loop, which already has play, tricks, AI turns, a raise window, House raise, House draw, and *Xét*. The adopted House trigger skips that prompt.
3. **Defensive trick hoarding.** Players may hold a Trick as insurance against being forced. The v1 kit is Peek, Swap, Plant 0, and *Tố*, with a 2-to-3 Trick budget and Soul Burn.
4. **Overlap with *Tố*.** Raise already pressures the House to draw via psychology: fold, or call and then draw under raise pressure. A player Force Draw would push the House to take a card more directly.

### Still out of v1

- **Peek + Force Draw:** a 2-trick combo against the House. Peek the top card, then force the House to take it. Peek is already countered by *Burn Top*; the forced House draw is already answerable by *House Swap*. No new reaction phase is required. Still a likely dominant line if Peek is cheap.
- **Player-to-player Force Draw.** The four caveats still apply.

The archived canvas does not implement *Ép Rút*. It still implements Lock-In.

## Short Duel Mode notes

These are locked-in run numbers, not measured balance.

- Start: You, Coward, and Maniac **21g** each. Dealer **63g**.
- Antes: 2g, then 4g, then 6g Sudden Death. Raise doubles. Fold is half.
- Tricks: start 2, +1 per hand, cap 3. Soul Burn: −1g Soul for +1 Trick while Soul > 1g and Tricks < 3.

Unmeasured watch-items: run length, how often Soul Burn is correct, whether Sudden Death antes empty a 21g seat too fast, and whether *Ép Rút* on every 2-card stand (including a made 20) is too wide. See [open questions](open-questions-and-balance-caveats.md).

## Other prototype algorithms worth knowing

These are implementation facts from the archived canvas, useful when reading the source. Several of them describe the previous loop.

- **House Spy weak card:** 0, or 2–6. Aces and tens are not weak.
- **Seen boost:** if Spy saw a weak card still in a hand, House raise chance on that hand rises by 0.35; a strong seen card lowers it by 0.10.
- **Unlock:** hand 1 is Peek-only unless `handNo >= 2` or the unlock toggle is on. Short Duel trick economy replaces that budget.
- **Broke check:** after settlement, chips below the current minimum burn a candle. Short Duel uses 0g Soul Claimed instead.
- **`dealerAnswersRaise`:** still lacks a dedicated visible 5th-card 0 fear. **Verified** on 24 Dec 2026.

## What to measure next

No sim has been recorded. Useful first studies, each with method and sample written down:

1. Raise EV by player total, with and without hidden *quắc*, under the prototype House call curve, including the specified 5th-card 0 fear once it is in the canvas.
2. House bust rate after a called raise, split by House 16 / 17 / 18.
3. Plant 0 win rate and 1.5× *Ngũ Linh* rate, split by Burn Top present vs absent, and split by early plant vs 5th-card 0.
4. Player-fold EV when the House raises a hidden *quắc*, under 50% fold, ~75% fold penalty, and 100% fold with *Tố* costing 1 Trick.
5. Short Duel run-win rate from 21g vs a 63g Dealer, with escalating 2g / 4g / 6g antes, Soul Burn on vs off.
6. *Ép Rút* trigger rate on 2-card stands, split by naturals vs non-naturals, and by Peek / Plant 0 / voluntary 3rd-card pre-counters.

Until those exist, treat balance statements as hypotheses.
