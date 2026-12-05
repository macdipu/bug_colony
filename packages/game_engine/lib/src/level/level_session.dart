import 'package:equatable/equatable.dart';
import 'package:game_engine/src/level/level_definition.dart';
import 'package:game_engine/src/level/objective.dart';
import 'package:game_engine/src/progress/upgrade.dart';
import 'package:game_engine/src/sim/simulation.dart';

/// Why a level was lost.
enum LossReason {
  timeUp,

  /// The food store stayed empty for the level's starveSeconds.
  starved,

  /// A predator reached the queen.
  queenLost,
}

/// Where an attempt stands.
sealed class LevelOutcome extends Equatable {
  const LevelOutcome();
}

class LevelRunning extends LevelOutcome {
  const LevelRunning();
  @override
  List<Object?> get props => [];
}

class LevelWon extends LevelOutcome {
  const LevelWon({required this.stars, required this.seconds});

  /// 1 to 3 (see [starsFor]).
  final int stars;
  final double seconds;

  @override
  List<Object?> get props => [stars, seconds];
}

class LevelLost extends LevelOutcome {
  const LevelLost(this.reason);
  final LossReason reason;
  @override
  List<Object?> get props => [reason];
}

/// Stars for a won level: 1 for the primary objectives, +1 when every
/// optional objective is done, +1 when finished within par time. Levels
/// without optional objectives or par give those stars for free, so 3
/// stars are always reachable.
int starsFor({
  required bool optionalDone,
  required double seconds,
  required int? parSeconds,
}) {
  var stars = 1;
  if (optionalDone) stars++;
  if (parSeconds == null || seconds <= parSeconds) stars++;
  return stars;
}

/// One attempt at a level: the simulation plus win/lose rules.
class LevelSession {
  LevelSession(this.level, {Map<Upgrade, int> upgrades = const {}})
    : simulation = level.createSimulation(upgrades: upgrades);

  final LevelDefinition level;
  final Simulation simulation;
  LevelOutcome _outcome = const LevelRunning();

  LevelOutcome get outcome => _outcome;

  List<ObjectiveProgress> get primary => [
    for (final o in level.objectives) o.progress(simulation),
  ];

  List<ObjectiveProgress> get optional => [
    for (final o in level.optional) o.progress(simulation),
  ];

  /// Advances the clock by [dt] seconds unless the level is over, then
  /// re-checks the rules. Returns ticks run.
  int advance(double dt) {
    if (_outcome is! LevelRunning) return 0;
    final ran = simulation.advance(dt);
    if (ran > 0) _evaluate();
    return ran;
  }

  void _evaluate() {
    final seconds = simulation.seconds;
    if (primary.every((p) => p.done)) {
      _outcome = LevelWon(
        stars: starsFor(
          optionalDone: optional.every((p) => p.done),
          seconds: seconds,
          parSeconds: level.parSeconds,
        ),
        seconds: seconds,
      );
      return;
    }
    if (level.queen != null && !simulation.queenAlive) {
      _outcome = const LevelLost(LossReason.queenLost);
      return;
    }
    final starve = level.starveSeconds;
    if (starve != null && simulation.starvingSeconds >= starve) {
      _outcome = const LevelLost(LossReason.starved);
      return;
    }
    final limit = level.timeLimitSeconds;
    if (limit != null && seconds >= limit) {
      _outcome = const LevelLost(LossReason.timeUp);
    }
  }
}
