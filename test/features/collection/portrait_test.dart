import 'dart:io';

import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/collection/data/collection_entry.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/game/widgets/priority_panel.dart';
import 'package:bug_colony/features/game/widgets/resource_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/find_glyph.dart';

void main() {
  test('every card, resource, room and portrait category has an image', () {
    final ids = [
      for (final e in collectionEntries) e.id,
      for (final r in ResourceType.values) r.name,
      for (final t in StructureType.values) t.name,
      ...PriorityPanel.portraits.values,
    ];
    for (final id in ids) {
      expect(File(Portrait.path(id)).existsSync(), isTrue, reason: id);
    }
  });

  testWidgets('a missing portrait shows its painted fallback', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Portrait(id: 'no_such_thing', fallback: HudGlyph.pupa),
      ),
    );
    await t.pumpAndSettle();
    expect(findGlyph(HudGlyph.pupa), findsOneWidget);
  });

  test('every collection card has its own painted fallback', () {
    final glyphs = [for (final e in collectionEntries) e.glyph];
    expect(glyphs.toSet(), hasLength(glyphs.length));
  });

  test('every resource and job slider has a painted fallback', () {
    expect(ResourceBar.glyphs.keys.toSet(), ResourceType.values.toSet());
    expect(
      PriorityPanel.glyphs.keys.toSet(),
      PriorityPanel.categoriesWithExplore.toSet(),
    );
  });
}
