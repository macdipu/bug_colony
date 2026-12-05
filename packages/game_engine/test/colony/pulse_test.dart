import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Storage room left, a long tunnel to food on the right, a cut-off room
/// at the far end and soil to order digs in.
LevelDefinition level({int food = 10, Map<String, Object?>? pulse}) =>
    LevelDefinition.fromJson({
      'id': 'pulse',
      'name': 'Pulse',
      'chapter': 1,
      'map': ['oottttttt.', 'oo######Ro', '########Ro'],
      'storage': [
        [0, 0],
        [1, 0],
      ],
      'workers': 3,
      'inventory': {'food': food},
      'nodes': [
        {
          'type': 'wood',
          'pos': [9, 0],
          'amount': 500,
        },
      ],
      'objectives': [
        {'kind': 'survive', 'seconds': 999},
      ],
      'pulse': ?pulse,
    });

void main() {
  test('fires, costs food, reports reach and stuck work', () {
    final sim = level().createSimulation()
      // Next to the tunnel: reachable.
      ..orderDig(const GridPos(3, 1))
      // Two cells deep: nobody can stand next to it yet.
      ..orderDig(const GridPos(3, 2));
    final result = sim.pulse();
    expect(result.ok, isTrue);
    final report = result.report!;
    expect(sim.inventory[ResourceType.food], 7);
    expect(report.connected, contains(const GridPos(9, 0)));
    expect(report.connected, isNot(contains(const GridPos(3, 1))));
    expect(report.blockedDigs, [const GridPos(3, 2)]);
    expect(report.idleWorkers, 3, reason: 'fired before the first tick');
    expect(report.cutOff, isEmpty);
    expect(sim.lastPulse, report);
  });

  test('cools down, then fires again', () {
    final sim = level().createSimulation();
    expect(sim.pulse().ok, isTrue);
    expect(sim.pulse(), const PulseResult.refused(PulseIssue.coolingDown));
    expect(sim.snapshot().pulseCooldown, 600);
    for (var i = 0; i < 600; i++) {
      sim.step();
    }
    expect(sim.pulseCooldown, 0);
    expect(sim.pulse().ok, isTrue);
  });

  test('needs food', () {
    final sim = level(food: 2).createSimulation();
    expect(sim.pulse(), const PulseResult.refused(PulseIssue.cannotAfford));
    expect(sim.inventory[ResourceType.food], 2);
  });

  test('the boost makes workers deliver sooner', () {
    int ticksToFirstWood({required bool boost}) {
      final sim = level().createSimulation();
      if (boost) sim.pulse();
      var t = 0;
      while (sim.inventory[ResourceType.wood] == 0) {
        sim.step();
        t++;
      }
      return t;
    }

    final plain = ticksToFirstWood(boost: false);
    final boosted = ticksToFirstWood(boost: true);
    expect(boosted, lessThan(plain));
    expect(boosted, greaterThan(plain * 0.55));
  });

  test('boost runs out', () {
    final sim = level().createSimulation()..pulse();
    expect(sim.boostTicksLeft, 150);
    for (var i = 0; i < 150; i++) {
      sim.step();
    }
    expect(sim.boostTicksLeft, 0);
    expect(sim.snapshot().boostTicksLeft, 0);
  });

  test('levels tune the pulse', () {
    final sim = level(
      pulse: {
        'foodCost': 1,
        'cooldownSeconds': 5,
        'boostSeconds': 2,
        'boostPercent': 100,
      },
    ).createSimulation();
    expect(sim.pulse().ok, isTrue);
    expect(sim.inventory[ResourceType.food], 9);
    expect(sim.pulseCooldown, 50);
    expect(sim.boostTicksLeft, 20);
    expect(sim.config.pulseBoostPercent, 100);
  });
}
