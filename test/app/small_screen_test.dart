import 'dart:io';

import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/app/ui/game_theme.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/game/widgets/briefing_card.dart';
import 'package:bug_colony/features/game/widgets/result_overlay.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

LevelDefinition _level(String id) => LevelDefinition.fromJson({
  'id': id,
  'name': 'Level $id',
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

List<LevelDefinition> _shipped() => [
  for (final f in Directory('assets/levels').listSync().whereType<File>())
    if (!f.path.endsWith('index.json'))
      LevelDefinition.parse(f.readAsStringSync()),
];

/// The smallest supported phone in landscape (A6.1): 640x360 dp, less the
/// system bars. Any overflow fails the test through the framework error.
void _smallPhone(WidgetTester t) {
  t.view
    // On Android 11 and older the 3-button bar takes 48 dp beside the app
    // in landscape, so a 640x360 phone gives the app 592x360 (seen on a
    // Nexus 5 AVD), less the status bar.
    ..physicalSize = const Size(1184, 720)
    ..devicePixelRatio = 2
    ..padding = const FakeViewPadding(top: 48)
    ..viewPadding = const FakeViewPadding(top: 48);
  addTearDown(t.view.reset);
}

Widget _overlay(Widget child) => MaterialApp(
  theme: gameTheme(),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('menu screens fit a 640x360 dp landscape phone', (t) async {
    _smallPhone(t);
    await t.pumpWidget(
      App(
        store: MemoryBlobStore(),
        levels: FakeLevelRepository([_level('1-1'), _level('1-2')]),
        audio: FakeAudioService(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('menu_play')), findsOneWidget);

    for (final key in ['menu_shop', 'menu_collection', 'menu_settings']) {
      await t.tap(find.byKey(Key(key)));
      await t.pumpAndSettle();
      await t.pageBack();
      await t.pumpAndSettle();
    }

    await t.tap(find.byKey(const Key('menu_play')));
    await t.pumpAndSettle();
    // First Play shows How to play; walk every step.
    while (find.byKey(const Key('howto_next')).evaluate().isNotEmpty) {
      await t.tap(find.byKey(const Key('howto_next')));
      await t.pumpAndSettle();
    }
    expect(find.text('Level 1-1'), findsOneWidget);
  });

  testWidgets('every shipped briefing fits with Start visible', (t) async {
    _smallPhone(t);
    final levels = _shipped();
    expect(levels, hasLength(15));
    for (final level in levels) {
      await t.pumpWidget(_overlay(BriefingCard(level: level, onStart: () {})));
      await t.pump();
      expect(
        find.byKey(const Key('briefing_start')).hitTestable(),
        findsOneWidget,
        reason: level.id,
      );
    }
  });

  testWidgets('win and loss results fit', (t) async {
    _smallPhone(t);
    for (final outcome in const [
      LevelWon(stars: 3, seconds: 600),
      LevelLost(LossReason.queenLost),
    ]) {
      await t.pumpWidget(
        _overlay(
          ResultOverlay(
            outcome: outcome,
            onRetry: () {},
            onLevels: () {},
            onNext: () {},
          ),
        ),
      );
      await t.pump();
      expect(
        find.byKey(const Key('result_retry')).hitTestable(),
        findsOneWidget,
      );
    }
  });
}
