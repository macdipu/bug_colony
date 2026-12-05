# Bug Colony: Game Design

Source: Business Requirements Document v1.0 (Draft). This file is the working design; the BRD stays the business reference.
Where the BRD conflicts with `CLAUDE.md` guardrails, the guardrails win (see §12).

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
Only hazards a level design needs are built. Candidates: predator attack (the one MVP predator), food shortage, blocked tunnel, loss of a food source.
Future: heavy rain or flooding, more predators and events.

## 9. Levels and progression
15 handcrafted, data-driven levels (JSON).

| Chapter | Levels | Theme | Focus |
|---|---|---|---|
| 1 | 1 to 5 | Backyard Beginnings | Movement, gathering, tunnels, first construction |
| 2 | 6 to 10 | Mushroom Forest | New resources, predator threats, priority decisions |
| 3 | 11 to 15 | Rocky Underground | Complex objectives, connectivity, colony strategy |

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
