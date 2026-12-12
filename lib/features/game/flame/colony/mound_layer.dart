import 'dart:async';
import 'dart:ui' show Color;

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Entrance mounds (M9.8): a pile of dug soil at every surface cell that
/// opens into the nest. It grows with the colony stage, so a young nest
/// has a small heap and a thriving one a proper anthill. One merged mesh,
/// rebuilt only when the stage or the grid changes.
class MoundLayer extends Component3D {
  MoundLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Half-width and height of the mound per [ColonyStage].
  static const List<(double, double)> sizes = [
    (0.14, 0.07),
    (0.2, 0.11),
    (0.26, 0.16),
    (0.33, 0.22),
    (0.4, 0.3),
  ];

  static const Color soil = Color(0xFF8A5C38);

  ColonyStage? _stageShown;
  int? _revisionShown;
  MeshComponent? _mesh;

  /// Drops the mesh so the next frame rebuilds (after a restart).
  void rebuild() {
    removeAll(children);
    _mesh = null;
    _stageShown = null;
    _revisionShown = null;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final snap = cubit.state.snapshot;
    final stage = colonyStage(snap);
    if (stage == _stageShown && snap.gridRevision == _revisionShown) return;
    _stageShown = stage;
    _revisionShown = snap.gridRevision;
    final old = _mesh;
    if (old != null) remove(old);
    _mesh = null;
    final (radius, height) = sizes[stage.index];
    final g = Geometry();
    final grid = cubit.grid;
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        if (grid.at(x, y) != CellType.surface) continue;
        final opens = GridPos.directions.any((d) {
          final t = grid.at(x + d.x, y + d.y);
          return t == CellType.tunnel || t == CellType.room;
        });
        if (!opens) continue;
        g.addEllipsoid(
          Vector3(x + 0.5, 0, y + 0.5),
          Vector3(radius, height, radius),
        );
      }
    }
    if (g.vertexCount == 0) return;
    final mesh = MeshComponent(
      mesh: Mesh()..addSurface(g.toSurface(ColonyPalette.overlay(soil))),
    );
    _mesh = mesh;
    unawaited(addAll([mesh]));
  }
}
