import 'package:bug_colony/features/game/flame/prototype_map.dart';
import 'package:game_engine/game_engine.dart';

/// Hard-coded M1/M2 test level: the prototype map, a few resource piles on
/// the surface and the top-left room as storage. Replaced by level JSON
/// in M4.
class PrototypeLevel {
  PrototypeLevel._();

  static ColonyGrid grid() => ColonyGrid.fromRows(prototypeMap);

  static List<ResourceNode> nodes() => [
    ResourceNode(
      id: 1,
      pos: const GridPos(3, 0),
      type: ResourceType.food,
      amount: 60,
    ),
    ResourceNode(
      id: 2,
      pos: const GridPos(20, 1),
      type: ResourceType.food,
      amount: 60,
    ),
    ResourceNode(
      id: 3,
      pos: const GridPos(7, 1),
      type: ResourceType.wood,
      amount: 30,
    ),
    ResourceNode(
      id: 4,
      pos: const GridPos(16, 0),
      type: ResourceType.leaves,
      amount: 40,
    ),
  ];

  /// Room cells at rows 5-7, columns 4-6.
  static Set<GridPos> storage() => {
    for (var y = 5; y <= 7; y++)
      for (var x = 4; x <= 6; x++) GridPos(x, y),
  };

  /// Workers start spread over the storage room.
  static List<GridPos> starts(int count) {
    final cells = storage().toList();
    return [for (var i = 0; i < count; i++) cells[i % cells.length]];
  }

  static Simulation simulation({int workers = 12, int seed = 1}) => Simulation(
    grid: grid(),
    nodes: nodes(),
    storage: storage(),
    workerStarts: starts(workers),
    seed: seed,
  );
}
