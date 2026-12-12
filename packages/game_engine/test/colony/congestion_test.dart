import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Storage at the bottom of a one-wide shaft; food on the surface.
Simulation shaft({required int capacity, bool wide = false}) {
  final column = wide ? '#tt#######' : '#t########';
  return Simulation(
    grid: ColonyGrid.fromRows([
      '..........',
      '..........',
      column,
      column,
      column,
      column,
      '#o########',
    ]),
    nodes: [
      ResourceNode(
        id: 0,
        pos: const GridPos(4, 1),
        type: ResourceType.food,
        amount: 900,
        maxGatherers: 12,
      ),
    ],
    storage: {const GridPos(1, 6)},
    workerStarts: List.filled(12, const GridPos(1, 6)),
    config: SimConfig(tunnelCapacity: capacity),
    priorities: Priorities(const {TaskCategory.gather: 100}),
  );
}

int foodAfter(Simulation sim, int ticks) {
  for (var i = 0; i < ticks; i++) {
    sim.step();
  }
  return sim.inventory[ResourceType.food];
}

void main() {
  bottleneckTests();
  test('a crowded one-wide shaft slows the colony', () {
    final free = foodAfter(shaft(capacity: 99), 900);
    final jammed = foodAfter(shaft(capacity: 2), 900);
    expect(jammed, lessThan(free));
    expect(jammed, greaterThan(0));
  });

  test('a second lane gives back the lost speed', () {
    final narrow = foodAfter(shaft(capacity: 2), 900);
    final wide = foodAfter(shaft(capacity: 2, wide: true), 900);
    expect(wide, greaterThan(narrow));
  });

  test('head-on traffic never deadlocks and is deterministic', () {
    expect(
      foodAfter(shaft(capacity: 1), 900),
      foodAfter(shaft(capacity: 1), 900),
    );
    expect(foodAfter(shaft(capacity: 1), 900), greaterThan(0));
  });
}

void bottleneckTests() {
  test('the snapshot lists the packed shaft cells', () {
    final sim = shaft(capacity: 2);
    for (var i = 0; i < 300; i++) {
      sim.step();
    }
    expect(sim.snapshot().crowded, isNotEmpty);
    final wide = shaft(capacity: 2, wide: true);
    for (var i = 0; i < 300; i++) {
      wide.step();
    }
    expect(wide.snapshot().crowded, isEmpty);
  });
}
