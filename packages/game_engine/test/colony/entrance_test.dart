import 'dart:convert';
import 'dart:io';

import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Nest under a surface strip; the spider spawns on the right. With
/// [rightDoor] a second tunnel opens to the surface near the spawn.
LevelDefinition nest({bool rightDoor = false, int atSeconds = 30}) =>
    LevelDefinition.fromJson({
      'id': 'e',
      'name': 'Entrances',
      'chapter': 1,
      'map': [
        '..........',
        '..........',
        if (rightDoor) '#t######t#' else '#t########',
        '#tttttttt#',
        '#o########',
      ],
      'storage': [
        [1, 4],
      ],
      'workers': 6,
      'queen': [1, 4],
      'inventory': {'food': 20},
      'predators': [
        {
          'spawn': [9, 0],
          'atSeconds': atSeconds,
        },
      ],
      'objectives': [
        {'kind': 'repel', 'count': 1},
      ],
    });

void run(Simulation sim, int ticks) {
  for (var i = 0; i < ticks; i++) {
    sim.step();
  }
}

void main() {
  levelTests();
  test('the spider comes in through the entrance nearest its spawn', () {
    expect(nest().createSimulation().guardEntrance, const GridPos(1, 2));
    expect(
      nest(rightDoor: true).createSimulation().guardEntrance,
      const GridPos(8, 2),
    );
  });

  test('no guard post while the spider is still far off', () {
    final sim = nest(atSeconds: 100).createSimulation()
      ..priorities = Priorities(const {TaskCategory.defend: 100});
    run(sim, 20);
    expect(sim.guardEntrance, isNull);
    expect(sim.snapshot().guardEntrance, isNull);
    expect(
      sim.snapshot().workers.map((w) => w.state),
      everyElement(WorkerState.idle),
    );
  });

  test('defenders wait at that entrance before the spider appears', () {
    final sim = nest(rightDoor: true).createSimulation()
      ..priorities = Priorities(const {TaskCategory.defend: 100});
    run(sim, 290);
    expect(sim.snapshot().guardEntrance, const GridPos(8, 2));
    final guards = sim.snapshot().workers.where(
      (w) => w.x == 8.5 && w.y == 2.5,
    );
    expect(guards, isNotEmpty);
  });

  test('guards fight the spider at the door and save the queen', () {
    final sim = nest(rightDoor: true).createSimulation()
      ..priorities = Priorities(const {TaskCategory.defend: 100});
    var t = 0;
    while (sim.predatorsRepelled == 0 && t++ < 3000) {
      sim.step();
    }
    expect(sim.predatorsRepelled, 1);
    expect(sim.queenAlive, isTrue);
    expect(sim.guardEntrance, isNull);
  });

  test('guarding is deterministic', () {
    List<(double, double)> cells() {
      final sim = nest(rightDoor: true).createSimulation()
        ..priorities = Priorities(const {
          TaskCategory.defend: 60,
          TaskCategory.gather: 40,
        });
      run(sim, 400);
      return [for (final w in sim.snapshot().workers) (w.x, w.y)];
    }

    expect(cells(), cells());
  });
}

void levelTests() {
  test('level 2-4: a new tunnel by the wood becomes the spider door', () {
    final json =
        jsonDecode(File('../../assets/levels/2-4.json').readAsStringSync())
            as Map<String, Object?>;
    final sim = LevelDefinition.fromJson(json).createSimulation();
    while (sim.seconds < 55) {
      sim.step();
    }
    expect(sim.guardEntrance, const GridPos(4, 2));
    sim.grid[const GridPos(11, 3)] = CellType.tunnel;
    sim.grid[const GridPos(11, 2)] = CellType.tunnel;
    sim.step();
    expect(sim.guardEntrance, const GridPos(11, 2));
  });
}
