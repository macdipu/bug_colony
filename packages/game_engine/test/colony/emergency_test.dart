import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

Simulation colony() =>
    LevelDefinition.fromJson({
        'id': 'm',
        'name': 'Emergency',
        'chapter': 1,
        'map': ['oo........', 'oo........', '##########', '##########'],
        'storage': [
          [0, 0],
          [1, 0],
        ],
        'workers': 10,
        'queen': [0, 1],
        'inventory': {'food': 20},
        'nodes': [
          {
            'type': 'food',
            'pos': [6, 0],
            'amount': 900,
          },
        ],
        'predators': [
          {
            'spawn': [9, 1],
            'atSeconds': 60,
            'health': 40,
          },
        ],
        'objectives': [
          {'kind': 'repel', 'count': 1},
        ],
      }).createSimulation()
      ..priorities = Priorities(const {
        TaskCategory.gather: 50,
        TaskCategory.defend: 50,
      });

void main() {
  test('ants over their share drop work when the guard window opens', () {
    final sim = colony();
    while (sim.tick < 295) {
      sim.step();
    }
    // Before the spider the colony is gathering with everyone it can.
    expect(sim.busyByCategory[TaskCategory.defend], 0);
    for (var i = 0; i < 10; i++) {
      sim.step();
    }
    expect(sim.busyByCategory[TaskCategory.defend], greaterThanOrEqualTo(4));
  });

  test('ants carrying food finish their delivery first', () {
    final sim = colony();
    while (sim.tick < 600) {
      sim.step();
    }
    final carrying = sim.snapshot().workers.where((w) => w.carrying != null);
    // Carriers are never idle: they keep walking to the store.
    for (final w in carrying) {
      expect(w.state, isNot(WorkerState.idle));
    }
  });

  test('after the spider is gone ants go back to gathering', () {
    final sim = colony();
    var t = 0;
    while (sim.predatorsRepelled == 0 && t++ < 3000) {
      sim.step();
    }
    expect(sim.predatorsRepelled, 1);
    for (var i = 0; i < 300; i++) {
      sim.step();
    }
    expect(sim.busyByCategory[TaskCategory.defend], 0);
    expect(sim.busyByCategory[TaskCategory.gather], greaterThan(0));
  });
}
