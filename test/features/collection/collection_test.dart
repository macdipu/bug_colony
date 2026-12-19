import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/collection/data/collection_entry.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

LevelDefinition _level(String id, Map<String, Object?> extra) =>
    LevelDefinition.fromJson({
      'id': id,
      'name': id,
      'chapter': 1,
      'map': ['oo..'],
      'storage': [
        [0, 0],
      ],
      'workers': 1,
      'objectives': [
        {'kind': 'survive', 'seconds': 5},
      ],
      ...extra,
    });

void main() {
  final levels = [
    _level('a', {
      'structures': ['nursery'],
    }),
    _level('b', {
      'queen': [1, 0],
      'predators': [
        {
          'spawn': [3, 0],
          'atSeconds': 1,
        },
      ],
    }),
  ];

  test('nothing met before any win; completed levels reveal cards', () {
    expect(metEntries(levels, const PlayerProgress()), isEmpty);
    final p = const PlayerProgress().recordWin('a', 1);
    expect(metEntries(levels, p), {'worker', 'storage', 'nursery'});
    expect(metEntries(levels, p.recordWin('b', 1)), {
      'worker',
      'storage',
      'nursery',
      'queen',
      'brood',
      'spider',
    });
    expect(collectionEntries.map((e) => e.id).toSet(), hasLength(8));
  });

  testWidgets('menu opens the collection with locked cards', (t) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] = '{"version":1,"bestStars":{"a":1}}';
    await t.pumpWidget(
      App(
        store: store,
        levels: FakeLevelRepository(levels),
        audio: FakeAudioService(),
      ),
    );
    await t.pump();
    await t.tap(find.byKey(const Key('menu_collection')));
    await t.pumpAndSettle();
    expect(find.text('Worker Ant'), findsOneWidget);
    expect(find.text('Nursery'), findsOneWidget);
    expect(find.text('???'), findsNWidgets(5));
    // Game panels, not stock Material cards (M6.6).
    expect(find.byType(Card), findsNothing);
  });
}
