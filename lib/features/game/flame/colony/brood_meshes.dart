import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';

/// Primitive queen, egg, larva and pupa meshes until asset task A1
/// delivers the generated models. Shared by every instance.
class BroodMeshes {
  BroodMeshes._();

  /// Small pale oval lying on the nursery floor.
  static final Mesh egg = Mesh()
    ..addSurface(
      (Geometry()..addEllipsoid(
            Vector3(0, 0.05, 0),
            Vector3(0.07, 0.05, 0.05),
            segments: 8,
          ))
          .toSurface(ColonyPalette.matte(ColonyPalette.egg)),
    );

  /// Curled grub: three overlapping segments.
  static final Mesh larva = Mesh()
    ..addSurface(
      (Geometry()
            ..addEllipsoid(
              Vector3(-0.08, 0.06, 0),
              Vector3(0.07, 0.06, 0.06),
              segments: 8,
            )
            ..addEllipsoid(
              Vector3(0, 0.07, 0),
              Vector3(0.07, 0.07, 0.07),
              segments: 8,
            )
            ..addEllipsoid(
              Vector3(0.08, 0.06, 0),
              Vector3(0.06, 0.055, 0.055),
              segments: 8,
            ))
          .toSurface(ColonyPalette.matte(ColonyPalette.larva)),
    );

  /// Cocoon: a longer, plumper oval than the egg.
  static final Mesh pupa = Mesh()
    ..addSurface(
      (Geometry()..addEllipsoid(
            Vector3(0, 0.06, 0),
            Vector3(0.1, 0.058, 0.055),
            segments: 8,
          ))
          .toSurface(ColonyPalette.matte(ColonyPalette.pupa)),
    );

  /// The queen's swollen abdomen, added to a scaled-up worker body.
  static final Mesh queenAbdomen = Mesh()
    ..addSurface(
      (Geometry()
            ..addEllipsoid(Vector3(-0.3, 0.17, 0), Vector3(0.2, 0.12, 0.12)))
          .toSurface(ColonyPalette.matte(ColonyPalette.queenBody)),
    );
}
