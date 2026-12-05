import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/decor_scatter.dart';

/// Bakes every decor prop into a few large geometries, so the meadow costs
/// a handful of draws instead of one skinned draw per prop (M7.2). Each
/// draw also uploads uniforms into flame_3d's 1 MB per-frame buffer, which
/// ants need far more.
class DecorBaker {
  const DecorBaker();

  /// 16-bit index buffers cap one surface at 65535 vertices.
  static const int maxVertices = 0xFFFF;

  /// Props stand 1.7x their true insect scale: smaller, they vanished at
  /// the game's zoom (seen on the emulator).
  static const double readableScale = 1.7;

  /// One geometry per [maxVertices] block, in [spots] order. Kinds missing
  /// from [shapes] (GLB failed to load) are skipped.
  List<Geometry> bake(List<DecorSpot> spots, Map<DecorKind, Geometry> shapes) {
    final out = <Geometry>[];
    var current = Geometry();
    for (final s in spots) {
      final shape = shapes[s.kind];
      if (shape == null || shape.isEmpty) continue;
      if (current.vertexCount + shape.vertexCount > maxVertices) {
        out.add(current);
        current = Geometry();
      }
      _append(current, shape, s);
    }
    if (!current.isEmpty) out.add(current);
    return out;
  }

  static void _append(Geometry into, Geometry shape, DecorSpot s) {
    final base = into.vertexCount;
    final scale = s.scale * readableScale;
    // Same turn as Quaternion.axisAngle(up, angle) on a ModelComponent.
    final c = math.cos(s.angle);
    final sn = math.sin(s.angle);
    final p = shape.positions;
    final n = shape.normals;
    for (var i = 0; i < shape.vertexCount; i++) {
      final x = p[i * 3] * scale;
      final y = p[i * 3 + 1] * scale;
      final z = p[i * 3 + 2] * scale;
      into.positions.addAll([s.x + c * x + sn * z, y, s.z - sn * x + c * z]);
      final nx = n[i * 3];
      final nz = n[i * 3 + 2];
      into.normals.addAll([c * nx + sn * nz, n[i * 3 + 1], -sn * nx + c * nz]);
    }
    into.uvs.addAll(shape.uvs);
    for (final i in shape.indices) {
      into.indices.add(base + i);
    }
  }
}
