# Open questions and balance caveats

Unresolved trade-offs for **21 Grams** (*Xì Dách — Legal Cheating*). Settled v1 rules live in [rules and tricks](rules-and-tricks.md). AI and math notes live in [algorithms and game theory](algorithms-and-game-theory.md). Dated choices live in [the decisions log](decisions-log.md).

This page keeps watch-items visible. It does **not** change the v1 kit. Claims are labeled **verified** (prototype source read on 24 Dec 2026) or **hypothesis**. No Monte Carlo study is recorded in this repository.

## Raise (*Tố*) — fold, 50% vs 100%, and the missed asymmetry

### Fold ends the hand

**Fold** means refuse the raise and end that hand immediately. The House does not get a post-fold "reconsideration." A House fold to a player raise pays the player half the original bet and skips the *Xét*. A player fold to a House raise loses half the original bet and skips the *Xét*. **Verified** in [`prototype/canvas/source.canvas.tsx`](../prototype/canvas/source.canvas.tsx): `dealerFold` and `youFold` settle at once.

### Why 50% fold, not 100%

| Policy | What it does | Cost |
| --- | --- | --- |
| **100% fold** when raised | Every raise collects the fold payout if the House always lays down. | Creates a strictly dominant **"always raise on 20–21"** strategy. Trap-quietly (+10) vs raise-greedily (+5 / +20) stops being a mind game. |
| **50% fold** | Half the time a raise is called and goes to the *Xét*. | Preserves that trap-vs-raise choice. Cost: a busted hand can still cash a fold, and a busted player facing a House raise can buy a half-stake exit. |

v1 stays **not** 100% fold. The prototype House uses a strength-based call curve in `dealerAnswersRaise`, not a flat 50% fold. Whether that curve actually avoids "always raise 20–21" is a **hypothesis**. Detail: [algorithms](algorithms-and-game-theory.md).

### Post-raise House draw pressure (one-way)

Because the House draws **after** the raise window, a player raise gives the House a 3-way choice: fold (pays the player half the original bet, +5 to the player on a 10-chip stake), call and stand, or call and draw aggressively and risk *quắc*. Current prototype tuning in `runDealerStep` (**verified**): 80% hit on 16, 55% on 17, 20% on 18 vs a **2-card** raise. The extra draw is suppressed if *House Spy* saw a weak card still in the raised hand.

### Missed / asymmetric caveat

This draw-pressure logic only works one way. When the **House** raises the **player**, the player has already finished drawing. A busted (*quắc*) player who folds for −5 on a 10-chip stake still gets a 50% bailout discount instead of losing −10 at the *Xét*. The House cannot pressure that player to take another card.

Open options, none chosen:

1. Keep the symmetric 50% fold payout in both directions.
2. Tighten the player-fold penalty to about **75%** of the original bet when the House raises.
3. Move to **100% fold**, and make *Tố* cost **1 Trick**, so automatic 20–21 raises spend budget.

Until one of those is chosen, treat the House-raise bailout as an open leak. See [algorithms](algorithms-and-game-theory.md).

## Plant 0 (*Cài Lá 0*) — visibility, fake *Ngũ Linh*, and balance gaps

Plant 0 puts a visible 0 on top of the shoe. A planted 0 scores **0**. It cannot pull a *quắc* total back to ≤ 21. What it can do is complete a five-card picture.

### Subtle flip: 5th-card 0 telegraphs *Ngũ Linh*

Taking a visible 0 as the **5th card** telegraphs "1.5× *Ngũ Linh*." On a raise, a smart House should **fold**, not call. That makes taking a visible 5th-card 0 on a busted 4-card (*quắc*) hand a **fake *Ngũ Linh* bluff**: the player wants the dealer to fold so the chips are stolen **without flipping**.

### Early vs late Plant 0

- **Early (3rd or 4th card):** the player still draws unknown real cards afterward. The table cannot tell whether the hand later hit *Ngũ Linh*, stopped on 19, or busted. Unreadable bluffs stay live.
- **Late (5th card):** the 0 is the last public fact. The picture is loud. The intended House answer is fear of *Ngũ Linh*, which is exactly what the fake-bust bluff wants.

### Open prototype / balance gaps

**(a) Guaranteed 1.5× *Ngũ Linh* without Burn Top.** Without *Burn Top*, Plant 0 on any 4-card hand that is still ≤ 21 is a guaranteed 1.5× *Ngũ Linh*, because the 0 adds a fifth card and 0 points. Watch for a dominant strategy in playtests. Possible fixes, none chosen: a planted 0 does **not** count toward *Ngũ Linh*, or Plant 0 is limited to once per table or run. Frequency and EV are **hypotheses** until measured.

**(b) Dealer AI does not yet fear a visible 5th-card 0.** `dealerAnswersRaise` only applies a −10% call-rate adjustment for any 4–5 card hand. It does **not** specifically fear a visible 5th-card 0. **Verified** in source. A human House would fold more often to that picture. Until the AI does, fake *Ngũ Linh* bluffs may be under-punished. **Hypothesis.**

Burn Top always answers Plant 0 when that House trick is live. The leak is the rounds where Burn Top is absent, especially Table 1.

## Force Draw (*Ép Rút*) — counterplay and four caveats

Force Draw is **not** in the v1 kit. Reactive counterplay (**Plant 0**, **Peek**, **Swap**) can turn Force Draw into a resource fight. That is the best argument for adding it. Four caveats still have to be weighed **before** adding it:

1. **Target problem.** In *Xì Dách* you only compete against the *Nhà Cái*, not other players. Forcing the Coward or the Maniac rarely changes the human payout.
2. **Turn-order / reaction-window bloat.** A force needs a timing window, a target, and a response. Extra `if/else` windows slow the one-room loop.
3. **Defensive trick hoarding.** Players hold 1 Trick every round as insurance against being forced.
4. **Overlap with *Tố*.** Raise already pressures the House to draw via psychology. Force Draw would push the same House draw more directly.

Viable **narrow** versions, if Force Draw is ever added:

- A **Peek + Force Draw** 2-trick combo against the House. Peek is already countered by *Burn Top*; the forced House draw is already answerable by *House Swap*. No new reaction phase is required.
- A **House-only** anti-*dằn-dơ* trigger on 2-card stands, aimed at stalling rather than a free player combat trick.

v1 decision: leave Force Draw out. See [decisions log](decisions-log.md).

## Other watch-items already on the algorithms page

- Whether 80% House hits on 16 after a called raise farms House busts from made player hands.
- Table 1 vs Table 3 run-win rate from 50 chips, 3 candles, target 150.

Those stay hypotheses until a named sim is written down on [algorithms](algorithms-and-game-theory.md).
