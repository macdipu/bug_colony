import 'dart:async';

import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Renders a [ColonyGrid] as chunked meshes, one surface per material per
/// chunk, so draw calls stay at (chunks x materials) however big the map is.
class ColonyGridComponent extends Component3D {
  ColonyGridComponent({required this.grid, this.chunkSize = 16});

  final ColonyGrid grid;
  final int chunkSize;

  static const _builder = GridMeshBuilder();
  static final Map<GridMaterial, Material> _materials = {
    for (final e in ColonyPalette.gridColors.entries)
      e.key: ColonyPalette.matte(e.value),
  };

  int _builtRevision = -1;

  @override
  void update(double dt) {
    super.update(dt);
    if (grid.revision != _builtRevision) unawaited(_rebuild());
  }

  @override
  Future<void> onLoad() => _rebuild();

  Future<void> _rebuild() {
    _builtRevision = grid.revision;
    removeAll(children);
    final chunks = <MeshComponent>[];
    for (var cy = 0; cy < grid.height; cy += chunkSize) {
      for (var cx = 0; cx < grid.width; cx += chunkSize) {
        final parts = _builder.build(
          grid,
          x0: cx,
          y0: cy,
          x1: (cx + chunkSize).clamp(0, grid.width),
          y1: (cy + chunkSize).clamp(0, grid.height),
        );
        final mesh = Mesh();
        for (final e in parts.entries) {
          if (e.value.isEmpty) continue;
          mesh.addSurface(e.value.toSurface(_materials[e.key]!));
        }
        if (mesh.surfaceCount > 0) chunks.add(MeshComponent(mesh: mesh));
      }
    }
    return addAll(chunks);
  }
}
