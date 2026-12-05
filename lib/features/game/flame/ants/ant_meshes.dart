import 'dart:ui';

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';

/// Placeholder ant built from primitives (ADR-0003: option 3 for the M1
/// prototype). Faces +X, about 0.5 units long, feet at y = 0.
///
/// Meshes are shared by every ant so GPU buffers are uploaded once.
class AntMeshes {
  AntMeshes._();

  static const double hipHeight = 0.13;

  static final Mesh body = _mesh(buildBody(), ColonyPalette.antBody);

  /// Tripod A: front-left, middle-right, back-left legs. Tripod B is the
  /// mirror; the two swing in opposite phase for a tripod gait.
  static final Mesh legsA = _mesh(
    buildLegs(tripodA: true),
    ColonyPalette.antLeg,
  );
  static final Mesh legsB = _mesh(
    buildLegs(tripodA: false),
    ColonyPalette.antLeg,
  );

  static final Mesh shadow = Mesh()
    ..addSurface(
      (Geometry()..addDisc(Vector3(0, 0, 0), 0.32, 0.16)).toSurface(
        UnlitMaterial(albedoColor: ColonyPalette.shadow),
      ),
    );

  static Mesh _mesh(Geometry g, Color color) =>
      Mesh()..addSurface(g.toSurface(ColonyPalette.matte(color)));

  static Geometry buildBody() {
    final g = Geometry()
      // Abdomen, thorax, head.
      ..addEllipsoid(
        Vector3(-0.17, hipHeight + 0.03, 0),
        Vector3(0.13, 0.09, 0.09),
      )
      ..addEllipsoid(Vector3(0, hipHeight, 0), Vector3(0.07, 0.045, 0.045))
      ..addEllipsoid(
        Vector3(0.12, hipHeight + 0.02, 0),
        Vector3(0.06, 0.055, 0.06),
      );
    // Antennae.
    for (final side in [-1.0, 1.0]) {
      final base = Vector3(0.16, hipHeight + 0.06, 0.03 * side);
      final elbow = Vector3(0.2, hipHeight + 0.14, 0.07 * side);
      final tip = Vector3(0.3, hipHeight + 0.12, 0.1 * side);
      g
        ..addTube(base, elbow, 0.008, sides: 4)
        ..addTube(elbow, tip, 0.007, sides: 4);
    }
    return g;
  }

  static Geometry buildLegs({required bool tripodA}) {
    final g = Geometry();
    // (forward offset, side): side +1 = left (+z).
    const legs = [(0.05, 1.0), (0.0, -1.0), (-0.05, 1.0)];
    for (final (dx, s) in legs) {
      final side = tripodA ? s : -s;
      final reach = dx * 2.6;
      final hip = Vector3(dx, hipHeight, 0.03 * side);
      final knee = Vector3(dx + reach * 0.5, hipHeight + 0.07, 0.14 * side);
      final foot = Vector3(dx + reach, 0, 0.24 * side);
      g
        ..addTube(hip, knee, 0.012, sides: 4)
        ..addTube(knee, foot, 0.01, sides: 4);
    }
    return g;
  }
}
