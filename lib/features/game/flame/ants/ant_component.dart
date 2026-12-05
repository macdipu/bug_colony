import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/ants/ant_meshes.dart';
import 'package:bug_colony/features/game/flame/ants/ant_model_component.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// Prototype ant: wanders between random walkable cells along A* paths.
///
/// In M2 the simulation (game_engine) drives ant positions and this
/// component only interpolates and animates; wandering here exists to load
/// the renderer for the M1 stress test.
class AntComponent extends Component3D {
  AntComponent({
    required ColonyGrid grid,
    required PathFinder pathFinder,
    required math.Random rng,
    required GridPos start,
    Model? model,
    double speed = 1.4,
  }) : this._(
         grid: grid,
         pathFinder: pathFinder,
         rng: rng,
         start: start,
         speed: speed,
         model: model == null ? null : AntModelComponent(model: model),
         body: model == null ? MeshComponent(mesh: AntMeshes.body) : null,
         legsA: model == null ? MeshComponent(mesh: AntMeshes.legsA) : null,
         legsB: model == null ? MeshComponent(mesh: AntMeshes.legsB) : null,
       );

  AntComponent._({
    required this.grid,
    required this.pathFinder,
    required this.rng,
    required GridPos start,
    required this.speed,
    required AntModelComponent? model,
    required MeshComponent? body,
    required MeshComponent? legsA,
    required MeshComponent? legsB,
  }) : _cell = start,
       _model = model,
       _body = body,
       _legsA = legsA,
       _legsB = legsB,
       _phase = rng.nextDouble() * math.pi * 2,
       super(
         position: Vector3(start.x + 0.5, 0, start.y + 0.5),
         children: [
           MeshComponent(mesh: AntMeshes.shadow),
           ?model,
           ?body,
           ?legsA,
           ?legsB,
         ],
       );

  final ColonyGrid grid;
  final PathFinder pathFinder;
  final math.Random rng;

  /// Cells per second.
  final double speed;

  /// Generated GLB model (asset task A1), or null for the primitive ant.
  final AntModelComponent? _model;
  final MeshComponent? _body;
  final MeshComponent? _legsA;
  final MeshComponent? _legsB;

  static final Vector3 _up = Vector3(0, 1, 0);

  GridPos _cell;
  List<GridPos> _path = const [];
  int _next = 0;
  double _phase;
  double _heading = 0;
  int _idleTicks = 0;

  @override
  void update(double dt) {
    super.update(dt);
    if (_next >= _path.length) {
      _pickDestination();
      _animate(dt, moving: false);
      return;
    }

    final target = _path[_next];
    final tx = target.x + 0.5;
    final tz = target.y + 0.5;
    final dx = tx - position.x;
    final dz = tz - position.z;
    final dist = math.sqrt(dx * dx + dz * dz);
    final step = speed * dt;
    if (dist <= step) {
      position.setValues(tx, 0, tz);
      _cell = target;
      _next++;
    } else {
      position.setValues(
        position.x + dx / dist * step,
        0,
        position.z + dz / dist * step,
      );
      _turnTowards(math.atan2(-dz, dx), dt);
    }
    _animate(dt, moving: true);
  }

  void _pickDestination() {
    // Retry next frames instead of looping when the grid is cramped.
    if (_idleTicks-- > 0) return;
    final goal = GridPos(rng.nextInt(grid.width), rng.nextInt(grid.height));
    final path = grid.isWalkable(goal) ? pathFinder.find(_cell, goal) : null;
    if (path == null || path.length < 2) {
      _idleTicks = 5;
      return;
    }
    _path = path;
    _next = 1;
  }

  void _turnTowards(double angle, double dt) {
    var diff = angle - _heading;
    while (diff > math.pi) {
      diff -= 2 * math.pi;
    }
    while (diff < -math.pi) {
      diff += 2 * math.pi;
    }
    _heading += diff * math.min(1, dt * 10);
    rotation.setAxisAngle(_up, _heading);
  }

  void _animate(double dt, {required bool moving}) {
    final model = _model;
    if (model != null) {
      model.play(moving ? AntAnimation.walk : AntAnimation.idle);
      return;
    }
    if (!moving) return;
    _phase += dt * speed * 14;
    final swing = math.sin(_phase) * 0.45;
    _legsA!.rotation.setAxisAngle(_up, swing);
    _legsB!.rotation.setAxisAngle(_up, -swing);
    _body!.position.y = math.sin(_phase * 2).abs() * 0.012;
  }
}
