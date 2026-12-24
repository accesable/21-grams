# Vision and pillars

**Xì Dách — Legal Cheating** is Vietnamese blackjack in one smoky room. The familiar game is the floor. Legal cheating is the layer on top. The stakes are a debt, three candles, and a short climb across three tables.

See also: [user stories](user-stories.md), [rules and tricks](rules-and-tricks.md), [algorithms](algorithms-and-game-theory.md), [decisions log](decisions-log.md).

## Pitch

You owe the house. You sit down with 50 chips and three candles. Reach 150 chips and the debt is paid. Go broke and a candle burns; the stack refills to 40. Lose the last candle and the house keeps the table.

The hand is still *Xì Dách*: hit or stand, *đủ tuổi* at 16, naturals, *Ngũ Linh*, and a busted *quắc* that stays hidden until the *Xét*. What changes is permission. Peeking the shoe, swapping a card, planting a 0, opening a second *cửa*, and raising (*Tố*) are legal at this table. The *Nhà Cái* cheats back, face-up.

Two other seats fill the room: a Coward and a Maniac. They are algorithms with readable tells, so the table feels occupied before any online multiplayer exists.

## Four-part blueprint

The v1 blueprint is archived as Excalidraw checkpoint `acf5bda6645942c6a4`. See [prototype notes](../prototype/README.md).

### 1. Familiar *Xì Dách* rule

The base game must feel like the Vietnamese table people already know.

- Score toward 21. Naturals are *Xì Bàng* (A+A) and *Xì Dách* (A + ten-card).
- *Ngũ Linh*: five cards totaling 21 or less. The lower five-card total wins.
- *Đủ tuổi*: 16 is the minimum stand.
- Aces are 11 on a two-card hand, then 10 or 1 once the hand has three or more cards.
- Over 21 is *quắc*. The hand stays hidden. Two *quắc* hands push.

If the base game is muddy, the cheating layer has nothing to hang on. Full scoring lives in [rules and tricks](rules-and-tricks.md).

### 2. Legal cheating layer

Cheating is a budget, not a secret the UI hides from the player.

- Five Player Tricks, two per round. Hand 1 is Peek-only unless the full kit is unlocked.
- Four House Counter-Tricks (*Chiêu Nhà Cái*), shown face-up. One on Table 1, two on Tables 2 and 3.
- Hidden *quắc* is the bluff. *Tố* is how that bluff cashes or gets called.

The design test: every trick needs a counter, a cost, or a read. A trick that is always correct is a leak. Open leaks and watch-items are listed in [algorithms and game theory](algorithms-and-game-theory.md).

### 3. Visceral stakes: 3 Candles and 50 → 150 across 3 tables

The run is short and physical.

| Piece | v1 value |
| --- | --- |
| Candles | 3 lives |
| Starting stack | 50 chips |
| Refill after a burn | 40 chips |
| Debt target | 150 chips |
| Table 1 | under 70 chips, min bet 5 |
| Table 2 | 70+ chips, min bet 10 |
| Table 3 | 100+ chips, min bet 20 |

Higher tables raise the minimum and add House pressure: two counter-tricks, and Lock-In enters the pool. The climb from 50 to 150 is the session, not a lobby.

### 4. Tight one-room replayable loop

One room. Four seats. One shoe in the center. Deal, play, cheat, read tells, *Tố* or pass, then a slow *Xét*.

The loop the blueprint named:

1. Deal two cards. Respect *đủ tuổi*, naturals, and the opening score.
2. Push luck: hit, chase *Ngũ Linh*, or hide a *quắc*.
3. Cheat and bluff: spend tricks, read the Coward and the Maniac.
4. *Xét*: peel the hidden hands.

Hand 1 stays Peek-only so the first round teaches the table before the full kit arrives. After a win or a last-candle loss, the player starts another run in the same room.

## What v1 is optimizing for

- A hand that a *Xì Dách* player recognizes in one deal.
- Cheating that creates choices, including the choice to look honest.
- Stakes the player can see: candles, chips, table minimums.
- A loop short enough to replay immediately.

Production language and engine are still open. The playable reference is the [Canvas prototype](../prototype/README.md).
