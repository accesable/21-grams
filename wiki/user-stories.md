# User stories

Player-facing stories for the v1 loop. Rules detail lives in [rules and tricks](rules-and-tricks.md). Design trade-offs live in [algorithms and game theory](algorithms-and-game-theory.md). Unresolved caveats live in [open questions and balance caveats](open-questions-and-balance-caveats.md).

## Dealing and playing loop

- As a player, I want to sit down with 50 chips, 3 candles, and a 150-chip target, so the run has a clear start and end.
- As a player, I want to place a bet at the current table minimum, then watch cards deal around the four seats, so the hand starts like a real table.
- As a player, I want to hit or stand on my hand, and be forced to hit below 16 (*đủ tuổi*), so the base game stays *Xì Dách*.
- As a player, I want *Xì Bàng*, *Xì Dách*, and *Ngũ Linh* to score and pay as they do at a Vietnamese table, so the cheating layer sits on a familiar game.
- As a player, I want the other seats to finish their hands with readable tells, then enter a raise window, then watch the *Xét*, so the round has a rhythm I can learn.
- As a player, I want a broke stack to burn a candle and refill to 40, and a 150-chip stack to end the run as a win, so every hand matters.

## Hidden *quắc* bluffing

- As a player, I want a hand over 21 to stay hidden until the *Xét*, so I can still look live.
- As a player, I want two *quắc* hands to push, so a busted House hand is not an automatic loss for me and not an automatic win either.
- As a player, I want to raise (*Tố*) a hidden *quắc* and sometimes collect when the *Nhà Cái* folds, so the bluff has a cash-out. A fold ends the hand immediately, with no House reconsideration.
- As a player, I want the House to raise me too, including on a busted House hand, so I have to decide whether to call the bluff or fold for half.
- As a player, I want House Spy to sometimes see one of my cards, so a *quắc* bluff is not free once the House has a read.

## Optional 2nd *cửa*

- As a player, I want to start with one *cửa*, so the first decisions stay small.
- As a player, I want to spend a trick to open a 2nd *cửa* with a matching bet, so I can play two hands when the shoe or my first hand invites it.
- As a player, I want one Swap Bets (*Đổi Cược*) after the 2nd *cửa* is open, so I can move chips onto the stronger hand.
- As a player, I want Lock-In on Tables 2 and 3 to freeze both bets if I have not swapped yet, so the 2nd *cửa* is a timing puzzle, not a free rearrange.

## Five Player Tricks

Hand 1 is Peek-only unless the full kit is unlocked. Each round has two trick uses. See [rules and tricks](rules-and-tricks.md) for costs and timing.

- As a player, I want **Peek (*Soi Nọc*)** to show the top card of the shoe, so I can decide whether to hit, swap, or stand.
- As a player, I want **Swap (*Tráo Bài*)** to trade my last card with the top of the shoe, or with my other *cửa*, so a bad last card is not always final.
- As a player, I want **Plant 0 (*Cài Lá 0*)** to put a visible 0 on top of the shoe, so I can set up a later draw. An early plant keeps later real cards unreadable. A visible 5th-card 0 telegraphs *Ngũ Linh*, including as a fake *Ngũ Linh* bluff on a busted four-card hand.
- As a player, I want **Open 2nd Cửa + Swap Bets (*Mở Cửa Phụ* + *Đổi Cược*)** as one trick family, so splitting the hand and moving the bets belong together.
- As a player, I want **Raise or Fold (*Tố*)** in the window before the *Xét*, so I can double a hand I believe in, or fold when the House raises me.
- As a player, I want Burn Top to threaten Peek and Plant 0, so information and planted cards can be taken away.

## Four House Counter-Tricks

- As a player, I want House Counter-Tricks shown face-up beside the *Nhà Cái*, so I know what the House can still do this round.
- As a player, I want **Burn Top (*Đốt Bài*)** to burn the top card after Peek or Plant 0, so those tricks are not safe information.
- As a player, I want **House Spy (*Soi 1 Lá*)** to tag one of my cards as Seen, so the House can call or raise with a partial read.
- As a player, I want **House Swap (*Tráo Nọc*)** to let a weak or *quắc* House swap its last card with the shoe, so the House can also cheat.
- As a player, I want **Lock-In (*Khóa Cửa*)** only on Tables 2 and 3, so later tables punish a slow Swap Bets.

## Centered poker-table layout

- As a player, I want the *Nhà Cái* at the top center, the shoe in the middle, the Coward on the left, the Maniac on the right, and my *cửa* at the bottom center, so the room reads as one table.
- As a player, I want House Counter-Tricks visible next to the dealer, so the face-up House kit is part of the table, not a side menu.
- As a player, I want my cards face-up to me and other seats hidden until the *Xét*, so hidden *quắc* stays hidden.
- As a player, I want candles, chips, table name, and minimum bet always visible, so the run state is never a separate screen.
- As a player, I want the shoe to show remaining count and a coarse mix (aces, tens, lows, mids), so counting is possible without turning the game into a spreadsheet.
- As a player, I want a planted 0 to sit face-up on the shoe, so Plant 0 is public information, including when I use it as a bluff.
