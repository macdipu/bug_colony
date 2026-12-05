import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/decor_baker.dart';
import 'package:bug_colony/features/game/flame/world/decor_scatter.dart';
import 'package:flame_3d/game.dart';
import 'package:flutter_test/flutter_test.dart';

Geometry _triangle() => Geometry()
  ..addVertex(Vector3(1, 0, 0), Vector3(1, 0, 0), 0.25, 0.5)
  ..addVertex(Vector3(0, 1, 0), Vector3(0, 1, 0))
  ..addVertex(Vector3(0, 0, 1), Vector3(0, 0, 1))
  ..indices.addAll([0, 1, 2]);

DecorSpot _spot(DecorKind kind, {double angle = 0, double scale = 1}) =>
    DecorSpot(kind: kind, x: 5, z: 7, angle: angle, scale: scale);

void main() {
  const baker = DecorBaker();

  test('places, scales and turns props like a ModelComponent would', () {
    final out = baker.bake(
      [_spot(DecorKind.pebbles, angle: math.pi / 2, scale: 2)],
      {DecorKind.pebbles: _triangle()},
    );
    expect(out, hasLength(1));
    final g = out.single;
    const s = 2 * DecorBaker.readableScale;
    // A quarter turn about +y takes +x to -z.
    expect(g.positions[0], closeTo(5, 1e-9));
    expect(g.positions[1], closeTo(0, 1e-9));
    expect(g.positions[2], closeTo(7 - s, 1e-9));
    // +y stays up, at the scaled height.
    expect(g.positions[4], closeTo(s, 1e-9));
    // +z goes to +x.
    expect(g.positions[6], closeTo(5 + s, 1e-9));
    expect(g.positions[8], closeTo(7, 1e-9));
    // Normals turn but do not scale.
    expect(g.normals[0], closeTo(0, 1e-9));
    expect(g.normals[2], closeTo(-1, 1e-9));
    expect(g.uvs.take(2), [0.25, 0.5]);
  });

  test('offsets indices of later props and skips missing kinds', () {
    final out = baker.bake(
      [
        _spot(DecorKind.pebbles),
        _spot(DecorKind.daisy),
        _spot(DecorKind.pebbles),
      ],
      {DecorKind.pebbles: _triangle()},
    );
    expect(out.single.vertexCount, 6);
    expect(out.single.indices, [0, 1, 2, 3, 4, 5]);
  });

  test('starts a new geometry before 16-bit indices overflow', () {
    final big = Geometry();
    for (var i = 0; i < 30000; i++) {
      big.addVertex(Vector3.zero(), Vector3(0, 1, 0));
    }
    big.indices.addAll([0, 1, 2]);
    final out = baker.bake(List.filled(5, _spot(DecorKind.boulder)), {
      DecorKind.boulder: big,
    });
    expect(out.map((g) => g.vertexCount), [60000, 60000, 30000]);
    for (final g in out) {
      expect(g.vertexCount, lessThanOrEqualTo(DecorBaker.maxVertices));
    }
  });

  test('no spots, no geometry', () {
    expect(baker.bake([], {DecorKind.pebbles: _triangle()}), isEmpty);
  });
}
