import 'package:bloc/bloc.dart';
import 'package:bug_colony/features/game/cubit/build_state.dart';
import 'package:bug_colony/features/game/cubit/build_tool.dart';
import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:game_engine/game_engine.dart';

/// Turns map taps into player commands for the selected tool.
///
/// Rooms use tap-to-preview, tap-again-to-confirm: the first tap shows the
/// footprint and any problems, a second tap on the same cell places it.
class BuildCubit extends Cubit<BuildState> {
  BuildCubit(this._sim) : super(const BuildState());

  final SimulationCubit _sim;

  void selectTool(BuildTool tool) => emit(BuildState(tool: tool));

  void tapCell(GridPos? cell) {
    if (cell == null) {
      emit(BuildState(tool: state.tool));
      return;
    }
    final structure = state.tool.structure;
    switch (state.tool) {
      case BuildTool.inspect:
        emit(BuildState(cursor: cell));
      case BuildTool.dig:
        final r = _sim.orderDig(cell);
        emit(
          BuildState(
            tool: BuildTool.dig,
            cursor: cell,
            issues: r.issues,
            message: r.ok ? 'Dig ordered' : "Can't dig: ${describe(r.issues)}",
          ),
        );
      case BuildTool.seal:
        final r = _sim.orderSeal(cell);
        emit(
          BuildState(
            tool: BuildTool.seal,
            cursor: cell,
            issues: r.issues,
            message: r.ok
                ? 'Seal ordered'
                : "Can't seal: ${describe(r.issues)}",
          ),
        );
      case BuildTool.storage:
      case BuildTool.nursery:
      case BuildTool.barracks:
      case BuildTool.queenChamber:
        if (state.cursor == cell && state.issues.isEmpty) {
          final r = _sim.place(structure!, cell);
          emit(
            BuildState(
              tool: state.tool,
              issues: r.issues,
              message: r.ok
                  ? '${label(structure)} placed'
                  : "Can't build: ${describe(r.issues)}",
            ),
          );
          return;
        }
        final issues = _sim.checkPlacement(structure!, cell);
        emit(
          BuildState(
            tool: state.tool,
            cursor: cell,
            issues: issues,
            message: issues.isEmpty
                ? 'Tap again to build ${label(structure).toLowerCase()}'
                : "Can't build: ${describe(issues)}",
          ),
        );
    }
  }

  static String label(StructureType t) => switch (t) {
    StructureType.storage => 'Storage',
    StructureType.nursery => 'Nursery',
    StructureType.barracks => 'Barracks',
    StructureType.queenChamber => 'Queen chamber',
  };

  static String describe(Set<PlacementIssue> issues) => [
    for (final i in PlacementIssue.values)
      if (issues.contains(i))
        switch (i) {
          PlacementIssue.outOfBounds => 'off the map',
          PlacementIssue.blocked => 'space is blocked',
          PlacementIssue.notConnected => 'not connected to the colony',
          PlacementIssue.cannotAfford => 'not enough resources',
          PlacementIssue.notSoil => 'only soil can be dug',
          PlacementIssue.alreadyOrdered => 'already ordered',
          PlacementIssue.notAvailable => 'not available in this level',
          PlacementIssue.flooded => 'under water',
          PlacementIssue.notTunnel => 'only tunnels can be sealed',
        },
  ].join(', ');
}
