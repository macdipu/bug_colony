import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/ants/ant_meshes.dart';
import 'package:bug_colony/features/game/flame/ants/ant_model_component.dart';
import 'package:bug_colony/features/game/flame/resources/resource_meshes.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// Renders one worker. Pure view: the simulation decides where it is and
/// what it does; [show] copies that in every frame (ADR-0001).
class AntComponent extends Component3D {
  factory AntComponent({Model? model}) => AntComponent._(
    model: model == null ? null : AntModelComponent(model: model),
    body: model == null ? MeshComponent(mesh: AntMeshes.body) : null,
    legsA: model == null ? MeshComponent(mesh: AntMeshes.legsA) : null,
    legsB: model == null ? MeshComponent(mesh: AntMeshes.legsB) : null,
  );

  AntComponent._({
    required AntModelComponent? model,
    required MeshComponent? body,
    required MeshComponent? legsA,
    required MeshComponent? legsB,
  }) : _model = model,
       _body = body,
       _legsA = legsA,
       _legsB = legsB,
       super(
         children: [
           MeshComponent(mesh: AntMeshes.shadow),
           ?model,
           ?body,
           ?legsA,
           ?legsB,
         ],
       );

  /// Generated GLB model (asset task A1), or null for the primitive ant.
  final AntModelComponent? _model;
  final MeshComponent? _body;
  final MeshComponent? _legsA;
  final MeshComponent? _legsB;

  /// One carried-item mesh per resource type, hidden unless carrying.
  final Map<ResourceType, MeshComponent> _carried = {};

  static final Vector3 _up = Vector3(0, 1, 0);

  double _heading = 0;
  double _phase = 0;
  bool _moving = false;
  ResourceType? _carrying;

  @override
  Future<void> onLoad() async {
    for (final type in ResourceType.values) {
      final item = MeshComponent(
        mesh: ResourceMeshes.carried(type),
        position: Vector3(0.27, 0.12, 0),
        scale: Vector3.zero(),
      );
      _carried[type] = item;
    }
    await addAll(_carried.values);
  }

  /// Places the ant at world ([x], [z]), facing its movement.
  void show({
    required double x,
    required double z,
    required double dx,
    required double dz,
    required ResourceType? carrying,
    required double dt,
  }) {
    position.setValues(x, 0, z);
    _moving = dx * dx + dz * dz > 1e-8;
    if (_moving) _turnTowards(math.atan2(-dz, dx), dt);
    if (carrying != _carrying) {
      _carried[_carrying]?.scale.setZero();
      _carried[carrying]?.scale.setValues(1, 1, 1);
      _carrying = carrying;
    }
    _animate(dt);
  }

  void _turnTowards(double angle, double dt) {
    var diff = angle - _heading;
    while (diff > math.pi) {
      diff -= 2 * math.pi;
    }
    while (diff < -math.pi) {
      diff += 2 * math.pi;
    }
    _heading += diff * math.min(1, dt * 12);
    rotation.setAxisAngle(_up, _heading);
  }

  void _animate(double dt) {
    final model = _model;
    if (model != null) {
      model.play(
        !_moving
            ? AntAnimation.idle
            : _carrying != null
            ? AntAnimation.carry
            : AntAnimation.walk,
      );
      return;
    }
    if (!_moving) return;
    _phase += dt * 20;
    final swing = math.sin(_phase) * 0.45;
    _legsA!.rotation.setAxisAngle(_up, swing);
    _legsB!.rotation.setAxisAngle(_up, -swing);
    _body!.position.y = math.sin(_phase * 2).abs() * 0.012;
  }
}
