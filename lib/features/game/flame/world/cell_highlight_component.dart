import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Translucent square over the selected cell.
class CellHighlightComponent extends MeshComponent {
  CellHighlightComponent() : super(mesh: _buildMesh());

  static Mesh _buildMesh() {
    const inset = 0.04;
    final g = Geometry()
      ..addQuad(
        Vector3(inset, 0, inset),
        Vector3(1 - inset, 0, inset),
        Vector3(1 - inset, 0, 1 - inset),
        Vector3(inset, 0, 1 - inset),
        Vector3(0, 1, 0),
      );
    return Mesh()..addSurface(
      g.toSurface(UnlitMaterial(albedoColor: ColonyPalette.highlight)),
    );
  }

  GridPos? _cell;
  GridPos? get cell => _cell;

  /// Shows the highlight on [cell] of [grid], or hides it when null.
  void select(GridPos? cell, ColonyGrid grid) {
    _cell = cell;
    if (cell == null || !grid.contains(cell)) {
      _cell = null;
      scale.setValues(0, 0, 0);
      return;
    }
    scale.setValues(1, 1, 1);
    position.setValues(
      cell.x.toDouble(),
      GridMeshBuilder.heightOf(grid[cell]) + 0.02,
      cell.y.toDouble(),
    );
  }
}
