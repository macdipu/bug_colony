import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/app/ui/hud_panel.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Colony stock: one wooden pill per resource, with a rendered pile per
/// type whose shape reads without colour (GAME_DESIGN §10); the icons are
/// the fallback.
class ResourceBar extends StatelessWidget {
  const ResourceBar({required this.inventory, super.key});

  final Inventory inventory;

  /// Painted fallbacks (A5.2, M6.6) for missing portraits.
  static const Map<ResourceType, HudGlyph> glyphs = {
    ResourceType.food: HudGlyph.food,
    ResourceType.wood: HudGlyph.wood,
    ResourceType.leaves: HudGlyph.leaf,
    ResourceType.amber: HudGlyph.amber,
  };

  static const TextStyle _count = TextStyle(
    color: GameColors.cream,
    fontWeight: FontWeight.w800,
    fontSize: 14,
  );

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 2,
      children: [
        for (final type in ResourceType.values)
          HudPanel(
            key: Key('resource_${type.name}'),
            radius: 14,
            padding: const EdgeInsets.fromLTRB(3, 2, 8, 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Portrait(id: type.name, fallback: glyphs[type]!, size: 22),
                const SizedBox(width: 4),
                Text('${inventory[type]}', style: _count),
              ],
            ),
          ),
      ],
    );
  }
}
