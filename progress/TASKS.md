# Task board

Status words: TODO, IN PROGRESS (machine, date), BLOCKED (reason), DONE (date).
Phases follow the BRD schedule (docs/GAME_DESIGN.md §11). Each task: deliverable, then acceptance after "Done when".
Two tracks run in parallel: **code** (M1-M8) and **3D assets** (A0-A6). Asset tasks name the milestone that needs them.

## M0: Project setup
**DONE (2026-12-05)**
- [x] Created from flutter_game_template in place: package com.chowdhuryelab.bug_colony
- [x] Harness, game_engine package, flutter-flame-games skill, placeholder tap game
- [x] docs/GAME_DESIGN.md from BRD v1.0; ADR-0002 (flame_3d, accepted), ADR-0003 (art/audio, proposed)

---

## M1: Technical prototype (weeks 1-2)
**IN PROGRESS (chowdhury, 2026-12-05)**
Goal: prove flame_3d on real Android devices before production (ADR-0002). Code lives in `lib/features/game/` (kept, not throwaway).
Status: all code tasks done and unit-tested; **no Android device was connected**, so every "on device" check is still open (M1.8). Release APK/AAB build fine.

- [x] M1.0 Owner: rendering decided, flame_3d (ADR-0002 accepted, 2026-12-05)
- [ ] M1.1 Setup (code done; device check open)
  - [x] `flame_3d: 0.3.2` pinned exactly in pubspec.yaml
  - [x] AndroidManifest: `<meta-data android:name="io.flutter.embedding.android.EnableFlutterGPU" android:value="true"/>` (release-allowed flag)
  - [x] `GpuBackend.initialize()` before `runApp`
  - [x] Landscape lock (`SystemChrome.setPreferredOrientations`) + Android `screenOrientation`
  - Done when: a lit `CuboidMesh` renders on a physical Android phone in debug and release
- [x] M1.2 Grid world: `ColonyGridComponent` + `GridMeshBuilder`, 24x16 test map, 16x16 chunks, one surface per material, hidden walls culled (rebuild timing on device open)
  - Merge cells into one mesh per chunk, not one component per cell (draw calls)
  - Done when: map shows clearly, rebuilds a chunk in <4 ms when a cell changes
- [x] M1.3 Camera: `ColonyCamera` + pure `IsoCameraRig` (yaw 45°, pitch 50°, perspective FOV 30); exact grab-pan, pinch and wheel zoom, clamped (feel on device open)
  - Fixed isometric-style angle (yaw 45°, pitch ~35°), perspective with low FOV vs orthographic: try both, pick one
  - One-finger pan, pinch zoom, both clamped to map bounds; motion uses `dt`
  - Done when: pan/zoom feel smooth at 60 fps, can't leave the map
- [x] M1.4 Tap picking: screen point to ray (inverse view-projection), ray to ground plane, plane to grid cell
  - Done when: tapped cell highlights; unit test for ray math on known matrices
- [x] M1.5 Ant placeholder (primitive ant + GLB worker ant, HUD toggle "GLB ant"): primitive-mesh ant (spheres + cylinders), walk cycle by per-part transforms
  - Then swap in the A1 test GLB with skeletal walk via `ModelParser.parse` + `playAnimationByName`
  - Done when: both variants walk a looping path
- [x] M1.6 Shadows: blob shadow decal (alpha quad) under each ant
- [x] M1.7 Stress: HUD presets 10/30/60/100 workers (simulated, not random walk), fps overlay
- [ ] M1.8 Device test. 2026-12-05 emulator run (Pixel_10_Pro_XL AVD, Android 16, host GPU): release APK installs, menu, level select and level 1-1 render in 3D with GLB ants, carried items, decor and HUD portraits. Fixed from it: unreadable hint banner, hint under the resource bar, black backdrop, tiny decor, bare starting storage, thick pulse ring, snackbar over the tools. Checked: pulse, nursery placement and dig, win screen, Next. Second run: chapter 2 (2-4) with spiders; fixed the scene going blank mid-level (flame_3d animation sampler throw, AnimatedModelComponent) and audio timeouts (player pools). Low-end AVD 2026-12-19 (BugColony_LowEnd_API30: Nexus 5 profile, Android 11, 3 GB RAM, 2 cores, Vulkan off so Impeller runs on GLES; landscape leaves the app 592x360 dp): all 6 flows pass, renders on GLES, perf 60 fps to 60 ants, 58 at 100. Fixed from it: only 2 build tools fit beside Pulse (Pulse now stacks above the toolbar under 720 dp), flow tests tapping mid page transition. Real phones still needed;: one low-end (Android 10-11, ~3 GB RAM, Vulkan-less if possible) and one mid-range phone
  - Record fps (avg/1% low), memory, APK/AAB size, cold start time, GLES fallback behaviour
  - Done when: results table added to ADR-0002, go/no-go recorded (fallback: 2.5D sprites)
