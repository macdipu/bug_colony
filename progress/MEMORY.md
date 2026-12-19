# Project memory

Facts and decisions that are not obvious from the code. Architectural ones also get an ADR in docs/adr/.

## Facts
- flame_3d 0.3.2 loads .glb with skeletal animation; Android needs manifest meta-data io.flutter.embedding.android.EnableFlutterGPU=true.
- Remote: origin https://github.com/macdipu/bug_colony.git (owner pushes).
- Created from flutter_game_template by copying the folder and renaming in place (not via create_game.sh).
- Flutter is the fvm-managed SDK; use `bash scripts/dart.sh` for Dart (an old Dart on PATH is too old).
- Engine package is named `game_engine` on purpose, so renaming the app does not touch it.
- Requirements source: BRD v1.0 (Draft), summarized in docs/GAME_DESIGN.md.

- flame_3d SpatialMaterial ignores vertex colours (colour = texture x albedoColor), has only ambient + point lights (no directional), Reinhard tone-map + gamma at the end. So: one surface per colour or a palette texture, sRGB colours converted to linear in code, palette.png stored linear, lights brighter than 1.
- flame_3d skinning: max 16 joints per surface. Ants use 15 rigid-bound bones.
- Blender glTF export varies triangle order between runs; build_all.py canonicalizes index buffers so GLBs are byte-identical.
- Blender 4.5.10 LTS installed at C:/Program Files/Blender Foundation/Blender 4.5/ (machine chowdhury). Set BLENDER=... elsewhere.
- Gestures come from a Flutter GestureDetector around GameWidget (Flame TapDetector is deprecated and conflicts with scale).
- web/ target exists only for local visual checks (flutter run -d chrome); flame_3d web uses WebGPU and is experimental.
- flame_3d 0.3.2 keyframe sampler throws "This should never happen" when the animation clock equals a clip's last key time exactly. The throw happens mid-flush and leaves the render context broken, so the whole 3D scene went blank for the rest of the level while the HUD kept running (intermittent, seen on the emulator). Every animated model therefore uses AnimatedModelComponent, which skips the model for that frame. Statics never sample, so plain ModelComponent is fine for them.
- flame_3d writes all uniforms of a frame into one 1 MB HostBuffer block. Past that, `HostBuffer.emplace` throws mid-flush and the scene goes blank (each skinned draw uploads its joint matrices). Zero-scaled models still cost a full draw, so hide models with VisibilityGroup, never with scale 0. Sandbox, 100 GLB ants: 124+ draws, overflow, blank at 4 fps before; 251 draws, 36 fps after (emulator, 2026-12-05).
- Static props that repeat (surface decor) are baked into one mesh: flame_3d surfaces expose only positions and indices, so parseStaticGlb reads the GLB itself (our generator layout: one primitive, no node transforms, identity bind pose). Decor GLBs are skinned to one root bone, so each unbaked prop was a skinned draw.
- logcat on the emulator rotates quickly (audio codec spam), so read it right after a repro: `adb logcat -d | grep "I flutter"`.
- Emulator testing: launch with `adb shell am start -n com.chowdhuryelab.bug_colony/.MainActivity`, not `monkey ... 1` (monkey injects one random input, which once fired the pulse).

