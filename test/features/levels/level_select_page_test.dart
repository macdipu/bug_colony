import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('lists campaign levels with their goals, then the sandbox', (
    t,
  ) async {
    final level = LevelDefinition.fromJson({
      'id': '1-1',
      'name': 'First Crumbs',
      'chapter': 1,
      'map': ['o.'],
      'storage': [
        [0, 0],
      ],
      'workers': 1,
      'objectives': [
        {'kind': 'collect', 'resource': 'food', 'amount': 10},
      ],
    });
    await t.pumpWidget(App(levels: FakeLevelRepository([level])));
    await t.pump();
    expect(find.text('1-1  First Crumbs'), findsOneWidget);
    expect(find.text('Collect 10 food'), findsOneWidget);
    expect(find.byKey(const Key('level_sandbox')), findsOneWidget);
  });
}
