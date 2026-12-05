# ADR-0002: Render the game world in 3D with flame_3d

- Status: Accepted
- Date: 2026-12-05

## Context
The BRD asks for a 3D isometric presentation with animated ants, on low and mid-range Android, built with Flutter + Flame. Flame is a 2D engine; `flame_3d` (flame-engine.org, MIT) adds 3D on top of Flutter GPU.

State of `flame_3d` when decided (0.3.2, pub.dev):
- Marked experimental: "Please do not use this for production environments." No semver guarantee; 0.1, 0.2 and 0.3 each broke the API.
- Needs Flutter 3.47+ with Impeller and Flutter GPU. Our fvm Flutter is 3.50.1.
- Tested on Android, iOS, macOS. Windows and Linux not supported.
- Has meshes, OBJ parsing, model parsing with basic skeletal animation, lights, materials and custom shaders, `CameraComponent3D`, frustum culling. No shadows and no glTF/GLB listed.

## Options
1. **flame_3d.** Real meshes, lighting and camera. Free camera angle later, true 3D look. Experimental and changing.
2. 2.5D in Flame 2D with sprites pre-rendered at fixed angles. Stable and fast on low-end, but locks the camera angle and lighting.
3. Another engine (Unity/Godot). Mature 3D, but leaves the Flutter + Flame stack and the shared harness.

## Decision
Use **flame_3d** for the game world (terrain, tunnels, rooms, insects). Flutter widgets keep menus, HUD and overlays.

Guard the risk:
- Pin the exact `flame_3d` version in `pubspec.yaml` (no caret). Upgrade only as a dedicated task with a real-device check.
- All 3D code stays in `lib/features/game/flame/`, behind a thin layer of our own components (e.g. `AntModelComponent`, `GridMeshComponent`). Game rules stay in `game_engine` and never import `flame_3d`.
- Fallback stays open: if the M1 prototype fails the checks below, revisit this ADR and fall back to option 2. Only the Flame layer changes.

## M1 prototype must prove on real devices (BRD 14.2)
- Isometric-style camera over a grid with terrain, tunnels and rooms.
- An ant model with walk, carry and work animation (skeletal or vertex/rigid-part animation).
- 30+ insects animated at once at a stable frame rate.
- Touch: tap-to-cell picking (ray cast), pan and zoom within limits.
- Frame rate and memory on one low-end and one mid-range Android phone, including devices where Impeller falls back from Vulkan.
- `flutter build appbundle --release` works.

## Consequences
- Upgrades of `flame_3d` and Flutter may need refactors; budget time for them.
- No built-in shadows: fake them (blob shadow decals) or write a custom shader.
- Model format follows what `flame_3d` loads (OBJ confirmed; animated model format to confirm in M1). The art pipeline (ADR-0003) generates those files.
- Golden tests for 3D scenes may not run in headless `flutter test`; visual checks rely on device screenshots until proven otherwise.
