import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/decor_baker.dart';
import 'package:bug_colony/features/game/flame/world/decor_scatter.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/resources.dart';

/// Grass, daisies and pebbles on the surface (asset task A2.5). Purely
/// decorative: kinds whose GLB failed to load are left out. All props are
/// baked into one mesh (DecorBaker), rebuilt only when the grid changes
/// (digging, building).
class DecorLayer extends Component3D {
  DecorLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Decor triangles by kind, read with parseStaticGlb.
  final Map<DecorKind, Geometry> shapes = {};

  /// The shared palette material of the decor GLBs; no decor without it.
  Material? material;

  static const _baker = DecorBaker();

  int? _revisionShown;

  /// Forces a rebuild next frame (after a restart).
  void rebuild() => _revisionShown = null;

  @override
  void update(double dt) {
    super.update(dt);
    final revision = cubit.state.snapshot.gridRevision;
    if (revision == _revisionShown) return;
    _revisionShown = revision;
    removeAll(children);
    final material = this.material;
    if (material == null || shapes.isEmpty) return;
    final spots = scatterDecor(cubit.grid, [
      for (final n in cubit.nodes) n.pos,
    ], chapter: cubit.level.chapter);
    final mesh = Mesh();
    for (final g in _baker.bake(spots, shapes)) {
      mesh.addSurface(g.toSurface(material));
    }
    if (mesh.surfaceCount > 0) unawaited(addAll([MeshComponent(mesh: mesh)]));
  }
}
