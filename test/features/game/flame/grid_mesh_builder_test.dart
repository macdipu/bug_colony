import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  const builder = GridMeshBuilder();

  // Flat up-facing quads; the rim grass lip leans outwards so is skipped.
  int upQuads(Geometry? g) {
    if (g == null) return 0;
    var n = 0;
    for (var i = 0; i < g.vertexCount; i++) {
      if (g.normals[i * 3 + 1] == 1) n++;
    }
    return n ~/ 4;
  }

  test('every cell gets exactly one top face', () {
    final grid = ColonyGrid.fromRows(['.t#', 'oR#']);
    final parts = builder.build(grid);
    final tops = [
      GridMaterial.grass,
      GridMaterial.grassAlt,
      GridMaterial.tunnel,
      GridMaterial.tunnelAlt,
      GridMaterial.room,
      GridMaterial.roomAlt,
      GridMaterial.soilTop,
      GridMaterial.soilTopAlt,
      GridMaterial.soilTopMid,
      GridMaterial.soilTopMidAlt,
      GridMaterial.soilTopDeep,
      GridMaterial.soilTopDeepAlt,
      GridMaterial.rockTop,
    ].fold<int>(0, (sum, m) => sum + upQuads(parts[m]));
    expect(tops, 6);
  });

  test('walls only where a lower neighbour or the edge is', () {
    // Single soil block: 4 visible sides.
    final lone = builder.build(ColonyGrid.fromRows(['#']));
    expect(lone[GridMaterial.soilSide]!.triangleCount, 8);

    // Two soil blocks side by side: the shared wall is hidden (6 sides).
    final pair = builder.build(ColonyGrid.fromRows(['##']));
    expect(pair[GridMaterial.soilSide]!.triangleCount, 12);

    // Soil next to taller rock: no soil wall towards the rock.
    final step = builder.build(ColonyGrid.fromRows(['#R']));
    expect(step[GridMaterial.soilSide]!.triangleCount, 6);
    // Rock shows its step down onto the soil, plus 3 outer sides.
    expect(step[GridMaterial.rockSide]!.triangleCount, 8);
  });

  test('floors sit at 0 and blocks at their height', () {
    final parts = builder.build(ColonyGrid.fromRows(['t#']));
    final floorYs = <double>{
      for (var i = 1; i < parts[GridMaterial.tunnel]!.positions.length; i += 3)
        parts[GridMaterial.tunnel]!.positions[i],
    };
    expect(floorYs, {0.0});
    final soil = parts[GridMaterial.soilTopAlt]!;
    expect(soil.positions[1], closeTo(GridMeshBuilder.soilHeight, 1e-6));
  });

  test('chunk bounds limit the region but still see neighbours', () {
    final grid = ColonyGrid.fromRows(['##', '##']);
    final part = builder.build(grid, x1: 1, y1: 1);
    final tops =
        (part[GridMaterial.soilTop]?.triangleCount ?? 0) +
        (part[GridMaterial.soilTopAlt]?.triangleCount ?? 0);
    expect(tops, 2);
    // Neighbours outside the chunk are solid, so only the 2 map edges show.
    expect(part[GridMaterial.soilSide]!.triangleCount, 4);
  });

  test('soil darkens in three bands by depth', () {
    GridMaterial top(int y) => GridMeshBuilder.soilTop(y, 9, alt: false);
    expect(top(0), GridMaterial.soilTop);
    expect(top(2), GridMaterial.soilTop);
    expect(top(3), GridMaterial.soilTopMid);
    expect(top(6), GridMaterial.soilTopDeep);
    expect(top(8), GridMaterial.soilTopDeep);
    expect(
      GridMeshBuilder.soilTop(4, 9, alt: true),
      GridMaterial.soilTopMidAlt,
    );
  });

  test('heightOf covers every cell type', () {
    expect(GridMeshBuilder.heightOf(null), 0);
    expect(GridMeshBuilder.heightOf(CellType.rock), GridMeshBuilder.rockHeight);
    expect(GridMeshBuilder.heightOf(CellType.room), 0);
  });

  test('tunnel cells get their auto-tiled kit piece', () {
    final grid = ColonyGrid.fromRows(['###', 'ttt', '#t#']);
    final parts = builder.build(grid);
    // Dead end + tee + dead end + dead end: 10 + 4 + 10 + 10 trail tris.
    expect(parts[GridMaterial.tunnelTrail]!.triangleCount, 34);
    expect(
      builder.build(ColonyGrid.fromRows(['.#']))[GridMaterial.tunnelTrail],
      isNull,
    );
  });

  test('the map rim gets a two-band cliff and surface a grass lip', () {
    final lone = builder.build(ColonyGrid.fromRows(['.']));
    // 4 sides x 2 segments, one quad per band.
    expect(lone[GridMaterial.cliffUpper]!.triangleCount, 16);
    expect(lone[GridMaterial.cliffLower]!.triangleCount, 16);
    // Top plus four lips.
    expect(lone[GridMaterial.grass]!.triangleCount, 10);
    final soil = builder.build(ColonyGrid.fromRows(['#']));
    expect(soil[GridMaterial.grass], isNull);
    expect(soil[GridMaterial.cliffUpper]!.triangleCount, 16);

    final lower = lone[GridMaterial.cliffLower]!;
    for (var i = 1; i < lower.positions.length; i += 3) {
      expect(
        lower.positions[i],
        inInclusiveRange(
          -GridMeshBuilder.cliffDepth - GridMeshBuilder.cliffJitter,
          -GridMeshBuilder.cliffSeam + GridMeshBuilder.cliffJitter,
        ),
      );
    }

    // Inner cells of a 3x3 map add no rim.
    final big = builder.build(ColonyGrid(3, 3), x0: 1, y0: 1, x1: 2, y1: 2);
    expect(big[GridMaterial.cliffUpper], isNull);
  });

  test('rim noise is deterministic and in 0..1', () {
    for (var i = -20; i < 20; i++) {
      final v = GridMeshBuilder.rimNoise(i, i * 3, 1);
      expect(v, inInclusiveRange(0, 1));
      expect(GridMeshBuilder.rimNoise(i, i * 3, 1), v);
    }
    expect(
      GridMeshBuilder.rimNoise(4, 0, 1),
      isNot(GridMeshBuilder.rimNoise(4, 0, 2)),
    );
  });
}
