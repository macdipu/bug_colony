import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Surface strip; the right part (x 8..11) is fogged and holds a cache.
LevelDefinition foggy({
  Map<String, int> priorities = const {},
  bool cache = true,
}) => LevelDefinition.fromJson({
  'id': 'f',
  'name': 'Fog',
  'chapter': 1,
  'map': ['oo..........', 'oo..........', '############'],
  'storage': [
    [0, 0],
    [1, 0],
  ],
  'workers': 6,
  'inventory': {'food': 0},
  'nodes': [
    {
      'type': 'food',
      'pos': [3, 0],
      'amount': 100,
    },
    if (cache)
      {
        'type': 'food',
        'pos': [10, 1],
        'amount': 100,
      },
  ],
  'fog': {
    'radius': 2,
    'regions': [
      [8, 0, 11, 1],
    ],
  },
  'objectives': [
    {'kind': 'collect', 'resource': 'food', 'amount': 150},
  ],
});

void main() {
  test('fog hides the region until ants come close', () {
    final sim = foggy().createSimulation();
    expect(sim.fogCells, hasLength(8));
    expect(sim.snapshot().fogCells, hasLength(8));
  });

  test('the Explore share walks ants out and lifts the fog', () {
    final sim = foggy().createSimulation();
    expect(
      sim.priorities[TaskCategory.explore],
      greaterThan(0),
      reason: 'fog levels start with some explorers',
    );
    for (var i = 0; i < 1500 && sim.fogCells.isNotEmpty; i++) {
      sim.step();
    }
    expect(sim.fogCells, isEmpty);
  });

  test('the cache can be gathered once it is revealed', () {
    final sim = foggy().createSimulation();
    for (var i = 0; i < 4000; i++) {
      sim.step();
    }
    expect(sim.inventory[ResourceType.food], greaterThan(100));
  });

  test('the cache stays untouched while it is hidden', () {
    final sim = foggy().createSimulation();
    for (var i = 0; i < 20; i++) {
      sim.step();
    }
    expect(sim.fogCells, isNotEmpty);
    expect(sim.snapshot().nodeAmounts[1], 100);
  });

  test('levels without fog are untouched', () {
    final sim = LevelDefinition.fromJson({
      'id': 'n',
      'name': 'N',
      'chapter': 1,
      'map': ['o.'],
      'storage': [
        [0, 0],
      ],
      'workers': 1,
      'objectives': [
        {'kind': 'survive', 'seconds': 5},
      ],
    }).createSimulation();
    expect(sim.fogCells, isEmpty);
    expect(sim.priorities[TaskCategory.explore], 0);
  });

  test('the validator rejects a fog region outside the map', () {
    final bad = LevelDefinition.fromJson({
      'id': 'b',
      'name': 'B',
      'chapter': 1,
      'map': ['o.'],
      'storage': [
        [0, 0],
      ],
      'workers': 1,
      'fog': {
        'regions': [
          [0, 0, 5, 5],
        ],
      },
      'objectives': [
        {'kind': 'survive', 'seconds': 5},
      ],
    });
    expect(validateLevel(bad), contains('fog region 1 is outside the map'));
  });
}
