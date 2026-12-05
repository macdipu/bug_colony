import 'package:bug_colony/features/game/level/prototype_level.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  test('every resource node is reachable from storage', () {
    final grid = PrototypeLevel.grid();
    final finder = PathFinder(grid);
    final storage = PrototypeLevel.storage();
    for (final cell in storage) {
      expect(grid[cell], CellType.room, reason: '$cell');
    }
    for (final node in PrototypeLevel.nodes()) {
      expect(grid.isWalkable(node.pos), isTrue, reason: 'node ${node.id}');
      expect(
        finder.findNearest(node.pos, storage),
        isNotNull,
        reason: 'node ${node.id} cannot reach storage',
      );
    }
  });

  test('starts reuse storage cells for any worker count', () {
    expect(PrototypeLevel.starts(20), hasLength(20));
    expect(
      PrototypeLevel.storage().containsAll(PrototypeLevel.starts(20)),
      isTrue,
    );
  });
}
