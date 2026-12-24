# Wiki index

Master map of the **21 Grams** (*Xì Dách — Legal Cheating*) LLM wiki. One topic per page. Relative links only.

## Pages

| Page | Topic |
| --- | --- |
| [Vision and pillars](vision-and-pillar.md) | Pitch and the four-part blueprint: authentic *Xì Dách*, legal cheating, Short Duel Soul stakes, one-room loop. |
| [User stories](user-stories.md) | Player-facing stories for Short Duel Mode, hidden *quắc*, four Player Tricks, four House Counter-Tricks, and the centered table. |
| [Rules and tricks](rules-and-tricks.md) | Complete v1 ruleset: scoring, Short Duel antes, four Player Tricks, four House Counter-Tricks including *Ép Rút*. |
| [Algorithms and game theory](algorithms-and-game-theory.md) | Seat AI, *Tố* fold rates, post-raise House draw pressure, Plant 0 bluffing, House-only *Ép Rút*. |
| [Open questions and balance caveats](open-questions-and-balance-caveats.md) | Unresolved *Tố* fold asymmetry, Plant 0 *Ngũ Linh* gaps, remaining Force Draw caveats, Short Duel edges, Dealer soul-balance art breakpoints, and canvas lag. |
| [Art and animation](art-and-animation.md) | Locked Steam visual direction: Godot sliced-PNG `CharacterPuppet` pipeline, classy-dark masquerade parlor, asymmetrical side half-masks, Demon Dealer wings and 4-stage states. Gloved hand overlays are optional v1.5. Owned with **21 Grams Art & Animation**. |
| [Decisions log](decisions-log.md) | Dated design decisions from 23–24 Dec 2026, with trade-offs. |

## Related artifacts outside `wiki/`

| Artifact | Topic |
| --- | --- |
| [Repository README](../README.md) | Folder map and the four-agent workflow. |
| [Agent instructions](../AGENTS.md) | Shared rules for gameplay-first work, the Godot Steam lock, pushback, wiki sync, and verified vs hypothesis. |
| [Prototype archive](../prototype/README.md) | Live Canvas prototype, Excalidraw v1 blueprint checkpoint, and source-sync notes. |
| [Canvas source](../prototype/canvas/source.canvas.tsx) | Archived playable prototype source. |
| [Godot 4.8 project](../game/project.godot) | GDScript (non-.NET) project. Main scene is the Demon Dealer animation demo: keys `1`–`4` for stages, `Space` / `Enter` for *Tố! Slam*. |
| [Demon Dealer sprite kit](../game/assets/characters/demon-dealer/) | Godot v1 busts: four brooch-aligned 512×512 RGBA stages, alignment preview, puppet timing spec, and slicer script. |
| [Table art kits](../game/assets/) | Drop-in Godot kits for Coward, Maniac, parlor/table layers, and cards, plus [`preview_all_kits.png`](../game/assets/preview_all_kits.png). |

## How to keep this wiki current

When a rule, trick, payout, AI behavior, algorithm, engine, or art-direction note changes, update the matching page, this index if the page set changes, and [the decisions log](decisions-log.md). Keep unresolved trade-offs on [open questions and balance caveats](open-questions-and-balance-caveats.md). See [agent instructions](../AGENTS.md).
