import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:game_engine/game_engine.dart';

/// One card in the Colony Collection (M5.5).
class CollectionEntry {
  const CollectionEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.glyph,
  });

  final String id;
  final String title;
  final String description;

  /// Painted fallback when the portrait is missing.
  final HudGlyph glyph;
}

/// Every card, in display order.
const List<CollectionEntry> collectionEntries = [
  CollectionEntry(
    id: 'worker',
    title: 'Worker Ant',
    description: 'Gathers, digs, builds, feeds larvae and defends.',
    glyph: HudGlyph.ant,
  ),
  CollectionEntry(
    id: 'queen',
    title: 'Queen',
    description: 'Lays eggs in nurseries. Lose her and the colony falls.',
    glyph: HudGlyph.crown,
  ),
  CollectionEntry(
    id: 'brood',
    title: 'Brood',
    description: 'Eggs become larvae; fed larvae pupate into new workers.',
    glyph: HudGlyph.pupa,
  ),
  CollectionEntry(
    id: 'spider',
    title: 'Garden Spider',
    description: 'Hunts the queen. Defenders drive it off.',
    glyph: HudGlyph.spider,
  ),
  CollectionEntry(
    id: 'storage',
    title: 'Storage',
    description: 'Where food and building stuff are kept.',
    glyph: HudGlyph.crate,
  ),
  CollectionEntry(
    id: 'nursery',
    title: 'Nursery',
    description: 'Holds one egg, larva or pupa per cell.',
    glyph: HudGlyph.egg,
  ),
  CollectionEntry(
    id: 'barracks',
    title: 'Barracks',
    description: 'Every barracks makes defenders bite harder.',
    glyph: HudGlyph.defend,
  ),
  CollectionEntry(
    id: 'queenChamber',
    title: 'Queen Chamber',
    description: 'A royal room: the queen lays eggs faster.',
    glyph: HudGlyph.chamber,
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
