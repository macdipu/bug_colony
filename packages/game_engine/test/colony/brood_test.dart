import 'dart:math' as math;

import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Storage room top-left with the queen in it, tunnel down, soil for a
/// 2x2 nursery at (2, 2), food on the surface.
LevelDefinition colony({
  int food = 50,
  int nodeFood = 400,
  Object? queen = const [0, 0],
  Map<String, Object?> extra = const {},
}) => LevelDefinition.fromJson({
  'id': 'q',
  'name': 'Queen',
  'chapter': 1,
  'map': ['ooo.....', 'ooo.....', 'tt######', 'tt######'],
  'storage': [
    [0, 0],
    [1, 0],
  ],
  'workers': 4,
  'queen': queen,
  'inventory': {'food': food, 'leaves': 10},
  'structures': ['nursery'],
  'nodes': [
    {
      'type': 'food',
      'pos': [7, 0],
      'amount': nodeFood,
    },
  ],
  'objectives': [
    {'kind': 'population', 'count': 6},
  ],
  ...extra,
});

Simulation withNursery(LevelDefinition level) {
  final sim = level.createSimulation();
  expect(sim.place(StructureType.nursery, const GridPos(2, 2)).ok, isTrue);
  return sim;
}

void run(Simulation sim, int ticks, [void Function()? each]) {
  for (var i = 0; i < ticks; i++) {
    sim.step();
    each?.call();
  }
}

