import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/app/ui/hud_panel.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/game/flame/resources/resource_meshes.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Colony stock: one wooden pill per resource, with a rendered pile per
/// type whose shape reads without colour (GAME_DESIGN §10); the icons are
/// the fallback.
class ResourceBar extends StatelessWidget {
  const ResourceBar({required this.inventory, super.key});

  final Inventory inventory;

  static const Map<ResourceType, IconData> icons = {
    ResourceType.food: Icons.bakery_dining,
    ResourceType.wood: Icons.carpenter,
    ResourceType.leaves: Icons.eco,
    ResourceType.amber: Icons.diamond,
  };

  /// Painted fallbacks (A5.2), used before [icons].
  static const Map<ResourceType, HudGlyph> glyphs = {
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
                Portrait(
                  id: type.name,
                  fallback: icons[type]!,
                  fallbackGlyph: glyphs[type],
                  size: 22,
                  color: ResourceMeshes.colors[type],
                ),
                const SizedBox(width: 4),
                Text('${inventory[type]}', style: _count),
              ],
            ),
          ),
      ],
    );
  }
}
