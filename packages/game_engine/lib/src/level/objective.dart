import 'package:equatable/equatable.dart';
import 'package:game_engine/src/build/structure_type.dart';
import 'package:game_engine/src/resources/resource_type.dart';
import 'package:game_engine/src/sim/simulation.dart';

/// Progress toward one objective.
class ObjectiveProgress extends Equatable {
  const ObjectiveProgress(this.current, this.target);

  final int current;
  final int target;

  bool get done => current >= target;
  double get fraction => target == 0 ? 1 : (current / target).clamp(0, 1);

  @override
  List<Object?> get props => [current, target];
}

/// A level goal (GAME_DESIGN §9). Parsed from level JSON.
sealed class Objective extends Equatable {
  const Objective();

  factory Objective.fromJson(Map<String, Object?> json) {
    final kind = json['kind'];
    return switch (kind) {
      'collect' => CollectObjective(
        ResourceType.values.byName(json['resource']! as String),
        json['amount']! as int,
      ),
      'build' => BuildObjective(
        StructureType.values.byName(json['structure']! as String),
        (json['count'] as int?) ?? 1,
      ),
      'survive' => SurviveObjective(json['seconds']! as int),
      'population' => PopulationObjective(json['count']! as int),
      'repel' => RepelObjective(json['count']! as int),
      _ => throw FormatException('unknown objective kind', kind),
    };
  }

  ObjectiveProgress progress(Simulation sim);

  /// Short player-facing text, e.g. "Collect 30 food".
  String get label;
}

/// Deliver [amount] of [resource] to storage over the level.
class CollectObjective extends Objective {
  const CollectObjective(this.resource, this.amount);

  final ResourceType resource;
  final int amount;

  @override
  ObjectiveProgress progress(Simulation sim) =>
      ObjectiveProgress(sim.collected[resource], amount);

  @override
  String get label => 'Collect $amount ${resource.name}';

  @override
  List<Object?> get props => [resource, amount];
}

/// Finish building [count] rooms of [structure].
class BuildObjective extends Objective {
  const BuildObjective(this.structure, this.count);

  final StructureType structure;
  final int count;

  @override
  ObjectiveProgress progress(Simulation sim) => ObjectiveProgress(
    sim.structures.where((s) => s.type == structure && s.complete).length,
    count,
  );

  @override
  String get label => count == 1
      ? 'Build a ${structure.label}'
      : 'Build $count ${structure.plural}';

  @override
  List<Object?> get props => [structure, count];
}

/// Keep the colony going for [seconds] of game time.
class SurviveObjective extends Objective {
  const SurviveObjective(this.seconds);

  final int seconds;

  @override
  ObjectiveProgress progress(Simulation sim) =>
      ObjectiveProgress(sim.seconds.floor(), seconds);

  @override
  String get label => 'Survive ${seconds}s';

  @override
  List<Object?> get props => [seconds];
}

/// Grow the colony to [count] workers (needs a queen and a nursery).
class PopulationObjective extends Objective {
  const PopulationObjective(this.count);

  final int count;

  @override
  ObjectiveProgress progress(Simulation sim) =>
      ObjectiveProgress(sim.workerCount, count);

  @override
  String get label => 'Reach $count ants';

  @override
  List<Object?> get props => [count];
}

/// Beat off [count] predator attacks (kill them or drive them away).
class RepelObjective extends Objective {
  const RepelObjective(this.count);

  final int count;

  @override
  ObjectiveProgress progress(Simulation sim) =>
      ObjectiveProgress(sim.predatorsRepelled, count);

  @override
  String get label =>
      count == 1 ? 'Drive off the spider' : 'Drive off $count spider attacks';

  @override
  List<Object?> get props => [count];
}
