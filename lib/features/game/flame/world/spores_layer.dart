import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';

/// Glowing spores drifting over the Mushroom Forest (asset task A4.1).
/// A fixed set of motes rises slowly and wraps, so it costs nothing to
/// allocate during play. Pure decoration; no simulation state.
class SporesLayer extends Component3D {
  SporesLayer({required this.width, required this.depth, this.count = 28});

  final double width;
  final double depth;
  final int count;

  static const double _top = 2.2;

  static final Mesh _mote = Mesh()
    ..addSurface(
      (Geometry()
            ..addEllipsoid(Vector3.zero(), Vector3.all(0.025), segments: 5))
          .toSurface(ColonyPalette.overlay(ColonyPalette.spore)),
    );

  final List<MeshComponent> _motes = [];
  final List<double> _phase = [];
  double _time = 0;

  @override
  Future<void> onLoad() async {
    // Golden-ratio spread: even cover without a random source.
    for (var i = 0; i < count; i++) {
      _phase.add(i * 0.618034 % 1);
      _motes.add(
        MeshComponent(
          mesh: _mote,
          position: Vector3(
            (i * 0.754877 % 1) * width,
            0,
            (i * 0.569840 % 1) * depth,
          ),
        ),
      );
    }
    await addAll(_motes);
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    for (var i = 0; i < _motes.length; i++) {
      final m = _motes[i];
      // Each mote climbs to the top in ~12 s, sways, then starts again.
      final h = (_phase[i] + _time / 12) % 1;
      m.position.y = h * _top;
      m.position.x += math.sin(_time * 0.7 + i) * 0.04 * dt;
      // Fade in and out at the ends by size (overlay alpha is fixed).
      final s = math.sin(h * math.pi);
      m.scale.setValues(s, s, s);
    }
  }
}
