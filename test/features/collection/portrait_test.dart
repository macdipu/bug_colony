import 'dart:io';

import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/collection/data/collection_entry.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/game/widgets/priority_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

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

  testWidgets('a missing portrait shows the fallback icon', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Portrait(id: 'no_such_thing', fallback: Icons.bug_report),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.bug_report), findsOneWidget);
  });

  testWidgets('a painted fallback wins over the Material icon', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: Portrait(
          id: 'no_such_thing',
          fallback: Icons.egg,
          fallbackGlyph: HudGlyph.pupa,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.egg), findsNothing);
    final icon = t.widget<HudIcon>(find.byType(HudIcon));
    expect(icon.glyph, HudGlyph.pupa);
  });
}
