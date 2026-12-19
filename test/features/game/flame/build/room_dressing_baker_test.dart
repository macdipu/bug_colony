import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/build/room_dressing_baker.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/decor_baker.dart';
import 'package:flame_3d/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

Geometry _triangle() => Geometry()
  ..addVertex(Vector3(1, 0.5, 0), Vector3(1, 0, 0), 0.25, 0.5)
  ..addVertex(Vector3(0, 1, 0), Vector3(0, 1, 0))
  ..addVertex(Vector3(0, 0, 1), Vector3(1, 1, 0))
  ..indices.addAll([0, 1, 2]);

void main() {
  const baker = RoomDressingBaker();

  test('places and stretches dressing like a scaled ModelComponent', () {
    final out = baker.bake(
      [
        const RoomPlacement(
          type: StructureType.storage,
          x: 5,
          z: 7,
          scaleX: 2,
          scaleZ: 0.5,
        ),
      ],
      {StructureType.storage: _triangle()},
    );
    final g = out.single;
    expect(g.positions.sublist(0, 3), [7, 0.5, 7]);
    expect(g.positions.sublist(6, 9), [5, 0, 7.5]);
    // Axis normals keep their direction; a slanted one tilts away from
    // the stretched axis and stays unit length.
    expect(g.normals.sublist(0, 3), [1, 0, 0]);
    expect(g.normals[6], closeTo(1 / math.sqrt(5), 1e-9));
    expect(g.normals[7], closeTo(2 / math.sqrt(5), 1e-9));
    expect(g.uvs.take(2), [0.25, 0.5]);
  });

  test('offsets indices of later rooms and skips missing types', () {
    final out = baker.bake(
      [
        const RoomPlacement(type: StructureType.nursery, x: 0, z: 0),
        const RoomPlacement(type: StructureType.barracks, x: 0, z: 0),
        const RoomPlacement(type: StructureType.nursery, x: 3, z: 0),
      ],
      {StructureType.nursery: _triangle()},
    );
    expect(out.single.vertexCount, 6);
    expect(out.single.indices, [0, 1, 2, 3, 4, 5]);
    expect(out.single.positions[9], 4);
  });

  test('starts a new geometry before 16-bit indices overflow', () {
    final big = Geometry();
    for (var i = 0; i < 30000; i++) {
      big.addVertex(Vector3.zero(), Vector3(0, 1, 0));
    }
    big.indices.addAll([0, 1, 2]);
    final out = baker.bake(
      List.filled(
        5,
        const RoomPlacement(type: StructureType.storage, x: 0, z: 0),
      ),
      {StructureType.storage: big},
    );
    expect(out.map((g) => g.vertexCount), [60000, 60000, 30000]);
    for (final g in out) {
      expect(g.vertexCount, lessThanOrEqualTo(DecorBaker.maxVertices));
    }
  });

  test('no rooms, no geometry', () {
    expect(baker.bake([], {StructureType.storage: _triangle()}), isEmpty);
  });
}
