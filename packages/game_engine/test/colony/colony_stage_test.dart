import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

SimSnapshot snap({required int ants, required int rooms}) => SimSnapshot(
  tick: 0,
  inventory: Inventory.empty,
  nodeAmounts: const {},
  workers: [
    for (var i = 0; i < ants; i++)
      WorkerView(
        id: i,
        x: 0,
        y: 0,
        nextX: 0,
        nextY: 0,
        state: WorkerState.idle,
        carrying: null,
      ),
  ],
  structures: [
    for (var i = 0; i < rooms; i++)
      StructureView(
        id: i,
        type: StructureType.storage,
        origin: GridPos(i, 0),
        progress: 1,
        dug: true,
      ),
  ],
);

void main() {
  test('a new colony is a seedling nest', () {
    expect(colonyStage(snap(ants: 6, rooms: 0)), ColonyStage.seedling);
  });

  test('both ants and finished rooms are needed', () {
    expect(colonyStage(snap(ants: 40, rooms: 0)), ColonyStage.seedling);
    expect(colonyStage(snap(ants: 8, rooms: 1)), ColonyStage.small);
    expect(colonyStage(snap(ants: 14, rooms: 1)), ColonyStage.small);
    expect(colonyStage(snap(ants: 14, rooms: 2)), ColonyStage.growing);
    expect(colonyStage(snap(ants: 24, rooms: 3)), ColonyStage.established);
    expect(colonyStage(snap(ants: 36, rooms: 5)), ColonyStage.thriving);
  });

  test('every stage has a name and the five stages exist', () {
    expect(ColonyStage.values, hasLength(5));
    expect(ColonyStage.values.map((s) => s.label).toSet(), hasLength(5));
  });
}
