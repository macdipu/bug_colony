import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/world/decor_scatter.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';

/// Grass, daisies and pebbles on the surface (asset task A2.5). Purely
/// decorative: kinds whose GLB failed to load are left out. Rebuilt only
/// when the grid changes (digging, building).
class DecorLayer extends Component3D {
  DecorLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Loaded decor models by kind.
  final Map<DecorKind, Model> models = {};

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
    final spots = scatterDecor(cubit.grid, [
      for (final n in cubit.nodes) n.pos,
    ], chapter: cubit.level.chapter);
    final props = <Component3D>[];
    for (final s in spots) {
      final model = models[s.kind];
      if (model == null) continue;
      props.add(
        ModelComponent(
          model: model,
          position: Vector3(s.x, 0, s.z),
          rotation: Quaternion.axisAngle(Vector3(0, 1, 0), s.angle),
          // Modelled at true insect scale they vanished at the game's
          // zoom (seen on the emulator); 1.7x keeps them readable.
          scale: Vector3.all(s.scale * 1.7),
        ),
      );
    }
    unawaited(addAll(props));
  }
}
