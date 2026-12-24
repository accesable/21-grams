# Algorithms and game theory

Current AI and math notes for **Xì Dách — Legal Cheating**. Rules: [rules and tricks](rules-and-tricks.md). Decisions: [decisions log](decisions-log.md).

**Status of numbers.** Probabilities on this page that appear in the Canvas prototype are **prototype behavior**, verified by reading [`prototype/canvas/source.canvas.tsx`](../prototype/canvas/source.canvas.tsx) on 24 Dec 2026. They are not Monte Carlo results. This repository has **no recorded simulation study** yet. EV claims that have not been measured are **hypotheses**.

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
- AI seats bet the table minimum. Their results do not move the human stack.

### Multiplayer drop-in

Keep seat AI behind a small interface: observe public state, choose hit or stand, emit an optional tell. Do not bake LLM calls into the seat. Hidden information (*quắc*, Peek, House Spy) must stay hidden from any seat that should not see it.

## Raise (*Tố*) game theory

*Tố* is the bluff cash-out for hidden *quắc* and the pressure tool for a strong hand.

### 50% fold vs 100% fold

Two House fold policies were compared as design options:

| Policy | What it does | Cost |
| --- | --- | --- |
| **100% fold** when raised | Every raise collects the fold payout if the House always lays down. | Creates a dominant **"always raise on 20–21"** strategy. The raise window stops being a read. |
| **50% fold** | Half the time a raise is called and goes to the *Xét*. | Preserves the trap-vs-raise choice. Cost: a busted hand gets a **50% bailout** when raised by the House, because half the time the raise is not called and the *quắc* never stands a showdown. |

The v1 choice is **not** 100% fold. A 100% fold rate makes raising 20–21 automatic and deletes the trap. A 50% fold rate keeps the choice alive: raise as a bluff or as value, and sometimes get called.

The cost of 50% is real. A busted hand that raises still gets a bailout whenever the House folds. That bailout is the price of keeping 20–21 from being an automatic raise.

**Prototype behavior (verified in source, not a sim):** the House does not use a flat 50% or 100% fold. `dealerAnswersRaise` calls with a strength-based probability:

- Natural or *Ngũ Linh*: call 100%.
- *Quắc*: call 10% (the House usually folds a busted hand, and can still bluff-call rarely).
- 19+: call 90%. 17–18: call 60%. Else: call 30%.
- A 4–5 card player hand lowers call chance by 10 points (*Ngũ Linh* chase read).
- House Spy adjusts the call if the seen card is still in that hand.

So the prototype is closer to a **variable call rate** than to a flat 50% fold. The 50% vs 100% discussion remains the design frame: never make fold automatic, and never make raise automatic on 20–21. Whether the prototype curve actually avoids "always raise 20–21" is a **hypothesis** until someone measures raise EV by hand strength.

### Player response when the House raises

Prototype: call for double, or fold and lose half the original bet. The House raises more often with a strong hand (natural, *Ngũ Linh*, or 19+), rarely with 17 or less, and sometimes bluff-raises a *quắc* (50% of the time it considers the bluff, then raises). House Spy prefers to raise the hand where it saw a weak card.

A player who always folds to a House raise loses half and never catches a House *quắc* bluff. A player who always calls pays the full double when the House is strong. That is the intended mix, still unmeasured.

## Post-raise House draw pressure (implemented)

When the player raises and the House calls, the House draws more aggressively. Implemented in the prototype `runDealerStep`:

| House total | Draw chance after a called player raise |
| --- | --- |
| 16 | 80% |
| 17 | 55% |
| 18 | 20%, and only vs a **2-card** raise |
| other | no extra pressure from this rule |

The extra draw does **not** fire if House Spy saw a **weak** card still sitting in the raised hand. A weak seen card means the House is less afraid and can stand on a modest total.

Intent: a bold raise can bait the House into busting. Standing pat on 16–17 after a call would make raises on made hands too safe for the House.

Without a raise, the prototype House must hit below 16. On Tables 2–3 it also draws on 16 with 35% chance ("greedy"). That greedy 16 is separate from raise pressure.

**Watch-item (hypothesis):** 80% on 16 after a call may be correct pressure, or it may make raising 20 a way to farm House busts. Needs a sim: House bust rate and player EV on raise-and-called, split by player total.

## Plant 0 (*Cài Lá 0*) and fake *Ngũ Linh* bluffing

