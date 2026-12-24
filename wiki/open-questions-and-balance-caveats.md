# Open questions and balance caveats

Unresolved trade-offs for **21 Grams** (*Xì Dách — Legal Cheating*). Settled v1 rules live in [rules and tricks](rules-and-tricks.md). AI and math notes live in [algorithms and game theory](algorithms-and-game-theory.md). Dated choices live in [the decisions log](decisions-log.md).

This page keeps watch-items visible. It does **not** change the v1 kit. Claims are labeled **verified** (prototype source read on 24 Dec 2026) or **hypothesis**. No Monte Carlo study is recorded in this repository.

Locked-in on 24 Dec 2026: 2nd Door and *Khóa Cửa* are cut; House-only *Ép Rút* is in v1; Short Duel Mode replaces the candle ladder; Dealer AI is specified to fear a visible 5th-card 0; Godot is the Steam target engine; the classy-dark masquerade look, Demon Dealer, and 4-stage Dealer are locked. Remaining gaps stay here.

## Raise (*Tố*) — fold, 50% vs 100%, and the missed asymmetry

### Fold ends the hand

**Fold** means refuse the raise and end that hand immediately. The House does not get a post-fold "reconsideration." A House fold to a player raise pays the player half the original ante and skips the *Xét*. A player fold to a House raise loses half the original ante and skips the *Xét*. **Verified** in [`prototype/canvas/source.canvas.tsx`](../prototype/canvas/source.canvas.tsx): `dealerFold` and `youFold` settle at once. Short Duel folds are 1g, 2g, and 3g.

### Why 50% fold, not 100%

| Policy | What it does | Cost |
| --- | --- | --- |
| **100% fold** when raised | Every raise collects the fold payout if the House always lays down. | Creates a strictly dominant **"always raise on 20–21"** strategy. Trap-quietly vs raise-greedily stops being a mind game. |
| **50% fold** | Half the time a raise is called and goes to the *Xét*. | Preserves that trap-vs-raise choice. Cost: a busted hand can still cash a fold, and a busted player facing a House raise can buy a half-stake exit. |

v1 stays **not** 100% fold. The archived prototype House uses a strength-based call curve in `dealerAnswersRaise`, not a flat 50% fold. Whether that curve actually avoids "always raise 20–21" is a **hypothesis**. Detail: [algorithms](algorithms-and-game-theory.md).

### Post-raise House draw pressure (one-way)

Because the House draws **after** the raise window, a player raise gives the House a 3-way choice: fold (pays the player half the original ante), call and stand, or call and draw aggressively and risk *quắc*. Current archived prototype tuning in `runDealerStep` (**verified**): 80% hit on 16, 55% on 17, 20% on 18 vs a **2-card** raise. The extra draw is suppressed if *House Spy* saw a weak card still in the raised hand.

### Missed / asymmetric caveat

This draw-pressure logic only works one way. When the **House** raises the **player**, the player has already finished drawing. A busted (*quắc*) player who folds for half the ante still gets a 50% bailout discount instead of losing the full ante at the *Xét*. The House cannot pressure that player to take another card.

Open options, none chosen:

1. Keep the symmetric 50% fold payout in both directions.
2. Tighten the player-fold penalty to about **75%** of the original ante when the House raises.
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

**(a) Guaranteed 1.5× *Ngũ Linh* without Burn Top.** Without *Burn Top*, Plant 0 on any 4-card hand that is still ≤ 21 is a guaranteed 1.5× *Ngũ Linh*, because the 0 adds a fifth card and 0 points. Watch for a dominant strategy in playtests. Possible fixes, none chosen: a planted 0 does **not** count toward *Ngũ Linh*, or Plant 0 is limited to once per run. Frequency and EV are **hypotheses** until measured.

**(b) Dealer AI 5th-card 0 fear: specified for v1, canvas still lagging.** Locked-in v1: `dealerAnswersRaise` specifically fears a visible 5th-card 0, so fake-*Ngũ Linh* bluffs can work against the AI Dealer. The archived source read on 24 Dec 2026 still only applies a −10% call-rate adjustment for any 4–5 card hand. **Verified** canvas lag. The previous "unimplemented design gap" is closed as a v1 spec. The remaining work is prototype sync. Fake-*Ngũ Linh* EV after the fear lands is a **hypothesis**.

Burn Top always answers Plant 0 when that House trick is live. The leak is the rounds where Burn Top is absent.

## Force Draw (*Ép Rút*) — adopted narrow House trigger; general Force Draw still out

v1 adopts the **House-only anti-*dằn-dơ*** shape:

- Fourth *Chiêu Nhà Cái*, replacing *Khóa Cửa*.
- Naturals *Xì Dách* and *Xì Bàng* are immune.
- If active, a stand on exactly 2 cards forces 1 draw from the top of the shoe, with no reaction prompt.
- Pre-counter on the player's turn: *Soi Nọc*, *Cài Lá 0*, or a voluntary 3rd card.

Player-to-player Force Draw and a general player Force Draw stay **out of v1**. The four caveats still block those wider shapes:

1. **Target problem.** In *Xì Dách* you only compete against the *Nhà Cái*, not other players. Forcing the Coward or the Maniac rarely changes the human payout.
2. **Turn-order / reaction-window bloat.** A general force needs a timing window, a target, and a response. The adopted House trigger avoids that prompt.
3. **Defensive trick hoarding.** Players may hold 1 Trick as insurance against being forced.
4. **Overlap with *Tố*.** Raise already pressures the House to draw via psychology. A player Force Draw would push the same House draw more directly.

Still out of v1, even as a later candidate:

- A **Peek + Force Draw** 2-trick combo against the House. Peek is already countered by *Burn Top*; the forced House draw is already answerable by *House Swap*.

### Watch-items on the adopted *Ép Rút*

These are **hypotheses**. No sim has been run.

- The locked wording triggers on **exactly 2 cards**, not only on a low *dằn dơ* total. A made 18–21 that is not a natural would also be forced to draw. That may be wider than an anti-stall rule.
- Swap is not listed as a pre-counter. After the forced card arrives, Swap timing is unspecified.
- Whether *Ép Rút* is always live, or drawn from the four-trick House pool, is unspecified. The archived canvas still deals 1 or 2 House tricks by table.
- Whether *Ép Rút* also fires on Coward and Maniac 2-card stands is unspecified.

## Short Duel Mode — unspecified edges

Locked-in numbers are on [rules and tricks](rules-and-tricks.md). These edges were not named in the 24 Dec 2026 lock-in:

- What happens when Soul is below the current ante, including Sudden Death 6g.
- Whether Coward and Maniac Soul wins drain the 63g Dealer, or only the human's hands move Dealer Soul.
- When the +1 Trick recharge is granted: end of the hand, or start of the next hand.
- Whether *Tố* spends a Trick under the new 2-to-3 budget. The archived prototype does not spend a Trick on *Tố*.
- How many House Counter-Tricks are live each Short Duel hand, now that chip-band tables are gone.
- Whether Soul Burn can be used after a forced *Ép Rút* draw, or only before the stand.

## Dealer sprite states — soul-balance breakpoints still open

Locked-in art on 24 Dec 2026: the *Nhà Cái* is the Demon Dealer, with four discrete sprite states tied to soul balance. Full pictures live on [art and animation](art-and-animation.md). The lock names the states. It does **not** name the gram thresholds. Theme is locked; facial aesthetics can be polished later via drop-in PNG swaps.

Open breakpoints, none chosen:

- Exact soul-balance cutovers among **Masked Neutral**, **Obsessed Monstrous Yandere** (as the player loses souls), and **Unmasked Human** (as the player wins).
- Whether **Cold Disgust** (draining Coward / Maniac) can fire at all until the Short Duel edge is closed: do side-seat Soul wins drain the 63g Dealer, or do only the human's hands move Dealer Soul?
- Whether a Dealer state may change mid-hand, or only between hands, so the picture cannot leak a hidden *quắc* or an unread raise.

Until those thresholds exist, treat any specific gram number as a **hypothesis**. Do not invent breakpoints. Keep Dealer states as juice on public Soul stacks, not as a hidden-information tell.

## Other watch-items

- Whether 80% House hits on 16 after a called raise farms House busts from made player hands.
- Short Duel run-win rate from 21g vs 63g, with and without Soul Burn.
- The archived Canvas prototype still implements 2nd Door, *Khóa Cửa*, candles, 50 → 150, and the old `dealerAnswersRaise` curve. Wiki v1 and the sketch currently disagree. See [prototype notes](../prototype/README.md).
- Godot is locked as the Steam target engine. [`game/`](../game/project.godot) holds a Godot 4.8 table sandbox and the Demon Dealer animation demo. Canvas remains the rule-iteration sketch. The sandbox dresses the parlor and card-motion beats; it does not settle Short Duel Soul or run seat AI.

Balance watch-items stay hypotheses until a named sim is written down on [algorithms](algorithms-and-game-theory.md). Dealer soul-balance breakpoints stay open until a later art lock names the gram thresholds.
