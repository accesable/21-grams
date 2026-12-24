# 21 Grams

*Xì Dách — Legal Cheating*

Vietnamese blackjack with a legal cheating layer. The chips are soul. You sit at a four-seat table, hide a busted hand until the *Xét*, and spend a small budget of tricks to peek, swap, plant, or raise. The House answers with face-up counter-tricks, including *Ép Rút*. The run is Short Duel Mode: 21g of Soul against a fixed *Nhà Cái* holding 63g.

The soul-as-chips fantasy is inspired by D'Arby the Gambler: the wager is the self, not a plastic stack. The locked look is a classy-dark masquerade soul-gambling parlor: ink outlines, cel-shading, candlelit Victorian / baroque room, emerald felt, cyan Soul Chips, asymmetrical porcelain side half-masks, and a four-state Demon Dealer. Theme is locked; facial aesthetics can be polished later via drop-in PNG swaps. See [`wiki/art-and-animation.md`](wiki/art-and-animation.md).

This repository is a **docs, specs, agent-workspace, prototype-archive, and Godot 4.8 demo**. **Godot** is locked as the target engine for the Steam build. The Canvas prototype remains for fast gameplay and rule iteration. The Godot 4.8 GDScript project lives under [`game/`](game/project.godot); its current scene is a Demon Dealer animation demo, not the full table. Gameplay, algorithms, and the current playable prototype come first.

## Folder map

| Path | What it holds |
| --- | --- |
| [`wiki/`](wiki/INDEX.md) | LLM wiki: vision, user stories, v1 rules, algorithms, open questions, art direction, and the decision log. Start at [`wiki/INDEX.md`](wiki/INDEX.md). |
| [`prototype/`](prototype/README.md) | Archived playable Canvas prototype and notes for keeping [`prototype/canvas/source.canvas.tsx`](prototype/canvas/source.canvas.tsx) in sync with the live canvas. |
| [`game/`](game/project.godot) | Godot 4.8 GDScript (non-.NET) project. Main scene: Demon Dealer animation demo. Open `game/project.godot` in Godot 4.8. |
| [`game/assets/characters/demon-dealer/`](game/assets/characters/demon-dealer/) | Godot Demon Dealer sprite kit: four brooch-aligned 512×512 RGBA stage busts, checkerboard alignment preview, `puppet-spec.json`, and `slice_sprites.py`. |
| [`game/assets/`](game/assets/) | Drop-in Godot table art kits: Coward and Maniac side-seat busts, parlor/table layers, card kit, and [`preview_all_kits.png`](game/assets/preview_all_kits.png). |
| [`.cursor/`](.cursor/rules/gameplay-first.mdc) | Always-on and wiki-scoped agent rules: gameplay-first work, `poteto/pstack` conventions, and wiki writing rules. |

Shared agent instructions live in [`AGENTS.md`](AGENTS.md). [`GROK.md`](GROK.md) and [`CLAUDE.md`](CLAUDE.md) point there.

## Four-agent workflow

Work is split across four named agents. Each one has a lane. The orchestrator keeps the lanes from drifting.

### 1. Game ideas (orchestrator)

Owns the design conversation. Frames the question, routes work, and refuses to treat a prototype tweak as settled design until the wiki and the prototype agree.

- Sends code, simulation, and prototype work to **21 Grams Coding & Tech**.
- Sends wiki updates to **21 Grams Wiki Keeper**.
- Sends visual and juice work to **21 Grams Art & Animation**.
- Asks for independent pushback on game-theory leaks, dominant strategies, and edge cases before a rule change is treated as v1.
- Keeps verified simulation results separate from hypotheses.
- Keeps unresolved trade-offs visible on [`wiki/open-questions-and-balance-caveats.md`](wiki/open-questions-and-balance-caveats.md).

### 2. 21 Grams Coding & Tech

Owns playable artifacts, rules engines, and simulations. Dual-mode: local Mac clone on desktop, CloudAgent on phone.

