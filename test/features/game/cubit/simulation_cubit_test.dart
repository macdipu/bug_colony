import 'package:bloc_test/bloc_test.dart';
import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/cubit/simulation_state.dart';
import 'package:bug_colony/features/game/level/prototype_level.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  SimulationCubit build() =>
      SimulationCubit(() => PrototypeLevel.session(workers: 4));

  test('starts at tick 0 with standard priorities', () {
    final cubit = build();
    expect(cubit.state.snapshot.tick, 0);
    expect(cubit.state.priorities, Priorities.standard());
    expect(cubit.state.snapshot.workers, hasLength(4));
  });

  blocTest<SimulationCubit, SimulationState>(
    'emits only when a tick runs',
    build: build,
    act: (c) => c
      ..advance(0.05) // half a tick: nothing
      ..advance(0.05) // completes tick 1
      ..advance(0.2), // ticks 2-3, one emit
    verify: (c) => expect(c.state.snapshot.tick, 3),
    expect: () => [
      isA<SimulationState>().having((s) => s.snapshot.tick, 'tick', 1),
      isA<SimulationState>().having((s) => s.snapshot.tick, 'tick', 3),
    ],
  );

  blocTest<SimulationCubit, SimulationState>(
    'setShare rescales priorities',
    build: build,
    act: (c) => c.setShare(TaskCategory.gather, 80, {
      TaskCategory.gather,
      TaskCategory.construct,
      TaskCategory.defend,
      TaskCategory.nursery,
    }),
    expect: () => [
      isA<SimulationState>().having(
        (s) => s.priorities[TaskCategory.gather],
        'gather',
        80,
      ),
    ],
  );

  blocTest<SimulationCubit, SimulationState>(
    'paused cubit does not tick; unpause resumes',
    build: build,
    act: (c) => c
      ..togglePause()
      ..advance(1)
      ..togglePause()
      ..advance(0.1),
    verify: (c) => expect(c.state.snapshot.tick, 1),
  );

  test('restart swaps the simulation and keeps priorities', () {
    final cubit = build()
      ..setShare(TaskCategory.gather, 70, {
        TaskCategory.gather,
        TaskCategory.defend,
      })
      ..advance(1)
      ..restart(() => PrototypeLevel.session(workers: 9));
    expect(cubit.state.snapshot.tick, 0);
    expect(cubit.state.snapshot.workers, hasLength(9));
    expect(cubit.state.priorities[TaskCategory.gather], 70);
    cubit.reset();
    expect(cubit.state.snapshot.workers, hasLength(4));
    expect(cubit.alpha, 0);
    expect(cubit.nodes, isNotEmpty);
  });

  test('workers bring resources home within a minute of game time', () {
    final cubit = SimulationCubit(PrototypeLevel.session);
    for (var i = 0; i < 600; i++) {
      cubit.advance(0.1);
    }
    expect(cubit.state.snapshot.inventory.total, greaterThan(0));
  });

  test('pulse spends food, stores the report and then cools down', () {
    final cubit = build();
    final food = cubit.state.snapshot.inventory[ResourceType.food];
    final result = cubit.pulse();
    expect(result.ok, isTrue);
    expect(cubit.state.lastPulse, result.report);
    expect(
      cubit.state.snapshot.inventory[ResourceType.food],
      food - cubit.pulseFoodCost,
    );
    expect(cubit.state.snapshot.pulseCooldown, greaterThan(0));
    expect(cubit.pulse().issue, PulseIssue.coolingDown);
    expect(cubit.ticksPerSecond, 10);
  });

  test('supply drop adds food once and resets on restart', () {
    final cubit = build();
    final before = cubit.state.snapshot.inventory[ResourceType.food];
    expect(cubit.state.supplyUsed, isFalse);
    expect(cubit.supplyDrop(), isTrue);
    expect(cubit.state.supplyUsed, isTrue);
    expect(
      cubit.state.snapshot.inventory[ResourceType.food],
      before + cubit.supplyFood,
    );
    expect(cubit.supplyDrop(), isFalse);
    cubit.reset();
    expect(cubit.state.supplyUsed, isFalse, reason: 'a new attempt');
  });

  test('game speed scales simulated time', () {
    final cubit = build()
      ..speed = 2
      ..advance(0.1);
    expect(cubit.state.snapshot.tick, 2);
  });
}
