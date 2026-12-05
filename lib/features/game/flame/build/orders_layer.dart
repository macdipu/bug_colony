import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/build/overlay_meshes.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:game_engine/game_engine.dart';

/// Markers for pending dig orders and unfinished building sites. Rebuilt
/// only when the snapshot's lists change.
class OrdersLayer extends Component3D {
  OrdersLayer({required this.cubit});

  final SimulationCubit cubit;

  List<GridPos>? _digShown;
  List<StructureView>? _sitesShown;

  @override
  void update(double dt) {
    super.update(dt);
    final snap = cubit.state.snapshot;
    if (identical(snap.digOrders, _digShown) &&
        identical(snap.structures, _sitesShown)) {
      return;
    }
    _digShown = snap.digOrders;
    _sitesShown = snap.structures;
    removeAll(children);
    final grid = cubit.grid;
    final markers = <MeshComponent>[
      for (final cell in snap.digOrders)
        MeshComponent(
          mesh: OverlayMeshes.digMarker,
          position: Vector3(
            cell.x.toDouble(),
            GridMeshBuilder.heightOf(grid.at(cell.x, cell.y)) + 0.02,
            cell.y.toDouble(),
          ),
        ),
      for (final s in snap.structures)
        if (!s.complete)
          MeshComponent(
            mesh: OverlayMeshes.siteFill,
            position: Vector3(
              s.origin.x.toDouble(),
              0.015,
              s.origin.y.toDouble(),
            ),
            // Grows with build progress so the player sees it advancing.
            scale: Vector3(
              s.type.width.toDouble(),
              1,
              s.type.height * (0.15 + 0.85 * s.progress),
            ),
          ),
    ];
    unawaited(addAll(markers));
  }
}