- Implements or revises the prototype against [`wiki/rules-and-tricks.md`](wiki/rules-and-tricks.md).
- Runs or records simulations when a balance claim needs numbers.
- Labels every numeric claim as **verified** (method, sample, date) or **hypothesis**.
- Hands rule or algorithm changes back so the wiki can be updated in the same change.

The current playable artifact is the Canvas prototype linked from [`prototype/README.md`](prototype/README.md). The archived source is [`prototype/canvas/source.canvas.tsx`](prototype/canvas/source.canvas.tsx).

### 3. 21 Grams Wiki Keeper

Owns [`wiki/`](wiki/INDEX.md).

- Keeps one topic per Markdown file, with relative links between pages.
- Updates rules, algorithms, user stories, open questions, art notes, and [`wiki/decisions-log.md`](wiki/decisions-log.md) when a prototype or design decision changes.
- Writes dated decision entries that name the trade-off, not only the winning option.
- Does not invent simulation results. If a number is not measured, it stays a hypothesis.

### 4. 21 Grams Art & Animation

Owns the locked visual brief on [`wiki/art-and-animation.md`](wiki/art-and-animation.md).

- Keeps the locked masquerade brief, Godot `CharacterPuppet` pipeline, asymmetrical masks, Demon Dealer wings, and 4-stage Dealer readable on [`wiki/art-and-animation.md`](wiki/art-and-animation.md).
- Ties juice to rules beats: deal, Peek, Plant 0, *Tố*, *Ép Rút*, *Xét*, Soul Claimed, Soul Burn.
- Does not rewrite scoring, tricks, or payouts to fit a picture.
- Hands rule-facing juice questions back to **Game ideas** before a watch-item is treated as settled.

## How to use this repo

1. Read [`wiki/vision-and-pillar.md`](wiki/vision-and-pillar.md) for the pitch.
2. Read [`wiki/rules-and-tricks.md`](wiki/rules-and-tricks.md) for the v1 ruleset.
3. Read [`wiki/algorithms-and-game-theory.md`](wiki/algorithms-and-game-theory.md) for AI seats, *Tố*, Plant 0, and House-only *Ép Rút*.
4. Read [`wiki/open-questions-and-balance-caveats.md`](wiki/open-questions-and-balance-caveats.md) for unresolved fold, Plant 0, remaining Force Draw caveats, Short Duel edges, and Dealer soul-balance sprite breakpoints.
5. Read [`wiki/art-and-animation.md`](wiki/art-and-animation.md) for the locked Steam visual direction, Godot puppet pipeline, and juice beats.
6. Play or inspect the prototype from [`prototype/README.md`](prototype/README.md).
7. Open [`game/project.godot`](game/project.godot) in Godot 4.8 to run the Demon Dealer animation demo. Keys `1`–`4` switch Dealer stages; `Space` / `Enter` play *Tố! Slam*.
8. When a rule, algorithm, engine, or art-direction note changes, update the wiki in the same change and add a dated decision.

## What this repo is not

- A finished Steam client. Godot is locked as the Steam target engine. [`game/`](game/project.godot) is a Godot 4.8 Demon Dealer animation demo, not the playable table.
- A published web app. The Canvas prototype is a design artifact, archived here for agents and humans, and remains the fast rule-iteration sketch.
- A finished art-asset pack. The Demon Dealer v1 bust kit is in [`game/assets/characters/demon-dealer/`](game/assets/characters/demon-dealer/). Coward, Maniac, parlor/table, and card drop-in kits are in [`game/assets/`](game/assets/). Wing slices and optional v1.5 hand overlays are not in this repository yet. `TableScene.tscn` is not on `main` yet.
- A balance certificate. Several watch-items are still open, including Dealer soul-balance sprite breakpoints; see [open questions and balance caveats](wiki/open-questions-and-balance-caveats.md).
