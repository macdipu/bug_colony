import 'package:bloc_test/bloc_test.dart';
import 'package:bug_colony/features/game/cubit/build_cubit.dart';
import 'package:bug_colony/features/game/cubit/build_state.dart';
import 'package:bug_colony/features/game/cubit/build_tool.dart';
import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

/// Storage room left, tunnel row 2, soil below, rich colony.
LevelSession session() => LevelSession(
  LevelDefinition.fromJson(const {
    'id': 'build',
    'name': 'Build',
    'chapter': 0,
    'map': ['oo######', 'oo######', 'tttttt##', '########', '#####RR#'],
    'storage': [
      [0, 0],
    ],
    'workers': 1,
    'inventory': {'wood': 50, 'leaves': 50, 'food': 50},
    'structures': ['storage', 'nursery', 'barracks'],
    'objectives': [
      {'kind': 'survive', 'seconds': 3600},
    ],
  }),
);

void main() {
  late SimulationCubit simCubit;
  setUp(() => simCubit = SimulationCubit(session));

  blocTest<BuildCubit, BuildState>(
    'inspect just moves the cursor',
    build: () => BuildCubit(simCubit),
    act: (c) => c.tapCell(const GridPos(1, 1)),
    expect: () => [const BuildState(cursor: GridPos(1, 1))],
  );

  blocTest<BuildCubit, BuildState>(
    'dig orders soil and explains refusals',
    build: () => BuildCubit(simCubit),
    act: (c) => c
      ..selectTool(BuildTool.dig)
      ..tapCell(const GridPos(6, 2))
      ..tapCell(const GridPos(0, 2)),
    expect: () => [
      const BuildState(tool: BuildTool.dig),
      const BuildState(
        tool: BuildTool.dig,
        cursor: GridPos(6, 2),
        message: 'Dig ordered',
      ),
      const BuildState(
        tool: BuildTool.dig,
        cursor: GridPos(0, 2),
        issues: {PlacementIssue.notSoil},
        message: "Can't dig: only soil can be dug",
      ),
    ],
    verify: (_) =>
        expect(simCubit.state.snapshot.digOrders, [const GridPos(6, 2)]),
  );

  blocTest<BuildCubit, BuildState>(
    'room needs a second tap on the same cell to build',
    build: () => BuildCubit(simCubit),
    act: (c) => c
      ..selectTool(BuildTool.nursery)
      ..tapCell(const GridPos(2, 3))
      ..tapCell(const GridPos(2, 3)),
    expect: () => [
      const BuildState(tool: BuildTool.nursery),
      const BuildState(
        tool: BuildTool.nursery,
        cursor: GridPos(2, 3),
        message: 'Tap again to build nursery',
      ),
      const BuildState(tool: BuildTool.nursery, message: 'Nursery placed'),
    ],
    verify: (_) => expect(simCubit.state.snapshot.structures, hasLength(1)),
  );

  blocTest<BuildCubit, BuildState>(
    'invalid spot shows reasons and never places',
    build: () => BuildCubit(simCubit),
    act: (c) => c
      ..selectTool(BuildTool.barracks)
      ..tapCell(const GridPos(5, 3))
      ..tapCell(const GridPos(5, 3)),
    skip: 1,
    // The second tap re-shows the same refusal, so only one state.
    expect: () => [
      isA<BuildState>()
          .having((s) => s.issues, 'issues', contains(PlacementIssue.blocked))
          .having((s) => s.previewing, 'previewing', isTrue)
          .having((s) => s.message, 'message', startsWith("Can't build")),
    ],
    verify: (_) => expect(simCubit.state.snapshot.structures, isEmpty),
  );

  blocTest<BuildCubit, BuildState>(
    'tapping off the map clears the cursor',
    build: () => BuildCubit(simCubit),
    act: (c) => c
      ..tapCell(const GridPos(1, 1))
      ..tapCell(null),
    expect: () => [const BuildState(cursor: GridPos(1, 1)), const BuildState()],
  );

  floodMain();

  test('describe lists issues in a fixed order', () {
    expect(
      BuildCubit.describe({
        PlacementIssue.cannotAfford,
        PlacementIssue.outOfBounds,
      }),
      'off the map, not enough resources',
    );
    for (final t in StructureType.values) {
      expect(BuildCubit.label(t), isNotEmpty);
    }
  });
}

void floodMain() {
  blocTest<BuildCubit, BuildState>(
    'seal orders a tunnel and explains refusals',
    build: () => BuildCubit(
      SimulationCubit(
        () => LevelSession(
          LevelDefinition.fromJson(const {
            'id': 'rain',
            'name': 'Rain',
            'chapter': 0,
            'map': ['....', 'oot#', '####'],
            'storage': [
              [0, 1],
            ],
            'workers': 1,
            'inventory': {'wood': 10},
            'objectives': [
              {'kind': 'survive', 'seconds': 3600},
            ],
            'flood': {'atSeconds': 600, 'durationSeconds': 10},
          }),
        ),
      ),
    ),
    act: (c) => c
      ..selectTool(BuildTool.seal)
      ..tapCell(const GridPos(2, 1))
      ..tapCell(const GridPos(0, 1)),
    expect: () => [
      const BuildState(tool: BuildTool.seal),
      const BuildState(
        tool: BuildTool.seal,
        cursor: GridPos(2, 1),
        message: 'Seal ordered',
      ),
      const BuildState(
        tool: BuildTool.seal,
        cursor: GridPos(0, 1),
        issues: {PlacementIssue.notTunnel},
        message: "Can't seal: only tunnels can be sealed",
      ),
    ],
  );
}
