import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Entrance shaft at x 3 from the surface down to a storage room on the
/// left and a tunnel running right into a dead end at (7, 5).
const map = [
  '..........',
  '###t######',
  '###t######',
  '#oottttt##',
  '#######t##',
  '#######t##',
];

final storage = {const GridPos(1, 3), const GridPos(2, 3)};

Simulation sim({
  int atSeconds = 5,
  int durationSeconds = 30,
  List<GridPos>? workers,
  Inventory inventory = const Inventory({ResourceType.wood: 4}),
  Flood? flood,
}) => Simulation(
  grid: ColonyGrid.fromRows(map),
  nodes: const [],
  storage: storage,
  workerStarts: workers ?? const [],
  inventory: inventory,
  flood:
      flood ??
      Flood(
        atSeconds: atSeconds,
        durationSeconds: durationSeconds,
        spreadSeconds: 1,
      ),
);

/// Steps until [seconds] of game time have passed.
void runTo(Simulation s, int seconds) {
  while (s.tick < seconds * s.config.ticksPerSecond) {
    s.step();
  }
}

void main() {
  test('water enters at the entrance and moves one cell per step', () {
    final s = sim();
    runTo(s, 4);
    expect(s.floodPhase, FloodPhase.dry);
    expect(s.flooded, isEmpty);
    runTo(s, 5);
    expect(s.floodPhase, FloodPhase.raining);
    expect(s.flooded, [const GridPos(3, 1)]);
    runTo(s, 6);
    expect(s.flooded, [const GridPos(3, 1), const GridPos(3, 2)]);
    runTo(s, 8);
    expect(
      s.flooded,
      containsAll([
        const GridPos(2, 3),
        const GridPos(3, 3),
        const GridPos(4, 3),
      ]),
    );
    expect(s.flooded, isNot(contains(const GridPos(1, 3))));
    expect(s.grid.isWalkable(const GridPos(3, 3)), isFalse);
    expect(s.grid[const GridPos(3, 3)], CellType.tunnel, reason: 'overlay');
    runTo(s, 20);
    // Fills everything it can reach, never the surface or soil.
    expect(s.flooded, hasLength(11));
    expect(s.grid.isFlooded(const GridPos(3, 0)), isFalse);
  });

  test('water does not climb', () {
    // A tunnel rising from a flooded room to a pocket above stays dry.
    final s = Simulation(
      grid: ColonyGrid.fromRows(const ['.....', '#t#t#', '#t#t#', '#ttt#']),
      nodes: const [],
      storage: {const GridPos(1, 1)},
      workerStarts: const [],
      flood: const Flood(atSeconds: 0, durationSeconds: 50, spreadSeconds: 1),
    );
    // Seal the right shaft's mouth: water may only come down the left.
    s.grid[const GridPos(3, 1)] = CellType.soil;
    runTo(s, 20);
    expect(s.grid.isFlooded(const GridPos(3, 3)), isTrue);
    expect(s.grid.isFlooded(const GridPos(3, 2)), isFalse);
  });

  test('a sealed tunnel keeps the water out of the nest', () {
    final s = sim(atSeconds: 20, workers: [const GridPos(2, 3)]);
    expect(s.orderSeal(const GridPos(3, 2)).ok, isTrue);
    expect(s.inventory[ResourceType.wood], 2);
    expect(s.sealOrders, [const GridPos(3, 2)]);
    runTo(s, 19);
    expect(s.sealed, {const GridPos(3, 2)});
    expect(s.sealOrders, isEmpty);
    runTo(s, 40);
    expect(s.flooded, [const GridPos(3, 1)]);
    expect(s.grid.isWalkable(const GridPos(3, 2)), isTrue, reason: 'walkable');
    expect(s.workerCount, 1);
  });

  test('seal orders explain refusals', () {
    final s = sim(atSeconds: 1);
    expect(s.orderSeal(const GridPos(1, 3)).issues, {PlacementIssue.notTunnel});
    expect(s.orderSeal(const GridPos(30, 3)).issues, {
      PlacementIssue.outOfBounds,
    });
    expect(s.orderSeal(const GridPos(5, 3)).ok, isTrue);
    expect(s.orderSeal(const GridPos(5, 3)).issues, {
      PlacementIssue.alreadyOrdered,
    });
    expect(s.orderSeal(const GridPos(6, 3)).ok, isTrue);
    expect(s.orderSeal(const GridPos(7, 3)).issues, {
      PlacementIssue.cannotAfford,
    });
    runTo(s, 1);
    expect(s.orderSeal(const GridPos(3, 1)).issues, {PlacementIssue.flooded});
    expect(
      s.checkPlacement(StructureType.storage, const GridPos(2, 1)),
      containsAll([PlacementIssue.flooded, PlacementIssue.blocked]),
    );

    final dry = Simulation(
      grid: ColonyGrid.fromRows(map),
      nodes: const [],
      storage: storage,
      workerStarts: const [],
      inventory: const Inventory({ResourceType.wood: 4}),
    );
    expect(dry.orderSeal(const GridPos(5, 3)).issues, {
      PlacementIssue.notAvailable,
    });
    expect(dry.floodPhase, FloodPhase.dry);
  });

  test('ants step out of rising water; trapped ants keep a dry cell', () {
    final s = sim(workers: [const GridPos(4, 3), const GridPos(7, 5)]);
    runTo(s, 8);
    // (4, 3) flooded at 8 s; its ant moved on to dry (5, 3).
    final cells = [
      for (final w in s.snapshot().workers) GridPos(w.x.floor(), w.y.floor()),
    ];
    expect(cells, contains(const GridPos(5, 3)));
    expect(cells.every(s.grid.isWalkable), isTrue);
    runTo(s, 20);
    // Both end up in the dead end: one cell stays dry around them.
    expect(s.workerCount, 2);
    expect(s.grid.isFlooded(const GridPos(7, 5)), isFalse);
    expect(s.grid.isFlooded(const GridPos(7, 4)), isTrue);
  });

  test('water drains after the rain, newest first', () {
    final s = sim(durationSeconds: 10, workers: [const GridPos(1, 3)]);
    runTo(s, 14);
    expect(s.floodPhase, FloodPhase.raining);
    final peak = s.flooded.length;
    runTo(s, 15);
    expect(s.floodPhase, FloodPhase.draining);
    expect(s.flooded.length, lessThan(peak));
    // The entrance flooded first, so it is the last to drain.
    expect(s.flooded, contains(const GridPos(3, 1)));
    runTo(s, 40);
    expect(s.flooded, isEmpty);
    expect(s.floodPhase, FloodPhase.dry);
    expect(s.grid.isWalkable(const GridPos(7, 5)), isTrue);
    expect(s.snapshot().floodPhase, FloodPhase.dry);
  });

  test('the colony recovers and gathers again after a flood', () {
    final level = LevelDefinition.fromJson({
      'id': 'f',
      'name': 'Flood',
      'chapter': 1,
      'map': map,
      'storage': [
        [1, 3],
        [2, 3],
      ],
      'workers': 2,
      'nodes': [
        {
          'type': 'food',
          'pos': [9, 0],
          'amount': 500,
        },
      ],
      'objectives': [
        {'kind': 'survive', 'seconds': 999},
      ],
      'flood': {'atSeconds': 10, 'durationSeconds': 20},
    });
    expect(validateLevel(level), isEmpty);
    final s = level.createSimulation();
    runTo(s, 70);
    final before = s.collected[ResourceType.food];
    runTo(s, 130);
    expect(s.flooded, isEmpty);
    expect(s.collected[ResourceType.food], greaterThan(before));
  });

  test('flooding the nursery loses brood; the queen stays dry', () {
    final level = LevelDefinition.fromJson({
      'id': 'q',
      'name': 'Queen',
      'chapter': 1,
      'map': ['ooo.....', 'ooo.....', 'tt######', 'tt######'],
      'storage': [
        [0, 0],
        [1, 0],
      ],
      'workers': 4,
      'queen': [0, 0],
      'inventory': {'food': 50, 'leaves': 10},
      'structures': ['nursery'],
      'nodes': [
        {
          'type': 'food',
          'pos': [7, 0],
          'amount': 400,
        },
      ],
      'objectives': [
        {'kind': 'population', 'count': 6},
      ],
      'flood': {'atSeconds': 200, 'durationSeconds': 100},
    });
    final s = level.createSimulation();
    expect(s.place(StructureType.nursery, const GridPos(2, 2)).ok, isTrue);
    runTo(s, 199);
    final broodBefore = s.broodCount;
    expect(broodBefore, greaterThan(0));
    var lost = false;
    while (s.tick < 260 * s.config.ticksPerSecond) {
      final n = s.broodCount;
      s.step();
      if (s.broodCount < n) lost = true;
      final wet = s.flooded.toSet();
      for (final b in s.snapshot().brood) {
        expect(wet, isNot(contains(b.cell)));
      }
    }
    expect(lost, isTrue);
    expect(s.grid.isFlooded(const GridPos(0, 0)), isFalse);
    expect(s.queenAlive, isTrue);
  });

  test('same setup gives the same flood', () {
    List<Object?> trace() {
      final s = sim(workers: [const GridPos(1, 3), const GridPos(2, 3)]);
      final out = <Object?>[];
      for (var i = 0; i < 500; i++) {
        s.step();
        out.add(s.snapshot());
      }
      return out;
    }

    expect(trace(), trace());
  });

  test('levels parse flood data and seal commands', () {
    final level = LevelDefinition.fromJson({
      'id': 'f',
      'name': 'Flood',
      'chapter': 1,
      'map': map,
      'storage': [
        [1, 3],
      ],
      'workers': 1,
      'inventory': {'leaves': 3},
      'objectives': [
        {'kind': 'survive', 'seconds': 10},
      ],
      'flood': {
        'atSeconds': 30,
        'durationSeconds': 20,
        'spreadSeconds': 2,
        'sealCost': {'leaves': 3},
      },
      'solution': [
        {
          'seal': [3, 2],
          'atSeconds': 4,
        },
      ],
    });
    final flood = level.flood!;
    expect(flood.spreadSeconds, 2);
    expect(flood.sealCost[ResourceType.leaves], 3);
    final cmd = level.solution.single;
    expect(cmd.seal, isTrue);
    expect(cmd.atSeconds, 4);
    expect(cmd.applyTo(level.createSimulation()), isTrue);
  });

  test('validator checks flood data', () {
    final level = LevelDefinition.fromJson({
      'id': 'f',
      'name': 'Flood',
      'chapter': 1,
      'map': map,
      'storage': [
        [1, 3],
      ],
      'workers': 1,
      'objectives': [
        {'kind': 'survive', 'seconds': 10},
      ],
      'timeLimitSeconds': 40,
      'flood': {
        'atSeconds': 50,
        'durationSeconds': 0,
        'spreadSeconds': 0,
        'sealCost': {'amber': 1},
      },
    });
    final errors = validateLevel(level).join('\n');
    expect(errors, contains('flood: durationSeconds must be positive'));
    expect(errors, contains('flood: spreadSeconds must be positive'));
    expect(errors, contains('flood starts after the time limit'));
    expect(errors, contains('flood: sealCost must not use amber'));
  });

  test('a cave-in clears seals and water in that cell', () {
    final s = Simulation(
      grid: ColonyGrid.fromRows(map),
      nodes: const [],
      storage: storage,
      workerStarts: const [GridPos(2, 3)],
      inventory: const Inventory({ResourceType.wood: 4}),
      caveIns: const [
        CaveIn(atSeconds: 30, cells: [GridPos(3, 2)]),
      ],
      flood: const Flood(atSeconds: 50, durationSeconds: 5),
    );
    expect(s.orderSeal(const GridPos(3, 2)).ok, isTrue);
    runTo(s, 20);
    expect(s.sealed, contains(const GridPos(3, 2)));
    runTo(s, 31);
    expect(s.grid[const GridPos(3, 2)], CellType.soil);
    expect(s.sealed, isEmpty);
  });
}
