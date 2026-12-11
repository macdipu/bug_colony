import 'package:game_engine/src/resources/inventory.dart';
import 'package:game_engine/src/resources/resource_type.dart';

/// Room kinds the player can build (GAME_DESIGN §M3.4). Numbers are
/// balancing data and will move to level/config JSON in M4.
enum StructureType {
  storage(
    width: 3,
    height: 3,
    buildTicks: 120,
    cost: {ResourceType.wood: 4, ResourceType.leaves: 2},
  ),
  nursery(
    width: 2,
    height: 2,
    buildTicks: 100,
    cost: {ResourceType.food: 4, ResourceType.leaves: 4},
  ),
  barracks(width: 2, height: 2, buildTicks: 100, cost: {ResourceType.wood: 6}),
  queenChamber(
    width: 3,
    height: 3,
    buildTicks: 200,
    cost: {ResourceType.food: 8, ResourceType.wood: 4},
  );

  const StructureType({
    required this.width,
    required this.height,
    required this.buildTicks,
    required Map<ResourceType, int> cost,
  }) : _cost = cost;

  final int width;
  final int height;

  /// Worker-ticks of build work after digging is done.
  final int buildTicks;

  final Map<ResourceType, int> _cost;

  Inventory get cost => Inventory.of(_cost);

  /// Player-facing name, e.g. "queen chamber".
  String get label => switch (this) {
    storage => 'storage room',
    nursery => 'nursery',
    barracks => 'barracks',
    queenChamber => 'queen chamber',
  };

  /// Plural of [label].
  String get plural => switch (this) {
    storage => 'storage rooms',
    nursery => 'nurseries',
    barracks => 'barracks',
    queenChamber => 'queen chambers',
  };
}
