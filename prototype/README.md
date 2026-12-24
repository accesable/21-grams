# Prototype archive

Playable and visual artifacts for **Xì Dách — Legal Cheating**. This folder stores the current prototype. It is not a production app and not a published web build.

Rules the prototype is meant to follow: [wiki/rules-and-tricks.md](../wiki/rules-and-tricks.md). AI notes: [wiki/algorithms-and-game-theory.md](../wiki/algorithms-and-game-theory.md). Unresolved caveats: [wiki/open-questions-and-balance-caveats.md](../wiki/open-questions-and-balance-caveats.md).

## Live interactive Canvas prototype

Playable table: [Xì Dách — Legal Cheating (playable prototype)](https://cursor.com/canvas/store-be73275e-97d5-439f-875d-4b6419883389/5afe71a9-1ad6-411e-9eae-f56515365e09)

The archived canvas is a playable sketch of the **previous** loop: four seats, hidden *quắc*, five Player Tricks including 2nd Door, four House Counter-Tricks including Lock-In, candles, and the 50 → 150 climb.

Locked-in v1 rules on 24 Dec 2026 live in the wiki: 2nd Door and *Khóa Cửa* cut, House-only *Ép Rút*, Short Duel Mode, and Dealer AI fear of a visible 5th-card 0. The wiki and this sketch currently disagree. Do not treat the canvas as the current v1 ruleset until the source is updated and this archive is refreshed.

## Excalidraw v1 blueprint

Checkpoint id: `acf5bda6645942c6a4`

The blueprint names the four-seat table, the original five legal cheating tricks, the core hand loop (hand 1 = Peek only), and the original run structure (3 candles, 3 escalating tables, debt target). Later lock-in on 24 Dec 2026 is written in [vision and pillars](../wiki/vision-and-pillar.md) and [rules and tricks](../wiki/rules-and-tricks.md). The blueprint itself was not redrawn in this change.

## Archived source

[`canvas/source.canvas.tsx`](canvas/source.canvas.tsx) is the archived Canvas module for the live prototype.

Keep it in sync:

1. When the live canvas changes, replace `canvas/source.canvas.tsx` with the new module source.
2. The file should start at the first `import` line. Do not keep a `Canvas "…" (url):` header.
3. If the change alters rules, tricks, payouts, AI, or algorithms, update the wiki in the same change and add a [decisions log](../wiki/decisions-log.md) entry.
4. Do not treat this TypeScript canvas module as the Steam client. Godot is locked as the Steam target engine. This Canvas module remains the fast gameplay and rule-iteration sketch.

## What the prototype currently implements

Verified by reading the archived source (24 Dec 2026), not by a Monte Carlo study:

- Authentic scoring, hidden *quắc*, both-*quắc* push, and the candle / table ladder.
- Five Player Tricks, including Open 2nd Cửa and Swap Bets. Two trick uses per round; hand 1 Peek-only unless **Unlock all 5 tricks from hand 1** is on.
- House Counter-Tricks Burn Top, House Spy, House Swap, and Lock-In. *Ép Rút* is not in the canvas.
- Raise (*Tố*) as a post-play window. A fold ends the hand immediately. A House fold pays the player half the original bet. A player fold to a House raise loses half the original bet.
- Post-raise House draw pressure in `runDealerStep` after the player raises and the House calls. `dealerAnswersRaise` uses a strength-based call curve and a −10% adjustment for any 4–5 card hand. It does **not** specifically fear a visible 5th-card 0.
- Plant 0 as a visible 0 on top of the shoe. A planted 0 scores 0. Burn Top always answers Plant 0 when that House trick is live.
- Algorithmic Coward and Maniac seats with probabilistic tells.

Wiki v1 now specifies Short Duel Mode, four Player Tricks, House-only *Ép Rút*, and 5th-card 0 fear in `dealerAnswersRaise`. Those items are **not** verified in this archived source.

No recorded simulation totals live in this repository yet. Balance watch-items stay hypotheses until a named sim is run.
