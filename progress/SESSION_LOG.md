# Session log

Append-only. Written by `bash scripts/session.sh end "summary" "next"`.

### 2026-12-05 07:09 · machine: chowdhury · branch: main@3f6b89f
- **Summary:** Renamed template in place to bug_colony; turned BRD v1.0 into docs/GAME_DESIGN.md, proposed ADR-0002 (rendering) and ADR-0003 (art/audio); task board M1-M8 from BRD schedule.
- **Next:** Owner confirms ADR-0002/0003 and open questions; then M1 isometric prototype or M2 engine grid + A*.

### 2026-12-05 08:02 · machine: chowdhury · branch: main@8270cff
- **Summary:** App runs levels through LevelSession: level select, objectives panel, hints, pause, result card with retry/next; sandbox kept for stress test
- **Next:** M4.9 briefing card, then M4.5 queen growth (brood, population objective, food failure)

### 2026-12-05 13:51 · machine: chowdhury · branch: main@b144f5e
- **Summary:** Assets: brood, resource piles, soldier (defenders swap model), surface decor for 3 chapters, room dressing, app icon; supply-drop rewarded ad behind AdsService (NoAdsService default); dig dust, spores, chapter terrain palettes
- **Next:** Device check of new visuals (M1.8); owner: ad SDK decision + hazard list; next code: A3.1 carried GLBs, A2.1/A2.2 terrain and tunnel kit, A5.2 HUD icons

### 2026-12-05 14:13 · machine: chowdhury · branch: main@5a4aebc
- **Summary:** Carried resource GLBs, portraits (collection, resource bar, build tools, priorities), soil depth bands, store drafts + feature graphic, launch splash, pulse wave, construction scaffold with in-place OrdersLayer, amber shard pile after greyscale pass, bot balance baseline
- **Next:** Device run to see all new visuals (M1.8, A6.1, M7.1); owner: ad SDK, hazard list, storage capacity, store placeholders; code left: tunnel kit A2.2, room walls, pupa

### 2026-12-05 15:21 · machine: chowdhury · branch: main@c64dd67
- **Summary:** Emulator run found two render failures that blanked the 3D scene: flame_3d animation sampler throw at clip end (AnimatedModelComponent) and 1 MB uniform overflow from zero-scaled hidden models (VisibilityGroup; 100 ants 251 draws, 36 fps). Audio now uses player pools (no more 30 s timeouts). Integration tests for 1-1 and spider level 1-5 pass on the emulator.
- **Next:** Real-device check (M1.8/M7.1); shop and settings integration flows; decor/room draw merge (M7.2); A2.2 tunnel kit

### 2026-12-05 16:56 · machine: chowdhury · branch: main@9acaadb
- **Summary:** Shop and settings integration flows; surface decor baked into one mesh (69 to 37 draws at 12 ants, 251 to 207 at 100)
- **Next:** Real-device check (M1.8/M7.1); room prop merge (M7.2); A2.2 tunnel kit; A2.3 room walls

### 2026-12-11 23:23 · machine: chowdhury · branch: main@8fefdba
- **Summary:** M9.1 flooding hazard (engine, seals, drain, brood loss; level 2-3 uses it) and its app side (water render, Seal tool, rain banner). Owner feedback logged as M9.0: game look and missing story/instructions
- **Next:** M9.0: story + how-to-play (M9.3) and game-style UI pass (M6.6); rerun the 2-3 rain integration flow when the emulator is free

