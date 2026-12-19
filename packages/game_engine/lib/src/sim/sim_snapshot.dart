import 'package:equatable/equatable.dart';
import 'package:game_engine/src/build/structure_type.dart';
import 'package:game_engine/src/colony/brood.dart';
import 'package:game_engine/src/colony/flood.dart';
import 'package:game_engine/src/colony/predator.dart';
import 'package:game_engine/src/grid/grid_pos.dart';
import 'package:game_engine/src/resources/inventory.dart';
import 'package:game_engine/src/resources/resource_type.dart';
import 'package:game_engine/src/tasks/task_category.dart';
import 'package:game_engine/src/workers/worker_state.dart';

/// Read-only worker state for rendering.
class WorkerView extends Equatable {
  const WorkerView({
    required this.id,
    required this.x,
    required this.y,
    required this.nextX,
    required this.nextY,
    required this.state,
    required this.carrying,
    this.category,
  });

  final int id;

  /// Position in cell units (cell centre = .5) at this tick.
  final double x;
  final double y;

  /// Position one tick later if nothing changes, so the renderer can
  /// interpolate smoothly between ticks.
  final double nextX;
  final double nextY;

  final WorkerState state;
  final ResourceType? carrying;

  /// Task category the worker is on, or null when idle. Defenders render
  /// as soldiers.
  final TaskCategory? category;

  @override
  List<Object?> get props => [
    id,
    x,
    y,
    nextX,
    nextY,
    state,
    carrying,
    category,
  ];
}

/// Read-only structure state for rendering and the HUD.
class StructureView extends Equatable {
  const StructureView({
    required this.id,
    required this.type,
    required this.origin,
    required this.progress,
    required this.dug,
  });

  final int id;
  final StructureType type;
  final GridPos origin;

  /// Build progress 0..1 (after digging).
  final double progress;

  /// True once every cell is dug out.
  final bool dug;

  bool get complete => progress >= 1;

  @override
  List<Object?> get props => [id, type, origin, progress, dug];
}

/// Read-only predator for rendering.
class PredatorView extends Equatable {
  const PredatorView({
    required this.id,
    required this.x,
    required this.y,
    required this.nextX,
    required this.nextY,
    required this.state,
    required this.health,
  });

  final int id;
  final double x;
  final double y;
  final double nextX;
  final double nextY;
  final PredatorState state;

  /// Remaining health, 0 to 1.
  final double health;

  @override
  List<Object?> get props => [id, x, y, nextX, nextY, state, health];
}

/// Read-only egg, larva or pupa for rendering.
class BroodView extends Equatable {
  const BroodView({
    required this.id,
    required this.cell,
    required this.stage,
    required this.fed,
  });

  final int id;
  final GridPos cell;
  final BroodStage stage;
  final int fed;

  @override
  List<Object?> get props => [id, cell, stage, fed];
}

/// Everything the UI needs from one simulation tick.
class SimSnapshot extends Equatable {
  const SimSnapshot({
    required this.tick,
    required this.inventory,
    required this.workers,
    required this.nodeAmounts,
    this.gridRevision = 0,
    this.digOrders = const [],
    this.structures = const [],
    this.queen,
    this.brood = const [],
    this.predators = const [],
    this.pulseCooldown = 0,
    this.boostTicksLeft = 0,
    this.flooded = const [],
    this.sealed = const [],
    this.sealOrders = const [],
    this.floodPhase = FloodPhase.dry,
    this.guardEntrance,
    this.crowded = const [],
    this.fogCells = const [],
  });

  final int tick;
  final Inventory inventory;
  final List<WorkerView> workers;

  /// Remaining amount per resource node id.
  final Map<int, int> nodeAmounts;

  /// Bumps when cells change, so the renderer knows to rebuild terrain.
  final int gridRevision;

  final List<GridPos> digOrders;
  final List<StructureView> structures;

  /// Queen's cell, null in levels without one.
  final GridPos? queen;
  final List<BroodView> brood;

  /// Predators on the map (spawned, not dead or gone).
  final List<PredatorView> predators;

  /// Ticks until the Colony Pulse is ready; 0 when ready.
  final int pulseCooldown;

  /// Ticks of pulse speed boost left.
  final int boostTicksLeft;

  /// Cells under water (M9.1).
  final List<GridPos> flooded;

  /// Tunnel cells sealed against water, and seal orders not yet done.
  final List<GridPos> sealed;
  final List<GridPos> sealOrders;

  final FloodPhase floodPhase;

  /// Entrance the next predator will use, while defenders wait there.
  final GridPos? guardEntrance;

  /// One-wide tunnel cells packed with ants: where traffic slows (M9.5).
  final List<GridPos> crowded;

  /// Cells still hidden by fog (M9.7); empty on levels without fog.
  final List<GridPos> fogCells;

  @override
  List<Object?> get props => [
    tick,
    inventory,
    workers,
    nodeAmounts,
    gridRevision,
    digOrders,
    structures,
    queen,
    brood,
    predators,
    pulseCooldown,
    boostTicksLeft,
    flooded,
    sealed,
    sealOrders,
    floodPhase,
    guardEntrance,
    crowded,
    fogCells,
  ];
}
