import 'dart:ui';

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Placeholder resource meshes until asset task A3 delivers GLB props.
/// Built once per type and shared.
class ResourceMeshes {
  ResourceMeshes._();

  static const Map<ResourceType, Color> colors = {
    ResourceType.food: Color(0xFFE6C27A),
    ResourceType.wood: Color(0xFF8A5A34),
    ResourceType.leaves: Color(0xFF4F9A3A),
    ResourceType.amber: Color(0xFFF2A516),
  };

  static final Map<ResourceType, Mesh> _piles = {};
  static final Map<ResourceType, Mesh> _carried = {};

  /// A pile filling most of a cell; scale it by the amount left.
  static Mesh pile(ResourceType type) =>
      _piles.putIfAbsent(type, () => _mesh(_pileGeometry(type), type));

  /// A small item held in the mandibles.
  static Mesh carried(ResourceType type) =>
      _carried.putIfAbsent(type, () => _mesh(_carriedGeometry(type), type));

  static Mesh _mesh(Geometry g, ResourceType type) =>
      Mesh()..addSurface(g.toSurface(ColonyPalette.matte(colors[type]!)));

  static Geometry _pileGeometry(ResourceType type) {
    final g = Geometry();
    switch (type) {
      case ResourceType.food:
      case ResourceType.amber:
        // Heap of crumbs.
        const crumbs = [
          (0.0, 0.0, 0.16),
          (0.18, 0.08, 0.11),
          (-0.15, 0.12, 0.12),
          (0.05, -0.18, 0.1),
          (-0.1, -0.1, 0.09),
          (0.02, 0.02, 0.1),
        ];
        for (final (i, (x, z, r)) in crumbs.indexed) {
          final y = i == crumbs.length - 1 ? 0.2 : r * 0.8;
          g.addEllipsoid(
            Vector3(x, y, z),
            Vector3(r, r * 0.8, r),
            segments: 7,
            rings: 5,
          );
        }
      case ResourceType.wood:
        // Crossed twigs.
        g
          ..addTube(Vector3(-0.35, 0.05, -0.1), Vector3(0.35, 0.05, 0.12), 0.05)
          ..addTube(Vector3(-0.2, 0.12, 0.25), Vector3(0.25, 0.1, -0.25), 0.045)
          ..addTube(Vector3(-0.3, 0.04, 0.2), Vector3(0.1, 0.04, 0.3), 0.04);
      case ResourceType.leaves:
        // Flat overlapping leaves.
        g
          ..addEllipsoid(
            Vector3(0, 0.03, 0),
            Vector3(0.32, 0.025, 0.16),
            segments: 8,
            rings: 4,
          )
          ..addEllipsoid(
            Vector3(0.05, 0.07, 0.1),
            Vector3(0.28, 0.025, 0.13),
            segments: 8,
            rings: 4,
          )
          ..addEllipsoid(
            Vector3(-0.08, 0.1, -0.08),
            Vector3(0.24, 0.025, 0.12),
            segments: 8,
            rings: 4,
          );
    }
    return g;
  }

  static Geometry _carriedGeometry(ResourceType type) {
    final g = Geometry();
    switch (type) {
      case ResourceType.wood:
        g.addTube(Vector3(0, 0, -0.1), Vector3(0, 0, 0.1), 0.025);
      case ResourceType.leaves:
        g.addEllipsoid(
          Vector3.zero(),
          Vector3(0.1, 0.015, 0.07),
          segments: 6,
          rings: 3,
        );
      case ResourceType.food:
      case ResourceType.amber:
        g.addEllipsoid(
          Vector3.zero(),
          Vector3.all(0.05),
          segments: 6,
          rings: 4,
        );
    }
    return g;
  }
}
