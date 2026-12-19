import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// One briefing row: text with the art of what it is about, so the player
/// meets the resource, room or insect before play starts (A5.3, M9.0).
/// Only maps level data to pictures; the rules stay in the engine.
class BriefingLine {
  const BriefingLine(this.text, {required this.glyph, this.portrait});

  /// Row for a goal: the resource, room or insect it names.
  factory BriefingLine.goal(Objective o) => switch (o) {
    CollectObjective(:final resource) => BriefingLine(
      o.label,
      portrait: resource.name,
      glyph: HudGlyph.crate,
    ),
    BuildObjective(:final structure) => BriefingLine(
      o.label,
      portrait: structure.name,
      glyph: HudGlyph.build,
    ),
    PopulationObjective() => BriefingLine(
      o.label,
      portrait: 'worker',
      glyph: HudGlyph.colony,
    ),
    RepelObjective() => BriefingLine(
      o.label,
      portrait: 'spider',
      glyph: HudGlyph.spider,
    ),
    SurviveObjective() => BriefingLine(o.label, glyph: HudGlyph.clock),
  };

  final String text;

  /// `assets/portraits/<id>.png`, or null to show [glyph] only.
  final String? portrait;

  /// Painted icon: the art when there is no portrait, else its fallback.
  final HudGlyph glyph;

  /// The art at [size], on a light disc so dark insects read on the
  /// dark panel.
  Widget art({double size = 24}) {
    final id = portrait;
    if (id == null) {
      return SizedBox.square(
        dimension: size,
        child: Center(child: HudIcon(glyph, size: size * 0.9)),
      );
    }
    return Portrait(id: id, fallback: glyph, size: size, backed: true);
  }
}
