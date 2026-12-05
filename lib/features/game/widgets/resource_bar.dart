import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/game/flame/resources/resource_meshes.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Colony stock: one chip per resource, with a rendered pile per type
/// whose shape reads without colour (GAME_DESIGN §10); the icons are the
/// fallback.
class ResourceBar extends StatelessWidget {
  const ResourceBar({required this.inventory, super.key});

  final Inventory inventory;

  static const Map<ResourceType, IconData> icons = {
    ResourceType.food: Icons.bakery_dining,
    ResourceType.wood: Icons.carpenter,
    ResourceType.leaves: Icons.eco,
    ResourceType.amber: Icons.diamond,
  };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      children: [
        for (final type in ResourceType.values)
          Chip(
            key: Key('resource_${type.name}'),
            avatar: Portrait(
              id: type.name,
              fallback: icons[type]!,
              size: 22,
              color: ResourceMeshes.colors[type],
            ),
            label: Text('${inventory[type]}'),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}
