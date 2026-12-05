import 'package:equatable/equatable.dart';
import 'package:game_engine/src/resources/inventory.dart';
import 'package:game_engine/src/resources/resource_type.dart';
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

  @override
  List<Object?> get props => [id, x, y, nextX, nextY, state, carrying];
}

/// Everything the UI needs from one simulation tick.
class SimSnapshot extends Equatable {
  const SimSnapshot({
    required this.tick,
    required this.inventory,
    required this.workers,
    required this.nodeAmounts,
  });

  final int tick;
  final Inventory inventory;
  final List<WorkerView> workers;

  /// Remaining amount per resource node id.
  final Map<int, int> nodeAmounts;

  @override
  List<Object?> get props => [tick, inventory, workers, nodeAmounts];
}
