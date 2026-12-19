# ADR-0005: Terrain, tunnel kit and cliff rim are code-built meshes

- Status: Accepted
- Date: 2026-12-19

## Context
ADR-0003 makes headless Blender the source of 3D art. The grid (soil, rock, grass, tunnels, rooms) was already built in code by `GridMeshBuilder`, chunked and merged per material. A2.2 asks for a tunnel kit (straight, corner, T, cross, dead end, ramp to surface) auto-tiled from grid neighbours, and A2.1 for modelled edge/cliff pieces. M3.6 needs the mesh to follow digging at runtime.

## Options
1. **Blender kit pieces** (`tool/models`), loaded as GLB and baked into the chunk mesh like the decor (`DecorBaker`). Richer shapes, but every dig re-bakes transformed copies of GLB vertices, the pieces must line up exactly with code-built soil walls, and every palette chapter needs material variants.
2. **Code-built pieces** in `lib/features/game/flame/world/`, generated per cell from the auto-tile result into the same per-material chunk geometry.

## Decision
Option 2. Terrain stays code-built; Blender stays the source for props, rooms, insects and predators.
- Auto-tile rule is pure engine code: `TunnelTile.of(grid, x, y)` (`packages/game_engine/lib/src/grid/tunnel_tile.dart`) gives shape, quarter-turn rotation, open-side mask and ramp sides (open sides onto surface). Rooms and surface count as open; soil, rock and the map edge as closed.
- `TunnelKitBuilder` draws each piece in cell-local space and turns it: a worn trail shaped like the piece (bar, quarter-circle bend, T, cross, rounded dead end) and low earth berms along closed sides.
- The walk plane stays at y 0 because ants, overlays and picking assume it. A ramp to the surface is therefore a mouth: the trail fans out and the side berms slope down to nothing at the surface edge.
- The map rim gets a cliff skirt below y 0 in two strata bands with a jagged seam and bottom (noise keyed on map position so chunks agree) and a drooping grass lip on surface cells.
- Draw calls: at most three more surfaces per chunk (trail, cliff upper, cliff lower); berms reuse the soil side material and the lip the grass material. Cliff surfaces exist only in rim chunks.
- Runtime update: `GridChunkTracker` diffs cells when `grid.revision` changes and rebuilds only the chunks touched, plus neighbour chunks of changed border cells. Frames without a change do one int compare.

## Consequences
- No Blender run needed for terrain changes; tests cover every tile mask.
- Swapping in modelled pieces later only replaces `TunnelKitBuilder`; the auto-tile rule and chunk tracker stay.
- Room shells (A2.3 walls) are not covered here.
