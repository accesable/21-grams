# Xì Dách — Legal Cheating

Vietnamese blackjack with a legal cheating layer. You sit at a four-seat table, hide a busted hand until the *Xét*, and spend a small budget of tricks to peek, swap, plant, split, or raise. The House answers with face-up counter-tricks. The run is one room: three candles, a 50-chip stack, and a 150-chip debt.

This repository is a **docs, specs, agent-workspace, and prototype-archive**. It does not lock a production language or game engine. Gameplay, algorithms, and the current playable prototype come first.

## Folder map

| Path | What it holds |
| --- | --- |
| [`wiki/`](wiki/INDEX.md) | LLM wiki: vision, user stories, v1 rules, algorithms, and the decision log. Start at [`wiki/INDEX.md`](wiki/INDEX.md). |
| [`prototype/`](prototype/README.md) | Archived playable Canvas prototype and notes for keeping [`prototype/canvas/source.canvas.tsx`](prototype/canvas/source.canvas.tsx) in sync with the live canvas. |
| [`.cursor/`](.cursor/rules/gameplay-first.mdc) | Always-on and wiki-scoped agent rules: gameplay-first work, `poteto/pstack` conventions, and wiki writing rules. |

Shared agent instructions live in [`AGENTS.md`](AGENTS.md). [`GROK.md`](GROK.md) and [`CLAUDE.md`](CLAUDE.md) point there.

## Three-agent workflow

Work is split across three named agents. Each one has a lane. The orchestrator keeps the lanes from drifting.

### 1. Game ideas (orchestrator)

Owns the design conversation. Frames the question, routes work, and refuses to treat a prototype tweak as settled design until the wiki and the prototype agree.

- Sends code, simulation, and prototype work to **Xi Dach Prototype Builder**.
- Sends wiki updates to **Xi Dach Wiki Keeper**.
- Asks for independent pushback on game-theory leaks, dominant strategies, and edge cases before a rule change is treated as v1.
- Keeps verified simulation results separate from hypotheses.

### 2. Xi Dach Prototype Builder

Owns playable artifacts, rules engines, and simulations.

- Implements or revises the prototype against [`wiki/rules-and-tricks.md`](wiki/rules-and-tricks.md).
- Runs or records simulations when a balance claim needs numbers.
- Labels every numeric claim as **verified** (method, sample, date) or **hypothesis**.
- Hands rule or algorithm changes back so the wiki can be updated in the same change.

The current playable artifact is the Canvas prototype linked from [`prototype/README.md`](prototype/README.md). The archived source is [`prototype/canvas/source.canvas.tsx`](prototype/canvas/source.canvas.tsx).

### 3. Xi Dach Wiki Keeper

Owns [`wiki/`](wiki/INDEX.md).

- Keeps one topic per Markdown file, with relative links between pages.
- Updates rules, algorithms, user stories, and [`wiki/decisions-log.md`](wiki/decisions-log.md) when a prototype or design decision changes.
- Writes dated decision entries that name the trade-off, not only the winning option.
- Does not invent simulation results. If a number is not measured, it stays a hypothesis.

## How to use this repo

1. Read [`wiki/vision-and-pillar.md`](wiki/vision-and-pillar.md) for the pitch.
2. Read [`wiki/rules-and-tricks.md`](wiki/rules-and-tricks.md) for the v1 ruleset.
3. Read [`wiki/algorithms-and-game-theory.md`](wiki/algorithms-and-game-theory.md) for AI seats, *Tố*, Plant 0, and open trade-offs.
4. Play or inspect the prototype from [`prototype/README.md`](prototype/README.md).
5. When a rule or algorithm changes, update the wiki in the same change and add a dated decision.

## What this repo is not

- A production app scaffold. No React, Unity, Godot, or Rust project is chosen yet.
- A published web app. The Canvas prototype is a design artifact, archived here for agents and humans.
- A balance certificate. Several watch-items are still open; see the algorithms page.
