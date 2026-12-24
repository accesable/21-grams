# Rules and tricks (v1)

Complete v1 ruleset for **Xì Dách — Legal Cheating**. Vision: [vision and pillars](vision-and-pillar.md). Stories: [user stories](user-stories.md). Math: [algorithms and game theory](algorithms-and-game-theory.md). Unresolved trade-offs: [open questions and balance caveats](open-questions-and-balance-caveats.md).

Where the Canvas prototype adds a concrete timing or probability, this page records it as **prototype behavior**. Those notes are implementation facts, not a balance certificate.

## Table

Four seats, one shared 52-card shoe:

| Seat | Role |
| --- | --- |
| You | Human. One *cửa* by default; optional 2nd *cửa*. |
| Coward | Algorithmic seat. See [algorithms](algorithms-and-game-theory.md). |
| Maniac | Algorithmic seat. See [algorithms](algorithms-and-game-theory.md). |
| *Nhà Cái* | House / dealer. |

Deal order in the prototype: Coward → You → Maniac → *Nhà Cái*, twice around. Each seat starts with two cards. The House shows its first card; the rest of the House hand stays down until the *Xét*. Your cards are face-up to you. Other player seats stay hidden until the *Xét*.

The shoe reshuffles in the prototype when fewer than 18 cards remain at the start of a deal. Planted 0s do not return to the shoe.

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

1. Place a bet at or above the table minimum.
2. Deal two cards to each seat.
3. Player turn: hit, stand, and spend tricks.
4. Coward and Maniac play.
5. Raise window (*Tố*): raise the House, or pass to the *Xét*.
6. The House may raise a player hand that was not already raised.
7. The House draws.
8. *Xét*: reveal and settle.

Naturals stand themselves after the deal.

## Escalation: candles, chips, tables

| Rule | v1 |
| --- | --- |
| Candles | 3 |
| Start | 50 chips |
| Broke | chips below the current minimum bet burns 1 candle and refills the stack to **40** |
| Last candle | run over |
| Target | **150** chips pays the debt and wins the run |

| Table | Chip band | Minimum bet | House Counter-Tricks |
| --- | --- | --- | --- |
| Table 1 | under 70 | 5 | 1 |
| Table 2 | 70+ | 10 | 2 |
| Table 3 | 100+ | 20 | 2 |

Table and minimum follow the current chip count. Prototype bet buttons are the minimum, 2× minimum, 4× minimum, and all-in, clipped to the stack.

## Player Tricks

**Two tricks per round.** Hand 1 is **Peek-only** unless the full kit is unlocked. The prototype exposes an unlock toggle for design testing.

| Trick | Vietnamese | Effect |
| --- | --- | --- |
| Peek | *Soi Nọc* | See the top card of the shoe. |
| Swap | *Tráo Bài* | Swap your last card with the top of the shoe. If a 2nd *cửa* is open, you may instead swap last cards between your two *cửa*. |
| Plant 0 | *Cài Lá 0* | Put a visible 0 on top of the shoe. The next draw takes it, unless Burn Top removes it. A 5th-card 0 on a ≤ 21 four-card hand is *Ngũ Linh*. The same picture on a busted four-card hand is a fake *Ngũ Linh* bluff. |
| Open 2nd Cửa + Swap Bets | *Mở Cửa Phụ* + *Đổi Cược* | Open a second hand with a matching bet and two new cards. Once per round, swap the two bets. |
| Raise or Fold | *Tố* | In the raise window, double a hand or decline. If the House raises you, call for double or fold for half. Fold ends that hand immediately. |

### Trick notes

- Peek, Swap, Plant 0, and Open 2nd Cửa spend from the two-trick budget.
- Swap Bets is part of the Open 2nd Cửa family. In the prototype it does **not** spend a second trick use. It is once per round, and Lock-In can disable it.
- Raise (*Tố*) is the fifth Player Trick. In the prototype it is a dedicated window after every seat has finished, and it does **not** spend from the two-trick budget. That timing is prototype behavior; see [algorithms](algorithms-and-game-theory.md).
- A swap can rescue a *quắc* hand. Status is recomputed after the swap.
- Opening the 2nd *cửa* requires enough chips to match the first bet. The new hand is dealt two cards immediately.

### Raise (*Tố*) payouts in the prototype

- You raise: you add chips equal to the current bet. Stake becomes 2×.
- House folds: the House pays you **half the original bet**, without flipping. Your raised stake returns with that half-bet profit.
- House calls: the hand goes to the *Xét* at the doubled stake.
- House raises you: call by matching the original bet (stake becomes 2×), or fold and lose **half the original bet**.
- Fold ends the hand immediately. The House does not reconsider after a fold. Folded hands skip the *Xét*.

Fold-rate design (50% vs 100%) and the House-raise asymmetry caveat are discussed in [algorithms](algorithms-and-game-theory.md) and kept open on [open questions](open-questions-and-balance-caveats.md). The prototype House does **not** fold 100% of the time; it uses a strength-based call probability.

Force Draw (*Ép Rút*) is **not** in the v1 kit. See [open questions](open-questions-and-balance-caveats.md).

## House Counter-Tricks (*Chiêu Nhà Cái*)

Face-up beside the dealer. Drawn from the table pool at the start of the round.

- Table 1 pool: Burn Top, House Spy, House Swap. The House receives **1**.
- Tables 2–3 pool: those three plus Lock-In. The House receives **2**.

| Trick | Vietnamese | Effect |
| --- | --- | --- |
| Burn Top | *Đốt Bài* | After your Peek or Plant 0, the House may burn the top card and clear the peek or the planted 0. |
| House Spy | *Soi 1 Lá* | The House peeks at one of your cards. That card is tagged Seen. The House uses the read when deciding to raise, call, or fold. |
| House Swap | *Tráo Nọc* | While drawing, a House hand that is *quắc* or sitting on a weak 15–17 may swap its last card with the top of the shoe. |
| Lock-In | *Khóa Cửa* | Tables 2–3 only. If the 2nd *cửa* is open and Swap Bets is unused, the House can lock both bets. |

### Prototype triggers

These are implementation facts from the archived canvas, not measured frequencies.

- **Burn Top:** always answers Plant 0. After Peek, always burns if the top card is tempting (0, A, or 2–6); otherwise burns 75% of the time.
- **House Spy:** may fire on a player hit once the hand has 3+ cards (40%), and on a player stand.
- **House Swap:** checked at the start of a House draw step, before the draw.
- **Lock-In:** checked when the first *cửa* stands, and again when the raise window opens.

## Settlement

Each player *cửa* compares against the House.

- Win: collect the pay multiplier on the current stake (1×, 1.5×, or 2×).
- Loss: lose the stake.
- Push: stake returns.
- House folded to your raise: already settled at the fold payout.
- You folded to a House raise: already settled at half the original bet.

Coward and Maniac settle against the House for table flavor. They do not change your chip count.

## Layout

Centered poker table:

- Top center: *Nhà Cái*, with face-up *Chiêu Nhà Cái*.
- Middle: Coward on the left, shoe in the center, Maniac on the right.
- Bottom center: your *cửa* (and 2nd *cửa* when open).
- Always visible: candles, chips / 150, table name, minimum bet.

The shoe may show remaining count and a coarse mix (aces, tens, lows 2–6, mids 7–9). A planted 0 is face-up on the shoe.
