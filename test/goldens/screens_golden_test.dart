@Tags(['golden'])
library;

import 'dart:io';

import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/app/ui/game_theme.dart';
import 'package:bug_colony/app/ui/garden_background.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/game/widgets/briefing_card.dart';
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
}
