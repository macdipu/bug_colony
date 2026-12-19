import 'dart:convert';
import 'dart:io';

import 'package:bug_colony/features/game/flame/build/rooms_layer.dart';
import 'package:bug_colony/features/game/flame/model/static_glb.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

Set<GridPos> _rect(int x0, int y0, int w, int h) => {
  for (var y = y0; y < y0 + h; y++)
    for (var x = x0; x < x0 + w; x++) GridPos(x, y),
};

void main() {
  group('startingStorageRect', () {
    test('returns origin and size of a full rectangle', () {
      expect(RoomsLayer.startingStorageRect(_rect(2, 4, 3, 3)), (
        const GridPos(2, 4),
        3,
        3,
      ));
      expect(RoomsLayer.startingStorageRect(_rect(5, 1, 2, 4)), (
        const GridPos(5, 1),
        2,
        4,
      ));
    });

    test('skips storage too small for the goods heaps', () {
      expect(RoomsLayer.startingStorageRect({}), isNull);
      expect(RoomsLayer.startingStorageRect({const GridPos(1, 1)}), isNull);
      expect(RoomsLayer.startingStorageRect(_rect(0, 0, 3, 1)), isNull);
    });

    test('skips storage that does not fill its bounding box', () {
      final lShape = _rect(0, 0, 3, 3)..remove(const GridPos(2, 2));
      expect(RoomsLayer.startingStorageRect(lShape), isNull);
    });

    test('dresses the pre-built storage of every shipped level', () {
      final files = Directory('assets/levels')
          .listSync()
          .whereType<File>()
          .where((f) => RegExp(r'\d+-\d+\.json$').hasMatch(f.path));
      expect(files, isNotEmpty);
      for (final f in files) {
        final level = LevelDefinition.fromJson(
          jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
        );
        expect(
          RoomsLayer.startingStorageRect(level.storage),
          isNotNull,
          reason: f.path,
        );
      }
    });
  });

  test('room dressing stays on its footprint', () {
    // Banks hug the walls and props hug the corners (A2.3): nothing may
    // spill onto the soil or tunnel cells around the room. Heaps may sink
    // into the floor, so height is not checked.
    for (final type in StructureType.values) {
      final name = RoomsLayer.modelName(type);
      final g = parseStaticGlb(
        File('assets/models/$name.glb').readAsBytesSync(),
      );
      const eps = 1e-3;
      for (var i = 0; i < g.vertexCount; i++) {
        final x = g.positions[i * 3];
        final z = g.positions[i * 3 + 2];
        expect(x.abs(), lessThanOrEqualTo(type.width / 2 + eps), reason: name);
        expect(z.abs(), lessThanOrEqualTo(type.height / 2 + eps), reason: name);
      }
    }
  });
}
