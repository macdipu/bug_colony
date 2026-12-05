import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:flame_3d/game.dart';
import 'package:game_engine/game_engine.dart';

/// Turns a [ColonyGrid] region into per-material geometry.
///
/// Cell (x, y) covers world x..x+1 and z = y..y+1. Walkable cells are floors
/// at height 0; solid cells are raised blocks. Side faces are emitted only
/// where they can be seen (next to a lower cell or the map edge).
class GridMeshBuilder {
  const GridMeshBuilder();

  static const double soilHeight = 0.55;
  static const double rockHeight = 0.8;

  static double heightOf(CellType? type) => switch (type) {
    CellType.soil => soilHeight,
    CellType.rock => rockHeight,
    _ => 0,
  };

  /// Soil top for row [y]: three depth bands, each with a checker variant.
  static GridMaterial soilTop(int y, int height, {required bool alt}) =>
      switch (y * 3 ~/ math.max(height, 1)) {
        0 => alt ? GridMaterial.soilTopAlt : GridMaterial.soilTop,
        1 => alt ? GridMaterial.soilTopMidAlt : GridMaterial.soilTopMid,
        _ => alt ? GridMaterial.soilTopDeepAlt : GridMaterial.soilTopDeep,
      };

  Map<GridMaterial, Geometry> build(
    ColonyGrid grid, {
    int x0 = 0,
    int y0 = 0,
    int? x1,
    int? y1,
  }) {
    final out = <GridMaterial, Geometry>{};
    Geometry geo(GridMaterial m) => out.putIfAbsent(m, Geometry.new);
    final endX = x1 ?? grid.width;
    final endY = y1 ?? grid.height;

    for (var y = y0; y < endY; y++) {
      for (var x = x0; x < endX; x++) {
        final type = grid.at(x, y)!;
        final alt = (x + y).isOdd;
        final h = heightOf(type);
        final (top, side) = switch (type) {
          CellType.surface => (
            alt ? GridMaterial.grassAlt : GridMaterial.grass,
            null,
          ),
          CellType.tunnel => (
            alt ? GridMaterial.tunnelAlt : GridMaterial.tunnel,
            null,
          ),
          CellType.room => (
            alt ? GridMaterial.roomAlt : GridMaterial.room,
            null,
          ),
          CellType.soil => (
            soilTop(y, grid.height, alt: alt),
            GridMaterial.soilSide,
          ),
          CellType.rock => (GridMaterial.rockTop, GridMaterial.rockSide),
        };

        final fx = x.toDouble();
        final fz = y.toDouble();
        geo(top).addQuad(
          Vector3(fx, h, fz),
          Vector3(fx + 1, h, fz),
          Vector3(fx + 1, h, fz + 1),
          Vector3(fx, h, fz + 1),
          Vector3(0, 1, 0),
        );
        if (side == null) continue;

        // Edges of the map count as floor level, so outer walls show.
        void wall(int nx, int ny, Vector3 a, Vector3 b, Vector3 normal) {
          final nh = heightOf(grid.at(nx, ny));
          if (nh >= h) return;
          geo(side).addQuad(
            Vector3(a.x, nh, a.z),
            Vector3(b.x, nh, b.z),
            Vector3(b.x, h, b.z),
            Vector3(a.x, h, a.z),
            normal,
          );
        }

        wall(
          x + 1,
          y,
          Vector3(fx + 1, 0, fz),
          Vector3(fx + 1, 0, fz + 1),
          Vector3(1, 0, 0),
        );
        wall(
          x - 1,
          y,
          Vector3(fx, 0, fz + 1),
          Vector3(fx, 0, fz),
          Vector3(-1, 0, 0),
        );
        wall(
          x,
          y + 1,
          Vector3(fx + 1, 0, fz + 1),
          Vector3(fx, 0, fz + 1),
          Vector3(0, 0, 1),
        );
        wall(
          x,
          y - 1,
          Vector3(fx, 0, fz),
          Vector3(fx + 1, 0, fz),
          Vector3(0, 0, -1),
        );
      }
    }
    return out;
  }
}
