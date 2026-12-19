# Bug Colony: Game Design

Source: Business Requirements Document v1.0 (Draft). This file is the working design; the BRD stays the business reference.
Where the BRD conflicts with `CLAUDE.md` guardrails, the guardrails win (see §12).
Product direction: refined concept v2 (owner, 2026-12-05), "Builder + Survival". Its pillars, systems and the gap list against the build are in §15; where §15 and older sections differ, §15 wins.

## 1. Summary
Casual colony-management strategy game. The player builds and manages an underground insect colony: digs tunnels, places rooms, gathers resources and sets task priorities. Workers act on their own; the player organizes, not micromanages.

| Item | Value |
|---|---|
| Platform | Android first (iOS folder kept) |
| Tech | Flutter + Flame, pure-Dart `game_engine` |
| Genre | Casual strategy / colony management / simulation |
| View | 3D isometric-style camera (`flame_3d`, ADR-0002), landscape |
| Mode | Single-player, offline-first, level-based |
| Session | 3 to 7 minutes per level |
| MVP schedule | 16 weeks (8 to 10 week reduced option, §11) |

## 2. Goals and audience
Goals:
- A distinctive insect-colony management experience.
- Easy to learn, satisfying to optimize, fits short sessions.
- Clear progression through handcrafted levels.
- Fully offline: no account, no network needed to launch or finish the campaign.
- A base that can grow: more environments, insects, structures, level packs.

Audience: casual strategy and simulation players who like building, resource management and progression, play in short sessions and want an offline single-player game.

## 3. Scope
**In MVP**
- Android, landscape.
- Isometric garden environment (chapters may reuse it with visual variations if new environments threaten the schedule).
- Grid-based room and tunnel construction; tunnel connectivity and route validation.
- Automated worker task selection and assignment.
- Resource collection, transport and storage.
- Four resources: Food, Wood, Leaves, and Amber (limited reward resource).
- Colony Pulse ability.
- 15 handcrafted levels in 3 chapters.
- One basic predator encounter.
- Level unlocks and basic upgrades.
- Local save, offline play.
- Tutorial, settings, basic sound and visual effects.
- Optional rewarded ads (may be deferred).

**Out of MVP**
- Multiplayer or PvP; large-scale colony warfare.
- Many insect species with complex simulation.
- Hundreds of individually animated insects.
- Procedural infinite worlds; full terrain deformation.
- Cloud sync, accounts, online leaderboards, social features.
- Player trading or a global economy.
- Advanced seasonal ecosystem simulation.

## 4. Core loop
1. Explore the level area.
2. Find nearby resources and read mission requirements.
3. Set or adjust colony task priorities.
4. Workers gather and transport resources.
5. Build or upgrade rooms and tunnels.
6. Respond to hazards and predator encounters.
7. Complete mission objectives.
8. Earn stars and rewards.
9. Unlock the next level or buy an upgrade.

## 5. Insects and roles
| Insect | Responsibility | MVP behaviour |
|---|---|---|
| Queen | Population growth | Produces new colony members when nursery and resource conditions are met |
| Worker | Gathering, transport, construction | Picks tasks by priority and availability |
| Soldier | Protection | Supports defense, responds to basic predator threats |

Insect count per level stays small (tens, not hundreds) for readability and low-end performance.

## 6. Signature mechanic: Colony Pulse
Temporary colony-wide ability that gives strategic information and a short efficiency boost. While active it:
- highlights connected tunnels and accessible routes;
- marks disconnected rooms;
- highlights critical or blocked tasks;
- temporarily raises worker efficiency;
- shows remaining duration and cooldown.

It has a real cost (energy and/or cooldown) and is never purely cosmetic. Exact cost, duration and boost are balancing data, not code.

## 7. Worker automation
### 7.1 Task lifecycle
1. Find available tasks.
2. Evaluate priority and eligibility.
3. Find an accessible route (A* over the tunnel grid).
4. Travel to the task location.
5. Perform the task.
6. Transport resources when needed.
7. Return to a suitable storage room.
8. Pick the next task.

### 7.2 Task categories
Resource gathering, resource transport, construction, nursery assistance, defense support, exploration.

