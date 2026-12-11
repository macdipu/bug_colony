# Level file format

Levels live in `assets/levels/<id>.json`, parsed by `LevelDefinition.fromJson` in `packages/game_engine` and checked by `validateLevel`. Engine tests load every shipped file, validate it and replay its `solution` to prove it is winnable without ads or upgrades.

| Key | Type | Required | Meaning |
|---|---|---|---|
| `id` | string | yes | Unique id, e.g. `"1-3"` (chapter-level) |
| `name` | string | yes | Display name |
| `chapter` | int | yes | 1 to 3 |
| `environment` | string | no | `backyard` (default), `mushroom_forest`, `rocky_underground` |
| `map` | string[] | yes | Rows of cell symbols, all the same length. `.` surface, `#` soil, `R` rock, `t` tunnel, `o` room |
| `storage` | [x, y][] | yes | Room cells that accept deliveries; also the colony core for connectivity. Workers start here |
| `workers` | int | yes | Starting worker count |
| `inventory` | {resource: int} | no | Starting stock. Never `amber` (reward-only) |
| `nodes` | object[] | no | Resource piles: `type` (`food`, `wood`, `leaves`, `amber`), `pos` [x, y] on a walkable cell, `amount`, optional `maxGatherers` (default 3) |
| `structures` | string[] | no | Rooms the player may build: `storage`, `nursery`, `barracks`, `queenChamber` |
| `objectives` | object[] | yes | Primary goals; all must be done to win |
| `optional` | object[] | no | Extra goals for the second star |
| `timeLimitSeconds` | int | no | Lose when the clock reaches it |
| `parSeconds` | int | no | Win within it for the third star |
| `queen` | [x, y] | no | Queen's room cell. Enables eggs (cost food, need a built nursery connected to the core), larvae (need nursery-worker feeding) and new workers |
| `starveSeconds` | int | no | Lose when food stays at 0 this long. Needs `queen` |
| `predators` | object[] | no | Spider attacks: `spawn` [x, y] on a walkable cell, `atSeconds`, optional `health` (40). It walks to the queen (or raids storage without one), bites ants within one cell, retreats at 30% health. Reaching the queen loses the level |
| `caveIns` | object[] | no | Hazard: `atSeconds` and `cells` ([x, y][]) of tunnels that fill with soil. Ants inside step out; loaded ants cut off from storage dig their way back |
| `flood` | object | no | Rain hazard: `atSeconds`, `durationSeconds`, optional `spreadSeconds` (3) and `sealCost` ({"wood": 2}). Every step water enters each open entrance (tunnel or room cell next to the surface) and moves one cell sideways or down; never up. Flooded cells cannot be walked; ants step out to a dry neighbour (trapped ants keep their cell dry); brood in a flooded cell is lost; the queen's cell stays dry. After the rain the water drains one step at a time, newest first. Players seal tunnel cells (paid at order, built by Construct workers); sealed cells stay walkable and stop water |
| `pulse` | object | no | Colony Pulse tuning: `foodCost` (3), `cooldownSeconds` (60), `boostSeconds` (15), `boostPercent` (50) |
| `rewardAmber` | int | no | Amber granted on first win |
| `hints` | string[] | no | Tutorial lines shown in order |
| `story` | string | no | One or two lines of story shown on the briefing in the queen's voice (every shipped level has one; tests check it). Flavour only |
| `seed` | int | no | Simulation seed (default 1) |
| `solution` | object[] | no | Known-good commands for the winnability test: digs are `{"at": [x, y]}`, rooms `{"place": "nursery", "at": [x, y]}`, seals `{"seal": [x, y]}`. Optional `atSeconds` gives a command later, e.g. re-digging after a cave-in. Try a level with `bash scripts/dart.sh run packages/game_engine/tool/play_level.dart assets/levels/2-1.json` |

Objective kinds:
- `{"kind": "collect", "resource": "food", "amount": 30}`: deliver that much over the level (spending does not undo it).
- `{"kind": "build", "structure": "nursery", "count": 1}`: finish rooms. The structure must be listed in `structures`.
- `{"kind": "survive", "seconds": 120}`: keep going that long.
- `{"kind": "population", "count": 9}`: grow to that many workers. Needs `queen` and `nursery` in `structures`.
- `{"kind": "repel", "count": 1}`: kill or drive off that many predator attacks.

Stars: 1 for the primary objectives, +1 when all optional objectives are done, +1 within `parSeconds`. A level without optional objectives or par gives those stars for free.