- [ ] M1.9 `flutter build appbundle --release` passes (done, 42.8 MB; 50.3 MB on 2026-12-19 after the art pass, dev config). Release APK (50.7 MB) on the low-end AVD 2026-12-19: installs, cold start 621 ms, menu renders on Impeller GLES; app runs from the AAB on device (open)

---

## M2: Simulation foundation (weeks 3-4)
**IN PROGRESS (chowdhury, 2026-12-05)**
All in `packages/game_engine` (pure Dart, deterministic, 90%+ coverage).

- [x] M2.1 Core types: `GridPos`, `Cell` (soil, rock, tunnel, room, surface, blocked), `ColonyGrid` with bounds and neighbours
- [x] M2.2 Fixed-tick `Simulation` (e.g. 10 ticks/s), seeded `Rng`, `SimSnapshot` for rendering; same seed + inputs gives same snapshot (test)
- [x] M2.3 A* pathfinding over walkable cells (+ nearest-goal BFS). Path cache skipped: 98 us/tick with 80 workers (packages/game_engine/tool/bench.dart, desktop JIT); re-check in M7.1 device profiling
- [x] M2.4 Resources: `ResourceType`, `ResourceNode`, `Inventory` (done); storage capacity (open: not in GAME_DESIGN, owner decides if wanted). Owner 2026-12-19: no cap, storage stays unlimited
- [x] M2.5 Tasks (categories; gather is the only task kind until M3/M4; node `maxGatherers` is the reservation): `TaskCategory` (gather, transport, construct, nursery, defend, explore), `Task` with location, eligibility, reservation
- [x] M2.6 Assignment: workforce share per category (priority sliders), fair pick by distance + priority; no task taken twice
- [x] M2.7 Worker state machine (idle, toTask, working, toStorage; blocked path drops job, keeps load): idle, seekTask, travel, work, carry, deliver (lifecycle §7.1); stuck handling when path breaks
- [x] M2.8 App side: `SimulationCubit` ticks engine, exposes snapshot; Flame `AntsLayer` reads snapshot and interpolates positions between ticks
- [x] M2.9 Priority UI (+ resource bar): HUD panel with category sliders (sum 100%)
- Done when (milestone): workers gather food from 2 nodes into a storage room on device, priorities change behaviour visibly

---

## M3: Construction (weeks 5-6)
**IN PROGRESS (chowdhury, 2026-12-05)**
- [x] M3.1 Engine (cost spent at placement; data in StructureType enum until level JSON): `StructureType` data (cost, size, allowed cells, build time), placement validation with reasons (blocked, no connection, cost)
- [x] M3.2 Engine (dig orders queue; unreachable orders wait; build = worker-ticks after digging): dig tunnel tasks; construction tasks consume delivered resources over time
- [x] M3.3 Engine (root = starting storage room until queen chamber exists; no change events, callers re-query): connectivity graph (flood fill from queen chamber), disconnected rooms list, change events
- [x] M3.4 Room types MVP: storage (deliveries), nursery (brood), queen chamber (faster laying), barracks (defender damage); levels limit rooms via `structures` (engine-enforced)
- [x] M3.5 Build menu UI (tap to preview, tap again to build; invalid = red + X + reason text) + placement preview ghost: valid/invalid shown by colour and icon/pattern (not colour alone)
- [x] M3.6 Runtime mesh update when tunnels/rooms change. Code-built tunnel kit in place (A2.2); GridChunkTracker rebuilds only the dirty chunks (border cells dirty the neighbour chunk), 2026-12-19. Not yet seen on a device
- [x] M3.7 Feedback: error/ok banner with reason (done); event sounds incl. build-complete (done); dig dust VFX (done: pooled DustLayer puff when a dig order completes; not yet seen on a device)
- Done when: player digs tunnels, places rooms, workers build them; invalid placement explains why

---

## M4: Core gameplay (weeks 7-8)
**IN PROGRESS** (chowdhury, 2026-12-05)
- [x] M4.1 Level JSON schema (`docs/level_schema.md`) + loader + validator; invalid file gives clear error (tests). App loads `assets/levels/index.json` via `LevelRepository` (fake for tests); engine test checks the index lists every file
- [x] M4.2 Objectives: collect N, build X, reach population, survive, time/efficiency target (par star); optional objectives; HUD panel
- [x] M4.3 Failure conditions: queen dies, food runs out for T seconds (`starveSeconds`), time limit
- [x] M4.4 Star scoring from objectives (pure function, tested)
- [x] M4.5 Queen growth: lays eggs when nursery + food conditions met; egg, larva, adult timings (larvae need nursery-worker feeding; cap `maxPopulation`; primitive queen/egg/larva render; level 1-4 teaches it)
- [x] M4.6 Soldiers + one predator (A3): spawn, approach, fight, retreat/death; defend task category (defend-share workers act as soldiers, barracks add damage, `repel` objective, primitive spider until A3.3, level 1-5)
- [x] M4.7 Hazards for MVP levels: blocked tunnel, food shortage (confirm list with owner). Built: `caveIns` (blocked tunnel) and `starveSeconds` (food shortage); waiting on owner to confirm the list. Owner 2026-12-19: ship spider, flooding, cave-in and starvation; no food source loss
- [x] M4.8 Colony Pulse: cost/cooldown in data, connectivity overlay, disconnected rooms, blocked tasks, efficiency boost, HUD timer
- [x] M4.9 Pause menu, level briefing, level result screen (+ hint banner)
- Done when: 3 test levels playable start to win/fail with stars

