import 'package:game_engine/src/grid/colony_grid.dart';
import 'package:game_engine/src/grid/grid_pos.dart';
import 'package:game_engine/src/path/path_finder.dart';
import 'package:game_engine/src/resources/inventory.dart';
import 'package:game_engine/src/resources/resource_node.dart';
import 'package:game_engine/src/sim/rng.dart';
import 'package:game_engine/src/sim/sim_config.dart';
import 'package:game_engine/src/sim/sim_snapshot.dart';
import 'package:game_engine/src/tasks/priorities.dart';
import 'package:game_engine/src/tasks/task_category.dart';
import 'package:game_engine/src/workers/worker.dart';
import 'package:game_engine/src/workers/worker_state.dart';

/// Fixed-tick colony simulation (M2).
///
/// Deterministic: the same setup, seed and commands give the same
/// snapshots on every platform. Workers are processed in id order, and all
/// randomness comes from [Rng].
class Simulation {
  Simulation({
    required this.grid,
    required List<ResourceNode> nodes,
    required Set<GridPos> storage,
    required List<GridPos> workerStarts,
    Priorities? priorities,
    Inventory inventory = Inventory.empty,
    this.config = const SimConfig(),
    int seed = 1,
  }) : _nodes = List.of(nodes)..sort((a, b) => a.id.compareTo(b.id)),
       _storage = Set.unmodifiable(storage),
       priorities = priorities ?? Priorities.standard(),
       _inventory = inventory,
       rng = Rng(seed),
       _pathFinder = PathFinder(grid) {
    for (final (i, start) in workerStarts.indexed) {
      if (!grid.isWalkable(start)) {
        throw ArgumentError('worker $i starts on solid cell $start');
      }
      _workers.add(Worker(id: i, cell: start));
    }
  }

  final ColonyGrid grid;
  final SimConfig config;
  final Rng rng;
  final PathFinder _pathFinder;
  final List<ResourceNode> _nodes;
  final Set<GridPos> _storage;
  final List<Worker> _workers = [];

  /// Workforce split; the player may replace it any time. Workers move to
  /// their new jobs as they finish their current trip.
  Priorities priorities;
  Inventory _inventory;
  int _tick = 0;
  double _accumulator = 0;

  int get tick => _tick;
  Inventory get inventory => _inventory;
  List<ResourceNode> get nodes => List.unmodifiable(_nodes);

  /// Runs as many whole ticks as [dt] seconds allow; returns how many ran.
  /// Caps catch-up at 5 ticks so a long frame never freezes the game.
  int advance(double dt) {
    _accumulator += dt;
    var ran = 0;
    while (_accumulator >= config.secondsPerTick && ran < 5) {
      _accumulator -= config.secondsPerTick;
      step();
      ran++;
    }
    if (ran == 5) _accumulator = 0;
    return ran;
  }

  /// Fraction of the next tick already elapsed, for render interpolation.
  double get alpha => (_accumulator / config.secondsPerTick).clamp(0, 1);

  /// One simulation tick.
  void step() {
    _tick++;
    for (final w in _workers) {
      switch (w.state) {
        case WorkerState.idle:
          _assign(w);
        case WorkerState.toTask:
          if (_move(w)) _arriveAtTask(w);
        case WorkerState.working:
          if (--w.workTicks <= 0) _finishWork(w);
        case WorkerState.toStorage:
          if (_move(w)) _deliver(w);
      }
    }
  }

  /// Moves one tick along the path; true when the path is finished.
  bool _move(Worker w) {
    if (!w.moving) return true;
    final next = w.nextCell!;
    if (!grid.isWalkable(next)) {
      // Path broke (tunnel blocked). Drop the job; assignment re-plans.
      _abandon(w);
      return false;
    }
    if (++w.moveTicks >= config.ticksPerCell) {
      w
        ..cell = next
        ..pathIndex += 1
        ..moveTicks = 0;
    }
    return !w.moving;
  }

  void _assign(Worker w) {
    if (w.carrying != null) {
      // Finish an interrupted delivery first.
      final path = _pathFinder.findNearest(w.cell, _storage);
      if (path != null) {
        w
          ..state = WorkerState.toStorage
          ..setPath(path);
      }
      return;
    }
    final active = <TaskCategory>{
      if (_nodes.any(_hasFreeSlot)) TaskCategory.gather,
    };
    if (active.isEmpty) return;
    final wanted = priorities.split(_workers.length, active);
    final busy = _countByCategory();
    // Category with the biggest shortfall; enum order breaks ties.
    TaskCategory? best;
    var bestGap = 0;
    for (final c in TaskCategory.values) {
      final gap = wanted[c]! - busy[c]!;
      if (gap > bestGap) {
        best = c;
        bestGap = gap;
      }
    }
    if (best == TaskCategory.gather) _startGather(w);
  }

