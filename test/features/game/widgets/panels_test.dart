import 'package:bug_colony/features/game/widgets/priority_panel.dart';
import 'package:bug_colony/features/game/widgets/resource_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('resource bar shows every resource amount', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ResourceBar(
            inventory: Inventory.of(const {
              ResourceType.food: 12,
              ResourceType.leaves: 3,
            }),
          ),
        ),
      ),
    );
    expect(find.text('12'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
  });

  testWidgets('priority panel shows shares and reports slider moves', (
    tester,
  ) async {
    TaskCategory? changed;
    int? value;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PriorityPanel(
            priorities: Priorities.standard(),
            onChanged: (c, v) {
              changed = c;
              value = v;
            },
          ),
        ),
      ),
    );
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('priority_defend')),
      const Offset(60, 0),
    );
    expect(changed, TaskCategory.defend);
    expect(value, greaterThan(15));
  });
}