### 2026-12-11 23:49 · machine: chowdhury · branch: main@796d6b7
- **Summary:** M9.0: story for all 15 levels (Queen Maple, chapter intros), How to play, advisor line in the HUD, defeat tips; game UI look (ADR-0004): painted background, wooden panels, chunky buttons, level tunnel map, HUD panels; golden screenshots of menu screens
- **Next:** Look at the game on the emulator when it is free (another project's app holds it): rerun the 2-3 rain flow and the 1-1 flow, check HUD readability; then M9.4 entrance risk

### 2026-12-12 00:10 · machine: chowdhury · branch: main@dd93878
- **Summary:** Emulator check: all 5 integration flows pass (incl. 2-3 rain); water reads clearly; HUD trimmed (rain banner removed, compact advice and hint lines, water-drop Seal icon)
- **Next:** Restyle build chips and priority sliders; then M9.4 entrance risk

### 2026-12-12 08:41 · machine: chowdhury · branch: main@c938be9
- **Summary:** M9.4 engine: defenders guard the entrance the next spider will use; guardEntrance in snapshot; 5 tests
- **Next:** Show the guard post on screen; a level where entrance placement matters; then M9.5

### 2026-12-12 10:14 · machine: chowdhury · branch: main@f64e190
- **Summary:** M9.4 done (2-4 hint), M9.5 congestion, M9.6 emergency reaction, M9.8 stages and mounds, M9.9 level plan, M9.11 local analytics, M9.7 fog (engine, layer, Explore slider, 2-1 cache)
- **Next:** Emulator look for fog, amber and red tiles and mounds when the emulator is free; M9.9b map changes; owner decisions M9.12 and the 1-3 spider (M9.10)

### 2026-12-12 15:13 · machine: chowdhury · branch: main@3f307dd
- **Summary:** M9.2 rain streaks, M9.6 alert ping, M9.8 sandbox stage, M9.10 small spider in 1-3, M7.3 bot re-run (all 15 won, 2-1 bonus 12), M9.9b closed
- **Next:** Needs owner or device: M9.12 decisions, real phone M1.8 and M7.1, store and ads M8.x; art track

### 2026-12-19 09:12 · machine: chowdhury · branch: main@a2d056b
- **Summary:** Three parallel agent rounds: M9.0b HUD restyle, M6.6 done (no Material icons on game screens), M5.3 map art, A2.1/A2.2/M3.6 code-built tunnel kit and cliff rim (ADR-0005), A2.3 room banks and taller props, A1.5 pupa stage, A1.6 socket follow, A0.3 bevel and AO, A5.2/A5.3 icons and briefing portraits, A6.1 role rims, M7.2 room dressing baked to one mesh. Integration flows and store shots pass on the emulator; release AAB 50.3 MB
- **Next:** Only device and owner items left: real phones (M1.1, M1.8, M1.9, M7.1, M7.4, A6.1, A6.2), owner decisions (M9.12, M2.4, M4.7, M8.1), playtest times for M7.3

### 2026-12-19 14:22 · machine: chowdhury · branch: main@98f0e45
- **Summary:** Review of the session's agent commits (4 dimensions, verified): fixed pupa hatch delay when fed late, TunnelTile.isOpen bits, chip screen-reader tap, double-read icon buttons, settings label taps. Owner answered M9.12: keep 15 levels, no Workshop. Emulator 640x360 dp check found menu, How to play and HUD overlap; fixed with a small-screen widget test. Perf harness: emulator 60 fps up to 60 ants, 54 fps at 100
- **Next:** Real phones (M1.x, M7.1, M7.4, A6.1, A6.2); owner: storage cap M2.4, hazards and food source loss M4.7, ads M8.1, store details M8.3

### 2026-12-19 15:51 · machine: chowdhury · branch: main@9de15d5
- **Summary:** Owner decisions closed (no storage cap, current hazard list, no ads, no food source loss). Low-end AVD (Android 11, GLES, 592x360 dp): fixed Pulse crowding the build toolbar; flow helpers wait for tappable targets; all 6 flows pass, 58-60 fps, release cold start 621 ms
- **Next:** Real phones only: M1.1, M1.8, M1.9 (AAB), M7.1, M7.4, A6.1, A6.2; store details for M8.3

### 2026-12-19 16:24 · machine: chowdhury · branch: main@b3306bc
- **Summary:** M8.3 store docs filled: Chowdhury eLab, contact email, privacy page docs/privacy.html for GitHub Pages; policy now mentions the on-device play log; APK confirmed to request no permissions
- **Next:** Owner: push, turn on GitHub Pages (main, /docs); real phone for M1.x, M7.1, M7.4, A6.1, A6.2 and store screenshots

### 2026-12-19 22:54 · machine: chowdhury · branch: main@37841c8
- **Summary:** Play Console: release 1.0.0 in Google review (production)
- **Next:** Watch review result; push main so privacy page shows Chowdhury eLab