---

## M5: Progression (weeks 9-10)
**IN PROGRESS** (chowdhury, 2026-12-05)
- [x] M5.1 `ProgressRepository` + `BlobStore` interface; file store with atomic write (temp + rename) and schema version; fake for tests
- [x] M5.2 Save rules: write only on level complete/settings change; failed or quit level never touches saved progress (test)
- [x] M5.3 World map / level select: 3 chapters, locked/unlocked/stars, replay. Map art done 2026-12-19: code-drawn per chapter (ChapterMap: garden, mushroom forest, rocky underground), props kept off the tunnel and level nodes, locked chapters fade to grey. Not yet seen on a device
- [x] M5.4 Upgrade shop: 4 upgrades x 3 tiers (1/2/3 amber), amber only from first wins (22 in the campaign, 24 to max all); levels proven winnable without upgrades
- [x] M5.5 Colony Collection screen (insects and structures met so far; icons until A5.3 portraits)
- [x] M5.6 Settings: music, sfx, vibration, gameplay speed; persisted and applied
- [x] M5.7 Tutorial: data-driven hints in level JSON (tap-through banner), first 3 levels guided (camera, shares, building, pulse)
- [x] M5.8 Splash and main menu (menu done: Play, Settings; branded launch splash with the icon ant, Android 12+ splash API included; not yet seen on a device)
- Done when: full flow splash, menu, map, level, result, map works offline and survives app kill

---

## M6: Content (weeks 11-12)
**IN PROGRESS** (chowdhury, 2026-12-05)
- [x] M6.1 Levels 1-5 Backyard Beginnings (first balance pass; playtest on device)
- [x] M6.2 Levels 6-10 Mushroom Forest (2-1..2-5; environment art waits for A4)
- [x] M6.3 Levels 11-15 Rocky Underground (3-1..3-5; environment art waits for A4)
- [x] M6.4 Level test: engine bot plays each level JSON headless and proves it is winnable without ads/upgrades (test)
- [x] M6.5 Audio: music loops x2, sfx set (generated in tool/sfx_gen; played through AudioService on flame_audio; cues from snapshot diffs)
- [x] M6.6 UI art pass: icons, buttons, panels (2D, generated). 2026-12-19: HUD, overlays, shop and settings use HudPanel, GameChip, GameSlider, GameIconButton and GameButton. Painted glyphs for stars, goal checks, hint bulb, close, lock and the 4 upgrades; Settings rows on a GamePanel with GameSwitch (ON/OFF label); Collection cards are GamePanels (2026-12-19). Later the same day: GameScaffold(title, actions) with GameBackButton, painted glyphs on menu, How to play, advice, build message, supply drop, Sandbox and portrait fallbacks; no Material icons left on game screens. Seen on the emulator 2026-12-19

---

