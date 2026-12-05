import 'dart:math' as math;

import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';

/// CPU-side triangle soup used to build meshes in code.
///
/// Kept free of GPU calls so builders can be unit-tested; [toSurface] is the
/// only step that touches flame_3d resources.
class Geometry {
  final List<double> positions = [];
  final List<double> normals = [];
  final List<double> uvs = [];
  final List<int> indices = [];

  int get vertexCount => positions.length ~/ 3;
  int get triangleCount => indices.length ~/ 3;
  bool get isEmpty => indices.isEmpty;

  int addVertex(Vector3 p, Vector3 n, [double u = 0, double v = 0]) {
    positions.addAll([p.x, p.y, p.z]);
    normals.addAll([n.x, n.y, n.z]);
    uvs.addAll([u, v]);
    return vertexCount - 1;
  }

  /// Quad a-b-c-d (any winding; materials draw both sides) with flat [normal].
  void addQuad(Vector3 a, Vector3 b, Vector3 c, Vector3 d, Vector3 normal) {
    final i = addVertex(a, normal, 0, 0);
    addVertex(b, normal, 1, 0);
    addVertex(c, normal, 1, 1);
    addVertex(d, normal, 0, 1);
    indices.addAll([i, i + 1, i + 2, i + 2, i + 3, i]);
  }

  /// Axis-aligned box, all six faces.
  void addBox(Vector3 center, Vector3 size) {
    final h = size / 2;
    final x0 = center.x - h.x;
    final x1 = center.x + h.x;
    final y0 = center.y - h.y;
    final y1 = center.y + h.y;
    final z0 = center.z - h.z;
    final z1 = center.z + h.z;
    addQuad(
      Vector3(x0, y1, z0),
      Vector3(x1, y1, z0),
      Vector3(x1, y1, z1),
      Vector3(x0, y1, z1),
      Vector3(0, 1, 0),
    );
    addQuad(
      Vector3(x0, y0, z1),
      Vector3(x1, y0, z1),
      Vector3(x1, y0, z0),
      Vector3(x0, y0, z0),
      Vector3(0, -1, 0),
    );
    addQuad(
      Vector3(x0, y0, z1),
      Vector3(x1, y0, z1),
      Vector3(x1, y1, z1),
      Vector3(x0, y1, z1),
      Vector3(0, 0, 1),
    );
    addQuad(
      Vector3(x1, y0, z0),
      Vector3(x0, y0, z0),
      Vector3(x0, y1, z0),
      Vector3(x1, y1, z0),
      Vector3(0, 0, -1),
    );
    addQuad(
      Vector3(x1, y0, z1),
      Vector3(x1, y0, z0),
      Vector3(x1, y1, z0),
      Vector3(x1, y1, z1),
      Vector3(1, 0, 0),
    );
    addQuad(
      Vector3(x0, y0, z0),
      Vector3(x0, y0, z1),
      Vector3(x0, y1, z1),
      Vector3(x0, y1, z0),
      Vector3(-1, 0, 0),
    );
  }

  /// Ellipsoid with smooth normals.
  void addEllipsoid(
    Vector3 center,
    Vector3 radii, {
    int segments = 10,
    int rings = 6,
  }) {
    final start = vertexCount;
    for (var r = 0; r <= rings; r++) {
      final phi = math.pi * r / rings;
      final sy = math.cos(phi);
      final sr = math.sin(phi);
      for (var s = 0; s <= segments; s++) {
        final theta = 2 * math.pi * s / segments;
        final unit = Vector3(sr * math.cos(theta), sy, sr * math.sin(theta));
        final p = Vector3(
          center.x + unit.x * radii.x,
          center.y + unit.y * radii.y,
          center.z + unit.z * radii.z,
        );
        // Normal of an ellipsoid: unit sphere normal scaled by 1/radii.
        final n = Vector3(unit.x / radii.x, unit.y / radii.y, unit.z / radii.z)
          ..normalize();
        addVertex(p, n, s / segments, r / rings);
      }
    }
    final stride = segments + 1;
    for (var r = 0; r < rings; r++) {
      for (var s = 0; s < segments; s++) {
        final a = start + r * stride + s;
        final b = a + stride;
        indices.addAll([a, b, a + 1, a + 1, b, b + 1]);
      }
    }
  }

  /// Open cylinder (no caps) from [a] to [b]; good enough for thin legs.
  void addTube(Vector3 a, Vector3 b, double radius, {int sides = 5}) {
    final axis = b - a;
    if (axis.length2 == 0) return;
    axis.normalize();
    final helper = axis.y.abs() < 0.9 ? Vector3(0, 1, 0) : Vector3(1, 0, 0);
    final u = axis.cross(helper)..normalize();
    final v = axis.cross(u)..normalize();
    final start = vertexCount;
    for (var i = 0; i <= sides; i++) {
      final t = 2 * math.pi * i / sides;
      final n = u * math.cos(t) + v * math.sin(t);
      addVertex(a + n * radius, n, i / sides, 0);
      addVertex(b + n * radius, n, i / sides, 1);
    }
    for (var i = 0; i < sides; i++) {
      final k = start + i * 2;
      indices.addAll([k, k + 1, k + 2, k + 2, k + 1, k + 3]);
    }
  }

  /// Flat disc on the XZ plane facing up.
  void addDisc(Vector3 center, double rx, double rz, {int sides = 12}) {
    final up = Vector3(0, 1, 0);
    final c = addVertex(center, up, 0.5, 0.5);
    for (var i = 0; i <= sides; i++) {
      final t = 2 * math.pi * i / sides;
      addVertex(
        Vector3(
          center.x + math.cos(t) * rx,
          center.y,
          center.z + math.sin(t) * rz,
        ),
        up,
      );
    }
    for (var i = 0; i < sides; i++) {
      indices.addAll([c, c + 1 + i, c + 2 + i]);
    }
  }

  /// Uploads as one flame_3d surface. Index buffers are 16-bit.
  Surface toSurface(Material material) {
    if (vertexCount > 0xFFFF) {
      throw StateError('surface has $vertexCount vertices, max 65535');
    }
    final vertices = <Vertex>[
      for (var i = 0; i < vertexCount; i++)
        Vertex(
          position: Vector3(
            positions[i * 3],
            positions[i * 3 + 1],
            positions[i * 3 + 2],
          ),
          normal: Vector3(
            normals[i * 3],
            normals[i * 3 + 1],
            normals[i * 3 + 2],
          ),
          texCoord: Vector2(uvs[i * 2], uvs[i * 2 + 1]),
        ),
    ];
    return Surface(
      vertices: vertices,
      indices: indices,
      material: material,
      calculateNormals: false,
    );
  }
}
