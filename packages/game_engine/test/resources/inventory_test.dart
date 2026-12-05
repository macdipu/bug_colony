import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  test('add, total, equality', () {
    final inv = Inventory.empty
        .add(ResourceType.food, 3)
        .add(ResourceType.wood, 2)
        .add(ResourceType.food, 1);
    expect(inv[ResourceType.food], 4);
    expect(inv[ResourceType.amber], 0);
    expect(inv.total, 6);
    expect(
      inv,
      Inventory.of(const {ResourceType.food: 4, ResourceType.wood: 2}),
    );
    expect(inv.toString(), 'Inventory(food: 4, wood: 2)');
  });

  test('spend checks affordability', () {
    final inv = Inventory.of(const {ResourceType.food: 5});
    final cost = Inventory.of(const {ResourceType.food: 3});
    expect(inv.canAfford(cost), isTrue);
    expect(inv.spend(cost)[ResourceType.food], 2);
    expect(inv.spend(inv), Inventory.empty);
    expect(
      () => inv.spend(Inventory.of(const {ResourceType.wood: 1})),
      throwsStateError,
    );
  });

  test('rejects negative amounts', () {
    expect(
      () => Inventory.empty.add(ResourceType.food, -1),
      throwsArgumentError,
    );
    expect(
      () => Inventory.of(const {ResourceType.food: -2}),
      throwsArgumentError,
    );
  });

  test('resource node gives what it has', () {
    final node = ResourceNode(
      id: 1,
      pos: const GridPos(0, 0),
      type: ResourceType.leaves,
      amount: 3,
    );
    expect(node.take(2), 2);
    expect(node.take(2), 1);
    expect(node.depleted, isTrue);
    expect(node.take(5), 0);
  });
}
