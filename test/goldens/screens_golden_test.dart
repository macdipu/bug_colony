@Tags(['golden'])
library;

import 'dart:io';

import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/app/ui/game_icon_button.dart';
import 'package:bug_colony/app/ui/game_theme.dart';
import 'package:bug_colony/app/ui/garden_background.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/game/cubit/build_tool.dart';
import 'package:bug_colony/features/game/widgets/briefing_card.dart';
import 'package:bug_colony/features/game/widgets/build_toolbar.dart';
import 'package:bug_colony/features/game/widgets/hint_banner.dart';
import 'package:bug_colony/features/game/widgets/objectives_panel.dart';
import 'package:bug_colony/features/game/widgets/priority_panel.dart';
import 'package:bug_colony/features/game/widgets/pulse_button.dart';
import 'package:bug_colony/features/game/widgets/resource_bar.dart';
import 'package:bug_colony/features/game/widgets/result_overlay.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/menu/view/how_to_play_page.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Screenshots of the menu screens with real fonts and portraits, for
/// reviewing the look (ADR-0004) without a device:
///   bash scripts/golden.sh --update   (PNGs in test/goldens/screens/)
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final f in files) {
      final bytes = File('$dir/$f').readAsBytesSync();
      loader.addFont(Future.syncValue(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await family('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-black.ttf',
    'roboto-italic.ttf',
  ]);
  await family('MaterialIcons', ['materialicons-regular.otf']);
}

List<LevelDefinition> _shipped() => [
  for (final id in File(
    'assets/levels/index.json',
  ).readAsStringSync().split(RegExp('[^0-9-]+')).where((s) => s.contains('-')))
    LevelDefinition.parse(File('assets/levels/$id.json').readAsStringSync()),
];

Future<void> _settle(WidgetTester t) async {
  // Portraits decode off the fake clock.
  for (var i = 0; i < 3; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await t.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.views.first
      ..physicalSize = const Size(914, 411)
      ..devicePixelRatio = 1;
  });

  Future<void> shot(WidgetTester t, String name) async {
    await _settle(t);
    await expectLater(
      find.byType(MaterialApp).first,
      matchesGoldenFile('screens/$name.png'),
    );
  }

  final store = MemoryBlobStore()
    ..blobs['progress'] =
        '{"version":1,"bestStars":{"1-1":3,"1-2":2,"1-3":3,"1-4":1,"1-5":2,'
        '"2-1":3},"amber":5}'
    ..blobs['settings'] = '{"howToSeen":true}';

  testWidgets('menu', (t) async {
    await t.pumpWidget(
      App(
        store: store,
        levels: FakeLevelRepository(_shipped()),
        audio: FakeAudioService(),
      ),
    );
    await shot(t, 'menu');
    await t.tap(find.byKey(const Key('menu_play')));
    await t.pump(const Duration(seconds: 1));
    await shot(t, 'level_select');
  });

  testWidgets('how to play', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: gameTheme(),
        debugShowCheckedModeBanner: false,
        home: HowToPlayPage(onDone: () {}),
      ),
    );
    await shot(t, 'how_to_play');
  });

  Widget overlay(Widget child) => MaterialApp(
    theme: gameTheme(),
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      body: Stack(children: [const GardenBackground(skyFraction: 0.3), child]),
    ),
  );

  testWidgets('briefing', (t) async {
    final level = _shipped().firstWhere((l) => l.id == '2-3');
    await t.pumpWidget(overlay(BriefingCard(level: level, onStart: () {})));
    await shot(t, 'briefing');
  });

  testWidgets('result lost', (t) async {
    await t.pumpWidget(
      overlay(
        ResultOverlay(
          outcome: const LevelLost(LossReason.queenLost),
          onRetry: () {},
          onLevels: () {},
        ),
      ),
    );
    await shot(t, 'result_lost');
  });

  testWidgets('hud', (t) async {
    final level = _shipped().firstWhere((l) => l.id == '2-1');
    await t.pumpWidget(
      overlay(
        SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ObjectivesPanel(
                        level: level,
                        primary: const [],
                        optional: const [],
                        seconds: 75,
                      ),
                      const HintBanner(hints: ['Drag the Explore slider.']),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ResourceBar(
                        inventory: Inventory.of(const {
                          ResourceType.food: 14,
                          ResourceType.wood: 3,
                          ResourceType.amber: 1,
                        }),
                      ),
                      const SizedBox(width: 4),
                      GameIconButton(
                        glyph: HudGlyph.pause,
                        tooltip: 'Pause',
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: BuildToolbar(
                    tool: BuildTool.dig,
                    onTool: (_) {},
                    message: 'Dig order placed',
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PulseButton(
                        cooldownSeconds: 0,
                        boostSeconds: 0,
                        foodCost: 3,
                        onPressed: () {},
                      ),
                      const SizedBox(height: 6),
                      PriorityPanel(
                        priorities: Priorities.standard(),
                        onChanged: (_, _) {},
                        explore: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await shot(t, 'hud');
  });

  Future<void> openFromMenu(
    WidgetTester t,
    String key, {
    BlobStore? from,
  }) async {
    await t.pumpWidget(
      App(
        store: from ?? store,
        levels: FakeLevelRepository(_shipped()),
        audio: FakeAudioService(),
      ),
    );
    await _settle(t);
    await t.tap(find.byKey(Key(key)));
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('shop', (t) async {
    await openFromMenu(
      t,
      'menu_shop',
      from: MemoryBlobStore()
        ..blobs['progress'] =
            '{"version":1,"amber":4,"upgrades":{"strongJaws":3,"busyHands":1}}'
        ..blobs['settings'] = '{"howToSeen":true}',
    );
    await shot(t, 'shop');
  });

  testWidgets('settings', (t) async {
    await openFromMenu(t, 'menu_settings');
    await shot(t, 'settings');
  });

  testWidgets('collection', (t) async {
    await openFromMenu(t, 'menu_collection');
    await shot(t, 'collection');
  });

  testWidgets('result won', (t) async {
    await t.pumpWidget(
      overlay(
        ResultOverlay(
          outcome: const LevelWon(stars: 2, seconds: 50),
          onRetry: () {},
          onLevels: () {},
          onNext: () {},
        ),
      ),
    );
    await shot(t, 'result_won');
  });
}
