import 'package:game_engine/src/grid/grid_pos.dart';

/// What a predator is doing (M4.6).
enum PredatorState {
  /// Waiting for its spawn time.
  pending,

  /// Walking toward the queen or the food store.
  approaching,

  /// Standing on a cell with ants, biting.
  fighting,

  /// Hurt or fed; walking back to where it came from.
  retreating,

  /// Killed by defenders.
  dead,

  /// Left the map after retreating.
  gone,
}

/// One predator attack, from level data. Owned by the simulation.
class Predator {
  Predator({
    required this.id,
    required this.spawn,
    required this.spawnTick,
    required this.maxHealth,
  }) : cell = spawn,
       health = maxHealth;

  final int id;
  final GridPos spawn;
  final int spawnTick;
  final int maxHealth;

  GridPos cell;
  int health;
  PredatorState state = PredatorState.pending;
  List<GridPos> path = const [];
  int pathIndex = 0;
  int moveTicks = 0;

  /// Ticks since its last bite.
  int biteTicks = 0;

  bool get active =>
      state == PredatorState.approaching ||
      state == PredatorState.fighting ||
      state == PredatorState.retreating;

  bool get moving => pathIndex < path.length;
  GridPos? get nextCell => moving ? path[pathIndex] : null;

  void setPath(List<GridPos> p) {
    path = p;
    pathIndex = p.length > 1 ? 1 : p.length;
    moveTicks = 0;
  }
}

/// Predator attack as written in a level file.
class PredatorSpec {
  const PredatorSpec({
    required this.spawn,
    required this.atSeconds,
    this.health = 40,
  });

  factory PredatorSpec.fromJson(Map<String, Object?> json) {
    final p = json['spawn']! as List<Object?>;
    return PredatorSpec(
      spawn: GridPos(p[0]! as int, p[1]! as int),
      atSeconds: json['atSeconds']! as int,
      health: (json['health'] as int?) ?? 40,
    );
  }

  final GridPos spawn;
  final int atSeconds;
  final int health;
}
