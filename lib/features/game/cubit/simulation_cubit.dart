import 'package:bloc/bloc.dart';
import 'package:bug_colony/features/game/cubit/simulation_state.dart';
import 'package:game_engine/game_engine.dart';

/// Owns one level attempt ([LevelSession]: simulation + win/lose rules).
/// ADR-0001: rules live in game_engine, the cubit orchestrates. The Flame
/// game calls [advance] every frame; the cubit emits only when a tick ran
/// (10 Hz), not every frame.
class SimulationCubit extends Cubit<SimulationState> {
  factory SimulationCubit(LevelSession Function() factory) =>
      SimulationCubit._(factory, factory());

  SimulationCubit._(this._factory, LevelSession session)
    : _session = session,
      super(_stateOf(session, session.simulation.priorities));

  final LevelSession Function() _factory;
  LevelSession _session;

  static SimulationState _stateOf(LevelSession s, Priorities priorities) =>
      SimulationState(
        snapshot: s.simulation.snapshot(),
        priorities: priorities,
        primary: s.primary,
        optional: s.optional,
        outcome: s.outcome,
        seconds: s.simulation.seconds,
        supplyUsed: s.simulation.supplyUsed,
        advice: adviceFor(s),
      );

  Simulation get _sim => _session.simulation;
  LevelDefinition get level => _session.level;
  ColonyGrid get grid => _sim.grid;
  List<ResourceNode> get nodes => _sim.nodes;

  /// Fraction of the next tick already elapsed, for smooth rendering.
  double get alpha => _sim.alpha;

  /// Game speed from settings (1x, 1.5x, 2x).
  double speed = 1;

  void advance(double dt) {
    if (state.paused) return;
    if (_session.advance(dt * speed) > 0) _emitSim();
  }

  void _emitSim() => emit(
    state.copyWith(
      snapshot: _sim.snapshot(),
      primary: _session.primary,
      optional: _session.optional,
      outcome: _session.outcome,
      seconds: _sim.seconds,
      advice: () => adviceFor(_session),
    ),
  );

  void setShare(TaskCategory category, int value, Set<TaskCategory> among) {
    final p = state.priorities.withShare(category, value, among: among);
    _sim.priorities = p;
    emit(state.copyWith(priorities: p, advice: () => adviceFor(_session)));
  }

  /// Player command: dig a soil cell.
  PlacementResult orderDig(GridPos cell) => _command(() => _sim.orderDig(cell));

  /// Player command: seal a tunnel cell against rain (M9.1).
  PlacementResult orderSeal(GridPos cell) =>
      _command(() => _sim.orderSeal(cell));

  /// Player command: place a room with its top-left cell at [origin].
  PlacementResult place(StructureType type, GridPos origin) =>
      _command(() => _sim.place(type, origin));

  /// Placement issues without placing (for the preview).
  Set<PlacementIssue> checkPlacement(StructureType type, GridPos origin) =>
      _sim.checkPlacement(type, origin);

  PlacementResult _command(PlacementResult Function() run) {
    final result = run();
    if (result.ok) _emitSim();
    return result;
  }

  /// Player command: Colony Pulse.
  PulseResult pulse() {
    final result = _sim.pulse();
    if (result.ok) {
      _emitSim();
      emit(state.copyWith(lastPulse: result.report));
    }
    return result;
  }

  /// Grants the supply drop after a completed rewarded ad. Returns false
  /// if this attempt already used it.
  bool supplyDrop() {
    final ok = _sim.supplyDrop();
    if (ok) {
      _emitSim();
      emit(state.copyWith(supplyUsed: true));
    }
    return ok;
  }

  /// Food the supply drop gives in this level.
  int get supplyFood => _sim.config.supplyFood;

  /// Food the pulse costs in this level.
  int get pulseFoodCost => _sim.config.pulseFoodCost;

  int get ticksPerSecond => _sim.config.ticksPerSecond;

  void togglePause() => emit(state.copyWith(paused: !state.paused));

  /// Starts a new attempt from [factory] (another level or worker count).
  void restart(LevelSession Function() factory) {
    _session = factory();
    _sim.priorities = state.priorities;
    emit(_stateOf(_session, state.priorities));
  }

  /// Retries the current level from the start.
  void reset() => restart(_factory);
}