### 7.3 Priorities
The player sets a share of the workforce per category, not orders for single ants. Example start: Food 50%, Construction 25%, Defense 15%, Nursery 10%.

### 7.4 Simulation rules
- Deterministic: fixed tick, seeded randomness, same input gives same result. Testable without rendering.
- Lives entirely in `packages/game_engine`; Flame only renders state and sends player intents.

## 8. Hazards
Only hazards a level design needs are built. MVP (concept v2): predator attack and flooding, introduced gradually. Built: predator (spider), tunnel collapse (cave-in), food shortage (starvation), flooding (rain through the entrances; seal tunnels to stop it; first used in 2-3). Loss of a food source is not in the MVP (owner, 2026-12-19).
Future: more predators and events.

## 9. Levels and progression
15 handcrafted, data-driven levels (JSON).

| Chapter | Levels | Theme | Focus |
|---|---|---|---|
| 1 | 1 to 5 | Backyard Beginnings | Movement, gathering, tunnels, first construction |
| 2 | 6 to 10 | Mushroom Forest | New resources, predator threats, priority decisions |
| 3 | 11 to 15 | Rocky Underground | Complex objectives, connectivity, colony strategy |

### Level plan (M9.9 review, 2026-12-12)

What each level teaches. "New" is the one mechanic a player meets there for the first time.

| Level | New | Notes |
|---|---|---|
| 1-1 First Crumbs | Gathering, Food slider | Ants fetch food on their own |
| 1-2 A Room for the Brood | Building a nursery | Build tool, Build slider |
| 1-3 Twigs Before Dusk | Several resources, a first small spider | Collect leaves and wood; a weak spider at 120 s, raiding food only |
| 1-4 Long Live the Queen | Population | Queen lays eggs, food feeds them |
| 1-5 Eight Legs at the Door | Spider, soldiers | Barracks, Defend slider |
| 2-1 Under the Caps | Storage rooms | Central storage shortens trips |
| 2-2 Rumble Below | Cave-ins | Dig and rebuild routes |
| 2-3 Growing Pains | Flooding | Seal tunnels (M9.1) |
| 2-4 Two Hungry Visitors | Entrance risk | Two spiders; a tunnel by the wood is also a door (M9.4) |
| 2-5 Mushroom Fortress | Combined | Population, defense and building |
| 3-1 Stone Maze | Long routes | Plan: make the maze one-wide so crowding bites (M9.5) |
| 3-2 Deep Stores | Deep storage | Build storage near far food |
| 3-3 The Long Night | Survive waves | Plan: several surface entrances to guard (M9.4) |
| 3-4 Falling Stones | Cave-ins plus nursery | Protect the brood |
| 3-5 Colony Supreme | Combined | Everything together |

Gaps found: congestion (M9.5) and guard posts have no level that needs them in chapter 3, and 3-4 repeats 2-2. Follow-ups are on the board (M9.9b). Chapters 1 and 2 each add at least one mechanic; chapter 3 adds crowding and multi-entrance defence once those levels change.

Example objectives: collect N food; build a storage room; reach a population; survive a predator; finish within a time or efficiency target.

Each level file defines: unique id and display name; environment id; grid and terrain; starting colony; starting resources; available structures and insects; primary objectives; optional objectives; failure conditions; time or efficiency target (if any); completion rewards; tutorial or hint config.

Stars come from objectives. Completed levels can be replayed to improve the rating. Completing a level unlocks the next.

## 10. Screens and HUD
Screens: Splash, Main Menu, World Map / Level Select, Level Briefing, Gameplay, Pause, Level Result, Colony Collection, Upgrade Shop, Settings.

HUD: resource counts, objectives, task priority control, Colony Pulse button with cooldown, pause. Keep key info visible without clutter.

UX rules:
- Touch targets sized for phones; readable text, clear hierarchy.
- Available, unavailable and invalid actions look clearly different, and not by colour alone.
- Immediate feedback on construction and resource actions; clear feedback for success, failure, blocked paths and unavailable actions.

