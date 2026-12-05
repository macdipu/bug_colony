import 'dart:async';
import 'dart:math' as math;

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/ants/ant_meshes.dart';
import 'package:bug_colony/features/game/flame/colony/brood_meshes.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:game_engine/game_engine.dart';

/// Queen and nursery brood. Brood changes a few times a minute, so the
/// layer rebuilds its children only when the brood list changes.
class BroodLayer extends Component3D {
  BroodLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Generated queen GLB, or null for the primitive queen.
  Model? queenModel;

  List<BroodView> _shown = const [];
  GridPos? _queenShown;
  Component3D? _queen;
  final List<MeshComponent> _brood = [];

  @override
  void update(double dt) {
    super.update(dt);
    final snap = cubit.state.snapshot;
    if (snap.queen != _queenShown) _showQueen(snap.queen);
    if (listEquals(snap.brood, _shown)) return;
    _shown = snap.brood;
    removeAll(_brood);
    _brood
      ..clear()
      ..addAll([
        for (final b in snap.brood)
          MeshComponent(
            mesh: b.stage == BroodStage.egg
                ? BroodMeshes.egg
                : BroodMeshes.larva,
            position: Vector3(b.cell.x + 0.5, 0, b.cell.y + 0.5),
            // Stable per-id turn so a nursery does not look gridded.
            rotation: Quaternion.axisAngle(
              Vector3(0, 1, 0),
              (b.id * 2.39996) % (2 * math.pi),
            ),
          ),
      ]);
    unawaited(addAll(_brood));
  }

  void _showQueen(GridPos? cell) {
    _queenShown = cell;
    final old = _queen;
    if (old != null) remove(old);
    _queen = null;
    if (cell == null) return;
    final model = queenModel;
    final queen = _Queen(
      position: Vector3(cell.x + 0.5, 0, cell.y + 0.5),
      scale: Vector3.all(model == null ? 1.8 : 1.4),
      children: [
        MeshComponent(mesh: AntMeshes.shadow),
        if (model != null)
          ModelComponent(model: model)..playAnimationByName('idle')
        else ...[
          MeshComponent(mesh: AntMeshes.body),
          MeshComponent(mesh: AntMeshes.legsA),
          MeshComponent(mesh: AntMeshes.legsB),
          MeshComponent(mesh: BroodMeshes.queenAbdomen),
        ],
      ],
    );
    _queen = queen;
    unawaited(addAll([queen]));
  }
}

/// Static queen figure; a group so it can be placed and scaled as one.
class _Queen extends Component3D {
  _Queen({super.position, super.scale, super.children});
}
