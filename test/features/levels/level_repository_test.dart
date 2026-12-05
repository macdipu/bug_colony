import 'dart:convert';

import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Serves a fixed map of asset paths to text and counts reads.
class _MapBundle extends CachingAssetBundle {
  _MapBundle(this.files);

  final Map<String, String> files;
  int loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    final text = files[key];
    if (text == null) throw StateError('missing $key');
    return ByteData.sublistView(Uint8List.fromList(utf8.encode(text)));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final data = await load(key);
    return utf8.decode(data.buffer.asUint8List());
  }
}

String _level(String id) => jsonEncode({
  'id': id,
  'name': 'Level $id',
  'chapter': 1,
  'map': ['o.'],
  'storage': [
    [0, 0],
  ],
  'workers': 1,
  'objectives': [
    {'kind': 'survive', 'seconds': 5},
  ],
});

void main() {
  test('loads levels in index order and caches them', () async {
    final bundle = _MapBundle({
      'assets/levels/index.json': '{"levels": ["b", "a"]}',
      'assets/levels/a.json': _level('a'),
      'assets/levels/b.json': _level('b'),
    });
    final repo = AssetLevelRepository(bundle: bundle);
    final levels = await repo.loadAll();
    expect([for (final l in levels) l.id], ['b', 'a']);
    final reads = bundle.loads;
    await repo.loadAll();
    expect(bundle.loads, reads);
  });

  test('the fake returns what it was given', () async {
    final repo = FakeLevelRepository(const []);
    expect(await repo.loadAll(), isEmpty);
  });
}
