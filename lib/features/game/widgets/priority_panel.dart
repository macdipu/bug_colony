import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/game_slider.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/app/ui/hud_panel.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Workforce sliders (M2.9). Moving one rescales the others so the total
/// stays 100%; the engine does the maths (`Priorities.withShare`).
class PriorityPanel extends StatelessWidget {
  const PriorityPanel({
    required this.priorities,
    required this.onChanged,
    this.explore = false,
    super.key,
  });

  /// Categories with work in the MVP; the rest stay at 0 until they exist.
  static const Set<TaskCategory> categories = {
    TaskCategory.gather,
    TaskCategory.construct,
    TaskCategory.defend,
    TaskCategory.nursery,
  };

  /// The MVP categories plus Explore, on levels with fog (M9.7).
  static const Set<TaskCategory> categoriesWithExplore = {
    ...categories,
    TaskCategory.explore,
  };

  static const Map<TaskCategory, String> labels = {
    TaskCategory.gather: 'Food',
    TaskCategory.construct: 'Build',
    TaskCategory.defend: 'Defend',
    TaskCategory.nursery: 'Nursery',
    TaskCategory.explore: 'Explore',
  };

  /// Rendered portraits for categories that have a clear one (A5.2).
  /// Defend keeps its shield: the dark soldier vanished on the dark panel
  /// (seen on the emulator).
  static const Map<TaskCategory, String> portraits = {
    TaskCategory.gather: 'food',
    TaskCategory.nursery: 'brood',
  };

  /// Painted icons (A5.2); a category with a portrait uses its glyph only
  /// as the fallback.
  static const Map<TaskCategory, HudGlyph> glyphs = {
    TaskCategory.gather: HudGlyph.food,
    TaskCategory.construct: HudGlyph.build,
    TaskCategory.defend: HudGlyph.defend,
    TaskCategory.explore: HudGlyph.explore,
    TaskCategory.nursery: HudGlyph.pupa,
  };

  final Priorities priorities;
  final void Function(TaskCategory category, int value) onChanged;

  /// Width of the panel with its frame (230 content, 16 padding, 10
  /// frame), so the bottom HUD row can leave room for it.
  static const double outerWidth = 256;

  /// Shows the Explore slider.
  final bool explore;

  @override
  Widget build(BuildContext context) {
    return HudPanel(
      padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
      child: SizedBox(
        width: outerWidth - 26,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in explore ? categoriesWithExplore : categories)
              Row(
                children: [
                  if (portraits[c] case final id?)
                    Portrait(id: id, fallback: glyphs[c]!, size: 20)
                  else
                    HudIcon(glyphs[c]!, size: 20),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 56,
                    child: Text(labels[c]!, style: _labelStyle),
                  ),
                  Expanded(
                    child: GameSlider(
                      key: Key('priority_${c.name}'),
                      divisions: 20,
                      value: priorities[c].toDouble(),
                      label: '${priorities[c]}%',
                      onChanged: (v) => onChanged(c, v.round()),
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(
                      '${priorities[c]}%',
                      textAlign: TextAlign.end,
                      style: _valueStyle,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static const TextStyle _labelStyle = TextStyle(
    color: GameColors.cream,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle _valueStyle = TextStyle(
    color: GameColors.amber,
    fontWeight: FontWeight.w800,
  );
}
