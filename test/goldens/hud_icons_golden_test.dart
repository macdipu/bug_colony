@Tags(['golden'])
library;

import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Contact sheet of the HUD icons at three sizes on the HUD panel colour,
/// for review (A5.2): `bash scripts/golden.sh --update`.
void main() {
  testWidgets('hud icons', (t) async {
    t.view
      ..physicalSize = const Size(2700, 240)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: const Color(0xFF2A1A0E),
          child: RepaintBoundary(
            key: const Key('sheet'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final size in [18.0, 32.0, 56.0])
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final g in HudGlyph.values) HudIcon(g, size: size),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(const Key('sheet')),
      matchesGoldenFile('hud_icons.png'),
    );
    expect(GameColors.amber, isNotNull);
  });
}
