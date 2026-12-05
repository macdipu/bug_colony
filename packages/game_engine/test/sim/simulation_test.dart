import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Surface strip with food on the right and a storage room on the left.
Simulation makeSim({int workers = 3, int food = 20, int seed = 1}) {
  final grid = ColonyGrid.fromRows(['oo.......', 'oo.......', '####t####']);
  return Simulation(
    grid: grid,
    nodes: [
      ResourceNode(
        id: 1,
        pos: const GridPos(8, 0),
        type: ResourceType.food,
        amount: food,
      ),
    ],
    storage: {
      const GridPos(0, 0),
      const GridPos(1, 0),
      const GridPos(0, 1),
      const GridPos(1, 1),
    },
    workerStarts: [for (var i = 0; i < workers; i++) GridPos(1, i % 2)],
    seed: seed,
  );
}

void main() {
  test('workers gather food and deliver it to storage', () {
    final sim = makeSim();
    for (var i = 0; i < 400; i++) {
      sim.step();
    }
    expect(sim.inventory[ResourceType.food], greaterThan(0));
    expect(
      sim.inventory[ResourceType.food] + sim.nodes.first.amount,
      lessThanOrEqualTo(20),
    );
  });

  test('all food ends in storage and workers go idle', () {
    final sim = makeSim(food: 10);
    for (var i = 0; i < 2000; i++) {
      sim.step();
    }
    expect(sim.inventory[ResourceType.food], 10);
    expect(sim.nodes.first.depleted, isTrue);
    expect(
      sim.snapshot().workers.every((w) => w.state == WorkerState.idle),
      isTrue,
    );
  });

  test('same seed and steps give identical snapshots', () {
    final a = makeSim(workers: 5, seed: 7);
    final b = makeSim(workers: 5, seed: 7);
    for (var i = 0; i < 300; i++) {
      a.step();
      b.step();
      expect(a.snapshot(), b.snapshot());
    }
  });

  test('a node never has more gatherers than allowed', () {
    final sim = makeSim(workers: 8, food: 1000);
    for (var i = 0; i < 200; i++) {
      sim.step();
      final active = sim.snapshot().workers.where(
        (w) => w.state != WorkerState.idle,
      );
      expect(active.length, lessThanOrEqualTo(3));
    }
  });

  test(
    'priorities with no gather share still use idle hands for gathering',
    () {
      // Only gather has work, so its share expands to everyone (§7.3).
      final sim = makeSim(workers: 2)
        ..priorities = Priorities(const {TaskCategory.defend: 100});
      for (var i = 0; i < 400; i++) {
        sim.step();
      }
      expect(sim.inventory[ResourceType.food], greaterThan(0));
    },
  );

  test('snapshot positions interpolate along the path', () {
    // Tick 1 assigns, tick 2 is the first move.
    final sim = makeSim(workers: 1)
      ..step()
      ..step();
    final w = sim.snapshot().workers.single;
    expect(w.state, WorkerState.toTask);
    expect(w.nextX, greaterThan(w.x));
    expect(w.x, greaterThan(1.5));
  });

  test('advance runs fixed ticks and caps catch-up', () {
    final sim = makeSim();
    expect(sim.advance(0.25), 2);
    expect(sim.alpha, closeTo(0.5, 1e-9));
    expect(sim.advance(10), 5);
    expect(sim.tick, 7);
  });

  test('a blocked route makes workers drop the job and re-plan', () {
    final sim = makeSim(workers: 1, food: 50);
    for (var i = 0; i < 6; i++) {
      sim.step();
    }
    // Wall off the food.
    for (var y = 0; y < 2; y++) {
      sim.grid[GridPos(5, y)] = CellType.rock;
    }
    for (var i = 0; i < 60; i++) {
      sim.step();
    }
    final w = sim.snapshot().workers.single;
    expect(w.state, WorkerState.idle);
    expect(sim.inventory.total, 0);
  });

  test('rejects workers placed in solid cells', () {
    expect(
      () => Simulation(
        grid: ColonyGrid.fromRows(['#.']),
        nodes: const [],
        storage: const {},
        workerStarts: const [GridPos(0, 0)],
      ),
      throwsArgumentError,
    );
  });

  test('supply drop adds food once per level', () {
    final sim = makeSim();
    final before = sim.inventory[ResourceType.food];
    expect(sim.supplyUsed, isFalse);
    expect(sim.supplyDrop(), isTrue);
    expect(sim.inventory[ResourceType.food], before + sim.config.supplyFood);
    expect(sim.supplyUsed, isTrue);
    expect(sim.supplyDrop(), isFalse, reason: 'only once');
    expect(sim.inventory[ResourceType.food], before + sim.config.supplyFood);
  });
}
