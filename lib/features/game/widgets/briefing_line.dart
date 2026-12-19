import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// One briefing row: text with the art of what it is about, so the player
/// meets the resource, room or insect before play starts (A5.3, M9.0).
/// Only maps level data to pictures; the rules stay in the engine.
class BriefingLine {
  const BriefingLine(this.text, {required this.icon, this.portrait});

  /// Row for a goal: the resource, room or insect it names.
  factory BriefingLine.goal(Objective o) => switch (o) {
    CollectObjective(:final resource) => BriefingLine(
      o.label,
      portrait: resource.name,
      icon: Icons.inventory_2,
    ),
    BuildObjective(:final structure) => BriefingLine(
      o.label,
      portrait: structure.name,
      icon: Icons.home_work,
    ),
    PopulationObjective() => BriefingLine(
      o.label,
      portrait: 'worker',
      icon: Icons.groups,
    ),
    RepelObjective() => BriefingLine(
      o.label,
      portrait: 'spider',
      icon: Icons.bug_report,
    ),
    SurviveObjective() => BriefingLine(o.label, icon: Icons.timer),
  };

  final String text;

  /// `assets/portraits/<id>.png`, or null to show [icon] only.
  final String? portrait;
  final IconData icon;

  /// The art at [size], on a light disc so dark insects read on the
  /// dark panel.
  Widget art({double size = 24}) {
    final id = portrait;
    if (id == null) {
      return SizedBox.square(
        dimension: size,
        child: Icon(icon, size: size * 0.8, color: const Color(0xFFF1DDB8)),
      );
    }
    return Portrait(id: id, fallback: icon, size: size, backed: true);
  }
}
