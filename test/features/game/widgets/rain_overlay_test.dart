import 'package:bug_colony/features/game/widgets/rain_overlay.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

Widget _wrap(FloodPhase phase) => Directionality(
  textDirection: TextDirection.ltr,
  child: SizedBox(width: 400, height: 200, child: RainOverlay(phase: phase)),
);

void main() {
  testWidgets('draws while raining and never blocks touches', (t) async {
    await t.pumpWidget(_wrap(FloodPhase.raining));
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('rain_overlay')), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const Key('rain_overlay')),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
  });

  testWidgets('dry and draining phases settle without errors', (t) async {
    await t.pumpWidget(_wrap(FloodPhase.raining));
    await t.pump(const Duration(milliseconds: 300));
    await t.pumpWidget(_wrap(FloodPhase.draining));
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpWidget(_wrap(FloodPhase.dry));
    await t.pump(const Duration(milliseconds: 100));
    expect(t.takeException(), isNull);
  });
}
