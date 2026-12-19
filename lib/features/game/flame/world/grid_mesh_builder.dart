import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:bug_colony/features/game/flame/world/tunnel_kit_builder.dart';
import 'package:flame_3d/game.dart';
import 'package:game_engine/game_engine.dart';

/// Turns a [ColonyGrid] region into per-material geometry.
///
/// Cell (x, y) covers world x..x+1 and z = y..y+1. Walkable cells are floors
/// at height 0; solid cells are raised blocks. Side faces are emitted only
/// where they can be seen (next to a lower cell or the map edge). Tunnel
/// cells get an auto-tiled kit piece on top of their floor, and the map rim
/// a cliff skirt so the diorama reads as a slab cut out of the ground.
class GridMeshBuilder {
  const GridMeshBuilder();

  static const double soilHeight = 0.55;
  static const double rockHeight = 0.8;

  /// Cliff skirt (A2.1): two strata bands below the walk plane, with a
  /// jagged seam and bottom so the cut does not look like a ruler line.
  static const double cliffSeam = 0.5;
  static const double cliffDepth = 1.3;
  static const double cliffJitter = 0.14;

  /// Grass overhang at the rim: sticks out and droops a little.
  static const double lipOut = 0.06;
  static const double lipDrop = 0.08;

  static const _kit = TunnelKitBuilder();

  /// Deterministic 0..1 noise for a rim vertex at half-cell coordinates
  /// ([hx], [hz]). Keyed on map position, not on the chunk, so chunks agree
  /// on shared rim vertices.
  static double rimNoise(int hx, int hz, int salt) {
    var h = (hx * 73856093) ^ (hz * 19349663) ^ (salt * 83492791);
    h = ((h ^ (h >> 13)) * 0x5bd1e995) & 0x7FFFFFFF;
    h ^= h >> 15;
    return (h & 0xFFFF) / 0xFFFF;
  }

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
        if (type == CellType.tunnel) {
          _kit.add(TunnelTile.of(grid, x, y)!, x, y, geo);
        }
        _addRim(grid, x, y, type, geo);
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

  /// Cliff skirt and grass lip on the sides of ([x], [y]) that face off the
  /// map. Raised blocks already wall themselves down to 0 there.
  static void _addRim(
    ColonyGrid grid,
    int x,
    int y,
    CellType type,
    Geometry Function(GridMaterial) geo,
  ) {
    // One rim side from corner a to corner b with outward normal (nx, nz).
    void side(int ax, int az, int bx, int bz, double nx, double nz) {
      final n = Vector3(nx, 0, nz);
      // Corners and middle, in half-cell units so noise keys are integers.
      final hx = [ax * 2, ax + bx, bx * 2];
      final hz = [az * 2, az + bz, bz * 2];
      double seam(int k) =>
          -cliffSeam + (rimNoise(hx[k], hz[k], 1) - 0.5) * 2 * cliffJitter;
      double bottom(int k) =>
          -cliffDepth + (rimNoise(hx[k], hz[k], 2) - 0.5) * 2 * cliffJitter;
      for (var i = 0; i < 2; i++) {
        final x0 = hx[i] / 2;
        final z0 = hz[i] / 2;
        final x1 = hx[i + 1] / 2;
        final z1 = hz[i + 1] / 2;
        geo(GridMaterial.cliffUpper).addQuad(
          Vector3(x0, 0, z0),
          Vector3(x1, 0, z1),
          Vector3(x1, seam(i + 1), z1),
          Vector3(x0, seam(i), z0),
          n,
        );
        geo(GridMaterial.cliffLower).addQuad(
          Vector3(x0, seam(i), z0),
          Vector3(x1, seam(i + 1), z1),
          Vector3(x1, bottom(i + 1), z1),
          Vector3(x0, bottom(i), z0),
          n,
        );
      }
      if (type != CellType.surface) return;
      final lipNormal = Vector3(nx * lipDrop, lipOut, nz * lipDrop)
        ..normalize();
      geo(GridMaterial.grass).addQuad(
        Vector3(ax.toDouble(), 0.002, az.toDouble()),
        Vector3(bx.toDouble(), 0.002, bz.toDouble()),
        Vector3(bx + nx * lipOut, -lipDrop, bz + nz * lipOut),
        Vector3(ax + nx * lipOut, -lipDrop, az + nz * lipOut),
        lipNormal,
      );
    }

    if (x == grid.width - 1) side(x + 1, y, x + 1, y + 1, 1, 0);
    if (y == grid.height - 1) side(x + 1, y + 1, x, y + 1, 0, 1);
    if (x == 0) side(x, y + 1, x, y, -1, 0);
    if (y == 0) side(x, y, x + 1, y, 0, -1);
  }
}
