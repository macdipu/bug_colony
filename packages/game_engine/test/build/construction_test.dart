import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Storage room top-left, tunnel along row 2, soil below, rock bottom-right.
Simulation makeSim({Inventory? inventory, int workers = 4}) {
  final grid = ColonyGrid.fromRows([
    'oo########',
    'oo########',
    'tttttt####',
    '##########',
    '##########',
    '#######RRR',
  ]);
  return Simulation(
    grid: grid,
    nodes: const [],
    storage: {
      const GridPos(0, 0),
      const GridPos(1, 0),
      const GridPos(0, 1),
      const GridPos(1, 1),
    },
    workerStarts: [for (var i = 0; i < workers; i++) const GridPos(0, 0)],
    inventory:
        inventory ??
        Inventory.of(const {
          ResourceType.wood: 20,
          ResourceType.leaves: 20,
          ResourceType.food: 20,
        }),
    priorities: Priorities(const {TaskCategory.construct: 100}),
  );
}

void run(Simulation sim, int ticks) {
  for (var i = 0; i < ticks; i++) {
    sim.step();
  }
}

void main() {
  group('dig orders', () {
    test('workers dig ordered soil into tunnel', () {
      final sim = makeSim();
      expect(sim.orderDig(const GridPos(6, 2)).ok, isTrue);
      run(sim, 200);
      expect(sim.grid[const GridPos(6, 2)], CellType.tunnel);
      expect(sim.digOrders, isEmpty);
    });

    test('chained orders open up as neighbours are dug', () {
      final sim = makeSim();
      for (var x = 6; x < 10; x++) {
        sim.orderDig(GridPos(x, 2));
      }
      run(sim, 600);
      for (var x = 6; x < 10; x++) {
        expect(sim.grid[GridPos(x, 2)], CellType.tunnel);
      }
    });

    test('refuses rock, tunnels, duplicates and outside cells', () {
      final sim = makeSim();
      expect(sim.orderDig(const GridPos(8, 5)).issues, {
        PlacementIssue.notSoil,
      });
      expect(sim.orderDig(const GridPos(0, 2)).issues, {
        PlacementIssue.notSoil,
      });
      expect(sim.orderDig(const GridPos(99, 0)).issues, {
        PlacementIssue.outOfBounds,
      });
      sim.orderDig(const GridPos(6, 2));
      expect(sim.orderDig(const GridPos(6, 2)).issues, {
        PlacementIssue.alreadyOrdered,
      });
    });
  });

  group('placement', () {
    test('valid spot next to the tunnel is accepted and spends the cost', () {
      final sim = makeSim();
      final before = sim.inventory;
      final r = sim.place(StructureType.nursery, const GridPos(2, 3));
      expect(r.ok, isTrue);
      expect(r.id, 1);
      expect(sim.inventory, before.spend(StructureType.nursery.cost));
      expect(sim.digOrders, hasLength(4));
    });

    test('explains every reason it refuses', () {
      final sim = makeSim(inventory: Inventory.empty);
      expect(sim.checkPlacement(StructureType.nursery, const GridPos(2, 3)), {
        PlacementIssue.cannotAfford,
      });
      expect(
        sim.checkPlacement(StructureType.nursery, const GridPos(9, 4)),
        containsAll([PlacementIssue.outOfBounds, PlacementIssue.cannotAfford]),
      );
      expect(
        sim.checkPlacement(StructureType.barracks, const GridPos(7, 4)),
        containsAll([PlacementIssue.blocked, PlacementIssue.notConnected]),
      );
      expect(
        sim.checkPlacement(StructureType.nursery, const GridPos(0, 0)),
        contains(PlacementIssue.blocked),
      );
      expect(sim.place(StructureType.nursery, const GridPos(2, 3)).ok, isFalse);
    });

    test('rooms cannot overlap', () {
      final sim = makeSim();
      expect(sim.place(StructureType.nursery, const GridPos(2, 3)).ok, isTrue);
      expect(
        sim.checkPlacement(StructureType.barracks, const GridPos(3, 3)),
        contains(PlacementIssue.blocked),
      );
    });
  });

  group('building', () {
    test('rooms are dug, built and become room cells', () {
      final sim = makeSim();
      final id = sim.place(StructureType.storage, const GridPos(2, 3)).id!;
      run(sim, 1500);
      final s = sim.structures.singleWhere((s) => s.id == id);
      expect(s.complete, isTrue);
      for (final c in s.cells) {
        expect(sim.grid[c], CellType.room);
      }
      // A finished storage room accepts deliveries.
      expect(sim.storage, containsAll(s.cells));
      final view = sim.snapshot().structures.single;
      expect(view.complete, isTrue);
      expect(view.dug, isTrue);
      expect(sim.snapshot().gridRevision, greaterThan(0));
    });

    test('build waits for digging; snapshot shows progress', () {
      final sim = makeSim(workers: 1)
        ..place(StructureType.nursery, const GridPos(2, 3));
      run(sim, 5);
      final early = sim.snapshot().structures.single;
      expect(early.dug, isFalse);
      expect(early.progress, 0);
    });
  });

  group('connectivity', () {
    test('cut-off rooms are reported', () {
      final sim = makeSim()..place(StructureType.nursery, const GridPos(2, 3));
      run(sim, 1500);
      expect(sim.disconnected(), isEmpty);
      // Fill the tunnel between storage and the room.
      sim.grid[const GridPos(0, 2)] = CellType.rock;
      sim.grid[const GridPos(1, 2)] = CellType.rock;
      expect(sim.disconnected(), hasLength(1));
      expect(sim.connected(), isNot(contains(const GridPos(2, 3))));
    });

    test('connectedCells floods only walkable cells from roots', () {
      final grid = ColonyGrid.fromRows(['tt#t']);
      expect(connectedCells(grid, [const GridPos(0, 0)]), {
        const GridPos(0, 0),
        const GridPos(1, 0),
      });
      expect(connectedCells(grid, [const GridPos(2, 0)]), isEmpty);
    });
  });

  test('unreachable construct work falls back to gathering', () {
    final grid = ColonyGrid.fromRows(['oo...', '#####', '###t#']);
    final sim = Simulation(
      grid: grid,
      nodes: [
        ResourceNode(
          id: 1,
          pos: const GridPos(4, 0),
          type: ResourceType.food,
          amount: 10,
        ),
      ],
      storage: {const GridPos(0, 0)},
      workerStarts: const [GridPos(1, 0)],
      priorities: Priorities(const {TaskCategory.construct: 100}),
    );
    // Soil cell (3,1) has a walkable neighbour (3,2) that is not connected.
    expect(sim.orderDig(const GridPos(0, 2)).ok, isTrue);
    run(sim, 300);
    expect(sim.inventory[ResourceType.food], greaterThan(0));
  });

  test('structure types have sane data', () {
    for (final t in StructureType.values) {
      expect(t.width * t.height, greaterThan(0));
      expect(t.cost.total, greaterThan(0));
      expect(t.buildTicks, greaterThan(0));
    }
    final s = Structure(
      id: 1,
      type: StructureType.storage,
      origin: const GridPos(1, 1),
    );
    expect(s.cells, hasLength(9));
    expect(s.progressFraction, 0);
  });
}
