import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:game_engine/game_engine.dart';

/// Unexplored ground (M9.7): one dark block per hidden cell, tall enough
/// to cover nodes and decor. One merged mesh, rebuilt only when ants reveal
/// cells, so fog costs a single draw.
class FogLayer extends Component3D {
  FogLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Block height: above mushrooms and food piles.
  static const double height = 0.9;

  List<GridPos> _shown = const [];
  MeshComponent? _mesh;

  /// Drops the mesh so the next frame rebuilds (after a restart).
  void rebuild() {
    removeAll(children);
    _mesh = null;
    _shown = const [];
  }

  @override
  void update(double dt) {
    super.update(dt);
    final cells = cubit.state.snapshot.fogCells;
    if (listEquals(cells, _shown)) return;
    _shown = cells;
    final old = _mesh;
    if (old != null) remove(old);
    _mesh = null;
    if (cells.isEmpty) return;
    final g = Geometry();
    for (final c in cells) {
      g.addBox(
        Vector3(c.x + 0.5, height / 2, c.y + 0.5),
        Vector3(1, height, 1),
      );
    }
    final mesh = MeshComponent(
      mesh: Mesh()
        ..addSurface(g.toSurface(ColonyPalette.overlay(ColonyPalette.fog))),
    );
    _mesh = mesh;
    unawaited(addAll([mesh]));
  }
}