## M7: Optimization and QA (weeks 13-14)
**TODO**
- [ ] M7.1 Device matrix (3+ phones, 2+ aspect ratios), frame-time profiling, fix hot spots. Harness: `bash scripts/perf.sh <device>` (profile mode, sandbox presets). Emulator 2026-12-19 (Pixel_10_Pro_XL AVD, host GPU): 10/30/60 ants 60 fps, 100 ants 54 fps; draws 34/73/133/213 (about 2 per ant). Low-end AVD (Android 11, GLES, host GPU): 60/60/60/58 fps. Both use the PC GPU, so real phones left
- [ ] M7.2 Asset budgets audit (tris, textures, draw calls), LOD or mesh merge where needed. Draw count now on the sandbox HUD. Hidden soldier and carried models were still drawn (zero scale) and overflowed flame_3d's 1 MB per-frame uniform buffer at 100 ants (blank scene); VisibilityGroup skips them: 12 ants 126 to 69 draws, 100 ants 251 draws at 36 fps on the emulator. Surface decor baked into one unskinned mesh (DecorBaker + parseStaticGlb): sandbox 12 ants 69 to 37 draws, 100 ants 251 to 207. Room dressing baked into one mesh (RoomDressingBaker, 2026-12-19): room draws N+1 to 1 (level 3-5 with six rooms 7 to 1). Profile run on the emulator after the art pass: see M7.1 (ants are now the main draw cost). Real-device numbers left. 2026-12-12: the new overlay layers (water, seal, order, guard, crowd, mounds, fog) are each one merged mesh rebuilt only on change, so at most 7 extra draws on a level that uses them all
- [ ] M7.3 Balancing pass on all 15 levels (data only). Re-run 2026-12-12 after M9.1 to M9.11 (hazards, fog, congestion, guards): all 15 won, 3 stars on 13, 2 stars on 2-2 (bonus 80/100 food) and 2-3 (bonus 1/2); 2-1 bonus food set to 12 so the hidden cache pays at default play (bot 14). Bot baseline 2026-12-05 (tool/play_level.dart): all 15 won; timed levels finish at 9-30% of the limit (1-3 60/360 s, 3-4 125/600 s); bot gets 2 stars on 2-2 (bonus 80/100 food) and 2-3 (bonus 1/2). Needs human playtest times before changing data
- [ ] M7.4 Integration tests for main flows; bug fixing. integration_test/app_flow_test.dart: menu, level 1-1, pause/resume, win, back to levels on the real renderer (passes on the emulator in ~40 s; fails on any render exception). Second flow: spider level 1-5 won on default priorities (~100 s). Shop flow (buy Busy Hands, upgrade saved, win 1-1 with it, ~48 s) and settings flow (music and sfx off, 2x speed saved, no sound during the level, 1-1 won in 18 s at 2x) pass too. Re-run 2026-12-19 after the art and UI pass: all 7 (5 flows + store shots) pass on the emulator; all 6 flows also pass on the low-end Android 11 AVD. Left: run on a real device

---

