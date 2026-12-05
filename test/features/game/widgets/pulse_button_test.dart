import 'package:bug_colony/features/game/widgets/pulse_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget w) => MaterialApp(home: Scaffold(body: w));

void main() {
  testWidgets('ready, cooling and boosting states', (t) async {
    var pressed = 0;
    Widget button(int cooldown, int boost) => _wrap(
      PulseButton(
        cooldownSeconds: cooldown,
        boostSeconds: boost,
        foodCost: 3,
        onPressed: () => pressed++,
      ),
    );

    await t.pumpWidget(button(0, 0));
    expect(find.text('Pulse (3 food)'), findsOneWidget);
    await t.tap(find.byKey(const Key('pulse_button')));
    expect(pressed, 1);

    await t.pumpWidget(button(40, 12));
    expect(find.text('Boost 12s'), findsOneWidget);

    await t.pumpWidget(button(40, 0));
    expect(find.text('Pulse in 40s'), findsOneWidget);
    await t.tap(find.byKey(const Key('pulse_button')));
    expect(pressed, 1, reason: 'disabled while cooling down');
  });
}
