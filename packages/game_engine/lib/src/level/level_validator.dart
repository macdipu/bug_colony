import 'package:game_engine/src/build/structure_type.dart';
import 'package:game_engine/src/grid/cell_type.dart';
import 'package:game_engine/src/grid/colony_grid.dart';
import 'package:game_engine/src/level/level_definition.dart';
import 'package:game_engine/src/level/objective.dart';
import 'package:game_engine/src/path/path_finder.dart';
import 'package:game_engine/src/resources/resource_type.dart';

/// Checks a level file for mistakes a designer can make. Returns
/// human-readable problems; empty means valid. Run in tests over every
/// shipped level (M4.1, M6.4).
List<String> validateLevel(LevelDefinition level) {
  final errors = <String>[];
  ColonyGrid grid;
  try {
    grid = ColonyGrid.fromRows(level.map);
  } on FormatException catch (e) {
    return ['map: ${e.message}'];
  }

  if (level.workers <= 0) errors.add('workers must be at least 1');
  if (level.storage.isEmpty) errors.add('storage: at least one cell needed');
  for (final c in level.storage) {
    if (!grid.contains(c)) {
      errors.add('storage $c is outside the map');
    } else if (grid[c] != CellType.room) {
      errors.add('storage $c is ${grid[c].name}, must be a room cell (o)');
    }
  }
  if (level.objectives.isEmpty) errors.add('objectives: at least one needed');

  // Soil counts as a route: the player can dig to a node. Only rock or
  // the map edge can truly cut it off.
  final finder = PathFinder(
    ColonyGrid.fromRows([
      for (final row in level.map) row.replaceAll('#', 't'),
    ]),
  );
  final ids = <int>{};
  for (final n in level.nodes) {
    if (!ids.add(n.id)) errors.add('node ${n.id}: duplicate id');
    if (n.amount <= 0) errors.add('node ${n.id}: amount must be positive');
    if (!grid.contains(n.pos)) {
      errors.add('node ${n.id} at ${n.pos} is outside the map');
      continue;
    }
    if (!grid[n.pos].walkable) {
      errors.add('node ${n.id} at ${n.pos} sits on ${grid[n.pos].name}');
      continue;
    }
    if (level.storage.isNotEmpty &&
        finder.findNearest(n.pos, level.storage) == null) {
      errors.add('node ${n.id} at ${n.pos} cannot reach storage');
    }
  }

  // Collect goals must be possible with what the map holds.
  for (final o in [...level.objectives, ...level.optional]) {
    switch (o) {
      case CollectObjective(:final resource, :final amount):
        final available = level.nodes
            .where((n) => n.type == resource)
            .fold(0, (s, n) => s + n.amount);
        if (available < amount) {
          errors.add(
            '"${o.label}" needs $amount ${resource.name}, map has $available',
          );
        }
      case BuildObjective(:final structure):
        if (!level.structures.contains(structure)) {
          errors.add('"${o.label}" but ${structure.name} is not buildable');
        }
      case PopulationObjective(:final count):
        if (count > level.workers &&
            (level.queen == null ||
                !level.structures.contains(StructureType.nursery))) {
          errors.add('"${o.label}" needs a queen and a buildable nursery');
        }
      case RepelObjective(:final count):
        if (count > level.predators.length) {
          errors.add(
            '"${o.label}" but the level has ${level.predators.length} attacks',
          );
        }
      case SurviveObjective(:final seconds):
        final limit = level.timeLimitSeconds;
        if (limit != null && seconds > limit) {
          errors.add('"${o.label}" is longer than the time limit ($limit s)');
        }
    }
  }

  final queen = level.queen;
  if (queen != null) {
    if (!grid.contains(queen)) {
      errors.add('queen $queen is outside the map');
    } else if (grid[queen] != CellType.room) {
      errors.add('queen $queen is ${grid[queen].name}, must be a room cell');
    }
  }
  for (final (i, p) in level.predators.indexed) {
    final at = 'predator ${i + 1} spawn ${p.spawn}';
    if (!grid.contains(p.spawn)) {
      errors.add('$at is outside the map');
    } else if (!grid[p.spawn].walkable) {
      errors.add('$at sits on ${grid[p.spawn].name}');
    }
    final limit = level.timeLimitSeconds;
    if (limit != null && p.atSeconds >= limit) {
      errors.add('predator ${i + 1} arrives after the time limit');
    }
    if (p.health <= 0) errors.add('predator ${i + 1}: health must be positive');
  }
  for (final (i, c) in level.caveIns.indexed) {
    for (final cell in c.cells) {
      if (!grid.contains(cell) || grid[cell] != CellType.tunnel) {
        errors.add('cave-in ${i + 1}: $cell is not a tunnel');
      }
    }
    final limit = level.timeLimitSeconds;
    if (limit != null && c.atSeconds >= limit) {
      errors.add('cave-in ${i + 1} happens after the time limit');
    }
  }
  final fog = level.fog;
  if (fog != null) {
    if (fog.radius <= 0) errors.add('fog: radius must be positive');
    if (fog.regions.isEmpty) errors.add('fog: needs at least one region');
    for (final (i, r) in fog.regions.indexed) {
      final inside =
          r.x0 >= 0 &&
          r.y0 >= 0 &&
          r.x1 < level.map.first.length &&
          r.y1 < level.map.length &&
          r.x0 <= r.x1 &&
          r.y0 <= r.y1;
      if (!inside) errors.add('fog region ${i + 1} is outside the map');
    }
  }
  final flood = level.flood;
  if (flood != null) {
    if (flood.atSeconds < 0) {
      errors.add('flood: atSeconds must not be negative');
    }
    if (flood.durationSeconds <= 0) {
      errors.add('flood: durationSeconds must be positive');
    }
    if (flood.spreadSeconds <= 0) {
      errors.add('flood: spreadSeconds must be positive');
    }
    final limit = level.timeLimitSeconds;
    if (limit != null && flood.atSeconds >= limit) {
      errors.add('flood starts after the time limit');
    }
    if (flood.sealCost[ResourceType.amber] > 0) {
      errors.add('flood: sealCost must not use amber (reward-only)');
    }
  }
  if (level.starveSeconds != null && queen == null) {
    errors.add('starveSeconds needs a queen');
  }

  final par = level.parSeconds;
  final limit = level.timeLimitSeconds;
  if (par != null && limit != null && par > limit) {
    errors.add('parSeconds ($par) is above timeLimitSeconds ($limit)');
  }
  if (level.inventory[ResourceType.amber] > 0) {
    errors.add('amber is reward-only; levels must not start with it');
  }
  return errors;
}