## M8: Release prep (weeks 15-16)
**TODO**
- [x] M8.1 Ads (if kept): `AdsService` + fake, test ids only, rewarded opt-in, reward on completion callback. Interface, `NoAdsService` default, `FakeAdsService` and the supply-drop placement done; ad SDK integration waits on owner decision (MEMORY.md). Owner 2026-12-19: no ads in MVP; NoAdsService ships, so the supply drop stays hidden. The seam stays for a later version
- [x] M8.2 Signing from key.properties (not committed, debug-key fallback), R8 via Flutter defaults (no custom keep rules needed yet), versioning; steps in docs/release.md. Release APK 49.4 MB
- [ ] M8.3 Privacy policy page, store listing text, screenshots, feature graphic. docs/store/ (privacy_policy.md, listing.md) filled 2026-12-19: developer Chowdhury eLab, contact email from the owner, privacy page docs/privacy.html for GitHub Pages (https://macdipu.github.io/bug_colony/privacy.html once the owner pushes and turns Pages on, /docs on main); feature graphic rendered (assets/branding/feature_graphic.png); screenshots taken from the emulator 2026-12-12, retaken 2026-12-19 after the art pass, in docs/store/screenshots (retake on a real phone)
- [ ] M8.4 (2026-12-19: Play Console app created, all App content forms done except privacy policy; store listing ready; production release 1 (1.0.0) drafted for 178 countries with the signed AAB. Blocked on the privacy URL: GitHub Pages is off. Then save Data safety and send for review) Closed testing track, crash-free check, final fixes

---

## M9: Concept v2, Builder + Survival (docs/GAME_DESIGN.md §15)
**TODO**. Ordered by player value. Each item names the motivation it serves.
- [ ] M9.0 Owner feedback 2026-12-11, top priority. Part (a) DONE 2026-12-11: How to play (5 steps, shown on first Play, menu button, `howToSeen` setting), advisor in the engine (`adviceFor`: danger, warning, next goal) shown as a coloured line under the goals, story briefings (M9.3). Part (b) first pass DONE 2026-12-11 (ADR-0004): game theme, painted garden background, wooden panels, chunky buttons, outlined title, menu with hero portraits, level select as a tunnel path per chapter with chapter intros, briefing/result/pause panels, defeat tips. Screenshots: `bash scripts/golden.sh` (test/goldens/screens). HUD panels use the frame colours; all 5 integration flows pass on the emulator 2026-12-12 (How to play skip included). Build chips and priority sliders restyled 2026-12-19 (GameChip, GameSlider in HudPanel; HUD golden test/goldens/screens/hud.png). Left: a quick menu look on a device. Original note: "many parts do not look like a game; no instructions, story or what to do". (a) Story and instructions: M9.3 plus a first-play "How to play" (goal, controls, what ants do on their own) and a clear "what to do now" line during play. (b) Game look: menus, level select, briefing, HUD and result still look like stock Material app screens (emulator screenshot of level select: plain dark cards, app bar). Restyle as game screens (M6.6): themed backgrounds, level map instead of a card grid, chunky buttons, portraits on the briefing.
- [x] M9.1 Flooding event (engine; survival). DONE 2026-12-11: `Flood` in level JSON (`flood`), grid water overlay, `orderSeal` (cost paid at order, Construct workers plug it, sealed cells stay walkable), drain after the rain newest-first, brood loss, queen cell dry, trapped ants keep their cell dry (no drowning). Level 2-3 uses it: bot wins at 175 s with seals (same as before), 250 s without (loses the par star). Rain starts at a level-set time; water enters at exposed tunnel cells and spreads one cell per interval into lower or adjacent tunnel cells; flooded cells are not walkable; workers seal or repair under the Build share; a flooded nursery loses brood. Data-driven in level JSON like cave-ins.
  - Done when: deterministic engine tests (spread, seal stops spread, brood loss, recovery); validator checks the data; one level uses it and stays winnable without ads
- [x] M9.2 Water look (render + A-track asset): flooded cells show water, rain overlay, seal visual. Code done 2026-12-11: FloodLayer (merged water, plug and seal-order meshes, rebuilt only on change, water bobs), Seal tool on flood levels with its price; rain warning comes from the advice line (RainBanner removed 2026-12-12: three stacked banners hid the colony). Integration flow "rain level 2-3" added; passes on the emulator 2026-12-12 and the water reads clearly. Left: rain overlay (streaks), modelled plug
  - Done when: flood readable at default zoom on the emulator; no allocations in update/render
  - Rain streaks (RainOverlay, 90 cached drops, fades in and out) added 2026-12-12 and seen on the emulator with the water readable; the seal plug stays a flat marker (modelled plug waits for the A-track).
- [x] M9.3 Level briefings and story (make survival personal). DONE 2026-12-11: `story` in all 15 level files (test enforces it), Queen Maple, chapter intros (lib/features/levels/data/chapters.dart) on each chapter's first briefing; briefing also lists the dangers ahead (spider, rain, cave-ins, starving).: one or two lines per level in JSON, shown on the briefing page; a named queen; chapter intro lines
  - Done when: all 15 levels have text; widget test for the briefing; no level needs the text to be won
- [x] M9.4 Entrance risk (tunnel strategy): predators come in through the nearest surface entrance; soldiers guard entrances; extra entrances shorten trips but add attack paths
  - Done when: engine tests for entrance choice and guarding; one level where entrance placement matters
  - Done so far (2026-12-12): engine guard post. Defend ants wait at the entrance the next spider will use (30 s lead, `guardLeadTicks`), `Simulation.guardEntrance` and `SimSnapshot.guardEntrance`; a new surface tunnel nearer the spawn becomes the way in. 5 tests in `entrance_test.dart`. The advice line names the side (left, middle, right tunnel). A red marker shows the guarded entrance (spider flow passes on the emulator). Level 2-4 hint: a tunnel by the wood shortens trips but becomes the spider door (test). M9.4 done
- [~] M9.5 Tunnel congestion (tunnel strategy): too many ants on a one-wide cell slow down, so wide halls and parallel tunnels pay off
  - Done when: engine tests; stays deterministic; Pulse marks bottlenecks
  - Done so far (2026-12-12): engine rule. A one-wide tunnel cell (two walkable neighbours at most) holding `tunnelCapacity` (3) ants makes the next ant crawl at half speed; rooms, junctions and two-lane tunnels never slow anyone; no blocking, so no deadlock. 3 tests in `congestion_test.dart`; all 15 level bots still win. Bottlenecks: `SimSnapshot.crowded` and an amber marker in the flood layer. Left: a level that needs a hall or a second tunnel
- [~] M9.6 Emergency reaction (living colony): when a threat starts, nearby workers drop low-priority work, defenders rush, all return to their tasks afterwards, and animations show it. Defenders walk at 1.7x clip speed (2026-12-12)
  - Done when: engine test for drop and return; visible on the emulator
  - Done so far (2026-12-12): engine. When defend work starts (guard window or attack), ants over their share drop work (carriers finish delivery) and re-pick by priorities; after the threat they return to normal work. `Simulation.busyByCategory`. 3 tests in `emergency_test.dart`. Alert ping when the guard post opens (soundCues, tested). Left: ants-rushing animation, emulator look
- [~] M9.7 Exploration (discovery): unknown cells hidden until explorers reach them; hidden food caches and chambers; Explore share
  - Done when: engine tests for reveal; one level with a hidden cache that helps a 3-star run
  - Done so far (2026-12-12): engine `Fog` (level JSON `fog`: regions + radius), hidden cells block gathering, ants reveal what they walk past, Explore share (`TaskCategory.explore`, fog levels start at 15%), `fogCells` in the snapshot, 6 tests in `fog_test.dart`; `FogLayer` (dark blocks), Explore slider on fog levels; level 2-1 has a hidden food cache and a bonus goal (collect 20 food). Emulator 2026-12-12: flow `fog level 2-1` passes, the Explore slider shows and the cache is found and gathered (food 10/20 within a minute at 2x); the dark blocks themselves were not captured. Left: advice line for Explore
- [~] M9.8 Colony evolution look (growth): nest look changes in stages with population and rooms (entrance mound, room dressing, traffic)
  - Done when: the five stages of §15.1 are visible in a sandbox preset
  - Done so far (2026-12-12): engine `colonyStage(snapshot)` (5 stages from ants and finished rooms, 3 tests) and an entrance mound that grows with the stage (`MoundLayer`; the seedling heap is visible on the emulator in 2-3). The stage name shows under the level title. The sandbox HUD shows the stage; build rooms and use the ant presets (10, 30, 60, 100) to walk through the stages. Left: room dressing per stage
- [x] M9.9 Level plan review (§15.3): map each of the 15 levels to the mechanic it introduces; fix any level that adds nothing new; slot flooding and entrance levels in
  - Done when: table in GAME_DESIGN §9; each chapter adds at least one mechanic
  - Done (2026-12-12): table in GAME_DESIGN §9.
- [x] M9.9b Chapter 3 levels use the new rules: 3-1 one-wide maze that rewards a second lane (congestion), 3-3 several entrances to guard; re-run the bots and stars
  - Done when: level tests pass, bot solutions still win, each level says what to do in its hint
  - Done so far: hints in 3-1 (second lane) and 3-3 (red guard tile). Left: reshape the maps so the lessons are needed, re-run bots
  - Closed 2026-12-12: 3-3 already has two entrances (top at x=4, right on row 7) that its spiders use differently, so the red guard tile moves between attacks; 3-1 is a one-wide dug tunnel for 8 ants, so the amber tiles and the second-lane hint apply as is. No map changes needed.
- [~] M9.10 First-session pacing (§15.4): time levels 1-1 to 1-5 with the integration flows; first threat within about 5-7 min of total play
  - Done when: timings logged in TASKS; tuned levels pass their integration flows
  - Finding (2026-12-12, from par times): levels 1-1 to 1-4 add up to 1050 s (17.5 min) before the first spider (1-5 at 90 s), about 3x the 5-7 min target. Proposal: a lone weak spider in 1-3 (cut 1-4 par to about 300 s), then re-time with the integration flows. Needs the owner's call: it changes the level order of difficulty.
  - Done (2026-12-12): lone weak spider in 1-3 (120 s, health 12, no queen so it only raids food), 1-4 par 420 to 300 s. Bot times stay far under par (1-3 at 61 s, 1-4 at 100 s), so real play needs timing with the integration flows on a device.- [x] M9.11 On-device playtest metrics (§15.5): `AnalyticsService` with a local-only implementation (level start, win, fail, retry, duration) and a fake; export from a debug-only settings entry. No network
  - Done when: service tests; nothing leaves the device
  - Done (2026-12-12): `AnalyticsService` (+ `FakeAnalyticsService`), `LocalAnalyticsService` on the BlobStore (newest 1000 events, damaged file starts fresh, no network code). Logged: tutorialDone, levelStart, levelWin (seconds, stars), levelFail, levelRetry. Debug-only settings entry "Playtest data" shows the JSON.
- [x] M9.12 Owner decisions: level count (10 vs the 15 built), Workshop function, food source loss in MVP (MEMORY.md). Recommendations written 2026-12-12 in docs/owner_decisions.md. Answered 2026-12-19: keep 15 levels, no Workshop. No food source loss (2026-12-19)

---

# 3D asset track

Rules (ADR-0003): every 3D asset is built by Python scripts run in pinned headless Blender (`tool/models/`), exported as `.glb` to `assets/models/` (committed), rerun by `bash scripts/gen_assets.sh`. Look: "toy diorama" stylized low-poly, soft bevels, one shared palette texture + baked AO. Predator: spider.

Budgets (check in M1.7, tune in M7.2):
| Asset kind | Triangles | Bones | Notes |
|---|---|---|---|
| Ant (worker/soldier) | ≤ 800 | ≤ 16 | 30-60 on screen |
| Queen | ≤ 1500 | ≤ 20 | 1 per level |
| Predator | ≤ 2000 | ≤ 24 | 1-3 on screen |
| Resource prop | ≤ 300 | 0 | many |
| Room / tunnel piece | ≤ 500 | 0 | merged per chunk |
| Environment prop | ≤ 600 | 0 | |

## A0: Asset pipeline (weeks 1-2, needed by M1.5)
**DONE (2026-12-05)** (AO bake and bevel done 2026-12-19)
- [x] A0.1 Generator decided: scripted headless Blender (ADR-0003 accepted, 2026-12-05)
- [x] A0.2 Install current Blender LTS on each asset machine; write the version to `tool/models/BLENDER_VERSION`; `build_all.py` refuses other versions
- [x] A0.3 `tool/models/lib/kit.py`: clean scene, rigid parts (spheres, tapered limbs), palette UVs, armature, sockets, world-axis keyframing (bevel via `limb(bevel=)` chamfer and AO baked as palette darkening (flame_3d ignores vertex colours) added 2026-12-19, kit tests in tool/models/test_kit.py run before each build; rooms skip AO)
- [x] A0.4 Exporter wrapper: glTF binary, +Y up, apply modifiers, skins + animations (NLA tracks named `idle`, `walk`, ...), no cameras/lights
- [x] A0.5 Palette texture (`assets/models/palette.png`, 256x256) + swatch names exported as JSON for code
- [x] A0.6 Checker: after export, read each GLB, verify tris/bones/materials against budgets and required animation/socket names; fail on violation
- [x] A0.7 `scripts/gen_assets.sh` runs `blender --background --factory-startup --python tool/models/build_all.py`; re-export twice gives identical files
- [x] A0.8 `tool/models/preview.py`: renders a turntable PNG of each asset to `build/asset_previews/` for quick review (not committed)
- Done when: a generated test GLB (cube with 2-bone wave animation) loads and animates in the M1 prototype

## A1: Ants (weeks 1-4, needed by M1.5, M2.8)
**IN PROGRESS (chowdhury, 2026-12-05)**
- [x] A1.1 Worker rig (15 bones, 718 tris): head, thorax, abdomen, 6 legs x 2 segments, antennae, mandibles (≤ 16 bones)
- [x] A1.2 Worker animations: idle, walk (tripod gait), carry, dig, build (deliver dropped: carry+idle covers it)
- [x] A1.3 Soldier: worker rig with bigger head/mandibles; extra anims: attack, hit, die. 742 tris, 15 bones; defenders (snapshot `category == defend`) swap to it and play attack while fighting
- [x] A1.4 Queen: larger abdomen, wings stubs; anims: idle, walk, lay (820 tris, worker rig; used in game)
- [x] A1.5 Brood: egg, larva (wiggle anim), pupa. Egg (136 tris), larva (266 tris, wiggle) and pupa cocoon (166 tris) in BroodLayer; engine stage egg, larva (90 ticks), pupa (60 ticks, never fed), adult; bot results on all 15 levels unchanged (2026-12-19)
- [x] A1.6 Carried-item sockets (worker and soldier export it; since 2026-12-19 carried items follow the animated socket via ModelSocket/SocketAnchor, fixed offset only as fallback): named node `socket_mandible` used by code to attach resource props
- Done when: all ant GLBs pass budget check, animations play by name in-game

## A2: World kit (weeks 3-6, needed by M1.2, M3.6)
**TODO**
- [x] A2.1 Terrain blocks: soil (3 shades by depth), rock, surface grass, edge/cliff pieces. Soil 3 depth bands done in the code-built grid (mixed per chapter palette); rock and grass blocks are code-built. Edge/cliff done as a code-built rim (two strata bands, jagged seam keyed on map position, grass lip), ADR-0005, 2026-12-19. Not yet seen on a device
- [x] A2.2 Tunnel kit: straight, corner, T, cross, dead end, ramp to surface (auto-tiled from grid neighbours). Engine TunnelTile (mask, shape, rotation, ramp sides) plus code-built TunnelKitBuilder (trail and berms; ramp is a flaring mouth, walk plane stays at y=0), ADR-0005, 2026-12-19. Not yet seen on a device
- [x] A2.3 Room shells: storage, nursery, queen chamber, barracks (floor + walls + identifying props, readable at small size). Identifying prop sets done (storage goods heaps 534 tris, nursery leaf cradles, barracks thorn palisade, queen chamber petal cushion + amber pillars); RoomsLayer adds them when a room finishes. 2026-12-19: corner banks as walls (soil blocks are the outer walls, edge middles open for tunnels), taller props (storage 732, nursery 656, barracks 456, queen chamber 714 tris), pre-built storage dressed when it is a full rectangle of at least 2x2. Left: device look (prop height against soil 0.55)
- [x] A2.4 Construction stages: dig marker, scaffold/partial, complete. Dig marker, growing footprint, twig scaffold (240 tris) once dug that rises with progress, room dressing on complete. OrdersLayer now updates in place instead of rebuilding every tick. Not yet seen on a device
- [x] A2.5 Surface props chapter 1: grass tufts, pebbles, leaves, flower stems. grass_tuft (56 tris), pebbles (144), daisy (172); DecorLayer scatters them deterministically on open surface cells, off cell centres and resource cells; leaves covered by leaves_pile. Not yet seen on a device
- Done when: test map built only from kit pieces looks coherent; chunk merge works with them

## A3: Resources, predator, effects (weeks 5-8, needed by M2.4, M4.6, M4.8)
**TODO**
- [x] A3.1 Resource props: food (crumb, seed, berry), wood (twig), leaf, amber (glowing), plus small carried versions. Piles done (food 448, wood 128, leaves 160, amber 288 tris) and used by ResourceNodeComponent with primitive fallback; carried versions done (carried_food/wood/leaves/amber, 32-76 tris) and held by ants, primitive fallback
- [x] A3.2 Resource node states: full, half, depleted. Done as continuous cube-root shrink of the pile model, hidden at 0
- [x] A3.3 Predator spider: walk, attack (rear up), hit, die, idle. 824 tris, 10 bones (rigid bent legs: flame_3d caps joints at 16 per surface); used in game
- [x] A3.4 Effects meshes: Colony Pulse ring/wave, selection ring, blob shadow quad, dig dust puff, route highlight strip. All code-built: PulseWave ring from the queen, cell highlight, ant blob shadow, DustLayer, pulse reach tint (PulseOverlay). Not yet seen on a device
- Done when: all props/predator pass budgets and render in a test level

## A4: Chapter environments (weeks 11-12, needed by M6)
**TODO**
- [x] A4.1 Chapter 2 Mushroom Forest: mushrooms (3 sizes), moss, spore particles, palette variant. Mushroom (184 tris, sizes by scatter scale) and moss done and scattered on chapter 2 levels; damp terrain palette and drifting spores (SporesLayer) done; not yet seen on a device
- [x] A4.2 Chapter 3 Rocky Underground: boulders, crystals, root tangles, palette variant. Boulder, crystal, roots done and scattered on chapter 3 levels; dry grey terrain palette done
- [x] A4.3 Fallback if schedule slips: palette swap + prop swap of chapter 1 kit only (BRD allows reuse). Not needed: chapters 2 and 3 have their own props and palettes

## A5: 2D art and audio (weeks 9-12, needed by M5, M6)
**TODO**
- [x] A5.1 App icon, splash art (rendered from 3D models in a headless scene or drawn in code). App icon done: tool/branding/render_icon.py (scripts/gen_branding.sh) renders the worker ant into legacy, adaptive and 1024 store icons; launch splash done (icon ant on icon colours)
- [x] A5.2 HUD icons: 4 resources, 6 task categories, Colony Pulse, pause, build items. Rendered portraits for resources (ResourceBar), room build tools and gather/nursery priorities (defend keeps the shield: dark soldier unreadable on the panel), Material fallback; Painted icons (HudIcon, lib/app/ui/hud_icon.dart, 2026-12-12, seen on the emulator, contact sheet test/goldens/hud_icons.png) now cover look, dig, seal, build, defend, explore and pulse/boost. Pause, amber (angular shards) and pupa glyphs painted 2026-12-19; a Portrait without an image falls back to a painted glyph. Left: final art check on a device
- [x] A5.3 Insect/structure portraits for Colony Collection and briefing (render-to-image). tool/branding/render_portraits.py writes assets/portraits/*.png (13 ids, rooms on a floor tile); used in Collection cards; briefing shows the cast (workers, spider), goal and danger portraits since 2026-12-19
- [x] A5.4 Audio generator: sfx (dig, deliver, build done, pulse, alarm, win, lose, UI tap), 2 music loops

## A6: Asset QA (weeks 13-14)
**TODO**
- [ ] A6.1 Readability check at smallest supported screen: every insect/room/resource tellable apart (also in greyscale). Portrait pass 2026-12-05 (64 px greyscale sheet): amber and food piles looked alike, so amber is now angular shards; room portraits look alike at 64 px (props small on the floor tile); worker/soldier/queen differ mainly by head size and abdomen. In-game check at smallest screen needs a device. Sheet 2026-12-12 (test/goldens/readability.png, 24 and 40 px, colour and greyscale): resources, spider and HUD icons read well; worker, soldier and queen look alike at 24 px (dark on the dark panel); the four room portraits look alike at 24 px, so tool chips rely on their text label; brood is faint. 2026-12-19: soldier gets a 1.6x head, red pincer mandibles, head plate and spines (770 tris); queen lighter with gold bands, crown and white wing stubs (918 tris); ant portraits get a pale 8 px rim; room props taller and distinct (barracks and queen chamber clear at 24 px). Role-coloured portrait rims (worker pale, soldier red with pale edge, queen gold, spider thin yellow) 2026-12-19: all four tell apart at 24 px in greyscale. Defend keeps the painted shield (soldier still small at 16-20 px). Emulator at 640x360 dp (2026-12-19): menu, How to play and the game HUD overflowed or overlapped; fixed (menu scales down, toolbar and Pulse share a row left of the sliders, top-left stack stops above it and scrolls, briefing and result keep off the status bar); test/app/small_screen_test.dart guards menu screens, all 15 briefings and results. Open: real device check
- [ ] A6.2 Budget and draw-call audit with M7.2; fix outliers