void main() {
  test('the queen fills the nursery and fed larvae hatch as workers', () {
    final sim = withNursery(colony());
    var sawLarva = false;
    var maxBrood = 0;
    run(sim, 4000, () {
      final brood = sim.snapshot().brood;
      sawLarva |= brood.any((b) => b.stage == BroodStage.larva);
      if (brood.length > maxBrood) maxBrood = brood.length;
    });
    expect(sawLarva, isTrue);
    expect(maxBrood, lessThanOrEqualTo(4), reason: 'one brood per cell');
    expect(sim.workerCount, greaterThan(4));
  });

  test('brood goes egg, larva, pupa; feeding late never delays the hatch', () {
    final sim = withNursery(colony());
    final c = sim.config;
    final stages = <int, List<BroodStage>>{};
    final larvaTicks = <int, int>{};
    final pupaTicks = <int, int>{};
    var seen = <int>{};
    final hatched = <int>{};
    run(sim, 4000, () {
      final brood = sim.snapshot().brood;
      for (final b in brood) {
        final list = stages.putIfAbsent(b.id, () => []);
        if (list.isEmpty || list.last != b.stage) list.add(b.stage);
        if (b.stage == BroodStage.larva) {
          larvaTicks[b.id] = (larvaTicks[b.id] ?? 0) + 1;
        }
        if (b.stage == BroodStage.pupa) {
          pupaTicks[b.id] = (pupaTicks[b.id] ?? 0) + 1;
          // Fed fully as a larva, and nobody feeds a pupa.
          expect(b.fed, c.feedsPerLarva);
        }
      }
      final ids = {for (final b in brood) b.id};
      hatched.addAll(seen.difference(ids));
      seen = ids;
    });
    expect(hatched, isNotEmpty);
    for (final id in hatched) {
      expect(stages[id], [BroodStage.egg, BroodStage.larva, BroodStage.pupa]);
      final larva = larvaTicks[id]!;
      final pupa = pupaTicks[id]!;
      expect(larva, greaterThanOrEqualTo(c.larvaTicks));
      expect(pupa, inInclusiveRange(1, c.pupaTicks));
      // Larva and pupa share one clock: the hatch comes at the old
      // larva time, or one tick after a late last feeding.
      expect(larva + pupa, math.max(c.larvaTicks + c.pupaTicks, larva + 1));
    }
  });

  test('each egg costs food from storage', () {
    final sim = withNursery(colony(food: 4 + 3, nodeFood: 1));
    // Nursery took 4 food; 3 left buys exactly one egg.
    run(sim, 2000);
    expect(sim.inventory[ResourceType.food], lessThan(3));
    expect(sim.broodCount + sim.workerCount, 5);
  });

  test('no nursery, no eggs', () {
    final sim = colony().createSimulation();
    run(sim, 1500);
    expect(sim.broodCount, 0);
    expect(sim.workerCount, 4);
  });

  test('no queen, no eggs and no starving clock', () {
    final sim = withNursery(colony(queen: null, food: 4));
    run(sim, 1500);
    expect(sim.broodCount, 0);
    expect(sim.starvingSeconds, 0);
    expect(sim.snapshot().queen, isNull);
  });

  test('unfed larvae never hatch', () {
    // Room for every worker at the node, so gather never runs out of
    // slots and the idle-hands rule never moves anyone to the nursery.
    final level = colony(
      extra: {
        'nodes': [
          {
            'type': 'food',
            'pos': [7, 0],
            'amount': 4000,
            'maxGatherers': 10,
          },
        ],
      },
    );
    final sim = withNursery(level);
    while (!sim.structures.single.complete) {
      sim.step();
    }
    expect(sim.broodCount, 0, reason: 'switch before the first egg');
    sim.priorities = Priorities(const {TaskCategory.gather: 100});
    run(sim, 4000);
    expect(sim.workerCount, 4);
    expect(
      sim.snapshot().brood.where((b) => b.stage == BroodStage.larva),
      isNotEmpty,
    );
  });

  test('the colony stops growing at maxPopulation', () {
    final level = colony();
    final sim = Simulation(
      grid: ColonyGrid.fromRows(level.map),
      nodes: [for (final n in level.nodes) n.create()],
      storage: level.storage,
      workerStarts: const [GridPos(0, 0), GridPos(1, 0)],
      inventory: level.inventory,
      queen: const GridPos(0, 0),
      config: const SimConfig(maxPopulation: 3),
    );
    expect(sim.place(StructureType.nursery, const GridPos(2, 2)).ok, isTrue);
    run(sim, 5000);
    expect(sim.workerCount + sim.broodCount, lessThanOrEqualTo(3));
  });

  test('the queen must sit in a room', () {
    expect(() => colony(queen: [4, 0]).createSimulation(), throwsArgumentError);
  });

  test('a queen chamber makes the queen lay sooner', () {
    int eggsBy(int ticks, {required bool chamber}) {
      final level = colony(
        food: 200,
        extra: {
          'map': ['ooo.....', 'ooo.....', 'tt######', 'tt######', '########'],
          'inventory': {'food': 200, 'leaves': 10, 'wood': 10},
          'structures': ['nursery', 'queenChamber'],
        },
      );
      final sim = withNursery(level);
      if (chamber) {
        expect(
          sim.place(StructureType.queenChamber, const GridPos(5, 2)).ok,
          isTrue,
        );
      }
      while (!sim.structures.every((s) => s.complete)) {
        sim.step();
      }
      var laid = 0;
      var seen = <int>{};
      for (var i = 0; i < ticks; i++) {
        sim.step();
        final ids = {for (final b in sim.snapshot().brood) b.id};
        laid += ids.difference(seen).length;
        seen = ids;
      }
      return laid;
    }

    expect(
      eggsBy(1000, chamber: true),
      greaterThan(eggsBy(1000, chamber: false)),
    );
  });

  group('level rules', () {
    test('population objective wins once enough ants hatch', () {
      final level = colony(
        extra: {
          'solution': [
            {
              'place': 'nursery',
              'at': [2, 2],
            },
          ],
        },
      );
      expect(validateLevel(level), isEmpty);
      final session = LevelSession(level);
      expect(level.solution.single.applyTo(session.simulation), isTrue);
      for (var i = 0; i < 9000 && session.outcome is LevelRunning; i++) {
        session.advance(0.1);
      }
      expect(session.outcome, isA<LevelWon>());
      expect(const PopulationObjective(6).label, 'Reach 6 ants');
    });

    test('an empty food store loses after starveSeconds', () {
      final session = LevelSession(
        colony(food: 0, nodeFood: 1, extra: {'starveSeconds': 5}),
      );
      for (var i = 0; i < 100 && session.outcome is LevelRunning; i++) {
        session.advance(0.1);
      }
      expect(session.outcome, const LevelLost(LossReason.starved));
    });

    test('validator catches queen mistakes', () {
      final noQueen = validateLevel(
        colony(queen: null, extra: {'starveSeconds': 5}),
      ).join('\n');
      expect(noQueen, contains('needs a queen and a buildable nursery'));
      expect(noQueen, contains('starveSeconds needs a queen'));
      expect(
        validateLevel(colony(queen: [4, 0])).join(),
        contains('must be a room cell'),
      );
      expect(
        validateLevel(colony(queen: [40, 0])).join(),
        contains('outside the map'),
      );
    });
  });
}
