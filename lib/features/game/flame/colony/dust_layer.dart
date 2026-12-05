import 'dart:math' as math;

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Dust puff where a soil cell was just dug out (M3.7). A small fixed pool
/// of puffs is reused, so digging never allocates components mid-game.
class DustLayer extends Component3D {
  DustLayer({required this.cubit});

  final SimulationCubit cubit;

  static const int _puffs = 6;
  static const int _grains = 7;
  static const double _life = 0.7;

  static final Mesh _grain = Mesh()
    ..addSurface(
      (Geometry()..addBox(Vector3.zero(), Vector3.all(0.07))).toSurface(
        ColonyPalette.matte(ColonyPalette.dust),
      ),
    );

  /// Fixed outward directions (unit-ish, with upward kick) per grain.
  static final List<Vector3> _dirs = [
    for (var i = 0; i < _grains; i++)
      Vector3(
        math.cos(i * 2 * math.pi / _grains),
        1.4 + (i % 3) * 0.3,
        math.sin(i * 2 * math.pi / _grains),
      ),
  ];

  final List<_Puff> _pool = [];
  int _next = 0;
  Set<GridPos> _orders = const {};
  List<GridPos>? _ordersShown;

  @override
  Future<void> onLoad() async {
    for (var p = 0; p < _puffs; p++) {
      final grains = [
        for (var i = 0; i < _grains; i++)
          MeshComponent(mesh: _grain, scale: Vector3.zero()),
      ];
      _pool.add(_Puff(grains));
      await addAll(grains);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final snap = cubit.state.snapshot;
    if (!identical(snap.digOrders, _ordersShown)) {
      final now = snap.digOrders.toSet();
      // An order that vanished on a cell that is now open was dug out
      // (a cancelled order leaves soil behind).
      for (final cell in _orders) {
        if (!now.contains(cell) &&
            cubit.grid.at(cell.x, cell.y) != CellType.soil) {
          _start(cell);
        }
      }
      _orders = now;
      _ordersShown = snap.digOrders;
    }
    for (final puff in _pool) {
      if (puff.age >= _life) continue;
      puff.age += dt;
      final k = math.min<double>(puff.age / _life, 1);
      final s = 1 - k;
      for (var i = 0; i < _grains; i++) {
        final d = _dirs[i];
        final g = puff.grains[i];
        // Out and up, then gravity pulls the grain back towards the floor.
        g.position.setValues(
          puff.x + d.x * 0.35 * k,
          puff.y + d.y * 0.3 * k - 0.45 * k * k,
          puff.z + d.z * 0.35 * k,
        );
        g.scale.setValues(s, s, s);
      }
    }
  }

  void _start(GridPos cell) {
    final puff = _pool[_next];
    _next = (_next + 1) % _pool.length;
    puff
      ..age = 0
      ..x = cell.x + 0.5
      ..y = GridMeshBuilder.soilHeight * 0.5
      ..z = cell.y + 0.5;
  }
}

class _Puff {
  _Puff(this.grains);

  final List<MeshComponent> grains;
  double age = double.infinity;
  double x = 0;
  double y = 0;
  double z = 0;
}
