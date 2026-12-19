import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/decor_baker.dart';
import 'package:game_engine/game_engine.dart';

/// Where one room's dressing stands: footprint centre on the walk plane and
/// a stretch along x and z (the pre-built storage fills its own rectangle).
class RoomPlacement {
  const RoomPlacement({
    required this.type,
    required this.x,
    required this.z,
    this.scaleX = 1,
    this.scaleZ = 1,
  });

  final StructureType type;
  final double x;
  final double z;
  final double scaleX;
  final double scaleZ;
}

/// Bakes the dressing of every finished room into a few large geometries,
/// so the nest costs one draw instead of one skinned draw per room (M7.2,
/// same approach as DecorBaker for the meadow).
class RoomDressingBaker {
  const RoomDressingBaker();

  /// One geometry per [DecorBaker.maxVertices] block, in [placements]
  /// order. Types missing from [shapes] (GLB failed to read) are skipped.
  List<Geometry> bake(
    List<RoomPlacement> placements,
    Map<StructureType, Geometry> shapes,
  ) {
    final out = <Geometry>[];
    var current = Geometry();
    for (final p in placements) {
      final shape = shapes[p.type];
      if (shape == null || shape.isEmpty) continue;
      if (current.vertexCount + shape.vertexCount > DecorBaker.maxVertices) {
        out.add(current);
        current = Geometry();
      }
      _append(current, shape, p);
    }
    if (!current.isEmpty) out.add(current);
    return out;
  }

  static void _append(Geometry into, Geometry shape, RoomPlacement p) {
    final base = into.vertexCount;
    final pos = shape.positions;
    final n = shape.normals;
    for (var i = 0; i < shape.vertexCount; i++) {
      into.positions.addAll([
        p.x + pos[i * 3] * p.scaleX,
        pos[i * 3 + 1],
        p.z + pos[i * 3 + 2] * p.scaleZ,
      ]);
      // A stretch scales normals by its inverse, then they are renormalised.
      final nx = n[i * 3] / p.scaleX;
      final ny = n[i * 3 + 1];
      final nz = n[i * 3 + 2] / p.scaleZ;
      final len = math.sqrt(nx * nx + ny * ny + nz * nz);
      if (len == 0) {
        into.normals.addAll([0, 1, 0]);
      } else {
        into.normals.addAll([nx / len, ny / len, nz / len]);
      }
    }
    into.uvs.addAll(shape.uvs);
    for (final i in shape.indices) {
      into.indices.add(base + i);
    }
  }
}
