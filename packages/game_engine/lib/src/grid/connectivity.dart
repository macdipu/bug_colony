import 'package:game_engine/src/grid/colony_grid.dart';
import 'package:game_engine/src/grid/grid_pos.dart';

/// Walkable cells reachable from [roots] (flood fill, 4-way). Used for
/// placement checks, disconnected-room warnings and Colony Pulse.
Set<GridPos> connectedCells(ColonyGrid grid, Iterable<GridPos> roots) {
  final seen = <GridPos>{};
  final stack = <GridPos>[
    for (final r in roots)
      if (grid.isWalkable(r)) r,
  ];
  seen.addAll(stack);
  while (stack.isNotEmpty) {
    final p = stack.removeLast();
    for (final n in grid.walkableNeighbours(p)) {
      if (seen.add(n)) stack.add(n);
    }
  }
  return seen;
}
