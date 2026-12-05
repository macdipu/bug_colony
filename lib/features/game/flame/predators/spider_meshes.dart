import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';

/// Primitive spider (placeholder for asset A3.3). Faces +X, about twice an
/// ant's size, feet at y = 0. Legs come in two sets that swing in turn.
class SpiderMeshes {
  SpiderMeshes._();

  static const double _hip = 0.22;

  static final Mesh body = Mesh()
    ..addSurface(
      (Geometry()
            ..addEllipsoid(
              Vector3(-0.2, _hip + 0.06, 0),
              Vector3(0.24, 0.17, 0.2),
            )
            ..addEllipsoid(Vector3(0.1, _hip, 0), Vector3(0.12, 0.08, 0.1)))
          .toSurface(ColonyPalette.matte(ColonyPalette.spider)),
    )
    // Warning mark on the abdomen so it reads as a threat at a glance.
    ..addSurface(
      (Geometry()..addEllipsoid(
            Vector3(-0.22, _hip + 0.2, 0),
            Vector3(0.09, 0.04, 0.07),
            segments: 8,
          ))
          .toSurface(ColonyPalette.matte(ColonyPalette.spiderMark)),
    );

  static final Mesh legsA = _legs(setA: true);
  static final Mesh legsB = _legs(setA: false);

  static Mesh _legs({required bool setA}) {
    final g = Geometry();
    // Four legs per side, alternating between the two sets.
    const forward = [0.12, 0.05, -0.02, -0.09];
    for (final (i, dx) in forward.indexed) {
      for (final side in [-1.0, 1.0]) {
        final inA = (i.isEven) == (side > 0);
        if (inA != setA) continue;
        final reach = dx * 3;
        final hip = Vector3(0.1 + dx * 0.5, _hip, 0.06 * side);
        final knee = Vector3(0.1 + reach * 0.6, _hip + 0.18, 0.3 * side);
        final foot = Vector3(0.1 + reach, 0, 0.48 * side);
        g
          ..addTube(hip, knee, 0.018, sides: 4)
          ..addTube(knee, foot, 0.014, sides: 4);
      }
    }
    return Mesh()
      ..addSurface(g.toSurface(ColonyPalette.matte(ColonyPalette.spider)));
  }
}
