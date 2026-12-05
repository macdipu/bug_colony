import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  const builder = GridMeshBuilder();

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
    ].fold<int>(0, (sum, m) => sum + (parts[m]?.triangleCount ?? 0) ~/ 2);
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
}
