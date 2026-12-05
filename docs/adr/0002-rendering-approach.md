# ADR-0002: Rendering approach for the isometric 3D look

- Status: Proposed (decide at the end of the weeks 1 to 2 prototype)
- Date: 2026-12-05

## Context
The BRD asks for a 3D isometric presentation with animated ants, on low and mid-range Android, built with Flutter + Flame. Flame is a 2D engine. `flame_3d` and Flutter GPU depend on Impeller and are experimental; their APIs change and device support is uneven. The BRD itself requires a real-device prototype before committing, and says not to force the project into an unsuitable engine.

The camera is fixed-angle isometric and insect counts are small (tens). That means true runtime 3D buys little: a fixed camera never shows another side of a model.

## Options
1. **2.5D in Flame 2D with pre-rendered sprites.** 3D-looking art (terrain tiles, rooms, ants with walk/carry/work frames in 4 or 8 directions) generated offline by code in `tool/` and packed into atlases. Depth by isometric sort order. Stable, fast on low-end, testable with goldens.
2. **`flame_3d` / Flutter GPU.** Real meshes and lighting. Highest fidelity and free camera, but experimental, Impeller-only, risky on older devices and for the 16-week plan.
3. **Other engine (Unity/Godot) for rendering.** Mature 3D, but breaks the Flutter + Flame stack and the shared harness.

## Proposed decision
Option 1 as the baseline. Time-box a `flame_3d` spike (2 to 3 days) inside the prototype phase; adopt it only if it holds a stable frame rate on a low-end test device and builds cleanly for Android.

## Prototype must verify (BRD 14.2)
- Isometric scene with terrain, tunnels and rooms.
- Ant rendering and animation (walk, carry, work).
- Touch input: tap to place, pan and zoom within limits.
- Frame rate and memory on a low-end and a mid-range device.
- Android release build works.

## Consequences
- Simulation in `game_engine` is unaffected by this choice; only `lib/features/game/flame/` changes.
- Option 1 needs an offline art pipeline (ADR-0003) and direction-aware sprite selection.
