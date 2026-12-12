import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/ants/ant_meshes.dart';
import 'package:bug_colony/features/game/flame/ants/ant_model_component.dart';
import 'package:bug_colony/features/game/flame/model/visibility_group.dart';
import 'package:bug_colony/features/game/flame/resources/resource_meshes.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// Renders one worker. Pure view: the simulation decides where it is and
/// what it does; [show] copies that in every frame (ADR-0001).
class AntComponent extends Component3D {
  factory AntComponent({
    Model? model,
    Model? soldierModel,
    Map<ResourceType, Model> carriedModels = const {},
  }) => AntComponent._(
    carriedModels: carriedModels,
    model: model == null ? null : AntModelComponent(model: model),
    // Soldiers only exist as GLBs; primitive ants stay one look.
    soldier: model == null || soldierModel == null
        ? null
        : AntModelComponent(model: soldierModel),
    body: model == null ? MeshComponent(mesh: AntMeshes.body) : null,
    legsA: model == null ? MeshComponent(mesh: AntMeshes.legsA) : null,
    legsB: model == null ? MeshComponent(mesh: AntMeshes.legsB) : null,
  );

  AntComponent._({
    required this._carriedModels,
    required AntModelComponent? model,
    required AntModelComponent? soldier,
    required MeshComponent? body,
    required MeshComponent? legsA,
    required MeshComponent? legsB,
  }) : _model = model,
       _soldier = soldier,
       _modelGroup = VisibilityGroup(children: [?model]),
       _soldierGroup = VisibilityGroup(visible: false, children: [?soldier]),
       _body = body,
       _legsA = legsA,
       _legsB = legsB,
       super(
         children: [
           MeshComponent(mesh: AntMeshes.shadow),
           ?body,
           ?legsA,
           ?legsB,
         ],
       );

  /// Generated GLB model (asset task A1), or null for the primitive ant.
  final AntModelComponent? _model;

  /// Soldier GLB (asset task A1.3), shown instead of [_model] while the
  /// worker defends.
  final AntModelComponent? _soldier;

  // Hidden looks are skipped at render, not scaled to zero (still drawn).
  final VisibilityGroup _modelGroup;
  final VisibilityGroup _soldierGroup;
  final MeshComponent? _body;
  final MeshComponent? _legsA;
  final MeshComponent? _legsB;

  /// Generated carried-item GLBs (A3.1); missing types use primitives.
  final Map<ResourceType, Model> _carriedModels;

  /// One carried item per resource type, hidden unless carrying.
  final Map<ResourceType, VisibilityGroup> _carried = {};

  static final Vector3 _up = Vector3(0, 1, 0);

  double _heading = 0;
  double _phase = 0;
  bool _moving = false;
  bool _soldierShown = false;
  bool _working = false;
  TaskCategory? _category;
  ResourceType? _carrying;

  @override
  Future<void> onLoad() async {
    for (final type in ResourceType.values) {
      final model = _carriedModels[type];
      final position = Vector3(0.27, 0.12, 0);
      _carried[type] = VisibilityGroup(
        visible: false,
        children: [
          if (model != null)
            ModelComponent(model: model, position: position)
          else
            MeshComponent(
              mesh: ResourceMeshes.carried(type),
              position: position,
            ),
        ],
      );
    }
    await addAll([_modelGroup, _soldierGroup, ..._carried.values]);
  }

  /// Places the ant at world ([x], [z]), facing its movement.
  void show({
    required double x,
    required double z,
    required double dx,
    required double dz,
    required ResourceType? carrying,
    required double dt,
    TaskCategory? category,
    bool working = false,
  }) {
    position.setValues(x, 0, z);
    _category = category;
    _working = working;
    _showSoldier(category == TaskCategory.defend);
    _moving = dx * dx + dz * dz > 1e-8;
    if (_moving) _turnTowards(math.atan2(-dz, dx), dt);
    if (carrying != _carrying) {
      _carried[_carrying]?.visible = false;
      _carried[carrying]?.visible = true;
      _carrying = carrying;
    }
    _animate(dt);
  }

  void _showSoldier(bool soldier) {
    final model = _model;
    final alt = _soldier;
    if (soldier == _soldierShown || model == null || alt == null) return;
    _soldierShown = soldier;
    _modelGroup.visible = !soldier;
    _soldierGroup.visible = soldier;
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
    final model = _soldierShown ? _soldier : _model;
    if (model != null) {
      // Defenders hurry to the threat (M9.6): faster leg cycle.
      model.playbackRate = _moving && _category == TaskCategory.defend
          ? 1.7
          : 1;
      model.play(
        _moving
            ? (_carrying != null ? AntClips.carry : AntClips.walk)
            : !_working
            ? AntClips.idle
            : _soldierShown
            ? AntClips.attack
            : _category == TaskCategory.construct
            ? AntClips.dig
            : AntClips.idle,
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