  void _startGather(Worker w) {
    final candidates = _nodes.where(_hasFreeSlot).toList()
      ..sort((a, b) {
        final d = a.pos.manhattan(w.cell).compareTo(b.pos.manhattan(w.cell));
        return d != 0 ? d : a.id.compareTo(b.id);
      });
    for (final node in candidates) {
      final path = _pathFinder.find(w.cell, node.pos);
      if (path == null) continue;
      w
        ..state = WorkerState.toTask
        ..category = TaskCategory.gather
        ..nodeId = node.id
        ..setPath(path);
      return;
    }
  }

  void _arriveAtTask(Worker w) {
    w
      ..state = WorkerState.working
      ..workTicks = config.gatherTicks;
  }

  void _finishWork(Worker w) {
    final node = _node(w.nodeId);
    final got = node?.take(config.carryCapacity) ?? 0;
    if (got == 0) {
      w.clearTask();
      return;
    }
    w
      ..carrying = node!.type
      ..carryAmount = got;
    final path = _pathFinder.findNearest(w.cell, _storage);
    if (path == null) {
      // No storage reachable: keep the load and wait for a route.
      w.state = WorkerState.idle;
      return;
    }
    w
      ..state = WorkerState.toStorage
      ..setPath(path);
  }

  void _deliver(Worker w) {
    if (w.carrying != null && _storage.contains(w.cell)) {
      _inventory = _inventory.add(w.carrying!, w.carryAmount);
    }
    w
      ..carrying = null
      ..carryAmount = 0;
    final node = _node(w.nodeId);
    final overQuota = _overQuota(w.category);
    if (node == null || node.depleted || overQuota) {
      w.clearTask();
      return;
    }
    final path = _pathFinder.find(w.cell, node.pos);
    if (path == null) {
      w.clearTask();
      return;
    }
    w
      ..state = WorkerState.toTask
      ..setPath(path);
  }

  void _abandon(Worker w) {
    final carrying = w.carrying;
    final amount = w.carryAmount;
    // Keep what it carries; it will be delivered after re-planning.
    w
      ..clearTask()
      ..carrying = carrying
      ..carryAmount = amount;
  }

  /// True when [c] has more workers than the current priorities want,
  /// counting only categories that still have work.
  bool _overQuota(TaskCategory? c) {
    if (c == null) return false;
    final wanted = priorities.split(_workers.length, {
      c,
      if (_nodes.any((n) => !n.depleted)) TaskCategory.gather,
    });
    return _countByCategory()[c]! > wanted[c]!;
  }

  Map<TaskCategory, int> _countByCategory() {
    final counts = {for (final c in TaskCategory.values) c: 0};
    for (final w in _workers) {
      final c = w.category;
      if (c != null) counts[c] = counts[c]! + 1;
    }
    return counts;
  }

  bool _hasFreeSlot(ResourceNode n) {
    if (n.depleted) return false;
    var serving = 0;
    for (final w in _workers) {
      if (w.nodeId == n.id) serving++;
    }
    return serving < n.maxGatherers;
  }

  ResourceNode? _node(int? id) {
    if (id == null) return null;
    for (final n in _nodes) {
      if (n.id == id) return n;
    }
    return null;
  }

  SimSnapshot snapshot() => SimSnapshot(
    tick: _tick,
    inventory: _inventory,
    nodeAmounts: {for (final n in _nodes) n.id: n.amount},
    workers: [for (final w in _workers) _view(w)],
  );

  WorkerView _view(Worker w) {
    final (x, y) = _position(w, w.moveTicks);
    final (nx, ny) = w.moving ? _position(w, w.moveTicks + 1) : (x, y);
    return WorkerView(
      id: w.id,
      x: x,
      y: y,
      nextX: nx,
      nextY: ny,
      state: w.state,
      carrying: w.carrying,
    );
  }

  (double, double) _position(Worker w, int ticks) {
    final from = w.cell;
    final to = w.nextCell;
    if (to == null) return (from.x + 0.5, from.y + 0.5);
    final t = (ticks / config.ticksPerCell).clamp(0.0, 1.0);
    return (
      from.x + 0.5 + (to.x - from.x) * t,
      from.y + 0.5 + (to.y - from.y) * t,
    );
  }
}
