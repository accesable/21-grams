# Rules and tricks (v1)

Complete v1 ruleset for **Xì Dách — Legal Cheating**. Vision: [vision and pillars](vision-and-pillar.md). Stories: [user stories](user-stories.md). Math: [algorithms and game theory](algorithms-and-game-theory.md). Unresolved trade-offs: [open questions and balance caveats](open-questions-and-balance-caveats.md). Decisions: [decisions log](decisions-log.md).

Locked-in v1 on 24 Dec 2026: one hand vs the Dealer's one hand, four Player Tricks, House-only *Ép Rút*, and Short Duel Mode. Where the archived Canvas prototype still runs the previous loop, this page says so. Those notes are implementation facts, not a balance certificate.

## Table

Four seats, one shared 52-card shoe. Each player seat plays **one** hand against the Dealer's one hand.

| Seat | Role |
| --- | --- |
| You | Human. One *cửa*. |
| Coward | Algorithmic seat. See [algorithms](algorithms-and-game-theory.md). |
| Maniac | Algorithmic seat. See [algorithms](algorithms-and-game-theory.md). |
| *Nhà Cái* | House / dealer. Fixed for single-player v1. |

Deal order in the archived prototype: Coward → You → Maniac → *Nhà Cái*, twice around. Each seat starts with two cards. The House shows its first card; the rest of the House hand stays down until the *Xét*. Your cards are face-up to you. Other player seats stay hidden until the *Xét*.

The shoe reshuffles in the archived prototype when fewer than 18 cards remain at the start of a deal. Planted 0s do not return to the shoe.

