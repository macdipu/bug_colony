import 'package:bug_colony/features/game/flame/build/overlay_meshes.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:game_engine/game_engine.dart';

/// Placement preview: green fill when valid, red with an X when not.
class FootprintComponent extends Component3D {
  FootprintComponent()
    : super(
        children: [
          MeshComponent(mesh: OverlayMeshes.validFill, scale: Vector3.zero()),
          MeshComponent(mesh: OverlayMeshes.invalidFill, scale: Vector3.zero()),
        ],
      );

  MeshComponent get _valid => children.elementAt(0) as MeshComponent;
  MeshComponent get _invalid => children.elementAt(1) as MeshComponent;

  void hide() {
    _valid.scale.setZero();
    _invalid.scale.setZero();
  }

  /// Shows a [width] x [height] footprint at [origin], drawn just above the
  /// tallest cell it covers.
  void show(
    GridPos origin,
    int width,
    int height, {
    required bool valid,
    required ColonyGrid grid,
  }) {
    var top = 0.0;
    for (var y = origin.y; y < origin.y + height; y++) {
      for (var x = origin.x; x < origin.x + width; x++) {
        final h = GridMeshBuilder.heightOf(grid.at(x, y));
        if (h > top) top = h;
      }
    }
    position.setValues(origin.x.toDouble(), top + 0.03, origin.y.toDouble());
    (valid ? _valid : _invalid).scale.setValues(
      width.toDouble(),
      1,
      height.toDouble(),
    );
    (valid ? _invalid : _valid).scale.setZero();
  }
}