## 11. Schedule (BRD, 16 weeks)
| Weeks | Phase | Content |
|---|---|---|
| 1 to 2 | Technical prototype | `flame_3d` scene, camera, ant model, basic animation, real-device Android performance (ADR-0002) |
| 3 to 4 | Simulation foundation | Worker state machine, task assignment, gathering, A* pathfinding |
| 5 to 6 | Construction | Grid placement, rooms, tunnels, connectivity, validation |
| 7 to 8 | Core gameplay | Missions, level loading, predator encounter, win/fail, star scoring, Colony Pulse |
| 9 to 10 | Progression | World map, unlocks, upgrades, local save, tutorial |
| 11 to 12 | Content | 15 levels, environment assets, animations, UI, audio |
| 13 to 14 | Optimization and QA | Device testing, balancing, performance, bug fixing |
| 15 to 16 | Release prep | Closed testing, final fixes, store assets, privacy and ads review |

Reduced 8 to 10 week option: cut scope (fewer levels, one environment, fixed camera, one predator) rather than quality.

## 12. Requirements
| ID | Requirement | Priority |
|---|---|---|
| FR-001 | Start a level from the level select screen | Must |
| FR-002 | Load the correct level configuration | Must |
| FR-003 | View primary and optional objectives | Must |
| FR-004 | Workers select and execute eligible tasks automatically | Must |
| FR-005 | Workers gather and transport resources | Must |
| FR-006 | Place structures on valid grid cells | Must |
| FR-007 | Validate construction cost and placement rules | Must |
| FR-008 | Maintain tunnel and room connectivity | Must |
| FR-009 to FR-013 | Missing from the BRD copy received; to confirm with the owner (likely: priorities, queen growth, soldiers/predator, Colony Pulse, win/fail) | ? |
| FR-014 | Award stars from objectives | Must |
| FR-015 | Replay completed levels | Must |
| FR-016 | Completing a level unlocks the next | Must |
| FR-017 | Save and restore local progression | Must |
| FR-018 | Playable without internet | Must |
| FR-019 | Pause and resume | Must |
| FR-020 | Adjust audio and gameplay settings | Should |
| FR-021 | Basic upgrade system | Should |
| FR-022 | Show optional rewarded-ad opportunities | Could |

Non-functional:
- **Performance:** stable frame rate on low and mid-range Android; short loads; common screen sizes and aspect ratios.
- **Reliability:** a failed or quit level never corrupts saved progression.
- **Offline:** campaign, progression and saves work offline; ads may need network but never block play.
- **Maintainability:** simulation separate from rendering and UI; levels and balancing data-driven; engine unit-tested (90%+ target).

## 13. Monetization
- Whole campaign completable without purchases or ads; ads only make it easier.
- Rewarded ads opt-in, reward only on completion. No interstitials during play, no forced ad after every level.
- Candidate rewarded placements: double a level reward, small food bonus, daily bonus, retry a failed level (only if fair).
- Possible later: one-time remove-ads purchase, cosmetic skins and decorations, optional level packs.
- No gambling-like features (no spin wheels, slots, scratch cards).

**Conflicts with `CLAUDE.md` resolved here:**
- BRD lists "Amber packs" (real-money currency) as future monetization. Guardrail: in-game currency has no real-money value. Amber packs are dropped unless the owner changes the guardrail.
- BRD suggests GetX or BLoC: BLoC chosen (ADR-0001).
- BRD suggests Blender assets: guardrail prefers code-generated 3D models (ADR-0003).
- BRD asks to evaluate `flame_3d`: adopted (ADR-0002), version pinned, fallback to 2.5D kept open.
- BRD folder layout is layer-first; the repo stays feature-first (`lib/features/...`) with rules in `packages/game_engine`.

## 14. Architecture mapping
| BRD layer | Here |
|---|---|
| Flutter presentation (menus, HUD, overlays) | `lib/features/<feature>/view, widgets` |
| Application (game controller, level manager, progression) | Blocs/cubits in `lib/features/*`, repositories |
| Game engine (render, input, camera, animation) | `lib/features/game/flame/` (Flame + `flame_3d`) |
| Domain / simulation (behaviour, tasks, pathfinding, resources, construction, missions) | `packages/game_engine` |
| Data (persistence, level config) | `assets/levels/*.json`, repository + store interfaces with fakes |

