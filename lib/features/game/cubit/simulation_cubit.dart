import 'package:bloc/bloc.dart';
import 'package:bug_colony/features/game/cubit/simulation_state.dart';
import 'package:game_engine/game_engine.dart';

/// Owns the engine [Simulation] (ADR-0001: rules in game_engine, the cubit
/// orchestrates). The Flame game calls [advance] every frame; the cubit
/// emits only when a tick actually ran (10 Hz), not every frame.
class SimulationCubit extends Cubit<SimulationState> {
  factory SimulationCubit(Simulation Function() factory) =>
      SimulationCubit._(factory, factory());

  SimulationCubit._(this._factory, Simulation sim)
    : _sim = sim,
      super(
        SimulationState(snapshot: sim.snapshot(), priorities: sim.priorities),
      );

  final Simulation Function() _factory;
  Simulation _sim;

  ColonyGrid get grid => _sim.grid;
  List<ResourceNode> get nodes => _sim.nodes;

  /// Fraction of the next tick already elapsed, for smooth rendering.
  double get alpha => _sim.alpha;

  void advance(double dt) {
    if (state.paused) return;
    if (_sim.advance(dt) > 0) {
      emit(state.copyWith(snapshot: _sim.snapshot()));
    }
  }

  void setShare(TaskCategory category, int value, Set<TaskCategory> among) {
    final p = state.priorities.withShare(category, value, among: among);
    _sim.priorities = p;
    emit(state.copyWith(priorities: p));
  }

  /// Player command: dig a soil cell.
  PlacementResult orderDig(GridPos cell) => _command(() => _sim.orderDig(cell));

  /// Player command: place a room with its top-left cell at [origin].
  PlacementResult place(StructureType type, GridPos origin) =>
      _command(() => _sim.place(type, origin));

  /// Placement issues without placing (for the preview).
  Set<PlacementIssue> checkPlacement(StructureType type, GridPos origin) =>
      _sim.checkPlacement(type, origin);

  PlacementResult _command(PlacementResult Function() run) {
    final result = run();
    if (result.ok) emit(state.copyWith(snapshot: _sim.snapshot()));
    return result;
  }

  void togglePause() => emit(state.copyWith(paused: !state.paused));

  /// Rebuilds the simulation from the factory (new worker count, restart).
  void restart(Simulation Function() factory) {
    _sim = factory()..priorities = state.priorities;
    emit(state.copyWith(snapshot: _sim.snapshot()));
  }

  /// Restarts with the original factory.
  void reset() => restart(_factory);
}
