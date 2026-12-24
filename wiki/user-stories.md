# User stories

Player-facing stories for the v1 loop. Rules detail lives in [rules and tricks](rules-and-tricks.md). Design trade-offs live in [algorithms and game theory](algorithms-and-game-theory.md). Unresolved caveats live in [open questions and balance caveats](open-questions-and-balance-caveats.md).

## Short Duel Mode

- As a player, I want to sit down with 21g of Soul against a fixed *Nhà Cái* holding 63g, so the run is a soul duel with a clear start.
- As a player, I want the Coward and the Maniac to start with 21g as well, so the room is three player seats against one House stack.
- As a player, I want 0g to mean Soul Claimed, so going broke ends my run.
- As a player, I want draining the Dealer to 0g while I am still alive to win the run, so the House stack is the target.
- As a player, I want antes to escalate 2g, then 4g, then 6g Sudden Death, with raise and fold staying even-gram halves, so later hands cost more without fractional folds.
- As a player, I want to start with 2 Tricks, gain +1 Trick per hand up to 3, and Soul Burn 1g for +1 Trick while Soul is above 1g, so cheating stays scarce and Soul is a second budget.

## Dealing and playing loop

- As a player, I want to place the current ante, then watch cards deal around the four seats, so the hand starts like a real table.
- As a player, I want to hit or stand on my one hand, and be forced to hit below 16 (*đủ tuổi*), so the base game stays *Xì Dách*.
- As a player, I want *Xì Bàng*, *Xì Dách*, and *Ngũ Linh* to score and pay as they do at a Vietnamese table, so the cheating layer sits on a familiar game.
- As a player, I want the other seats to finish their hands with readable tells, then enter a raise window, then watch the *Xét*, so the round has a rhythm I can learn.
- As a player, I want one *cửa* against the Dealer's one hand, so the duel stays a single hidden-information fight.

## Hidden *quắc* bluffing

- As a player, I want a hand over 21 to stay hidden until the *Xét*, so I can still look live.
- As a player, I want two *quắc* hands to push, so a busted House hand is not an automatic loss for me and not an automatic win either.
- As a player, I want to raise (*Tố*) a hidden *quắc* and sometimes collect when the *Nhà Cái* folds, so the bluff has a cash-out. A fold ends the hand immediately, with no House reconsideration.
- As a player, I want the House to raise me too, including on a busted House hand, so I have to decide whether to call the bluff or fold for half.
- As a player, I want House Spy to sometimes see one of my cards, so a *quắc* bluff is not free once the House has a read.
- As a player, I want the Dealer AI to fear a visible 5th-card 0, so a fake *Ngũ Linh* bluff can steal a fold without a flip.

## Four Player Tricks

See [rules and tricks](rules-and-tricks.md) for costs and timing.

- As a player, I want **Peek (*Soi Nọc*)** to show the top card of the shoe, so I can decide whether to hit, swap, or stand, and so I can pre-counter *Ép Rút*.
- As a player, I want **Swap (*Tráo Bài*)** to trade my last card with the top of the shoe, so a bad last card is not always final.
- As a player, I want **Plant 0 (*Cài Lá 0*)** to put a visible 0 on top of the shoe, so I can set up a later draw. An early plant keeps later real cards unreadable. A visible 5th-card 0 telegraphs *Ngũ Linh*, including as a fake *Ngũ Linh* bluff on a busted four-card hand.
- As a player, I want **Raise or Fold (*Tố*)** in the window before the *Xét*, so I can double a hand I believe in, or fold when the House raises me.
- As a player, I want Burn Top to threaten Peek and Plant 0, so information and planted cards can be taken away.

## Four House Counter-Tricks

- As a player, I want House Counter-Tricks shown face-up beside the *Nhà Cái*, so I know what the House can still do this round.
- As a player, I want **Burn Top (*Đốt Bài*)** to burn the top card after Peek or Plant 0, so those tricks are not safe information.
- As a player, I want **House Spy (*Soi 1 Lá*)** to tag one of my cards as Seen, so the House can call or raise with a partial read.
- As a player, I want **House Swap (*Tráo Nọc*)** to let a weak or *quắc* House swap its last card with the shoe, so the House can also cheat.
- As a player, I want **Force Draw (*Ép Rút*)** to punish a 2-card stand when it is active, unless I hold a natural, so *dằn dơ* is not a free stall. I want to pre-counter on my turn with Peek, Plant 0, or a voluntary 3rd card, with no extra reaction prompt.

## Centered poker-table layout

- As a player, I want the *Nhà Cái* at the top center, the shoe in the middle, the Coward on the left, the Maniac on the right, and my *cửa* at the bottom center, so the room reads as one table.
- As a player, I want House Counter-Tricks visible next to the dealer, so the face-up House kit is part of the table, not a side menu.
- As a player, I want my cards face-up to me and other seats hidden until the *Xét*, so hidden *quắc* stays hidden.
- As a player, I want Soul grams, hand number, and current ante always visible, so the run state is never a separate screen.
- As a player, I want the shoe to show remaining count and a coarse mix (aces, tens, lows, mids), so counting is possible without turning the game into a spreadsheet.
- As a player, I want a planted 0 to sit face-up on the shoe, so Plant 0 is public information, including when I use it as a bluff.

## Cut from v1

- 2nd Door (*Mở Cửa Phụ* + *Đổi Cược*) is cut, so the duel stays one hand vs one House hand. It may return later as a boss or high-stakes table modifier.
- *Khóa Cửa* (Lock-In) is cut with 2nd Door.
