import 'package:game_engine/src/build/placement.dart';
import 'package:game_engine/src/build/structure.dart';
import 'package:game_engine/src/build/structure_type.dart';
import 'package:game_engine/src/colony/brood.dart';
import 'package:game_engine/src/colony/cave_in.dart';
import 'package:game_engine/src/colony/flood.dart';
import 'package:game_engine/src/colony/fog.dart';
import 'package:game_engine/src/colony/predator.dart';
import 'package:game_engine/src/colony/pulse.dart';
import 'package:game_engine/src/grid/cell_type.dart';
import 'package:game_engine/src/grid/colony_grid.dart';
import 'package:game_engine/src/grid/connectivity.dart';
import 'package:game_engine/src/grid/grid_pos.dart';
import 'package:game_engine/src/path/path_finder.dart';
import 'package:game_engine/src/resources/inventory.dart';
import 'package:game_engine/src/resources/resource_node.dart';
import 'package:game_engine/src/resources/resource_type.dart';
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
    this.queen,
    List<PredatorSpec> predators = const [],
    List<CaveIn> caveIns = const [],
    this.flood,
    this.fog,
    this.buildable,
    this.config = const SimConfig(),
    int seed = 1,
  }) : _caveIns = List.of(caveIns)
         ..sort((a, b) => a.atSeconds.compareTo(b.atSeconds)),
       _queenAlive = queen != null,
       _nextWorkerId = workerStarts.length,
       _predators = [
         for (final (i, p) in predators.indexed)
           Predator(
             id: i + 1,
             spawn: p.spawn,
             spawnTick: p.atSeconds * config.ticksPerSecond,
             maxHealth: p.health,
           ),
       ],
       _nodes = List.of(nodes)..sort((a, b) => a.id.compareTo(b.id)),
       _storage = Set.of(storage),
       _root = Set.unmodifiable(storage),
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
    final q = queen;
    if (q != null && grid[q] != CellType.room) {
      throw ArgumentError('queen must sit in a room cell, got $q');
    }
    _initFog();
  }

  final ColonyGrid grid;
  final SimConfig config;

  /// Queen's cell, or null for levels without population growth.
  final GridPos? queen;

  /// Rooms the player may place; null allows every type (tests, tools).
  final Set<StructureType>? buildable;
  final Rng rng;
  final PathFinder _pathFinder;
  final List<ResourceNode> _nodes;
  final Set<GridPos> _storage;

  /// Colony core for connectivity: the starting storage room.
  final Set<GridPos> _root;
  final List<Worker> _workers = [];
  final List<Structure> _structures = [];

  final List<Predator> _predators;

  /// Pending cave-ins, earliest first.
  final List<CaveIn> _caveIns;

  /// Rain hazard, or null for a dry level.
  final Flood? flood;

  /// Cells flooded per rain step, oldest first; draining pops the newest.
  final List<List<GridPos>> _floodWaves = [];

  /// Tunnel cells workers have sealed against water.
  final Set<GridPos> _sealed = {};

  /// Tunnel cells the player ordered sealed, in order given.
  final List<GridPos> _sealOrders = [];
  bool _queenAlive;
  int _nextWorkerId;
  int _repelled = 0;

  /// Tick the last pulse fired, or null if never.
  int? _pulseTick;
  PulseReport? _lastPulse;

  /// Fractional boost carried between ticks (percent points).
  int _boostCarry = 0;

  /// Whether workers get a second step this tick (pulse boost).
  bool _extraStep = false;
  bool _hadDefendWork = false;

  /// Unexplored ground, or null (M9.7).
  final Fog? fog;

  /// Hidden cells, row by row; same list object until something is revealed.
  List<GridPos> _fogCells = const [];
  final Set<GridPos> _hidden = {};

  /// Cells still hidden by fog, row by row (empty without fog).
  List<GridPos> get fogCells => _fogCells;

  void _initFog() {
    final f = fog;
    if (f == null) return;
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        if (f.hides(GridPos(x, y))) _hidden.add(GridPos(x, y));
      }
    }
    for (final w in _workers) {
      _reveal(w.cell);
    }
    _fogCells = _sortedHidden();
  }

  List<GridPos> _sortedHidden() =>
      _hidden.toList()
        ..sort((a, b) => a.y != b.y ? a.y.compareTo(b.y) : a.x.compareTo(b.x));

  /// An ant at `c` sees every hidden cell within the fog radius.
  void _reveal(GridPos c) {
    final f = fog;
    if (f == null || _hidden.isEmpty) return;
    var changed = false;
    final r = f.radius;
    for (var dy = -r; dy <= r; dy++) {
      for (var dx = -r + dy.abs(); dx <= r - dy.abs(); dx++) {
        if (_hidden.remove(GridPos(c.x + dx, c.y + dy))) changed = true;
      }
    }
    if (changed) _fogCells = _sortedHidden();
  }

  /// Ants with the Explore share have somewhere to go.
  bool get _exploreWork => _hidden.any(grid.isWalkable);

  void _startExplore(Worker w) {
    final goals = {
      for (final h in _hidden)
        if (grid.isWalkable(h)) h,
    };
    final path = _pathFinder.findNearest(w.cell, goals);
    if (path == null) return;
    w
      ..state = WorkerState.toTask
      ..category = TaskCategory.explore
      ..setPath(path);
  }

  final List<Brood> _brood = [];
  int _nextBroodId = 1;
  int _layTimer = 0;

  /// Consecutive ticks with an empty food store while a queen lives.
  int _starvingTicks = 0;

  /// Soil cells the player ordered dug, in order given.
  final List<GridPos> _digOrders = [];
  int _nextStructureId = 1;

  /// Workforce split; the player may replace it any time. Workers move to
  /// their new jobs as they finish their current trip.
  Priorities priorities;
  Inventory _inventory;

  /// Everything ever delivered, for collect objectives (spending does not
  /// lower it).
  Inventory _collected = Inventory.empty;
  int _tick = 0;
  double _accumulator = 0;

  int get tick => _tick;
  Inventory get inventory => _inventory;
  Inventory get collected => _collected;
  int get workerCount => _workers.length;
  double get seconds => _tick * config.secondsPerTick;
  int get broodCount => _brood.length;

  /// False once a predator reached the queen (always false without one).
  bool get queenAlive => _queenAlive;

  PulseReport? get lastPulse => _lastPulse;

  /// Ticks until the pulse can fire again; 0 when ready.
  int get pulseCooldown {
    final t = _pulseTick;
    if (t == null) return 0;
    final left = t + config.pulseCooldownTicks - _tick;
    return left > 0 ? left : 0;
  }

  /// Ticks of worker boost left.
  int get boostTicksLeft {
    final t = _pulseTick;
    if (t == null) return 0;
    final left = t + config.pulseBoostTicks - _tick;
    return left > 0 ? left : 0;
  }

  bool _supplyUsed = false;

  /// True once this level's supply drop was taken.
  bool get supplyUsed => _supplyUsed;

  /// Optional bonus the player earns by watching a rewarded ad (M8.1):
  /// adds [SimConfig.supplyFood] food, once per level. Levels are tuned
  /// to be winnable without it. Returns false when already used.
  bool supplyDrop() {
    if (_supplyUsed) return false;
    _supplyUsed = true;
    _inventory = _inventory.add(ResourceType.food, config.supplyFood);
    return true;
  }

  /// Player command: Colony Pulse. Spends food, speeds workers up for a
  /// while and reports where the colony reaches and what is stuck.
  PulseResult pulse() {
    if (pulseCooldown > 0) {
      return const PulseResult.refused(PulseIssue.coolingDown);
    }
    final cost = Inventory.of({ResourceType.food: config.pulseFoodCost});
    if (!_inventory.canAfford(cost)) {
      return const PulseResult.refused(PulseIssue.cannotAfford);
    }
    _inventory = _inventory.spend(cost);
    _pulseTick = _tick;
    _boostCarry = 0;
    final reach = connected();
    final report = PulseReport(
      tick: _tick,
      connected: reach,
      cutOff: [for (final s in disconnected()) s.id],
      blockedDigs: [
        for (final c in _digOrders)
          if (!GridPos.directions.any((d) => reach.contains(c + d))) c,
      ],
      idleWorkers: _workers.where((w) => w.state == WorkerState.idle).length,
    );
    _lastPulse = report;
    return PulseResult.fired(report);
  }

  /// True while a predator is on the map and attacking.
  bool get predatorAttacking => _predators.any(
    (p) =>
        p.state == PredatorState.approaching ||
        p.state == PredatorState.fighting,
  );

  /// Predator attacks beaten off (killed or driven away).
  int get predatorsRepelled => _repelled;

  /// Seconds the food store has been empty (0 without a queen).
  double get starvingSeconds => _starvingTicks * config.secondsPerTick;
  List<ResourceNode> get nodes => List.unmodifiable(_nodes);
  List<Structure> get structures => List.unmodifiable(_structures);
  List<GridPos> get digOrders => List.unmodifiable(_digOrders);
  Set<GridPos> get storage => Set.unmodifiable(_storage);

  /// Walkable cells connected to the colony core.
  Set<GridPos> connected() => connectedCells(grid, _root);

  /// Built structures no longer reachable from the colony core.
  List<Structure> disconnected() {
    final c = connected();
    return [
      for (final s in _structures)
        if (s.complete && !s.cells.any(c.contains)) s,
    ];
  }

  /// Player command: dig out a soil cell. Orders on cells that cannot be
  /// reached yet are kept and become work once a neighbour is dug.
  PlacementResult orderDig(GridPos cell) {
    if (!grid.contains(cell)) {
      return const PlacementResult.refused({PlacementIssue.outOfBounds});
    }
    if (grid[cell] != CellType.soil) {
      return const PlacementResult.refused({PlacementIssue.notSoil});
    }
    if (_digOrders.contains(cell)) {
      return const PlacementResult.refused({PlacementIssue.alreadyOrdered});
    }
    _digOrders.add(cell);
    return const PlacementResult.ok();
  }

  /// Checks a structure placement without changing anything.
  Set<PlacementIssue> checkPlacement(StructureType type, GridPos origin) {
    final probe = Structure(id: 0, type: type, origin: origin);
    final issues = <PlacementIssue>{
      if (buildable != null && !buildable!.contains(type))
        PlacementIssue.notAvailable,
    };
    final taken = {for (final s in _structures) ...s.cells};
    for (final c in probe.cells) {
      if (!grid.contains(c)) {
        issues.add(PlacementIssue.outOfBounds);
        continue;
      }
      final t = grid[c];
      if (grid.isFlooded(c)) issues.add(PlacementIssue.flooded);
      if (t != CellType.soil && t != CellType.tunnel || taken.contains(c)) {
        issues.add(PlacementIssue.blocked);
      }
    }
    if (!issues.contains(PlacementIssue.outOfBounds)) {
      final reach = connected();
      final touches = probe.cells.any(
        (c) =>
            reach.contains(c) ||
            GridPos.directions.any((d) => reach.contains(c + d)),
      );
      if (!touches) issues.add(PlacementIssue.notConnected);
    }
    if (!_inventory.canAfford(type.cost)) {
      issues.add(PlacementIssue.cannotAfford);
    }
    return issues;
  }

  /// Player command: place a room. Spends the cost now, queues digging of
  /// its soil cells, then workers build it.
  PlacementResult place(StructureType type, GridPos origin) {
    final issues = checkPlacement(type, origin);
    if (issues.isNotEmpty) return PlacementResult.refused(issues);
    _inventory = _inventory.spend(type.cost);
    final s = Structure(id: _nextStructureId++, type: type, origin: origin);
    _structures.add(s);
    for (final c in s.cells) {
      if (grid[c] == CellType.soil && !_digOrders.contains(c)) {
        _digOrders.add(c);
      }
    }
    return PlacementResult.ok(s.id);
  }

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
    _extraStep = false;
    if (boostTicksLeft > 0) {
      _boostCarry += config.pulseBoostPercent;
      if (_boostCarry >= 100) {
        _boostCarry -= 100;
        _extraStep = true;
      }
    }
    for (final w in _workers) {
      switch (w.state) {
        case WorkerState.idle:
          _assign(w);
        case WorkerState.toTask:
          if (_closingIn(w) || _move(w)) _arriveAtTask(w);
        case WorkerState.working:
          w.workTicks -= _extraStep ? 2 : 1;
          if (w.workTicks <= 0) _finishWork(w);
        case WorkerState.toStorage:
          if (_move(w)) _deliver(w);
      }
    }
    _tickPredators();
    final defendWork = _defendWork;
    if (defendWork && !_hadDefendWork) _emergency();
    _hadDefendWork = defendWork;
    _tickColony();
    _tickCaveIns();
    _tickFlood();
  }

  void _tickCaveIns() {
    while (_caveIns.isNotEmpty &&
        _tick >= _caveIns.first.atSeconds * config.ticksPerSecond) {
      _caveIns.removeAt(0).cells.forEach(_collapse);
    }
  }

  /// Where the rain is now (always dry without a [flood]).
  FloodPhase get floodPhase {
    final f = flood;
    if (f == null) return FloodPhase.dry;
    final tps = config.ticksPerSecond;
    if (_tick < f.atSeconds * tps) return FloodPhase.dry;
    if (_tick < (f.atSeconds + f.durationSeconds) * tps) {
      return FloodPhase.raining;
    }
    return _floodWaves.isEmpty ? FloodPhase.dry : FloodPhase.draining;
  }

  /// Water rises while it rains, then drains one wave per step.
  void _tickFlood() {
    final f = flood;
    if (f == null) return;
    final start = f.atSeconds * config.ticksPerSecond;
    final every = f.spreadSeconds * config.ticksPerSecond;
    if (_tick < start || (_tick - start) % (every < 1 ? 1 : every) != 0) {
      return;
    }
    switch (floodPhase) {
      case FloodPhase.raining:
        _rise();
      case FloodPhase.draining:
        for (final c in _floodWaves.removeLast()) {
          if (grid.contains(c)) grid.setFlooded(c, flooded: false);
        }
      case FloodPhase.dry:
        break;
    }
  }

  /// A dry, unsealed tunnel or room cell. The queen's cell stays dry: she
  /// is never drowned, only cut off.
  bool _canFlood(GridPos p) {
    if (!grid.contains(p) || grid.isFlooded(p)) return false;
    final t = grid[p];
    if (t != CellType.tunnel && t != CellType.room) return false;
    return !_sealed.contains(p) && p != queen;
  }

  /// One step of rising water: every open entrance takes in water, and
  /// water moves one cell sideways or down. Cells are collected first, so
  /// water advances exactly one cell per step.
  void _rise() {
    final wave = <GridPos>[];
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        final p = GridPos(x, y);
        if (!_canFlood(p)) continue;
        final entrance = GridPos.directions.any(
          (d) => grid.at(p.x + d.x, p.y + d.y) == CellType.surface,
        );
        final fed =
            grid.isFlooded(GridPos(x - 1, y)) ||
            grid.isFlooded(GridPos(x + 1, y)) ||
            grid.isFlooded(GridPos(x, y - 1));
        if (entrance || fed) wave.add(p);
      }
    }
    final flooded = [
      for (final p in wave)
        if (_floodCell(p)) p,
    ];
    if (flooded.isNotEmpty) _floodWaves.add(flooded);
  }

  /// Fills [cell] with water. Ants and predators inside flee to a dry
  /// neighbour; brood there is lost. With no way out the cell stays dry
  /// for this step: the flood costs brood and time, never trapped ants.
  bool _floodCell(GridPos cell) {
    final inside = _workers.where((w) => w.cell == cell).toList();
    final predators = [
      for (final p in _predators)
        if (p.active && p.cell == cell) p,
    ];
    final out = GridPos.directions
        .map((d) => cell + d)
        .where(grid.isWalkable)
        .firstOrNull;
    if ((inside.isNotEmpty || predators.isNotEmpty) && out == null) {
      return false;
    }
    grid.setFlooded(cell, flooded: true);
    for (final p in predators) {
      p
        ..cell = out!
        ..setPath(const []);
    }
    for (final w in inside) {
      _abandon(w);
      w.cell = out!;
    }
    _brood.removeWhere((b) => b.cell == cell);
    return true;
  }

  /// Player command: seal a tunnel cell so water cannot enter or pass it.
  /// Costs [Flood.sealCost] now; a construct worker then plugs it.
  PlacementResult orderSeal(GridPos cell) {
    final f = flood;
    if (f == null) {
      return const PlacementResult.refused({PlacementIssue.notAvailable});
    }
    if (!grid.contains(cell)) {
      return const PlacementResult.refused({PlacementIssue.outOfBounds});
    }
    if (grid[cell] != CellType.tunnel) {
      return const PlacementResult.refused({PlacementIssue.notTunnel});
    }
    if (grid.isFlooded(cell)) {
      return const PlacementResult.refused({PlacementIssue.flooded});
    }
    if (_sealed.contains(cell) || _sealOrders.contains(cell)) {
      return const PlacementResult.refused({PlacementIssue.alreadyOrdered});
    }
    if (!_inventory.canAfford(f.sealCost)) {
      return const PlacementResult.refused({PlacementIssue.cannotAfford});
    }
    _inventory = _inventory.spend(f.sealCost);
    _sealOrders.add(cell);
    return const PlacementResult.ok();
  }

  /// Sealed tunnel cells.
  Set<GridPos> get sealed => Set.unmodifiable(_sealed);

  /// Seal orders not yet done.
  List<GridPos> get sealOrders => List.unmodifiable(_sealOrders);

  /// Cells under water now, row by row.
  List<GridPos> get flooded => [
    for (final wave in _floodWaves)
      for (final c in wave)
        if (grid.isFlooded(c)) c,
  ]..sort((a, b) => a.y != b.y ? a.y.compareTo(b.y) : a.x.compareTo(b.x));

  bool _sealFree(GridPos cell) => !_workers.any((w) => w.sealCell == cell);

  bool _startSeal(Worker w) {
    final orders = _sealOrders.where(_sealFree).toList()
      ..sort((a, b) => a.manhattan(w.cell).compareTo(b.manhattan(w.cell)));
    for (final cell in orders) {
      final path = _pathFinder.find(w.cell, cell);
      if (path == null) continue;
      w
        ..state = WorkerState.toTask
        ..category = TaskCategory.construct
        ..sealCell = cell
        ..setPath(path);
      return true;
    }
    return false;
  }

  void _finishSeal(Worker w) {
    final cell = w.sealCell!;
    if (grid[cell] == CellType.tunnel && !grid.isFlooded(cell)) {
      _sealed.add(cell);
      _sealOrders.remove(cell);
    }
    w.clearTask();
  }

  /// Fills a tunnel cell with soil. Ants inside step out to a free
  /// neighbour and re-plan; a cell with no way out stays open.
  void _collapse(GridPos cell) {
    if (!grid.contains(cell) || grid[cell] != CellType.tunnel) return;
    final escape = GridPos.directions
        .map((d) => cell + d)
        .where(grid.isWalkable)
        .firstOrNull;
    final inside = _workers.where((w) => w.cell == cell).toList();
    if (inside.isNotEmpty && escape == null) return;
    grid[cell] = CellType.soil;
    _sealed.remove(cell);
    _sealOrders.remove(cell);
    for (final w in inside) {
      _abandon(w);
      w.cell = escape!;
    }
    for (final p in _predators) {
      if (p.cell == cell && escape != null) {
        p
          ..cell = escape
          ..setPath(const []);
      }
    }
  }

  void _tickPredators() {
    for (final p in _predators) {
      _checkHealth(p);
      switch (p.state) {
        case PredatorState.pending:
          if (_tick >= p.spawnTick) {
            p.state = PredatorState.approaching;
            _planPredator(p);
          }
        case PredatorState.approaching:
          if (_workersNear(p.cell).isNotEmpty) {
            p
              ..state = PredatorState.fighting
              ..biteTicks = 0;
          } else if (_movePredator(p)) {
            _predatorArrived(p);
          }
        case PredatorState.fighting:
          final victims = _workersNear(p.cell);
          if (victims.isEmpty) {
            p.state = PredatorState.approaching;
            _planPredator(p);
          } else if (++p.biteTicks >= config.biteTicks) {
            p.biteTicks = 0;
            _workers.remove(victims.first);
          }
        case PredatorState.retreating:
          if (_movePredator(p) && p.cell == p.spawn) {
            p.state = PredatorState.gone;
          }
        case PredatorState.dead:
        case PredatorState.gone:
          break;
      }
    }
  }

  /// Death or retreat from defender damage; both count as repelled.
  void _checkHealth(Predator p) {
    final attacking =
        p.state == PredatorState.approaching ||
        p.state == PredatorState.fighting;
    if (p.active && p.health <= 0) {
      if (attacking) _repelled++;
      p.state = PredatorState.dead;
    } else if (attacking &&
        p.health * 100 <= p.maxHealth * config.retreatHealthPercent) {
      _repelled++;
      _retreat(p);
    }
  }

  void _retreat(Predator p) {
    p
      ..state = PredatorState.retreating
      ..setPath(_pathFinder.find(p.cell, p.spawn) ?? const []);
  }

  Set<GridPos> _predatorTargets() => _queenAlive ? {queen!} : _storage;

  void _planPredator(Predator p) => p.setPath(
    _pathFinder.findNearest(p.cell, _predatorTargets()) ?? const [],
  );

  /// At the end of its path: bite the queen, raid the store, or re-plan.
  void _predatorArrived(Predator p) {
    if (_queenAlive && p.cell == queen) {
      _queenAlive = false;
      _brood.clear();
      _retreat(p);
    } else if (!_queenAlive && _storage.contains(p.cell)) {
      final food = _inventory[ResourceType.food];
      final take = food < config.stealFood ? food : config.stealFood;
      if (take > 0) {
        _inventory = _inventory.spend(Inventory.of({ResourceType.food: take}));
      }
      _retreat(p);
    } else {
      _planPredator(p);
    }
  }

  /// One tick along the predator's path; true when the path is done.
  bool _movePredator(Predator p) {
    if (!p.moving) return true;
    final next = p.nextCell!;
    if (!grid.isWalkable(next)) {
      p.setPath(const []);
      return true;
    }
    if (++p.moveTicks >= config.predatorTicksPerCell) {
      p
        ..cell = next
        ..pathIndex += 1
        ..moveTicks = 0;
    }
    return !p.moving;
  }

  /// Ants within reach (same or adjacent cell). Reach 1, not same-cell:
  /// ants and a predator walking at each other swap cells mid-step and
  /// would otherwise pass through one another.
  List<Worker> _workersNear(GridPos cell) => [
    for (final w in _workers)
      if (w.cell.manhattan(cell) <= 1) w,
  ];

  Predator? _predator(int? id) {
    for (final p in _predators) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// A defender stops walking as soon as its target is within reach.
  bool _closingIn(Worker w) {
    final p = _predator(w.predatorId);
    return p != null && p.active && p.cell.manhattan(w.cell) <= 1;
  }

  void _startDefend(Worker w) {
    final targets = _predators.where((p) => p.active).toList()
      ..sort((a, b) {
        final d = a.cell.manhattan(w.cell).compareTo(b.cell.manhattan(w.cell));
        return d != 0 ? d : a.id.compareTo(b.id);
      });
    for (final p in targets) {
      final path = _pathFinder.find(w.cell, p.cell);
      if (path == null) continue;
      w
        ..state = WorkerState.toTask
        ..category = TaskCategory.defend
        ..predatorId = p.id
        ..setPath(path);
      return;
    }
    if (targets.isEmpty) _startGuard(w);
  }

  /// Defend has work while a predator attacks, and shortly before one
  /// comes, so defenders can wait at its entrance.
  bool get _defendWork =>
      _predators.any((p) => p.active) || _nextPredator() != null;

  /// The first predator due within [SimConfig.guardLeadTicks], or null.
  Predator? _nextPredator() {
    Predator? next;
    for (final p in _predators) {
      if (p.state != PredatorState.pending) continue;
      if (p.spawnTick - _tick > config.guardLeadTicks) continue;
      if (next == null || p.spawnTick < next.spawnTick) next = p;
    }
    return next;
  }

  /// The nest cell where [p] will come in: the first non-surface cell on
  /// its route. A new tunnel to the surface closer to the spawn becomes
  /// the way in, so every entrance is also an attack path (M9.4).
  GridPos? _entranceOf(Predator p) {
    final route = _pathFinder.findNearest(p.cell, _predatorTargets());
    if (route == null) return null;
    for (final c in route) {
      if (grid[c] != CellType.surface) return c;
    }
    return null;
  }

  /// Entrance the next predator will use while defenders guard it.
  GridPos? get guardEntrance {
    if (_predators.any((p) => p.active)) return null;
    final p = _nextPredator();
    if (p == null) return null;
    // Guards ask every few ticks; the route only changes with the grid.
    if (_guardKey != (p.id, grid.revision, _queenAlive)) {
      _guardKey = (p.id, grid.revision, _queenAlive);
      _guardCache = _entranceOf(p);
    }
    return _guardCache;
  }

  (int, int, bool)? _guardKey;
  GridPos? _guardCache;

  void _startGuard(Worker w) {
    final at = guardEntrance;
    if (at == null) return;
    final path = _pathFinder.find(w.cell, at);
    if (path == null) return;
    w
      ..state = WorkerState.toTask
      ..category = TaskCategory.defend
      ..guardCell = at
      ..setPath(path);
  }

  /// Keep waiting until the predator shows up, then go and fight it.
  void _finishGuard(Worker w) {
    if (guardEntrance == w.guardCell) {
      w.workTicks = config.fightTicks;
    } else {
      w.clearTask();
    }
  }

  /// Reached where the predator was: fight if it is still here, else chase.
  void _arriveToFight(Worker w) {
    final p = _predator(w.predatorId);
    if (p == null || !p.active) {
      w.clearTask();
    } else if (p.cell.manhattan(w.cell) <= 1) {
      w
        ..state = WorkerState.working
        ..workTicks = config.fightTicks
        ..setPath([w.cell]);
    } else {
      final path = _pathFinder.find(w.cell, p.cell);
      if (path == null) {
        w.clearTask();
      } else {
        w.setPath(path);
      }
    }
  }

  void _finishDefend(Worker w) {
    final p = _predator(w.predatorId);
    if (p == null || !p.active || p.cell.manhattan(w.cell) > 1) {
      w.clearTask();
      return;
    }
    final barracks = _structures
        .where((s) => s.type == StructureType.barracks && s.complete)
        .length;
    p.health -= config.defenderDamage + config.barracksDamage * barracks;
    w.workTicks = config.fightTicks;
  }

  /// Queen and brood (M4.5). Runs after workers so hatchlings start next
  /// tick.
  void _tickColony() {
    if (!_queenAlive) return;
    _starvingTicks = _inventory[ResourceType.food] == 0
        ? _starvingTicks + 1
        : 0;
    for (final b in List.of(_brood)) {
      b.age++;
      switch (b.stage) {
        case BroodStage.egg when b.age >= config.eggTicks:
          b
            ..stage = BroodStage.larva
            ..age = 0;
        // Larva and pupa share one clock, so a larva fed late spends less
        // time in its cocoon and hatches when the old 150-tick larva did (at
        // most one tick later, so it is seen as a pupa): no slower growth.
        case BroodStage.larva
            when b.age >= config.larvaTicks && b.fed >= config.feedsPerLarva:
          b.stage = BroodStage.pupa;
        case BroodStage.pupa when b.age >= config.larvaTicks + config.pupaTicks:
          _hatch(b);
        case _:
          break;
      }
    }
    if (++_layTimer >= _layInterval) {
      _layTimer = 0;
      _lay();
    }
  }

  /// A finished queen chamber speeds up laying (M3.4 room effect).
  int get _layInterval {
    final chamber = _structures.any(
      (s) => s.type == StructureType.queenChamber && s.complete,
    );
    return chamber
        ? config.layTicks * config.chamberLayPercent ~/ 100
        : config.layTicks;
  }

  void _lay() {
    if (_workers.length + _brood.length >= config.maxPopulation) return;
    if (_inventory[ResourceType.food] < config.eggFood) return;
    final reach = connected();
    for (final s in _structures) {
      if (s.type != StructureType.nursery || !s.complete) continue;
      if (!s.cells.any(reach.contains)) continue;
      final used = {
        for (final b in _brood)
          if (b.nurseryId == s.id) b.cell,
      };
      final free = s.cells.where((c) => !used.contains(c)).toList()
        ..sort((a, b) => a.y != b.y ? a.y.compareTo(b.y) : a.x.compareTo(b.x));
      if (free.isEmpty) continue;
      _inventory = _inventory.spend(
        Inventory.of({ResourceType.food: config.eggFood}),
      );
      _brood.add(Brood(id: _nextBroodId++, nurseryId: s.id, cell: free.first));
      return;
    }
  }

  void _hatch(Brood b) {
    _brood.remove(b);
    _workers.add(Worker(id: _nextWorkerId++, cell: b.cell));
  }

  /// One-wide tunnel cells that hold [SimConfig.tunnelCapacity] ants or more,
  /// row by row (the bottlenecks the player sees).
  List<GridPos> get crowdedCells {
    final counts = <GridPos, int>{};
    for (final w in _workers) {
      counts[w.cell] = (counts[w.cell] ?? 0) + 1;
    }
    return [
      for (final e in counts.entries)
        if (e.value >= config.tunnelCapacity &&
            grid[e.key] == CellType.tunnel &&
            grid.walkableNeighbours(e.key).length <= 2)
          e.key,
    ]..sort((a, b) => a.y != b.y ? a.y.compareTo(b.y) : a.x.compareTo(b.x));
  }

  /// True when `cell` is a one-wide tunnel already holding `tunnelCapacity`
  /// ants other than `mover` (M9.5).
  bool _crowded(GridPos cell, Worker mover) {
    if (grid[cell] != CellType.tunnel) return false;
    // A cell with a side opening (two lanes, a junction) is wide enough.
    if (grid.walkableNeighbours(cell).length > 2) return false;
    var n = 0;
    for (final o in _workers) {
      if (o != mover && o.cell == cell && ++n >= config.tunnelCapacity) {
        return true;
      }
    }
    return false;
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
    if (_crowded(next, w)) {
      // Half speed, on every other tick: no blocking, so head-on traffic
      // can never deadlock.
      if (_tick.isEven) w.moveTicks += _extraStep ? 2 : 1;
    } else {
      w.moveTicks += _extraStep ? 2 : 1;
    }
    if (w.moveTicks >= config.ticksPerCell) {
      w
        ..cell = next
        ..pathIndex += 1
        ..moveTicks = 0;
      _reveal(next);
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
      } else if (!_startDig(w)) {
        // Cut off from storage (cave-in): dig, keeping the load, so the
        // way home can open again.
        _startBuild(w);
      }
      return;
    }
    final active = <TaskCategory>{
      if (_nodes.any(_hasFreeSlot)) TaskCategory.gather,
      if (_hasConstructWork()) TaskCategory.construct,
      if (_brood.any(_feedFree)) TaskCategory.nursery,
      if (_defendWork) TaskCategory.defend,
      if (_exploreWork) TaskCategory.explore,
    };
    if (active.isEmpty) return;
    final wanted = priorities.split(_workers.length, active);
    final busy = _countByCategory();
    // Biggest shortfall first (enum order breaks ties). Then any other
    // active category, so work nobody can reach never idles the colony.
    final short = [
      for (final c in TaskCategory.values)
        if (wanted[c]! - busy[c]! > 0) c,
    ]..sort((x, y) => (wanted[y]! - busy[y]!).compareTo(wanted[x]! - busy[x]!));
    for (final c in [...short, ...TaskCategory.values.where(active.contains)]) {
      _start(w, c);
      if (w.state != WorkerState.idle) return;
    }
  }

  void _start(Worker w, TaskCategory c) {
    switch (c) {
      case TaskCategory.gather:
        _startGather(w);
      case TaskCategory.construct:
        if (!_startSeal(w) && !_startDig(w)) _startBuild(w);
      case TaskCategory.nursery:
        _startFeed(w);
      case TaskCategory.defend:
        _startDefend(w);
      case TaskCategory.explore:
        _startExplore(w);
      case TaskCategory.transport:
        break;
    }
  }

  bool _hasConstructWork() =>
      _sealOrders.any(_sealFree) ||
      _digOrders.any(_digFree) ||
      _structures.any(_buildFree);

  bool _digFree(GridPos cell) => !_workers.any((w) => w.digCell == cell);

  /// A structure can take builders once all its cells are dug.
  bool _buildFree(Structure s) {
    if (s.complete) return false;
    if (s.cells.any(_digOrders.contains)) return false;
    var n = 0;
    for (final w in _workers) {
      if (w.structureId == s.id) n++;
    }
    return n < config.maxBuilders;
  }

  /// A larva that still needs feeding and nobody is feeding.
  bool _feedFree(Brood b) =>
      b.stage == BroodStage.larva &&
      b.fed < config.feedsPerLarva &&
      !_workers.any((w) => w.broodId == b.id);

  void _startFeed(Worker w) {
    for (final b in _brood.where(_feedFree)) {
      final path = _pathFinder.find(w.cell, b.cell);
      if (path == null) continue;
      w
        ..state = WorkerState.toTask
        ..category = TaskCategory.nursery
        ..broodId = b.id
        ..setPath(path);
      return;
    }
  }

  void _finishFeed(Worker w) {
    for (final b in _brood) {
      if (b.id == w.broodId) b.fed++;
    }
    w.clearTask();
  }

  bool _startDig(Worker w) {
    final orders = _digOrders.where(_digFree).toList()
      ..sort((a, b) => a.manhattan(w.cell).compareTo(b.manhattan(w.cell)));
    for (final cell in orders) {
      final stand = {
        for (final d in GridPos.directions)
          if (grid.isWalkable(cell + d)) cell + d,
      };
      final path = _pathFinder.findNearest(w.cell, stand);
      if (path == null) continue;
      w
        ..state = WorkerState.toTask
        ..category = TaskCategory.construct
        ..digCell = cell
        ..setPath(path);
      return true;
    }
    return false;
  }

  void _startBuild(Worker w) {
    for (final s in _structures.where(_buildFree)) {
      final path = _pathFinder.findNearest(w.cell, s.cells.toSet());
      if (path == null) continue;
      w
        ..state = WorkerState.toTask
        ..category = TaskCategory.construct
        ..structureId = s.id
        ..setPath(path);
      return;
    }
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
    if (w.category == TaskCategory.explore) {
      w.clearTask();
      return;
    }
    if (w.predatorId != null) return _arriveToFight(w);
    if (w.guardCell != null) {
      w
        ..state = WorkerState.working
        ..workTicks = config.fightTicks;
      return;
    }
    w
      ..state = WorkerState.working
      ..workTicks = w.digCell != null || w.sealCell != null
          ? config.digTicks
          : w.structureId != null
          ? config.buildTicksPerVisit
          : w.broodId != null
          ? config.feedTicks
          : config.gatherTicks;
  }

  void _finishWork(Worker w) {
    if (w.digCell != null) return _finishDig(w);
    if (w.sealCell != null) return _finishSeal(w);
    if (w.structureId != null) return _finishBuild(w);
    if (w.broodId != null) return _finishFeed(w);
    if (w.predatorId != null) return _finishDefend(w);
    if (w.guardCell != null) return _finishGuard(w);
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

  void _finishDig(Worker w) {
    final cell = w.digCell!;
    if (grid[cell] == CellType.soil) grid[cell] = CellType.tunnel;
    _digOrders.remove(cell);
    w.clearTask();
  }

  void _finishBuild(Worker w) {
    final s = _structures.firstWhere((s) => s.id == w.structureId);
    if (!s.complete) {
      s.progress += config.buildTicksPerVisit;
      if (s.complete) {
        for (final c in s.cells) {
          grid[c] = CellType.room;
        }
        if (s.type == StructureType.storage) _storage.addAll(s.cells);
      }
    }
    w.clearTask();
  }

  void _deliver(Worker w) {
    if (w.carrying != null && _storage.contains(w.cell)) {
      _inventory = _inventory.add(w.carrying!, w.carryAmount);
      _collected = _collected.add(w.carrying!, w.carryAmount);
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

  /// How many ants work on each task category right now.
  Map<TaskCategory, int> get busyByCategory => _countByCategory();

  /// A threat just started (guard time or an attack): ants over their
  /// share drop what they do so defenders can rush, and pick work again by
  /// priorities afterwards (M9.6). Ants carrying food finish the delivery
  /// first.
  void _emergency() {
    for (final w in _workers) {
      final c = w.category;
      if (c == null || c == TaskCategory.defend || w.carrying != null) continue;
      if (_overQuota(c)) _abandon(w);
    }
  }

  /// True when [c] has more workers than the current priorities want,
  /// counting only categories that still have work.
  bool _overQuota(TaskCategory? c) {
    if (c == null) return false;
    final wanted = priorities.split(_workers.length, {
      c,
      if (_nodes.any((n) => !n.depleted)) TaskCategory.gather,
      if (_hasConstructWork()) TaskCategory.construct,
      if (_brood.any(_feedFree)) TaskCategory.nursery,
      if (_defendWork) TaskCategory.defend,
      if (_exploreWork) TaskCategory.explore,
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
    if (n.depleted || _hidden.contains(n.pos)) return false;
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
    pulseCooldown: pulseCooldown,
    boostTicksLeft: boostTicksLeft,
    inventory: _inventory,
    nodeAmounts: {for (final n in _nodes) n.id: n.amount},
    gridRevision: grid.revision,
    digOrders: List.unmodifiable(_digOrders),
    flooded: flooded,
    sealed: List.unmodifiable(_sealed),
    sealOrders: List.unmodifiable(_sealOrders),
    floodPhase: floodPhase,
    guardEntrance: guardEntrance,
    fogCells: _fogCells,
    crowded: crowdedCells,
    structures: [
      for (final s in _structures)
        StructureView(
          id: s.id,
          type: s.type,
          origin: s.origin,
          progress: s.progressFraction,
          dug: !s.cells.any(_digOrders.contains),
        ),
    ],
    workers: [for (final w in _workers) _view(w)],
    queen: _queenAlive ? queen : null,
    predators: [
      for (final p in _predators)
        if (p.active) _predatorView(p),
    ],
    brood: [
      for (final b in _brood)
        BroodView(id: b.id, cell: b.cell, stage: b.stage, fed: b.fed),
    ],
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
      category: w.category,
    );
  }

  PredatorView _predatorView(Predator p) {
    final per = config.predatorTicksPerCell;
    final (x, y) = _lerp(p.cell, p.nextCell, p.moveTicks, per);
    final (nx, ny) = p.moving
        ? _lerp(p.cell, p.nextCell, p.moveTicks + 1, per)
        : (x, y);
    return PredatorView(
      id: p.id,
      x: x,
      y: y,
      nextX: nx,
      nextY: ny,
      state: p.state,
      health: p.health / p.maxHealth,
    );
  }

  (double, double) _position(Worker w, int ticks) =>
      _lerp(w.cell, w.nextCell, ticks, config.ticksPerCell);

  (double, double) _lerp(GridPos from, GridPos? to, int ticks, int per) {
    if (to == null) return (from.x + 0.5, from.y + 0.5);
    final t = (ticks / per).clamp(0.0, 1.0);
    return (
      from.x + 0.5 + (to.x - from.x) * t,
      from.y + 0.5 + (to.y - from.y) * t,
    );
  }
}
