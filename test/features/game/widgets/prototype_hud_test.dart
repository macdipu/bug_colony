import 'package:bug_colony/features/game/widgets/prototype_hud.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the sandbox HUD shows the nest stage', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrototypeHud(
            fps: 60,
            antCount: 30,
            selectedCell: null,
            onAntCount: (_) {},
            stage: 'Growing colony',
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('hud_stage')), findsOneWidget);
    expect(find.text('Growing colony'), findsOneWidget);
  });
}