## 15. Refined concept v2: Builder + Survival
Source: owner's refined concept (2026-12-05). Tagline: **Build. Grow. Explore. Survive.**

**Promise:** a living underground colony where every decision affects survival. Relaxing when things go well, engaging when problems arise, rewarding when the player overcomes them. The simulation itself is the attraction: the biggest risk is a generic resource game with ant graphics.

**USP:** living simulation + colony design + survival events. Ants work on their own; tunnel layout changes how well the colony runs; insects have roles; consequences show in real time.

**Player motivations** (each feature should serve at least one): growth ("look how much my colony has grown"), ownership ("I built it my way"), automation satisfaction ("everything finally runs"), survival ("can I save my colony?"), discovery ("what is in the next area?"), collection ("I want the next insect").

**Pillars:** Build, Manage, Explore, Defend, Grow.

**Loop:** explore, gather, build and organize, grow, survive a challenge, complete objectives and earn rewards, repeat.

### 15.1 Signature systems
| System | Concept v2 asks | Built (2026-12-05) | Gap |
|---|---|---|---|
| Living colony AI | Ants find tasks by priority, carry, follow tunnels, react to emergencies, return to work, show activity by animation | Task shares, A*, carry visuals, defend share, attack/carry clips | Clear "emergency" reaction (drop work, rush to threat) and a visible return to work |
| Tunnel strategy | Route length costs time; cut-off rooms get no workers; central storage shortens trips; more entrances = more risk; narrow tunnels bottleneck; defense rooms protect | Path length, connectivity, nearest storage | Entrance risk (predators use the nearest entrance), tunnel congestion, defense room effect on an area |
| Survival events | Rain/flooding, predator, food shortage, tunnel collapse, food source loss; introduced gradually; force decisions | Predator, cave-in, starvation, flooding (seal; drains after the rain) | Food source loss |
| Colony Pulse | Show critical routes, blocked tunnels, key tasks; short boost; cooldown | All four | None |
| Colony evolution | Five visible stages from small nest to advanced colony; more ants = more visible life | Rooms and props appear when built | Stage-based look of the nest (entrance mound, room dressing, traffic) |

### 15.2 MVP scope (concept v2)
Must: one low-poly garden, worker state machine, worker/soldier/queen, food/wood/leaves, structures storage/nursery/workshop/defense, grid placement, connectivity + A*, gathering and transport, task priorities, one predator + one flooding event, Colony Pulse, handcrafted levels with stars and unlocks, local save, tutorial, basic audio/VFX, offline.
Should: five permanent upgrades, insect unlocks, more event variants, secondary objectives, customization.
Future: more environments, more species, daily challenges, achievements, cloud saves, multiplayer, procedural worlds, ecosystem simulation, colony warfare.

Differences from the build, for the owner (MEMORY.md open questions):
- **Level count:** v2 recommends 10 levels; 15 are built and tested. Owner decision 2026-12-19: ship all 15.
- **Workshop:** in the v2 structure list with no function. Owner decision 2026-12-19: no Workshop in MVP. Built rooms are storage, nursery, barracks (defense, soldiers) and queen chamber.
- **Amber:** v2 lists three resources; Amber stays as the reward-only fourth (no real-money value).

### 15.3 Level rule
Every level introduces or combines a mechanic; every chapter introduces at least one new mechanic, not only a new background. v2 sequence: gathering, construction, connectivity, population, prioritization, defense room and soldiers, predator, flooding repair, protect the nursery, combined mission.

### 15.4 First session
| Time | Experience | Reaction |
|---|---|---|
| 0-30 s | Meet the tiny colony | Curiosity |
| 30-90 s | Collect food | Satisfaction |
| 90-180 s | Build the first room | Ownership |
| 3-5 min | Grow the colony | Achievement |
| 5-7 min | First threat | Excitement |
| 7-10 min | Survive, earn rewards | Accomplishment |

Success: after the first session the player knows they manage a living colony, not place buildings on a map.

### 15.5 Playtest metrics
Tutorial completion; completion of levels 1, 3 and 5; session length; replay rate; recovery after a failed level; return rate; performance and crash rate. Collected **on the device only** (offline-first, no network, no account), read from a debug export during playtests. No retention targets before baseline data exists.