## Decisions
- Product direction: concept v2 "Builder + Survival" (owner, 2026-12-05), GAME_DESIGN.md §15; backlog M9. Playtest metrics stay on the device (offline-first).
- 3D assets: Python scripts in pinned headless Blender export .glb (ADR-0003). Look "toy diorama" low-poly. Predator: spider.
- Rendering: flame_3d for the game world, exact version pinned, 3D code only in lib/features/game/flame/ (ADR-0002). Fallback: 2.5D sprites.
- State: flutter_bloc + flame_bloc (ADR-0001); BRD's GetX option rejected.
- Feature-first layout kept over the BRD's layer-first folder proposal.
- Simulation is deterministic (fixed tick, seeded RNG) and lives only in game_engine.
- Amber is a reward-only resource; no real-money currency packs (CLAUDE.md guardrail).
- Flooding (M9.1, 2026-12-11): water lives in a grid overlay (`ColonyGrid.isFlooded`), not a `CellType`, so drained cells keep their tunnel or room type and pathing/connectivity need no change. Rules chosen for a casual game: no drowning (a trapped ant keeps its cell dry), the queen's cell never floods, brood loss and lost time are the stakes. Sealed cells stay walkable; the cost (level data, default 2 wood) is the trade-off.
- UI look (ADR-0004, 2026-12-11): game screens drawn in code (lib/app/ui/: theme, GardenBackground, GamePanel, GameButton, GameTitle, GameScaffold); no fonts or bitmaps downloaded. Review screens without a device with `bash scripts/golden.sh --update` (real Roboto loaded from the Flutter SDK).
- Ads (M8.1): `AdsService` with `NoAdsService` as the shipped default, so no ad SDK is in the app yet. One placement: supply drop (+15 food, once per attempt, game paused while the ad shows, food only on the reward callback). Adding an SDK (google_mobile_ads, test IDs only in dev, UMP consent, privacy policy) waits on the owner.
- Terrain (ADR-0005, 2026-12-19): terrain, tunnel kit and cliff rim are code-built meshes; Blender stays for props, rooms, insects and predators. The auto-tile rule is in the engine (`TunnelTile`: rooms and surface count as open, a surface side is a ramp). The walk plane stays at y=0, so a ramp is a flaring mouth. The grid mesh rebuilds per dirty chunk (`GridChunkTracker`).
- HUD controls (2026-12-19): feature widgets use HudPanel, GameChip, GameSlider and GameIconButton from lib/app/ui, not ChoiceChip, Slider or Card. HUD icons stay painted (HudIcon); a Portrait without an image falls back to a painted glyph. A selected chip sinks and gets an amber rim, so selection reads without colour.
- Brood (A1.5, 2026-12-19): egg, larva (90 ticks), pupa (60 ticks), adult. The old 150-tick larva time was split, so balance is unchanged. Only larvae are fed.
- Art readability (A6.1, 2026-12-19): ant portraits get a pale 8 px rim; soldier and queen differ by shape and existing palette colours; the worker model stays frozen so the app icon does not change. Room dressing stays inside its footprint (test enforced); pre-built storage is dressed only as a full rectangle of at least 2x2. Re-render only changed portraits (`render_portraits.py -- --only a,b`) because EEVEE output is not bit-stable.
- Palette swatches are append-only: reuse existing swatches where possible, since a new one re-embeds the palette in every GLB.
- Sockets (A1.6, 2026-12-19): carried items follow `socket_mandible`, sampled in Dart (ModelSocket) along the socket's own bone chain with a twin animation clock, because flame_3d's processNodes allocates and its clock is private. Fixed offset (0.27, 0.12, 0) stays as fallback.
- Room dressing (M7.2, 2026-12-19): baked into one unskinned mesh like decor (RoomDressingBaker + parseStaticGlb), rebuilt only when a room finishes. Room GLBs must keep one primitive, no node transforms, shared palette material.
- Portrait rims (A6.1, 2026-12-19): role-coloured rims from existing swatches; a rim near the panel's grey value gets a pale outer edge; thin-legged models get thinner rims. Menu cards are GamePanels; dark portraits sit on a light disc (`backed: true`). Widget tests find painted icons with `findGlyph`.
- Briefing (2026-12-19): art comes from the level definition through `BriefingLine` (presentation only); Start and the time limit stay pinned outside the scroll.
- Game screens (2026-12-19): `GameScaffold(title:, actions:)` with `GameBackButton`, no Material AppBar or BackButton. Portrait fallbacks are HudGlyphs only. When adding glyphs, widen the hud_icons and readability golden sheets.
- Model AO (A0.3, 2026-12-19): flame_3d 0.3.2's shader ignores vertex colours, so AO is baked by moving occluded faces' UVs to a darker existing swatch (`palette.DARKER`). Rooms skip AO (blotchy). Kit tests (tool/models/test_kit.py) run before each model build.
- Owner decisions (2026-12-19): ship all 15 levels (not the 10 in concept v2); no Workshop; no storage cap; MVP hazards are spider, flooding, cave-in and starvation (no food source loss); no ads in MVP (`NoAdsService` ships, the `AdsService` seam stays).
- Test devices (2026-12-19): AVD `Pixel_10_Pro_XL` (Android 16, large) and `BugColony_LowEnd_API30` (Nexus 5 profile, Android 11, 3 GB, launch with `-feature -Vulkan` so Impeller uses GLES; landscape app area 592x360 dp because the 3-button bar sits beside the app). Both use the PC GPU, so their fps is not a phone's. Integration helpers wait for hit-testable targets and scroll to lazily built level cards.
- Store (M8.3, 2026-12-19): developer name Chowdhury eLab; the owner chose the git email as the public store contact; privacy policy hosted by GitHub Pages from /docs (docs/privacy.html, source docs/store/privacy_policy.md). The policy mentions the on-device play log, so update it if analytics ever leaves the device.
- Play Console (2026-12-19): app Bug Colony created in the Chowdhury eLab account (app id 4974582026694670845), category Strategy, ages 13+, rating ESRB Everyone / PEGI 7 (mild fantasy violence), no ads, no data collected, AI asset label: none (owner). Upload key: android/app/keystore/bug-colony-keystore.jks (gitignored, alias bug-colony, passwords only in android/key.properties); back both up. Store screenshots must be 16:9 (Play rejects over 2:1): take them on the low-end AVD with gesture navigation (cmd overlay enable-exclusive --category com.android.internal.systemui.navbar.gestural). Browser automation: ~/.edge-automation (start.sh, run.mjs step.mjs).

## Open questions
- Which Blender LTS version to pin (decide when installing, A0.2).
- FR-009 to FR-013 are missing from the BRD copy received.
- Target low-end test device.
- Store drafts (docs/store/) need developer name, contact email and a hosting URL for the privacy policy.
- Entrance risk (M9.4): a spider enters through the first non-surface cell of its shortest route to the queen. Defend ants guard that cell from `guardLeadTicks` (300 = 30 s) before it spawns. Extra surface tunnels near the spawn change the route, so they are also attack paths.
- Congestion (M9.5): slows, never blocks (half speed on every other tick) so head-on traffic cannot deadlock. Only one-wide tunnel cells count; a side opening makes a cell wide.
- Fog (M9.7): opt-in per level (`fog` in JSON). Idle ants explore when nothing else is free, so fog never blocks a level for good. Hidden nodes cannot be gathered until revealed.
- Emulator sharing: another project's session uses the same adb emulators (it can change `wm size` and take the top app). Check `dumpsys activity activities | grep topResumedActivity` and `wm size` before a run; do not reset its settings.
