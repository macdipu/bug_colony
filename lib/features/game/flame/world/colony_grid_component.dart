import 'dart:async';

import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:bug_colony/features/game/flame/world/grid_chunk_tracker.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Renders a [ColonyGrid] as chunked meshes, one surface per material per
/// chunk, so draw calls stay at (chunks x materials) however big the map is.
///
/// Digging and building rebuild only the chunks the change touched (M3.6):
/// the tunnel kit piece of a cell depends on its neighbours, so their
/// chunks are rebuilt too. Frames without a change cost one int compare.
class ColonyGridComponent extends Component3D {
  ColonyGridComponent({
    required this.grid,
    this.chunkSize = 16,
    this.chapter = 1,
  });

  final ColonyGrid grid;
  final int chunkSize;

  /// Picks the terrain palette (ColonyPalette.chapterGridColors).
  final int chapter;

  static const _builder = GridMeshBuilder();

  /// Shared per chapter so rebuilds after digging reuse the materials.
  static final Map<int, Map<GridMaterial, Material>> _byChapter = {};

  late final Map<GridMaterial, Material> _materials = _byChapter.putIfAbsent(
    chapter,
    () => {
      for (final e in ColonyPalette.gridColorsFor(chapter).entries)
        e.key: ColonyPalette.matte(e.value),
    },
  );

  late final GridChunkTracker _tracker = GridChunkTracker(
    grid,
    chunkSize: chunkSize,
  );

  late final List<MeshComponent?> _chunks = List.filled(
    _tracker.chunkCount,
    null,
  );

  @override
  void update(double dt) {
    super.update(dt);
    if (_tracker.stale) unawaited(_refresh());
  }

  @override
  Future<void> onLoad() => _refresh();

  Future<void> _refresh() {
    final added = <MeshComponent>[];
    for (final chunk in _tracker.takeDirty()) {
      final old = _chunks[chunk];
      if (old != null) remove(old);
      final next = _buildChunk(chunk);
      _chunks[chunk] = next;
      if (next != null) added.add(next);
    }
    return addAll(added);
  }

  MeshComponent? _buildChunk(int chunk) {
    final (x0, y0, x1, y1) = _tracker.bounds(chunk);
    final parts = _builder.build(grid, x0: x0, y0: y0, x1: x1, y1: y1);
    final mesh = Mesh();
    for (final e in parts.entries) {
      if (e.value.isEmpty) continue;
      mesh.addSurface(e.value.toSurface(_materials[e.key]!));
    }
    return mesh.surfaceCount > 0 ? MeshComponent(mesh: mesh) : null;
  }
}