Plant 0 puts a visible 0 on top of the shoe. Everyone can see it. The next draw takes it, unless Burn Top removes it.

### Early plant vs 5th-card visibility

- **Early (3rd or 4th card):** a planted 0 is a cheap extra card toward *Ngũ Linh*, or a way to dilute a stiff total. It is visible, so the House and the other seats know a 0 is coming.
- **5th card:** a visible 0 on a **busted 4-card hand** can complete a fake *Ngũ Linh*. The hand looks like a five-card chase. At the *Xét* the 0 may pull a *quắc* back to ≤ 21, or the player may stand on the story and hope the House folds to a later raise.

The bluff works because *Ngũ Linh* beats a normal 21 and pays 1.5×. A 5th-card 0 is the loudest version of that story.

### Balance watch-items

- **Guaranteed 1.5× *Ngũ Linh* when Burn Top is absent.** If Plant 0 is live and Burn Top is not in the House kit this round, a player who can draw the planted 0 as a fifth card and stay ≤ 21 has a guaranteed *Ngũ Linh* line. Table 1 often lacks Burn Top, because the House holds only one counter-trick from a three-trick pool. This is a **hypothesis** about frequency and EV until measured.
- **AI dealer does not yet specifically fear a 5th-card 0.** Prototype House call and raise logic looks at hand strength, card count (4–5 cards looks like a *Ngũ Linh* chase), and House Spy. It does not have a dedicated "visible 0 on a 4-card bust" fear. A human House would respect that picture more. Until the dealer AI treats a 5th-card 0 as a special case, Plant 0 bluffs may be under-punished. **Hypothesis.**

Burn Top always answers Plant 0 in the prototype when Burn Top is live. That is the intended hard counter. The leak is the rounds where Burn Top is absent.

## Force Draw (*Ép Rút*) evaluation

Force Draw was evaluated as a possible extra trick: compel a seat to take another card. It is **not** in the v1 kit.

### Four caveats

1. **Only the House is a meaningful target in *Xì Dách*.** Forcing the Coward or the Maniac to hit rarely changes the human's payout. The human is paid against the *Nhà Cái*, not against the other seats. A trick that mostly hits side seats is noise.
2. **Turn-order and reaction-window bloat.** A force needs a timing window, a target, and a response. The round already has play, tricks, AI turns, a raise window, House raise, House draw, and *Xét*. Another window slows the one-room loop.
3. **Trick hoarding.** A fifth-or-sixth combat trick encourages saving the budget for one perfect moment. The v1 kit already has Peek, Swap, Plant 0, and 2nd *cửa* competing for two uses.
4. **Overlap with *Tố*.** Raise already pressures the House: fold, or call and then draw under raise pressure. Force Draw would push the House to take a card more directly, which is close to what a called raise already does.

### What might still be worth keeping

- **Peek + Force Draw combo:** Peek the top card, then force the House to take it. That is a real information combo, and also a likely dominant line if Peek is cheap.
- **House-only anti-*dằn-dơ* trigger:** a narrow rule that forces a draw when a seat stands on a suspiciously low total, aimed at stalling (*dằn dơ*) rather than a free player trick.

v1 decision: leave Force Draw out. Revisit only with a sim that shows *Tố* plus raise-pressure cannot create enough House busts, and only as a House-only or tightly costed action. See [decisions log](decisions-log.md).

## Other prototype algorithms worth knowing

These are implementation facts, useful when reading the canvas source.

- **House Spy weak card:** 0, or 2–6. Aces and tens are not weak.
- **Seen boost:** if Spy saw a weak card still in a hand, House raise chance on that hand rises by 0.35; a strong seen card lowers it by 0.10.
- **Unlock:** hand 1 is Peek-only unless `handNo >= 2` or the unlock toggle is on.
- **Broke check:** after settlement, chips below the current minimum burn a candle.

## What to measure next

No sim has been recorded. Useful first studies, each with method and sample written down:

1. Raise EV by player total, with and without hidden *quắc*, under the prototype House call curve.
2. House bust rate after a called raise, split by House 16 / 17 / 18.
3. Plant 0 win rate and 1.5× *Ngũ Linh* rate, split by Burn Top present vs absent.
4. Table 1 vs Table 3 run-win rate from 50 chips, 3 candles, target 150.

Until those exist, treat balance statements as hypotheses.
