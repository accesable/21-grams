# Agent instructions

Shared instructions for Grok CLI, Cursor, Claude, and any other agent working in this repository. [`GROK.md`](GROK.md) and [`CLAUDE.md`](CLAUDE.md) point here.

## Purpose

This repo is the design workspace for **Xì Dách — Legal Cheating**. Prefer gameplay, rules, algorithms, and the archived prototype over expanding a production app. **Godot** is locked as the target engine for the Steam build. The Godot 4.8 GDScript project lives under [`game/`](game/project.godot). Do not expand that project into the full Steam client, or scaffold any other engine app, unless a later task explicitly asks for it. The web Canvas prototype remains for fast gameplay and rule iteration.

Do not publish a web app from this repository. The Canvas prototype is a design artifact. Archive and sync it under [`prototype/`](prototype/README.md).

## Read first

1. [`README.md`](README.md) — folder map and the four-agent workflow.
2. [`wiki/INDEX.md`](wiki/INDEX.md) — map of every wiki page.
3. [`wiki/rules-and-tricks.md`](wiki/rules-and-tricks.md) — v1 ruleset.
4. [`wiki/algorithms-and-game-theory.md`](wiki/algorithms-and-game-theory.md) — AI, *Tố*, Plant 0, and House-only *Ép Rút*.
5. [`wiki/open-questions-and-balance-caveats.md`](wiki/open-questions-and-balance-caveats.md) — unresolved fold, Plant 0, remaining Force Draw caveats, Short Duel edges, and Dealer soul-balance sprite breakpoints.
6. [`prototype/README.md`](prototype/README.md) — live canvas, blueprint checkpoint, and source-sync notes.
7. [`game/project.godot`](game/project.godot) — Godot 4.8 table sandbox. The Demon Dealer animation demo remains in [`game/scenes/DemonDealerDemo.tscn`](game/scenes/DemonDealerDemo.tscn).

## Four-agent lanes

| Agent | Lane |
| --- | --- |
| **Game ideas** | Orchestrator. Frames the question, routes work, and demands pushback before a rule is treated as settled. |
| **21 Grams Coding & Tech** | Code, simulations, and prototype changes. Dual-mode: local Mac clone on desktop, CloudAgent on phone. |
| **21 Grams Wiki Keeper** | [`wiki/`](wiki/INDEX.md) LLM docs. |
| **21 Grams Art & Animation** | [`wiki/art-and-animation.md`](wiki/art-and-animation.md). Visual and juice brief. Does not rewrite rules. |

If you are acting alone, still follow the lanes: change the prototype only against the rules, then update the wiki in the same change.

## Gameplay over tech stack

- Argue from hands, information, stakes, and incentives.
- Godot is locked for the Steam build. Do not pick a different engine to make a design point.
- Prototype code may exist (the Canvas archive is TypeScript) because a playable sketch is useful. That sketch is the rule-iteration tool, not the Steam client.
- When a rule and the prototype disagree, say so. Do not silently rewrite the wiki to match a bug, or the prototype to match a wish.

## Consultant-style pushback

Never blindly agree. Give independent, logical pushback.

Flag, with a concrete hand or incentive:

- **Game-theory leaks** — a line that pays even when the opponent plays well.
- **Dominant strategies** — one action that is best in almost every spot, so the rest of the kit goes unused.
- **Edge cases** — both *quắc*, 5th-card 0, *Ép Rút* on a 2-card stand, Soul below the ante, Soul Burn at 1g, Ace values, *Ngũ Linh* vs 21.
- **Information leaks** — tells, shoe counters, or House Spy reads that make hidden *quắc* cheap.
- **Trick economy** — a trick that is always correct, or a counter-trick that deletes a player trick with no remaining choice.

If a proposal is sound, say why, including the cost it still carries. Agreement without a reason is not useful.

## Wiki sync

Whenever rules, tricks, payouts, AI behavior, algorithms, engine, or art direction change:

1. Update the matching wiki page.
2. Update [`wiki/INDEX.md`](wiki/INDEX.md) if a page is added, removed, or renamed.
3. Add a dated entry to [`wiki/decisions-log.md`](wiki/decisions-log.md) with the trade-off.
4. Keep unresolved trade-offs on [`wiki/open-questions-and-balance-caveats.md`](wiki/open-questions-and-balance-caveats.md).
5. If the Canvas prototype changed, refresh [`prototype/canvas/source.canvas.tsx`](prototype/canvas/source.canvas.tsx) and the notes in [`prototype/README.md`](prototype/README.md).

Wiki conventions: one topic per file, relative Markdown links, concise prose, dated decisions with trade-offs. See [`.cursor/rules/wiki-conventions.mdc`](.cursor/rules/wiki-conventions.mdc).

## Verified results vs hypotheses

Keep these labels apart.

- **Verified** — observed in the current prototype, or measured by a named simulation (method, sample size, date, and what was held constant).
- **Hypothesis** — a design belief, a back-of-envelope EV, or a watch-item that has not been measured.

Do not write a hypothesis as a finding. Do not invent win rates, fold rates, or EV numbers. If a simulation has not been run, say that.

Current status: wiki v1 records the 24 Dec 2026 lock-in (2nd Door cut, House-only *Ép Rút*, Short Duel Mode, 5th-card 0 Dealer fear, Godot Steam target, classy-dark masquerade art). The archived Canvas prototype still implements the previous loop. [`game/`](game/project.godot) holds a Godot 4.8 table sandbox and the Demon Dealer animation demo. This repository does **not** yet contain a recorded Monte Carlo balance study or a Godot rules engine.

## pstack

Use `poteto/pstack` as described in [`.cursor/rules/poteto-pstack.mdc`](.cursor/rules/poteto-pstack.mdc). Run `/setup-pstack` locally to configure `~/.cursor/rules/pstack-models.mdc`. Do not hardcode unverified model slugs in this repo.

## Out of scope unless asked

- Expanding the Godot project under [`game/`](game/project.godot) into the full Steam client, or scaffolding any other production engine app, unless asked.
- Publishing a hosted web app.
- Adding LLM bots as seat AI. Seat personalities stay deterministic or probabilistic algorithms so a later multiplayer drop-in can replace a seat without changing the rules.
