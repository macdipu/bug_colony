import 'dart:convert';

import 'package:game_engine/src/build/structure_type.dart';
import 'package:game_engine/src/colony/cave_in.dart';
import 'package:game_engine/src/colony/flood.dart';
import 'package:game_engine/src/colony/fog.dart';
import 'package:game_engine/src/colony/predator.dart';
import 'package:game_engine/src/grid/colony_grid.dart';
import 'package:game_engine/src/grid/grid_pos.dart';
import 'package:game_engine/src/level/objective.dart';
import 'package:game_engine/src/progress/upgrade.dart';
import 'package:game_engine/src/resources/inventory.dart';
import 'package:game_engine/src/resources/resource_node.dart';
import 'package:game_engine/src/resources/resource_type.dart';
import 'package:game_engine/src/sim/sim_config.dart';
import 'package:game_engine/src/sim/simulation.dart';
import 'package:game_engine/src/tasks/priorities.dart';

/// A handcrafted level, loaded from JSON (format: docs/level_schema.md).
class LevelDefinition {
  const LevelDefinition({
    required this.id,
    required this.name,
    required this.chapter,
    required this.environment,
    required this.map,
    required this.storage,
    required this.workers,
    required this.nodes,
    required this.objectives,
    this.optional = const [],
    this.inventory = Inventory.empty,
    this.structures = const {},
    this.timeLimitSeconds,
    this.parSeconds,
    this.queen,
    this.starveSeconds,
    this.predators = const [],
    this.config = const SimConfig(),
    this.caveIns = const [],
    this.flood,
    this.fog,
    this.rewardAmber = 0,
    this.hints = const [],
    this.story,
    this.seed = 1,
    this.solution = const [],
  });

  factory LevelDefinition.fromJson(Map<String, Object?> json) {
    List<Object?> list(String key) => (json[key] as List<Object?>?) ?? const [];
    GridPos pos(Object? v) {
      final l = v! as List<Object?>;
      return GridPos(l[0]! as int, l[1]! as int);
    }

    return LevelDefinition(
      id: json['id']! as String,
      name: json['name']! as String,
      chapter: json['chapter']! as int,
      environment: (json['environment'] as String?) ?? 'backyard',
      map: [for (final r in list('map')) r! as String],
      storage: {for (final p in list('storage')) pos(p)},
      workers: json['workers']! as int,
      nodes: [
        for (final (i, n) in list('nodes').indexed)
          ResourceNodeSpec.fromJson(i + 1, n! as Map<String, Object?>),
      ],
      objectives: [
        for (final o in list('objectives'))
          Objective.fromJson(o! as Map<String, Object?>),
      ],
      optional: [
        for (final o in list('optional'))
          Objective.fromJson(o! as Map<String, Object?>),
      ],
      inventory: Inventory.of({
        for (final e
            in ((json['inventory'] as Map<String, Object?>?) ?? {}).entries)
          ResourceType.values.byName(e.key): e.value! as int,
      }),
      structures: {
        for (final s in list('structures'))
          StructureType.values.byName(s! as String),
      },
      timeLimitSeconds: json['timeLimitSeconds'] as int?,
      queen: json['queen'] == null ? null : pos(json['queen']),
      starveSeconds: json['starveSeconds'] as int?,
      caveIns: [
        for (final c in list('caveIns'))
          CaveIn.fromJson(c! as Map<String, Object?>),
      ],
      flood: json['flood'] == null
          ? null
          : Flood.fromJson(json['flood']! as Map<String, Object?>),
      fog: json['fog'] == null
          ? null
          : Fog.fromJson(json['fog']! as Map<String, Object?>),
      config: _pulseConfig(json['pulse'] as Map<String, Object?>?),
      predators: [
        for (final p in list('predators'))
          PredatorSpec.fromJson(p! as Map<String, Object?>),
      ],
      parSeconds: json['parSeconds'] as int?,
      rewardAmber: (json['rewardAmber'] as int?) ?? 0,
      hints: [for (final h in list('hints')) h! as String],
      story: json['story'] as String?,
      seed: (json['seed'] as int?) ?? 1,
      solution: [
        for (final c in list('solution'))
          LevelCommand.fromJson(c! as Map<String, Object?>),
      ],
    );
  }

  factory LevelDefinition.parse(String source) =>
      LevelDefinition.fromJson(jsonDecode(source) as Map<String, Object?>);

  final String id;
  final String name;
  final int chapter;
  final String environment;
  final List<String> map;
  final Set<GridPos> storage;
  final int workers;
  final List<ResourceNodeSpec> nodes;
  final List<Objective> objectives;
  final List<Objective> optional;
  final Inventory inventory;

  /// Rooms the player may build here.
  final Set<StructureType> structures;

  /// Lose when the clock passes this, if set.
  final int? timeLimitSeconds;

  /// Finish within this for the third star, if set.
  final int? parSeconds;

  final int rewardAmber;

  /// Tutorial lines shown in order (M5.7).
  final List<String> hints;

