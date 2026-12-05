import 'dart:math' as math;

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Ring that sweeps out from the queen (or the map centre) when a Colony
/// Pulse fires (asset task A3.4). One shared ring mesh, scaled per frame.
class PulseWave extends MeshComponent {
  PulseWave({required this.cubit}) : super(mesh: _ring, scale: Vector3.zero());

  final SimulationCubit cubit;

  static const double _seconds = 1.2;
  static const int _sides = 48;

  /// Unit-radius ring, thin because it is scaled up to the whole map,
  /// floating above the soil blocks so they do not hide it.
  static final Mesh _ring = () {
    final g = Geometry();
    final up = Vector3(0, 1, 0);
    for (var i = 0; i < _sides; i++) {
      final a0 = i * 2 * math.pi / _sides;
      final a1 = (i + 1) * 2 * math.pi / _sides;
      Vector3 at(double a, double r) =>
          Vector3(math.cos(a) * r, 0.6, math.sin(a) * r);
      g.addQuad(at(a0, 0.975), at(a1, 0.975), at(a1, 1), at(a0, 1), up);
    }
    return Mesh()
      ..addSurface(g.toSurface(ColonyPalette.overlay(ColonyPalette.pulse)));
  }();

  PulseReport? _seen;
  double _age = _seconds;
  double _reach = 1;

  @override
  void update(double dt) {
    super.update(dt);
    final report = cubit.state.lastPulse;
    if (report != _seen) {
      _seen = report;
      if (report != null) _start();
    }
    if (_age >= _seconds) return;
    _age += dt;
    final k = math.min(_age / _seconds, 1).toDouble();
    // Ease out: fast start, slowing as it reaches the far tunnels.
    final r = _reach * (1 - (1 - k) * (1 - k));
    final s = k >= 1 ? 0.0 : r;
    scale.setValues(s, 1, s);
  }

  void _start() {
    final grid = cubit.grid;
    final from = cubit.state.snapshot.queen;
    final cx = from == null ? grid.width / 2 : from.x + 0.5;
    final cz = from == null ? grid.height / 2 : from.y + 0.5;
    position.setValues(cx, 0, cz);
    // Far enough to cross the whole map from the start point.
    _reach = math.sqrt(
      math.pow(math.max(cx, grid.width - cx), 2) +
          math.pow(math.max(cz, grid.height - cz), 2),
    );
    _age = 0;
  }
}
