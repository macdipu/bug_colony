import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/analytics/analytics_event.dart';
import 'package:bug_colony/features/analytics/analytics_service.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/levels/widgets/chapter_map.dart';
import 'package:bug_colony/features/levels/widgets/map_terrain.dart';
import 'package:bug_colony/features/menu/view/how_to_play_page.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/find_glyph.dart';

LevelDefinition _level(String id, String name, {int chapter = 1}) =>
    LevelDefinition.fromJson({
      'id': id,
      'name': name,
      'chapter': chapter,
      'map': ['o.'],
      'storage': [
        [0, 0],
      ],
      'workers': 1,
      'objectives': [
        {'kind': 'collect', 'resource': 'food', 'amount': 10},
      ],
    });

void main() {
  final levels = FakeLevelRepository([
    _level('1-1', 'First Crumbs'),
    _level('1-2', 'Second'),
    _level('1-3', 'Third'),
  ]);

  testWidgets('new player: first level open, the rest locked', (t) async {
    await t.pumpWidget(
      App(store: MemoryBlobStore(), levels: levels, audio: FakeAudioService()),
    );
    await t.tap(find.byKey(const Key('menu_play')));
    await t.pumpAndSettle();
    // A new player sees How to play first.
    expect(find.byKey(const Key('howto_skip')), findsOneWidget);
    await t.tap(find.byKey(const Key('howto_skip')));
    await t.pumpAndSettle();
    expect(find.text('First Crumbs'), findsOneWidget);
    expect(findGlyph(HudGlyph.lock), findsNWidgets(2));
    expect(find.byKey(const Key('level_sandbox')), findsOneWidget);
    expect(find.text('Chapter 1 · Backyard'), findsOneWidget);
  });

  howToMain();
  mapArtMain();

  testWidgets('saved progress shows stars, amber and the next unlock', (
    t,
  ) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] = '{"version":1,"bestStars":{"1-1":2},"amber":3}'
      ..blobs['settings'] = '{"howToSeen":true}';
    await t.pumpWidget(
      App(store: store, levels: levels, audio: FakeAudioService()),
    );
    await t.pump();
    await t.tap(find.byKey(const Key('menu_play')));
    await t.pumpAndSettle();
    expect(findGlyph(HudGlyph.lock), findsOneWidget);
    expect(t.widget<Text>(find.byKey(const Key('total_stars'))).data, ' 2');
    expect(t.widget<Text>(find.byKey(const Key('amber'))).data, ' 3');
  });
}

void howToMain() {
  testWidgets('How to play: Next through every step, then never again', (
    t,
  ) async {
    final analytics = FakeAnalyticsService();
    final store = MemoryBlobStore();
    await t.pumpWidget(
      App(
        store: store,
        levels: FakeLevelRepository([_level('1-1', 'First Crumbs')]),
        audio: FakeAudioService(),
        analytics: analytics,
      ),
    );
    await t.tap(find.byKey(const Key('menu_play')));
    await t.pumpAndSettle();
    for (var i = 0; i < HowToPlayPage.steps.length; i++) {
      expect(find.text(HowToPlayPage.steps[i].title), findsOneWidget);
      await t.tap(find.byKey(const Key('howto_next')));
      await t.pumpAndSettle();
    }
    expect(find.text('First Crumbs'), findsOneWidget);
    expect(store.blobs['settings'], contains('"howToSeen":true'));
    expect(analytics.logged.map((e) => e.kind), [AnalyticsKind.tutorialDone]);

    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('menu_play')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('howto_skip')), findsNothing);

    // Still reachable from the menu.
    await t.pageBack();
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('menu_howto')));
    await t.pumpAndSettle();
    expect(find.text(HowToPlayPage.steps.first.title), findsOneWidget);
  });
}

void mapArtMain() {
  testWidgets('each chapter has its map art; locked chapters fade', (t) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] = '{"version":1,"bestStars":{"1-1":3},"amber":1}'
      ..blobs['settings'] = '{"howToSeen":true}';
    await t.pumpWidget(
      App(
        store: store,
        levels: FakeLevelRepository([
          _level('1-1', 'First Crumbs'),
          _level('1-2', 'Second'),
          _level('2-1', 'Spores', chapter: 2),
          _level('3-1', 'Stones', chapter: 3),
        ]),
        audio: FakeAudioService(),
      ),
    );
    await t.pump();
    await t.tap(find.byKey(const Key('menu_play')));
    await t.pumpAndSettle();
    ChapterMap map(int n) => t.widget<ChapterMap>(
      find.byKey(Key('chapter_map_$n'), skipOffstage: false),
    );
    expect(map(1).terrain, MapTerrain.garden);
    expect(map(1).locked, isFalse);
    expect(map(2).terrain, MapTerrain.mushroomForest);
    expect(map(2).locked, isTrue);
    expect(map(1).points, hasLength(2));
    // Stars and the open level stay on top of the art.
    expect(find.text('First Crumbs'), findsOneWidget);
    expect(find.text('Second'), findsOneWidget);
    expect(findGlyph(HudGlyph.star), findsWidgets);
    // Scroll down: chapter 3's rock map is there, locked.
    await t.scrollUntilVisible(
      find.byKey(const Key('chapter_map_3')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(map(3).terrain, MapTerrain.rockyUnderground);
    expect(map(3).locked, isTrue);
  });
}
