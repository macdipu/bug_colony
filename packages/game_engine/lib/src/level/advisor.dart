import 'package:equatable/equatable.dart';
import 'package:game_engine/src/build/structure_type.dart';
import 'package:game_engine/src/colony/flood.dart';
import 'package:game_engine/src/level/level_session.dart';
import 'package:game_engine/src/level/objective.dart';
import 'package:game_engine/src/resources/resource_type.dart';
import 'package:game_engine/src/tasks/task_category.dart';

/// Kind of advice, so the HUD can pick an icon and urgency.
enum AdviceKind { danger, warning, goal }

/// One "what to do now" line for the HUD (M9.0).
class Advice extends Equatable {
  const Advice(this.kind, this.text);

  final AdviceKind kind;
  final String text;

  @override
  List<Object?> get props => [kind, text];
}

/// Seconds of warning before a timed threat (rain, spider).
const int adviceLeadSeconds = 30;

/// What the player should do now, most urgent first: threats happening,
/// threats coming, colony trouble, then the next unfinished goal. Null
/// when everything is done or the level is over.
///
/// Pure: reads the session, changes nothing. Texts name the HUD controls
/// (sliders Food, Build, Defend, Nursery; tools Dig, Seal and the rooms).
Advice? adviceFor(LevelSession session) {
  if (session.outcome is! LevelRunning) return null;
  final level = session.level;
  final sim = session.simulation;
  final now = sim.seconds;

  final flood = level.flood;
  final sealing = sim.sealed.isNotEmpty || sim.sealOrders.isNotEmpty;
  if (flood != null) {
    if (sim.floodPhase == FloodPhase.raining && !sealing) {
      return const Advice(
        AdviceKind.danger,
        'Rain is flooding the nest! Pick Seal and tap a tunnel near the '
        'surface.',
      );
    }
    final until = flood.atSeconds - now;
    if (until > 0 && until <= adviceLeadSeconds && !sealing) {
      return Advice(
        AdviceKind.warning,
        'Rain in ${until.ceil()}s! Pick Seal and tap the tunnels that lead '
        'to the surface.',
      );
    }
  }

  final defend = sim.priorities[TaskCategory.defend];
  if (sim.predatorAttacking) {
    return Advice(
      AdviceKind.danger,
      defend == 0
          ? 'A spider is attacking! Raise the Defend slider so ants fight.'
          : 'A spider is attacking! Keep Defend up until it runs away.',
    );
  }
  for (final p in level.predators) {
    final until = p.atSeconds - now;
    if (until > 0 && until <= adviceLeadSeconds) {
      final door = sim.guardEntrance;
      final where = door == null
          ? ''
          : door.x * 3 < sim.grid.width
          ? ' by the left tunnel'
          : door.x * 3 >= sim.grid.width * 2
          ? ' by the right tunnel'
          : ' by the middle tunnel';
      return Advice(
        AdviceKind.warning,
        'A spider comes in ${until.ceil()}s$where. Raise the Defend slider '
        'so ants guard it.',
      );
    }
  }

  if (level.queen != null && sim.inventory[ResourceType.food] == 0) {
    return const Advice(
      AdviceKind.danger,
      'The food store is empty! Raise the Food slider or the colony '
      'starves.',
    );
  }
  if (sim.disconnected().isNotEmpty) {
    return const Advice(
      AdviceKind.warning,
      'A room is cut off. Pick Dig and tap soil to open a tunnel to it.',
    );
  }

  if (sim.fogCells.isNotEmpty && sim.priorities[TaskCategory.explore] == 0) {
    return const Advice(
      AdviceKind.goal,
      'Something is hiding in the dark. Raise the Explore slider so ants '
      'find it.',
    );
  }

  final progress = session.primary;
  for (final (i, o) in level.objectives.indexed) {
    if (progress[i].done) continue;
    return Advice(AdviceKind.goal, _goalAdvice(session, o));
  }
  return null;
}

String _goalAdvice(LevelSession session, Objective o) {
  final sim = session.simulation;
  final level = session.level;
  bool placed(StructureType t) => sim.structures.any((s) => s.type == t);
  String buildHow(StructureType t) {
    final name = t.label;
    return 'Pick ${name[0].toUpperCase()}${name.substring(1)}, tap soil next '
        'to a tunnel, then tap again to build it.';
  }

  switch (o) {
    case BuildObjective(:final structure):
      if (!placed(structure) ||
          sim.structures
              .where((s) => s.type == structure)
              .every((s) => s.complete)) {
        return buildHow(structure);
      }
      return 'Ants are building the ${structure.label}. Keep the Build '
          'slider up.';
    case PopulationObjective():
      if (level.structures.contains(StructureType.nursery) &&
          !placed(StructureType.nursery)) {
        return 'The queen needs a nursery to lay eggs. '
            '${buildHow(StructureType.nursery)}';
      }
      return 'Larvae grow into ants when fed. Keep food coming and the '
          'Nursery slider up.';
    case CollectObjective(:final resource, :final amount):
      final left = amount - sim.collected[resource];
      return 'Ants fetch ${resource.name} on their own: $left to go. '
          'Raise the Food slider to speed them up.';
    case RepelObjective():
      return 'Drive off the spider when it comes: ants with the Defend '
          'slider fight it.';
    case SurviveObjective(:final seconds):
      final left = (seconds - sim.seconds).ceil();
      return 'Hold out $left more seconds. Keep food coming in.';
  }
}
