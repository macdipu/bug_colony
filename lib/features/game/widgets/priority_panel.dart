import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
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

  /// Painted icons (A5.2); the others use a rendered portrait.
  static const Map<TaskCategory, HudGlyph> glyphs = {
    TaskCategory.construct: HudGlyph.build,
    TaskCategory.defend: HudGlyph.defend,
    TaskCategory.explore: HudGlyph.explore,
  };

  static const Map<TaskCategory, IconData> icons = {
    TaskCategory.gather: Icons.bakery_dining,
    TaskCategory.construct: Icons.construction,
    TaskCategory.defend: Icons.shield,
    TaskCategory.nursery: Icons.egg,
    TaskCategory.explore: Icons.explore,
  };

  final Priorities priorities;
  final void Function(TaskCategory category, int value) onChanged;

  /// Shows the Explore slider.
  final bool explore;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: GameColors.hud,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: SizedBox(
          width: 230,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final c in explore ? categoriesWithExplore : categories)
                Row(
                  children: [
                    if (portraits[c] case final id?)
                      Portrait(id: id, fallback: icons[c]!, size: 20)
                    else if (glyphs[c] case final g?)
                      HudIcon(g, size: 20)
                    else
                      Icon(icons[c], size: 18, color: Colors.white),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 56,
                      child: Text(
                        labels[c]!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        key: Key('priority_${c.name}'),
                        max: 100,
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
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
