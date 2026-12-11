import 'package:bug_colony/features/game/widgets/rain_banner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester t, FloodPhase phase) => t.pumpWidget(
    MaterialApp(
      home: Scaffold(body: RainBanner(phase: phase)),
    ),
  );

  testWidgets('hidden while dry', (t) async {
    await pump(t, FloodPhase.dry);
    expect(find.byKey(const Key('rain_banner')), findsNothing);
  });

  testWidgets('warns while it rains and says when it drains', (t) async {
    await pump(t, FloodPhase.raining);
    expect(find.textContaining('Seal the tunnels'), findsOneWidget);
    await pump(t, FloodPhase.draining);
    expect(find.textContaining('draining'), findsOneWidget);
  });
}
