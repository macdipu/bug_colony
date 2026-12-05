import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:flame_3d/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Geometry', () {
    test('quad adds 4 vertices and 2 triangles', () {
      final g = Geometry()
        ..addQuad(
          Vector3(0, 0, 0),
          Vector3(1, 0, 0),
          Vector3(1, 0, 1),
          Vector3(0, 0, 1),
          Vector3(0, 1, 0),
        );
      expect(g.vertexCount, 4);
      expect(g.triangleCount, 2);
      expect(g.normals.sublist(0, 3), [0, 1, 0]);
      expect(g.isEmpty, isFalse);
    });

    test('box has 6 faces, ellipsoid and tube are closed grids', () {
      expect(
        (Geometry()..addBox(Vector3.zero(), Vector3.all(1))).triangleCount,
        12,
      );
      final e = Geometry()
        ..addEllipsoid(Vector3.zero(), Vector3(1, 2, 3), segments: 8, rings: 4);
      expect(e.vertexCount, 9 * 5);
      expect(e.triangleCount, 8 * 4 * 2);
      final t = Geometry()..addTube(Vector3.zero(), Vector3(0, 1, 0), 0.1);
      expect(t.triangleCount, 10);
      final d = Geometry()..addDisc(Vector3.zero(), 1, 1, sides: 6);
      expect(d.triangleCount, 6);
    });

    test('ellipsoid normals are unit length and point outwards', () {
      final g = Geometry()..addEllipsoid(Vector3(1, 1, 1), Vector3(0.5, 1, 2));
      for (var i = 0; i < g.vertexCount; i++) {
        final n = Vector3(
          g.normals[i * 3],
          g.normals[i * 3 + 1],
          g.normals[i * 3 + 2],
        );
        final p = Vector3(
          g.positions[i * 3],
          g.positions[i * 3 + 1],
          g.positions[i * 3 + 2],
        );
        expect(n.length, closeTo(1, 1e-5));
        expect(n.dot(p - Vector3(1, 1, 1)), greaterThanOrEqualTo(-1e-6));
      }
    });

    test('zero-length tube adds nothing', () {
      final g = Geometry()..addTube(Vector3.zero(), Vector3.zero(), 1);
      expect(g.isEmpty, isTrue);
    });

    test('indices always point at existing vertices', () {
      final g = Geometry()
        ..addBox(Vector3.zero(), Vector3.all(1))
        ..addEllipsoid(Vector3.zero(), Vector3.all(1))
        ..addTube(Vector3.zero(), Vector3(1, 1, 1), 0.1)
        ..addDisc(Vector3.zero(), 1, 2);
      expect(g.indices.every((i) => i >= 0 && i < g.vertexCount), isTrue);
      expect(g.uvs.length, g.vertexCount * 2);
    });
  });
}
