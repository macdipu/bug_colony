# Project memory

Facts and decisions that are not obvious from the code. Architectural ones also get an ADR in docs/adr/.

## Facts
- Created from flutter_game_template by copying the folder and renaming in place (not via create_game.sh).
- Flutter is the fvm-managed SDK; use `bash scripts/dart.sh` for Dart (an old Dart on PATH is too old).
- Engine package is named `game_engine` on purpose, so renaming the app does not touch it.
- Requirements source: BRD v1.0 (Draft), summarized in docs/GAME_DESIGN.md.

## Decisions
- State: flutter_bloc + flame_bloc (ADR-0001); BRD's GetX option rejected.
- Feature-first layout kept over the BRD's layer-first folder proposal.
- Simulation is deterministic (fixed tick, seeded RNG) and lives only in game_engine.
- Amber is a reward-only resource; no real-money currency packs (CLAUDE.md guardrail).

## Open questions
- ADR-0002: 2.5D pre-rendered sprites vs flame_3d. Proposed: 2.5D baseline + flame_3d spike.
- ADR-0003: OK to pin headless Blender for the asset generator, or pure Dart only?
- FR-009 to FR-013 are missing from the BRD copy received.
- Hazard list for MVP: which of predator, food shortage, blocked tunnel, food source loss?
- Rewarded ads in MVP or deferred? Persistence: plain JSON file vs Hive/SQLite (lean: JSON file, atomic write).
- Target low-end test device.
