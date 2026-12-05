import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:bug_colony/features/progress/data/file_blob_store.dart';
import 'package:bug_colony/features/progress/data/progress_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

LevelDefinition _level(String id, {int amber = 0}) => LevelDefinition.fromJson({
  'id': id,
  'name': id,
  'chapter': 1,
  'map': ['o.'],
  'storage': [
    [0, 0],
  ],
  'workers': 1,
  'objectives': [
    {'kind': 'survive', 'seconds': 5},
  ],
  'rewardAmber': amber,
});

void main() {
  group('FileBlobStore', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('blob'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('missing reads null; writes replace and leave no temp file', () async {
      final store = FileBlobStore(Directory('${dir.path}/nested'));
      expect(await store.read('k'), isNull);
      await store.write('k', 'one');
      await store.write('k', 'two');
      expect(await store.read('k'), 'two');
      final names = Directory('${dir.path}/nested')
          .listSync()
          .map((e) => e.uri.pathSegments.last)
          .toList();
      expect(names, ['k.json']);
    });
  });

  group('ProgressRepository', () {
    test('fresh when nothing is saved; round-trips', () async {
      final store = MemoryBlobStore();
      final repo = ProgressRepository(store);
      expect(await repo.load(), const PlayerProgress());
      final p = const PlayerProgress().recordWin('1-1', 2, rewardAmber: 1);
      await repo.save(p);
      expect(await repo.load(), p);
      final json = jsonDecode(store.blobs['progress']!) as Map;
      expect(json['version'], PlayerProgress.schemaVersion);
    });

    test('unreadable save starts fresh and is copied aside', () async {
      final store = MemoryBlobStore()..blobs['progress'] = '{"version": 99}';
      expect(await ProgressRepository(store).load(), const PlayerProgress());
      expect(store.blobs['progress.unreadable'], '{"version": 99}');
      store.blobs['progress'] = 'not json';
      expect(await ProgressRepository(store).load(), const PlayerProgress());
    });
  });

  group('ProgressCubit', () {
    late MemoryBlobStore store;
    setUp(() => store = MemoryBlobStore());

    blocTest<ProgressCubit, PlayerProgress>(
      'a win is saved; an equal or worse replay writes nothing',
      build: () => ProgressCubit(ProgressRepository(store)),
      act: (c) async {
        await c.recordWin(_level('1-1', amber: 2), 2);
        await c.recordWin(_level('1-1', amber: 2), 2);
        await c.recordWin(_level('1-1', amber: 2), 1);
      },
      expect: () => [
        const PlayerProgress(bestStars: {'1-1': 2}, amber: 2),
      ],
      verify: (_) => expect(store.writes, 1),
    );

    blocTest<ProgressCubit, PlayerProgress>(
      'load emits what was saved',
      setUp: () => store.blobs['progress'] =
          '{"version":1,"bestStars":{"1-1":3},"amber":1}',
      build: () => ProgressCubit(ProgressRepository(store)),
      act: (c) => c.load(),
      expect: () => [
        const PlayerProgress(bestStars: {'1-1': 3}, amber: 1),
      ],
    );
  });
}