2nd Door (*Mở Cửa Phụ* + *Đổi Cược*) is **cut for v1**. See [Cut and deferred](#cut-and-deferred).

## Authentic *Xì Dách* scoring

Card values: 2–10 face value; J/Q/K = 10; planted 0 = 0. A planted 0 adds a card and 0 points. It cannot pull a *quắc* total back to ≤ 21.

### Hand ranks (high to low)

| Rank | Hand | Pay on a win |
| --- | --- | --- |
| 1 | ***Xì Bàng*** — A+A | 2× stake |
| 2 | ***Xì Dách*** — A + 10/J/Q/K | 1.5× stake |
| 3 | ***Ngũ Linh*** — 5 cards totaling ≤ 21 | 1.5× stake |
| 4 | Points — 16–21, not a natural or *Ngũ Linh* | 1× stake |
| 5 | ***Quắc*** — over 21 | loss, unless both sides are *quắc* |

Same rank:

- Two *Xì Bàng* hands push. Two *Xì Dách* hands push. Two *quắc* hands push.
- Two *Ngũ Linh* hands: **the lower total wins**. Equal totals push.
- Two point hands: the higher total wins. Equal totals push.

*Ngũ Linh* beats a normal 21. A natural beats *Ngũ Linh*.

### Aces

- Two-card hand: Ace counts as **11**.
- Three or more cards: each Ace is **10 or 1**. Take the highest total that is still ≤ 21; if every assignment busts, take the lowest total.

### *Đủ tuổi*

16 is the minimum stand. Below 16, and not already *quắc*, the player must hit. A *quắc* hand may stand and stay hidden.

### Hidden *quắc*

Over 21 is *quắc*. The hand is not revealed when it busts. Other seats see a live-looking hand until the *Xét*. If both the player and the House are *quắc*, the hand **pushes**.

A five-card hand that is still ≤ 21 is *Ngũ Linh* and stops drawing.

## Round loop

1. Place the current Short Duel ante.
2. Deal two cards to each seat.
3. Player turn: hit, stand, spend tricks, and Soul Burn.
4. If *Ép Rút* is active and the player stands on exactly 2 cards, force 1 draw unless the hand is a natural.
5. Coward and Maniac play.
6. Raise window (*Tố*): raise the House, or pass to the *Xét*.
7. The House may raise a player hand that was not already raised.
8. The House draws.
9. *Xét*: reveal and settle.

Naturals stand themselves after the deal.

## Short Duel Mode (v1 run)

Single-player v1 uses a fixed *Nhà Cái*. Rotating *Nhà Cái* is saved for later multiplayer.

| Seat | Starting Soul |
| --- | --- |
| You | **21g** |
| Coward | **21g** |
| Maniac | **21g** |
| *Nhà Cái* | **63g** (3 × 21g) |

- Hit **0g**: Soul Claimed. That seat is eliminated. For the human, 0g is Game Over.
- Drain the Dealer to **0g** while you are still alive: Victory.

### Escalating Soul antes

Antes stay even so a 50% fold is an integer.

| Hands | Ante | Raise stake | Fold |
| --- | --- | --- | --- |
| 1–3 | **2g** | **4g** | **1g** |
| 4–6 | **4g** | **8g** | **2g** |
| 7+ (Sudden Death) | **6g** | **12g** | **3g** |

A raise doubles the ante. A fold costs half the ante.

The archived Canvas prototype still runs the previous candle ladder: 3 candles, 50 chips, refill to 40, target 150, three chip-band tables. That sketch is behind this locked-in run. See [prototype notes](../prototype/README.md).

## Trick economy

| Rule | v1 |
| --- | --- |
| Start | **2 Tricks** |
| Recharge | **+1 Trick per hand** |
| Cap | **3** |
| Soul Burn | On your turn, if Soul **> 1g** and Tricks **< 3**: pay **1g** Soul, gain **+1 Trick** |

Soul Burn is optional. It spends Soul to refill the trick budget. It cannot take Soul to 0g, because the burn requires Soul greater than 1g.

The archived prototype still uses two trick uses per round, with hand 1 Peek-only unless an unlock toggle is on.

## Player Tricks

The v1 player kit is **four** tricks.

| Trick | Vietnamese | Effect |
| --- | --- | --- |
| Peek | *Soi Nọc* | See the top card of the shoe. |
| Swap | *Tráo Bài* | Swap your last card with the top of the shoe. |
| Plant 0 | *Cài Lá 0* | Put a visible 0 on top of the shoe. The next draw takes it, unless Burn Top removes it. A 5th-card 0 on a ≤ 21 four-card hand is *Ngũ Linh*. The same picture on a busted four-card hand is a fake *Ngũ Linh* bluff. |
| Raise or Fold | *Tố* | In the raise window, double the ante or decline. If the House raises you, call for double or fold for half. Fold ends that hand immediately. |

### Trick notes

- Peek, Swap, and Plant 0 spend from the trick budget.
- Raise (*Tố*) is the fourth Player Trick. In the archived prototype it is a dedicated window after every seat has finished, and it does **not** spend from the trick budget. That timing is prototype behavior; see [algorithms](algorithms-and-game-theory.md). Whether *Tố* spends a Trick under Short Duel Mode is still open. See [open questions](open-questions-and-balance-caveats.md).
- A swap can rescue a *quắc* hand. Status is recomputed after the swap.
- Against active *Ép Rút*, the pre-counters on your turn are Peek, Plant 0, or drawing a 3rd card voluntarily.

### Raise (*Tố*) payouts

Short Duel fold amounts are the Fold column in the ante table. The archived prototype still uses chip stakes:

- You raise: you add chips equal to the current bet. Stake becomes 2×.
- House folds: the House pays you **half the original bet**, without flipping. Your raised stake returns with that half-bet profit.
- House calls: the hand goes to the *Xét* at the doubled stake.
- House raises you: call by matching the original bet (stake becomes 2×), or fold and lose **half the original bet**.
- Fold ends the hand immediately. The House does not reconsider after a fold. Folded hands skip the *Xét*.

Fold-rate design (50% vs 100%) and the House-raise asymmetry caveat are discussed in [algorithms](algorithms-and-game-theory.md) and kept open on [open questions](open-questions-and-balance-caveats.md). The archived House does **not** fold 100% of the time; it uses a strength-based call probability.

## House Counter-Tricks (*Chiêu Nhà Cái*)

Face-up beside the dealer. The v1 House kit is **four** tricks.

| Trick | Vietnamese | Effect |
| --- | --- | --- |
| Burn Top | *Đốt Bài* | After your Peek or Plant 0, the House may burn the top card and clear the peek or the planted 0. |
| House Spy | *Soi 1 Lá* | The House peeks at one of your cards. That card is tagged Seen. The House uses the read when deciding to raise, call, or fold. |
| House Swap | *Tráo Nọc* | While drawing, a House hand that is *quắc* or sitting on a weak 15–17 may swap its last card with the top of the shoe. |
| Force Draw | *Ép Rút* | House-only. If active, a player who stands on exactly 2 cards is forced to draw 1 card from the top of the shoe. Natural *Xì Dách* and *Xì Bàng* are immune. |

*Khóa Cửa* (Lock-In) is **cut for v1** with 2nd Door.

### *Ép Rút* (House-only Force Draw)

This is the narrow House-only anti-*dằn-dơ* version. Player-to-player Force Draw and a general Force Draw trick stay out of v1.

- Trigger: *Ép Rút* is active, and a player stands on exactly 2 cards.
- Effect: force 1 draw from the top of the shoe. No reaction prompt.
- Immunity: natural *Xì Dách* and *Xì Bàng*.
- Pre-counter on the player's turn: *Soi Nọc*, *Cài Lá 0*, or a voluntary 3rd card.

How many House tricks are live each Short Duel hand is not locked. The archived prototype still draws 1 trick on Table 1 and 2 tricks on Tables 2–3 from a pool that includes Lock-In.

### Archived prototype triggers

These are implementation facts from the archived canvas, not measured frequencies. The canvas still implements Lock-In and does not implement *Ép Rút*.

- **Burn Top:** always answers Plant 0. After Peek, always burns if the top card is tempting (0, A, or 2–6); otherwise burns 75% of the time.
- **House Spy:** may fire on a player hit once the hand has 3+ cards (40%), and on a player stand.
- **House Swap:** checked at the start of a House draw step, before the draw.
- **Lock-In:** still in the archived canvas. Checked when the first *cửa* stands, and again when the raise window opens. Cut from v1 rules.

## Settlement

Each player hand compares against the House.

- Win: collect the pay multiplier on the current stake (1×, 1.5×, or 2×).
- Loss: lose the stake.
- Push: stake returns.
- House folded to your raise: already settled at the fold payout.
- You folded to a House raise: already settled at half the ante.

Short Duel Soul moves with those results. A seat at 0g is Soul Claimed.

The archived prototype still settles Coward and Maniac against the House for table flavor only. Their results do not change the human chip count. Whether Short Duel side-seat Soul drains the Dealer is listed on [open questions](open-questions-and-balance-caveats.md).

## Layout

Centered poker table:

- Top center: *Nhà Cái*, with face-up *Chiêu Nhà Cái*.
- Middle: Coward on the left, shoe in the center, Maniac on the right.
- Bottom center: your one *cửa*.
- Always visible: Soul grams, hand number, current ante.

The shoe may show remaining count and a coarse mix (aces, tens, lows 2–6, mids 7–9). A planted 0 is face-up on the shoe.

The archived canvas still shows candles, chips / 150, table name, minimum bet, and a 2nd *cửa* when open.

## Cut and deferred

| Item | v1 status | Later |
| --- | --- | --- |
| 2nd Door (*Mở Cửa Phụ* + *Đổi Cược*) | Cut | May return as an optional boss or high-stakes table modifier. |
| *Khóa Cửa* (Lock-In) | Cut with 2nd Door | Tied to the 2nd *cửa* timing puzzle. |
| Player-to-player or general Force Draw | Out of v1 | Caveats remain on [open questions](open-questions-and-balance-caveats.md). |
| Rotating *Nhà Cái* | Out of single-player v1 | Saved for later multiplayer. |
| Candles, 50 → 150, three chip tables | Replaced by Short Duel Mode | Previous run loop. |
