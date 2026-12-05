import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Surface strip: storage + queen on the left, spider enters on the right,
/// soil below for a barracks.
LevelDefinition arena({
  int workers = 6,
  Object? queen = const [0, 1],
  int atSeconds = 30,
  int food = 20,
  Map<String, Object?> extra = const {},
}) => LevelDefinition.fromJson({
  'id': 'p',
  'name': 'Spider',
  'chapter': 1,
  'map': ['oo........', 'oo........', '##########', '##########'],
  'storage': [
    [0, 0],
    [1, 0],
  ],
  'workers': workers,
  'queen': queen,
  'inventory': {'food': food, 'wood': 10},
  'structures': ['barracks'],
  'nodes': [
    {
      'type': 'food',
      'pos': [5, 0],
      'amount': 500,
    },
  ],
  'predators': [
    {
      'spawn': [9, 1],
      'atSeconds': atSeconds,
    },
  ],
  'objectives': [
    {'kind': 'repel', 'count': 1},
  ],
  ...extra,
});

/// Steps until [done] or [max] ticks; returns ticks run.
int runUntil(Simulation sim, bool Function() done, {int max = 6000}) {
  var t = 0;
  while (!done() && t < max) {
    sim.step();
    t++;
  }
  return t;
}

void main() {
  test('stays hidden until its spawn time', () {
    final sim = arena(atSeconds: 5).createSimulation();
    runUntil(sim, () => sim.tick >= 49);
    expect(sim.snapshot().predators, isEmpty);
    sim.step();
    final p = sim.snapshot().predators.single;
    expect(p.state, PredatorState.approaching);
    expect(p.health, 1);
  });

  test('defenders drive the spider off and it leaves the map', () {
    final sim = arena().createSimulation()
      ..priorities = Priorities(const {TaskCategory.defend: 100});
    runUntil(sim, () => sim.predatorsRepelled == 1);
    expect(sim.predatorsRepelled, 1);
    expect(sim.queenAlive, isTrue);
    runUntil(sim, () => sim.snapshot().predators.isEmpty);
    expect(sim.snapshot().predators, isEmpty, reason: 'walked home');
  });

  test('defenders show their task in the snapshot', () {
    final sim = arena().createSimulation()
      ..priorities = Priorities(const {TaskCategory.defend: 100});
    runUntil(
      sim,
      () =>
          sim.snapshot().workers.any((w) => w.category == TaskCategory.defend),
    );
    expect(
      sim.snapshot().workers.map((w) => w.category),
      contains(TaskCategory.defend),
    );
  });

  test('idle ants in its way get bitten, then the queen is lost', () {
    // No work, so both ants idle in storage beside the queen.
    final sim = arena(
      workers: 2,
      extra: {'nodes': <Object>[]},
    ).createSimulation();
    runUntil(sim, () => !sim.queenAlive);
    expect(sim.queenAlive, isFalse);
    expect(sim.snapshot().queen, isNull);
    expect(sim.workerCount, 0);
  });

  test('a finished barracks makes defenders hit harder', () {
    int ticksToRepel({required bool barracks}) {
      final sim = arena(atSeconds: 120).createSimulation();
      if (barracks) {
        expect(sim.place(StructureType.barracks, const GridPos(2, 2)).ok, true);
        runUntil(sim, () => sim.structures.single.complete);
        expect(sim.structures.single.complete, isTrue);
      }
      runUntil(sim, () => sim.tick >= 1200);
      sim.priorities = Priorities(const {TaskCategory.defend: 100});
      return runUntil(sim, () => sim.predatorsRepelled == 1);
    }

    final plain = ticksToRepel(barracks: false);
    final strong = ticksToRepel(barracks: true);
    expect(strong, lessThan(plain));
  });

  test('without a queen the spider raids the food store', () {
    final sim = arena(queen: null, workers: 1, food: 25).createSimulation()
      ..priorities = Priorities(const {TaskCategory.gather: 100});
    // The lone gatherer may still deliver; the raid takes 10.
    var before = 0;
    runUntil(sim, () {
      final p = sim.snapshot().predators;
      if (p.isNotEmpty && p.single.state != PredatorState.retreating) {
        before = sim.inventory[ResourceType.food];
      }
      return p.isNotEmpty && p.single.state == PredatorState.retreating;
    });
    expect(sim.inventory[ResourceType.food], before - 10);
    expect(sim.predatorsRepelled, 0);
  });

  group('level rules', () {
    test('repelling wins; losing the queen loses', () {
      final win = LevelSession(arena(workers: 8));
      win.simulation.priorities = Priorities(const {
        TaskCategory.gather: 40,
        TaskCategory.defend: 60,
      });
      while (win.outcome is LevelRunning && win.simulation.tick < 6000) {
        win.advance(0.1);
      }
      expect(win.outcome, isA<LevelWon>());

      final lose = LevelSession(arena(workers: 1));
      lose.simulation.priorities = Priorities(const {TaskCategory.gather: 100});
      while (lose.outcome is LevelRunning && lose.simulation.tick < 6000) {
        lose.advance(0.1);
      }
      expect(lose.outcome, const LevelLost(LossReason.queenLost));
    });

    test('labels and validation', () {
      expect(const RepelObjective(1).label, 'Drive off the spider');
      expect(const RepelObjective(2).label, 'Drive off 2 spider attacks');
      final bad = arena(
        extra: {
          'objectives': [
            {'kind': 'repel', 'count': 3},
          ],
          'predators': [
            {
              'spawn': [3, 3],
              'atSeconds': 500,
              'health': 0,
            },
            {
              'spawn': [30, 0],
              'atSeconds': 5,
            },
          ],
          'timeLimitSeconds': 400,
        },
      );
      final errors = validateLevel(bad).join('\n');
      expect(errors, contains('the level has 2 attacks'));
      expect(errors, contains('predator 1 spawn (3, 3) sits on soil'));
      expect(errors, contains('predator 1 arrives after the time limit'));
      expect(errors, contains('predator 1: health must be positive'));
      expect(errors, contains('predator 2 spawn (30, 0) is outside'));
    });
  });
}
