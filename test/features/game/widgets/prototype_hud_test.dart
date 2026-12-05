import 'package:bug_colony/features/game/widgets/prototype_hud.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows stats, cell and reports ant presets', (tester) async {
    int? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrototypeHud(
            fps: 59.6,
            antCount: 30,
            selectedCell: const GridPos(3, 4),
            onAntCount: (n) => picked = n,
          ),
        ),
      ),
    );
    expect(find.text('60 fps · 30 ants · 0 draws'), findsOneWidget);
    expect(find.text('Cell (3, 4)'), findsOneWidget);
    await tester.tap(find.text('100'));
    expect(picked, 100);
  });

  testWidgets('asks for a tap when nothing is selected', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrototypeHud(
            fps: 0,
            antCount: 0,
            selectedCell: null,
            onAntCount: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Tap a cell'), findsOneWidget);
  });
}
