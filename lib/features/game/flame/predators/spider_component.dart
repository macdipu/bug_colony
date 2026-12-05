import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/ants/ant_meshes.dart';
import 'package:bug_colony/features/game/flame/predators/spider_meshes.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';

/// Renders one predator; pure view of `PredatorView` (ADR-0001).
class SpiderComponent extends Component3D {
  SpiderComponent()
    : super(
        children: [
          MeshComponent(mesh: AntMeshes.shadow, scale: Vector3.all(2)),
          MeshComponent(mesh: SpiderMeshes.body),
        ],
      );

  final MeshComponent _legsA = MeshComponent(mesh: SpiderMeshes.legsA);
  final MeshComponent _legsB = MeshComponent(mesh: SpiderMeshes.legsB);

  static final Vector3 _up = Vector3(0, 1, 0);
  double _heading = 0;
  double _phase = 0;

  @override
  Future<void> onLoad() => addAll([_legsA, _legsB]);

  void show({
    required double x,
    required double z,
    required double dx,
    required double dz,
    required double dt,
  }) {
    position.setValues(x, 0, z);
    if (dx * dx + dz * dz <= 1e-8) return;
    final target = math.atan2(-dz, dx);
    var diff = target - _heading;
    while (diff > math.pi) {
      diff -= 2 * math.pi;
    }
    while (diff < -math.pi) {
      diff += 2 * math.pi;
    }
    _heading += diff * math.min(1, dt * 8);
    rotation.setAxisAngle(_up, _heading);
    _phase += dt * 12;
    final swing = math.sin(_phase) * 0.3;
    _legsA.rotation.setAxisAngle(_up, swing);
    _legsB.rotation.setAxisAngle(_up, -swing);
  }
}
