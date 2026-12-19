import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// One card in the Colony Collection (M5.5).
class CollectionEntry {
  const CollectionEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
}

/// Every card, in display order.
const List<CollectionEntry> collectionEntries = [
  CollectionEntry(
    id: 'worker',
    title: 'Worker Ant',
    description: 'Gathers, digs, builds, feeds larvae and defends.',
    icon: Icons.pest_control,
  ),
  CollectionEntry(
    id: 'queen',
    title: 'Queen',
    description: 'Lays eggs in nurseries. Lose her and the colony falls.',
    icon: Icons.workspace_premium,
  ),
  CollectionEntry(
    id: 'brood',
    title: 'Brood',
    description: 'Eggs become larvae; fed larvae pupate into new workers.',
    icon: Icons.egg,
  ),
  CollectionEntry(
    id: 'spider',
    title: 'Garden Spider',
    description: 'Hunts the queen. Defenders drive it off.',
    icon: Icons.bug_report,
  ),
  CollectionEntry(
    id: 'storage',
    title: 'Storage',
    description: 'Where food and building stuff are kept.',
    icon: Icons.inventory_2,
  ),
  CollectionEntry(
    id: 'nursery',
    title: 'Nursery',
    description: 'Holds one egg, larva or pupa per cell.',
    icon: Icons.child_care,
  ),
  CollectionEntry(
    id: 'barracks',
    title: 'Barracks',
    description: 'Every barracks makes defenders bite harder.',
    icon: Icons.shield,
  ),
  CollectionEntry(
    id: 'queenChamber',
    title: 'Queen Chamber',
    description: 'A royal room: the queen lays eggs faster.',
    icon: Icons.castle,
  ),
];

/// Card ids the player has met: everything in levels they completed.
Set<String> metEntries(List<LevelDefinition> levels, PlayerProgress p) {
  final met = <String>{};
  for (final level in levels) {
    if (!p.completed(level.id)) continue;
    met
      ..add('worker')
      ..add('storage');
    if (level.queen != null) met.addAll(['queen', 'brood']);
    if (level.predators.isNotEmpty) met.add('spider');
    for (final s in level.structures) {
      met.add(s.name);
    }
  }
  return met;
}
