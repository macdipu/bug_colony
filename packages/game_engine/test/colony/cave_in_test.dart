import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Storage left, tunnel to food on the right, soil above and below.
LevelDefinition level(List<Object> caveIns, {int? limit}) =>
    LevelDefinition.fromJson({
      'id': 'c',
      'name': 'Cave',
      'chapter': 1,
      'map': ['##########', 'oottttttt.', '##########'],
      'storage': [
        [0, 1],
        [1, 1],
      ],
      'workers': 2,
      'nodes': [
        {
          'type': 'food',
          'pos': [9, 1],
          'amount': 500,
        },
      ],
      'objectives': [
        {'kind': 'survive', 'seconds': 999},
      ],
      'caveIns': caveIns,
      'timeLimitSeconds': ?limit,
    });

void main() {
  test('tunnels fill with soil at the set time and cut the route', () {
    final sim = level([
      {
        'atSeconds': 10,
        'cells': [
          [5, 1],
        ],
      },
    ]).createSimulation();
    for (var i = 0; i < 99; i++) {
      sim.step();
    }
    expect(sim.grid[const GridPos(5, 1)], CellType.tunnel);
    sim.step();
    expect(sim.grid[const GridPos(5, 1)], CellType.soil);
    for (final w in sim.snapshot().workers) {
      expect(
        w.x.floor() != 5 || w.y.floor() != 1,
        isTrue,
        reason: 'no ant buried',
      );
    }
    final before = sim.collected[ResourceType.food];
    for (var i = 0; i < 600; i++) {
      sim.step();
    }
    // At most the loads already past the cave-in get home.
    expect(sim.collected[ResourceType.food], lessThanOrEqualTo(before + 4));
    // Re-digging opens it again.
    expect(sim.orderDig(const GridPos(5, 1)).ok, isTrue);
    for (var i = 0; i < 600; i++) {
      sim.step();
    }
    expect(sim.grid[const GridPos(5, 1)], CellType.tunnel);
  });

  test('only tunnels collapse; rooms are left alone', () {
    final sim = level([
      {
        'atSeconds': 0,
        'cells': [
          [1, 1],
          [2, 1],
        ],
      },
    ]).createSimulation()..step();
    expect(sim.grid[const GridPos(1, 1)], CellType.room);
    expect(sim.grid[const GridPos(2, 1)], CellType.soil);
  });

  test('an ant inside a collapsing cell steps out', () {
    final sim = level([
      {
        'atSeconds': 1,
        'cells': [
          [3, 1],
        ],
      },
    ]).createSimulation();
    // Walk until an ant stands in (3, 1) right before the collapse tick.
    var ticks = 0;
    while (ticks < 9) {
      sim.step();
      ticks++;
    }
    sim.step();
    expect(sim.grid[const GridPos(3, 1)], CellType.soil);
    for (final w in sim.snapshot().workers) {
      final cell = GridPos(w.x.floor(), w.y.floor());
      expect(sim.grid.isWalkable(cell), isTrue, reason: '$cell');
    }
  });

  test('validator checks cells and timing', () {
    final errors = validateLevel(
      level([
        {
          'atSeconds': 50,
          'cells': [
            [0, 0],
          ],
        },
      ], limit: 40),
    ).join('\n');
    expect(errors, contains('cave-in 1: (0, 0) is not a tunnel'));
    expect(errors, contains('cave-in 1 happens after the time limit'));
  });
}