  /// One or two lines of story for the briefing (M9.3). Flavour only:
  /// no level needs it to be won.
  final String? story;
  final int seed;

  /// Queen's room cell; enables eggs, larvae and population growth.
  final GridPos? queen;

  /// Lose when food stays at 0 this long (needs a queen).
  final int? starveSeconds;

  /// Predator attacks, each spawning once at its time.
  final List<PredatorSpec> predators;

  /// Simulation balancing; levels may tune the Colony Pulse with `pulse`.
  final SimConfig config;

  /// Timed tunnel collapses (hazard).
  final List<CaveIn> caveIns;

  /// Rain that floods the nest (hazard, M9.1), or null.
  final Flood? flood;

  /// Hidden ground that ants must explore (M9.7), or null.
  final Fog? fog;

  static SimConfig _pulseConfig(Map<String, Object?>? json) {
    if (json == null) return const SimConfig();
    const d = SimConfig();
    final tps = d.ticksPerSecond;
    return SimConfig(
      pulseFoodCost: (json['foodCost'] as int?) ?? d.pulseFoodCost,
      pulseCooldownTicks:
          ((json['cooldownSeconds'] as int?) ?? d.pulseCooldownTicks ~/ tps) *
          tps,
      pulseBoostTicks:
          ((json['boostSeconds'] as int?) ?? d.pulseBoostTicks ~/ tps) * tps,
      pulseBoostPercent: (json['boostPercent'] as int?) ?? d.pulseBoostPercent,
    );
  }

  /// Designer's known-good commands; tests replay them to prove the level
  /// can be won without ads or upgrades (M6.4). The game ignores them.
  final List<LevelCommand> solution;

  /// A fresh simulation for one attempt, with any owned [upgrades].
  Simulation createSimulation({Map<Upgrade, int> upgrades = const {}}) {
    final count = workers + extraWorkers(upgrades);
    final starts = storage.toList()
      ..sort((a, b) => a.y != b.y ? a.y.compareTo(b.y) : a.x.compareTo(b.x));
    return Simulation(
      grid: ColonyGrid.fromRows(map),
      nodes: [for (final n in nodes) n.create()],
      storage: storage,
      workerStarts: [for (var i = 0; i < count; i++) starts[i % starts.length]],
      inventory: inventory,
      queen: queen,
      predators: predators,
      config: applyUpgrades(config, upgrades),
      caveIns: caveIns,
      flood: flood,
      fog: fog,
      priorities: fog == null ? null : Priorities.exploring(),
      buildable: structures,
      seed: seed,
    );
  }
}

/// A player command recorded in a level's solution.
class LevelCommand {
  const LevelCommand.dig(this.at, {this.atSeconds = 0})
    : structure = null,
      seal = false;
  const LevelCommand.place(this.structure, this.at, {this.atSeconds = 0})
    : seal = false;
  const LevelCommand.seal(this.at, {this.atSeconds = 0})
    : structure = null,
      seal = true;

  factory LevelCommand.fromJson(Map<String, Object?> json) {
    final when = (json['atSeconds'] as int?) ?? 0;
    final sealAt = json['seal'] as List<Object?>?;
    if (sealAt != null) {
      return LevelCommand.seal(
        GridPos(sealAt[0]! as int, sealAt[1]! as int),
        atSeconds: when,
      );
    }
    final at = json['at']! as List<Object?>;
    final pos = GridPos(at[0]! as int, at[1]! as int);
    final place = json['place'] as String?;
    return place == null
        ? LevelCommand.dig(pos, atSeconds: when)
        : LevelCommand.place(
            StructureType.values.byName(place),
            pos,
            atSeconds: when,
          );
  }

  /// Room to place, or null for a dig or seal order.
  final StructureType? structure;
  final GridPos at;

  /// True for a seal order against rain (M9.1).
  final bool seal;

  /// Game time the command is given (0 = at the start), e.g. re-digging
  /// after a cave-in.
  final int atSeconds;

  /// Applies the command; true when the simulation accepted it.
  bool applyTo(Simulation sim) => seal
      ? sim.orderSeal(at).ok
      : structure == null
      ? sim.orderDig(at).ok
      : sim.place(structure!, at).ok;
}

/// Starting resource pile in a level file.
class ResourceNodeSpec {
  const ResourceNodeSpec(
    this.id,
    this.pos,
    this.type,
    this.amount,
    this.maxGatherers,
  );

  factory ResourceNodeSpec.fromJson(int id, Map<String, Object?> json) {
    final p = json['pos']! as List<Object?>;
    return ResourceNodeSpec(
      id,
      GridPos(p[0]! as int, p[1]! as int),
      ResourceType.values.byName(json['type']! as String),
      json['amount']! as int,
      (json['maxGatherers'] as int?) ?? 3,
    );
  }

  final int id;
  final GridPos pos;
  final ResourceType type;
  final int amount;
  final int maxGatherers;

  ResourceNode create() => ResourceNode(
    id: id,
    pos: pos,
    type: type,
    amount: amount,
    maxGatherers: maxGatherers,
  );
}
