import 'dart:convert';
import 'dart:io';

import 'package:bug_colony/features/game/flame/build/room_dressing_baker.dart';
import 'package:bug_colony/features/game/flame/build/rooms_layer.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/model/static_glb.dart';
import 'package:bug_colony/features/game/level/prototype_level.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

Set<GridPos> _rect(int x0, int y0, int w, int h) => {
  for (var y = y0; y < y0 + h; y++)
    for (var x = x0; x < x0 + w; x++) GridPos(x, y),
};

StructureView _room(
  int id,
  StructureType type,
  int x,
  int y, {
  double progress = 1,
}) => StructureView(
  id: id,
  type: type,
  origin: GridPos(x, y),
  progress: progress,
  dug: true,
);

Map<StructureType, Geometry> _shapes() => {
  for (final type in StructureType.values)
    type: parseStaticGlb(
      File('assets/models/${RoomsLayer.modelName(type)}.glb').readAsBytesSync(),
    ),
};

LevelDefinition _level(String id) => LevelDefinition.fromJson(
  jsonDecode(File('assets/levels/$id.json').readAsStringSync())
      as Map<String, Object?>,
);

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

  group('placements', () {
    test('dresses the pre-built storage stretched over its rectangle', () {
      final out = RoomsLayer.placements([], _rect(2, 4, 4, 2));
      final p = out.single;
      expect(p.type, StructureType.storage);
      expect((p.x, p.z), (4.0, 5.0));
      expect((p.scaleX, p.scaleZ), (4 / 3, 2 / 3));
    });

    test('adds finished rooms at their footprint centre, skips the rest', () {
      final out = RoomsLayer.placements([
        _room(1, StructureType.nursery, 6, 3),
        _room(2, StructureType.barracks, 9, 3, progress: 0.5),
        _room(3, StructureType.queenChamber, 1, 8),
      ], {});
      expect(
        [for (final p in out) (p.type, p.x, p.z, p.scaleX)],
        [
          (StructureType.nursery, 7.0, 4.0, 1.0),
          (StructureType.queenChamber, 2.5, 9.5, 1.0),
        ],
      );
    });
  });

  group('draw count (M7.2): one draw for all room dressing', () {
    // Before the merge every placement was its own skinned ModelComponent
    // (one primitive, so one draw each); after, the baked surfaces.
    const baker = RoomDressingBaker();
    final shapes = _shapes();

    (int, int) draws(List<StructureView> rooms, Set<GridPos> storage) {
      final spots = RoomsLayer.placements(rooms, storage);
      return (spots.length, baker.bake(spots, shapes).length);
    }

    test('sandbox with one room of each type built', () {
      final level = PrototypeLevel.definition();
      final rooms = [
        _room(1, StructureType.storage, 10, 5),
        _room(2, StructureType.nursery, 14, 5),
        _room(3, StructureType.barracks, 17, 5),
        _room(4, StructureType.queenChamber, 10, 9),
      ];
      expect(draws([], level.storage), (1, 1));
      expect(draws(rooms, level.storage), (5, 1));
    });

    test('level 3-5 with six rooms built', () {
      final level = _level('3-5');
      final rooms = [
        for (var i = 0; i < 6; i++)
          _room(
            i,
            [
              StructureType.storage,
              StructureType.nursery,
              StructureType.barracks,
            ][i % 3],
            i * 3,
            10,
          ),
      ];
      expect(draws(rooms, level.storage), (7, 1));
    });

    test('forty rooms still fit one surface', () {
      final rooms = [
        for (var i = 0; i < 40; i++)
          _room(i, StructureType.values[i % 4], (i % 8) * 3, (i ~/ 8) * 3),
      ];
      expect(draws(rooms, PrototypeLevel.definition().storage), (41, 1));
    });
  });
}
