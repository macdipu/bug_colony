import 'package:game_engine/src/grid/grid_pos.dart';
import 'package:game_engine/src/resources/resource_type.dart';
import 'package:game_engine/src/tasks/task_category.dart';
import 'package:game_engine/src/workers/worker_state.dart';

/// Mutable worker state owned by the simulation. Outside code reads
/// `WorkerView` snapshots instead.
class Worker {
  Worker({required this.id, required this.cell});

  final int id;

  /// Cell the worker last fully entered.
  GridPos cell;

  WorkerState state = WorkerState.idle;
  TaskCategory? category;

  /// Resource node the worker serves, for gather tasks.
  int? nodeId;

  /// Soil cell being dug, for dig tasks.
  GridPos? digCell;

  /// Tunnel cell being sealed against water, for seal tasks.
  GridPos? sealCell;

  /// Structure being built, for build tasks.
  int? structureId;

  /// Larva being fed, for nursery tasks.
  int? broodId;

  /// Predator being fought, for defend tasks.
  int? predatorId;

  /// Entrance being guarded before a predator arrives.
  GridPos? guardCell;

  List<GridPos> path = const [];

  /// Index in [path] of the next cell to enter.
  int pathIndex = 0;

  /// Ticks spent moving toward `path[pathIndex]`.
  int moveTicks = 0;

  /// Ticks left in the current [WorkerState.working] action.
  int workTicks = 0;

  ResourceType? carrying;
  int carryAmount = 0;

  bool get moving => pathIndex < path.length;

  GridPos? get nextCell => moving ? path[pathIndex] : null;

  void setPath(List<GridPos> newPath) {
    path = newPath;
    // path[0] is the current cell.
    pathIndex = newPath.length > 1 ? 1 : newPath.length;
    moveTicks = 0;
  }

  void clearTask() {
    state = WorkerState.idle;
    category = null;
    nodeId = null;
    digCell = null;
    sealCell = null;
    structureId = null;
    broodId = null;
    predatorId = null;
    guardCell = null;
    path = const [];
    pathIndex = 0;
    moveTicks = 0;
    workTicks = 0;
  }
}
