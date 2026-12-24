# Vision and pillars

**21 Grams** is the official title. The subtitle is ***Xì Dách — Legal Cheating***: Vietnamese blackjack in one smoky room. The familiar game is the floor. Legal cheating is the layer on top. The stakes are Soul grams in a Short Duel against a fixed *Nhà Cái*.

See also: [user stories](user-stories.md), [rules and tricks](rules-and-tricks.md), [algorithms](algorithms-and-game-theory.md), [open questions](open-questions-and-balance-caveats.md), [art and animation](art-and-animation.md), [decisions log](decisions-log.md).

## Pitch

You owe the house more than money. The chips on the felt are soul. You sit down with **21g of Soul**. The Coward and the Maniac sit with 21g each. The *Nhà Cái* holds **63g**. Hit 0g and your Soul is claimed. Drain the Dealer to 0g while you are still alive and the duel is won.

The soul-as-chips theme is inspired by D'Arby the Gambler: the wager is personal, theatrical, and a little cruel. The hand is still *Xì Dách*: hit or stand, *đủ tuổi* at 16, naturals, *Ngũ Linh*, and a busted *quắc* that stays hidden until the *Xét*. What changes is permission. Peeking the shoe, swapping a card, planting a 0, and raising (*Tố*) are legal at this table. The *Nhà Cái* cheats back, face-up, including *Ép Rút* against a 2-card stand.

Two other seats fill the room: a Coward and a Maniac. They are algorithms with readable tells, so the table feels occupied before any online multiplayer exists. Single-player v1 keeps a fixed *Nhà Cái*. Rotating the House seat is saved for later multiplayer.

The intended look is a classy-dark masquerade soul-gambling parlor: bold ink outlines, clean cel-shading, warm candlelit Victorian / baroque room, deep emerald felt, glowing cyan Soul Chips, and black-gloved hands. Side seats and the Demon Dealer wear asymmetrical porcelain side half-masks so one eye and the full mouth stay readable. The *Nhà Cái* is the Demon Dealer, with four soul-balance sprite states and stage wings. Theme is locked; facial aesthetics can be polished later via drop-in PNG swaps. Full brief: [art and animation](art-and-animation.md).

## Four-part blueprint

The original v1 blueprint is archived as Excalidraw checkpoint `acf5bda6645942c6a4`. See [prototype notes](../prototype/README.md). The 24 Dec 2026 lock-in cuts 2nd Door, replaces Lock-In with *Ép Rút*, and replaces the candle ladder with Short Duel Mode. The four pillars below follow that lock-in.

### 1. Familiar *Xì Dách* rule

The base game must feel like the Vietnamese table people already know.

- Score toward 21. Naturals are *Xì Bàng* (A+A) and *Xì Dách* (A + ten-card).
- *Ngũ Linh*: five cards totaling 21 or less. The lower five-card total wins.
- *Đủ tuổi*: 16 is the minimum stand.
- Aces are 11 on a two-card hand, then 10 or 1 once the hand has three or more cards.
- Over 21 is *quắc*. The hand stays hidden. Two *quắc* hands push.
- One player hand vs the Dealer's one hand.

If the base game is muddy, the cheating layer has nothing to hang on. Full scoring lives in [rules and tricks](rules-and-tricks.md).

### 2. Legal cheating layer

Cheating is a budget, not a secret the UI hides from the player.

- Four Player Tricks: *Soi Nọc*, *Tráo Bài*, *Cài Lá 0*, *Tố*. Start with 2 Tricks, +1 per hand, cap 3. Soul Burn trades 1g for +1 Trick.
- Four House Counter-Tricks (*Chiêu Nhà Cái*), shown face-up: *Đốt Bài*, *Soi 1 Lá*, *Tráo Nọc*, *Ép Rút*.
- Hidden *quắc* is the bluff. *Tố* is how that bluff cashes or gets called.
- 2nd Door (*Mở Cửa Phụ* + *Đổi Cược*) and *Khóa Cửa* are cut for v1.

The design test: every trick needs a counter, a cost, or a read. A trick that is always correct is a leak. Open leaks and watch-items are listed in [open questions and balance caveats](open-questions-and-balance-caveats.md).

### 3. Visceral stakes: Short Duel Soul

The run is short and physical. Chips read as soul grams.

| Piece | v1 value |
| --- | --- |
| Player seats | You, Coward, Maniac: **21g** each |
| *Nhà Cái* | **63g** |
| Hands 1–3 ante | **2g** (raise **4g**, fold **1g**) |
| Hands 4–6 ante | **4g** (raise **8g**, fold **2g**) |
| Hand 7+ Sudden Death | **6g** (raise **12g**, fold **3g**) |
| Loss | **0g** = Soul Claimed |
| Win | Dealer at **0g** while you are alive |

Antes stay even so a 50% fold is an integer. The duel against the 63g House is the session, not a lobby.

### 4. Tight one-room replayable loop

One room. Four seats. One shoe in the center. Deal, play, cheat, read tells, *Tố* or pass, then a slow *Xét*.

The loop:

1. Deal two cards. Respect *đủ tuổi*, naturals, and the opening score.
2. Push luck: hit, chase *Ngũ Linh*, hide a *quắc*, or take a 3rd card to dodge *Ép Rút*.
3. Cheat and bluff: spend tricks, Soul Burn if needed, read the Coward and the Maniac.
4. *Xét*: peel the hidden hands.

After a win or a Soul Claimed loss, the player starts another duel in the same room.

## What v1 is optimizing for

- A hand that a *Xì Dách* player recognizes in one deal.
- Cheating that creates choices, including the choice to look honest.
- Stakes the player can see: Soul grams, escalating antes, the Dealer's 63g.
- A loop short enough to replay immediately.
- A masquerade table that reads at a glance. Visual direction and the Godot `CharacterPuppet` pipeline are locked on [art and animation](art-and-animation.md). Exact Dealer soul-balance breakpoints stay open.

**Godot** is locked as the target engine for the Steam build. The playable rules reference in this repository is still the [Canvas prototype](../prototype/README.md), kept for fast gameplay and rule iteration. That archived sketch still runs the previous candle loop and 2nd Door. The wiki records the locked-in v1 rules and the locked Steam art / engine direction. The Godot 4.8 project lives at [`game/project.godot`](../game/project.godot); its main scene is a table sandbox, and the Demon Dealer animation demo remains a separate scene.
