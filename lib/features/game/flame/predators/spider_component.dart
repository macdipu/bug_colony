import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/ants/ant_meshes.dart';
import 'package:bug_colony/features/game/flame/model/animated_model_component.dart';
import 'package:bug_colony/features/game/flame/predators/spider_meshes.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';

/// Renders one predator; pure view of `PredatorView` (ADR-0001). Uses the
/// generated spider GLB when given, else primitive meshes.
class SpiderComponent extends Component3D {
  factory SpiderComponent({Model? model}) => SpiderComponent._(
    model: model == null ? null : AnimatedModelComponent(model: model),
    legsA: model == null ? MeshComponent(mesh: SpiderMeshes.legsA) : null,
    legsB: model == null ? MeshComponent(mesh: SpiderMeshes.legsB) : null,
  );

  SpiderComponent._({
    required AnimatedModelComponent? model,
    required MeshComponent? legsA,
    required MeshComponent? legsB,
  }) : _model = model,
       _legsA = legsA,
       _legsB = legsB,
       super(
         children: [
           MeshComponent(mesh: AntMeshes.shadow, scale: Vector3.all(2)),
           ?model,
           if (model == null) MeshComponent(mesh: SpiderMeshes.body),
           ?legsA,
           ?legsB,
         ],
       );

  final AnimatedModelComponent? _model;
  final MeshComponent? _legsA;
  final MeshComponent? _legsB;

  static final Vector3 _up = Vector3(0, 1, 0);
  double _heading = 0;
  double _phase = 0;
  String? _clip;

  void show({
    required double x,
    required double z,
    required double dx,
    required double dz,
    required bool fighting,
    required double dt,
  }) {
    position.setValues(x, 0, z);
    final moving = dx * dx + dz * dz > 1e-8;
    _play(
      fighting
          ? 'attack'
          : moving
          ? 'walk'
          : 'idle',
    );
    if (!moving) return;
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
    if (_model != null) return;
    _phase += dt * 12;
    final swing = math.sin(_phase) * 0.3;
    _legsA!.rotation.setAxisAngle(_up, swing);
    _legsB!.rotation.setAxisAngle(_up, -swing);
  }

  void _play(String clip) {
    final model = _model;
    if (model == null || clip == _clip) return;
    _clip = clip;
    model.playAnimationByName(clip, resetClock: false);
  }
}
