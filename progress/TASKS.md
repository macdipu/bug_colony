# Task board

Status words: TODO, IN PROGRESS (machine, date), BLOCKED (reason), DONE (date).
Phases follow the BRD schedule (docs/GAME_DESIGN.md §11).

## M0: Project setup
**DONE (2026-12-05)**
- [x] Created from flutter_game_template in place: package com.chowdhuryelab.bug_colony
- [x] Harness, game_engine package, flutter-flame-games skill, placeholder tap game
- [x] docs/GAME_DESIGN.md from BRD v1.0; ADR-0002 (rendering), ADR-0003 (art/audio) proposed

## M1: Technical prototype (weeks 1-2)
**TODO**
- [x] Owner: rendering decided, flame_3d (ADR-0002 accepted, 2026-12-05)
- [ ] Owner: confirm ADR-0003, answer open questions in MEMORY.md
- [ ] Add flame_3d (exact version pin), enable Flutter GPU on Android, hello-cube on device
- [ ] Grid world in 3D: terrain, tunnels, rooms from a test map
- [ ] Placeholder ant from primitive meshes with walk/carry/work animation
- [ ] Camera: isometric-style angle, pan and zoom limits, tap-to-cell ray picking
- [ ] Stress: 30+ animated ants; fake blob shadows
- [ ] Real-device test (low-end + mid-range): fps, memory, release build; record in ADR-0002

## M2: Simulation foundation (weeks 3-4)
**TODO**
- [ ] Engine: grid model, cell types, deterministic fixed tick, seeded RNG
- [ ] Engine: A* pathfinding over walkable cells
- [ ] Engine: task model (categories, priorities, eligibility) and assignment by priority share
- [ ] Engine: worker state machine (lifecycle §7.1), gathering, carrying, storage
- [ ] Simulation bloc wiring engine ticks to Flame

## M3: Construction (weeks 5-6)
**TODO**
- [ ] Engine: placement rules and costs, tunnel digging, room types (storage, nursery, ...)
- [ ] Engine: connectivity graph, disconnected-room detection
- [ ] UI: build menu, placement preview (valid/invalid not by colour alone)

## M4: Core gameplay (weeks 7-8)
**TODO**
- [ ] Level JSON schema + loader + validation tests
- [ ] Objectives, failure conditions, star scoring
- [ ] Queen growth, soldiers, one predator encounter
- [ ] Colony Pulse (overlay, boost, cost, cooldown)
- [ ] Pause, level result screen

## M5: Progression (weeks 9-10)
**TODO**
- [ ] World map / level select, unlocks, replay
- [ ] Local save (atomic, versioned; failed level never corrupts progress)
- [ ] Upgrade shop, Colony Collection, settings
- [ ] Tutorial and hints

## M6: Content (weeks 11-12)
**TODO**
- [ ] 15 levels (3 chapters), environment variations, animations, UI art, audio

## M7: Optimization and QA (weeks 13-14)
**TODO**
- [ ] Device matrix testing, balancing pass, performance, bug fixing

## M8: Release prep (weeks 15-16)
**TODO**
- [ ] Ads service (test ids, opt-in rewarded only) if kept in MVP
- [ ] Signing, R8, privacy policy, store listing assets, closed testing
