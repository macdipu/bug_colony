import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

LevelDefinition _level(String id, String name) => LevelDefinition.fromJson({
  'id': id,
  'name': name,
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
    expect(find.text('1-1  First Crumbs'), findsOneWidget);
    expect(find.text('Collect 10 food'), findsNWidgets(3));
    expect(find.byIcon(Icons.lock), findsNWidgets(2));
    expect(find.byKey(const Key('level_sandbox')), findsOneWidget);
    expect(find.text('Chapter 1 · Backyard'), findsOneWidget);
  });

  testWidgets('saved progress shows stars, amber and the next unlock', (
    t,
  ) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] = '{"version":1,"bestStars":{"1-1":2},"amber":3}';
    await t.pumpWidget(
      App(store: store, levels: levels, audio: FakeAudioService()),
    );
    await t.pump();
    await t.tap(find.byKey(const Key('menu_play')));
    await t.pumpAndSettle();
    expect(find.byIcon(Icons.lock), findsOneWidget);
    expect(t.widget<Text>(find.byKey(const Key('total_stars'))).data, ' 2');
    expect(t.widget<Text>(find.byKey(const Key('amber'))).data, ' 3');
  });
}
