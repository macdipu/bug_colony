import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'package:bug_colony/features/game/flame/ants/ant_component.dart';
import 'package:bug_colony/features/game/flame/camera/colony_camera.dart';
import 'package:bug_colony/features/game/flame/camera/iso_camera_rig.dart';
import 'package:bug_colony/features/game/flame/world/cell_highlight_component.dart';
import 'package:bug_colony/features/game/flame/world/colony_grid_component.dart';
import 'package:flame_3d/camera.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flutter/foundation.dart';
import 'package:game_engine/game_engine.dart';

/// The colony scene: grid world, ants, camera gestures and cell picking.
///
/// Gestures arrive from a Flutter `GestureDetector` around the game widget
/// (tap and scale together), not from Flame detectors.
class ColonyGame extends FlameGame3D<World3D, ColonyCamera> {
  ColonyGame({required this.grid, int seed = 1})
    : _rng = math.Random(seed),
      super(
        world: World3D(),
        camera: ColonyCamera(
          rig: IsoCameraRig(
            boundsMin: Vector2(0, 0),
            boundsMax: Vector2(grid.width.toDouble(), grid.height.toDouble()),
          ),
        ),
      );

  final ColonyGrid grid;
  final math.Random _rng;
  late final PathFinder _pathFinder = PathFinder(grid);
  final CellHighlightComponent _highlight = CellHighlightComponent();
  final List<AntComponent> _ants = [];

  /// Selected cell, for the HUD.
  final ValueNotifier<GridPos?> selectedCell = ValueNotifier(null);

  /// Smoothed frames per second, refreshed twice a second for the HUD.
  final ValueNotifier<double> fps = ValueNotifier(0);
  double _fpsAccum = 0;
  int _fpsFrames = 0;

  double _zoomStartDistance = 0;

  int get antCount => _ants.length;

  @override
  Future<void> onLoad() async {
    final cx = grid.width / 2;
    final cz = grid.height / 2;
    await world.addAll([
      LightComponent.ambient(intensity: 0.8),
      // No directional light in flame_3d; a far, strong point light acts as
      // the sun and gives tops and sides different shading.
      LightComponent.point(
        position: Vector3(cx - 12, 30, cz + 18),
        intensity: 2600,
      ),
      ColonyGridComponent(grid: grid),
      _highlight..select(null, grid),
    ]);
    setAntCount(20);
  }

  /// Adds or removes ants to reach [count] (stress test, M1.7).
  void setAntCount(int count) {
    while (_ants.length > count) {
      _ants.removeLast().removeFromParent();
    }
    final starts = <GridPos>[
      for (var y = 0; y < grid.height; y++)
        for (var x = 0; x < grid.width; x++)
          if (grid.isWalkable(GridPos(x, y))) GridPos(x, y),
    ];
    if (starts.isEmpty) return;
    final added = <AntComponent>[
      for (var i = _ants.length; i < count; i++)
        AntComponent(
          grid: grid,
          pathFinder: _pathFinder,
          rng: _rng,
          start: starts[_rng.nextInt(starts.length)],
        ),
    ];
    _ants.addAll(added);
    unawaited(world.addAll(added));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _fpsAccum += dt;
    _fpsFrames++;
    if (_fpsAccum >= 0.5) {
      fps.value = _fpsFrames / _fpsAccum;
      _fpsAccum = 0;
      _fpsFrames = 0;
    }
  }

  /// Selects the cell under [local] (game widget pixels).
  void handleTap(Offset local) {
    final cell = camera.cellAt(local.dx, local.dy);
    final valid = cell != null && grid.contains(cell) ? cell : null;
    _highlight.select(valid, grid);
    selectedCell.value = valid;
  }

  void handleScaleStart() {
    _zoomStartDistance = camera.rig.distance;
  }

  /// One finger pans; two fingers pan and pinch-zoom. [focal] is the
  /// gesture focal point in game widget pixels.
  void handleScaleUpdate(
    Offset focal,
    Offset focalDelta,
    double scale,
    int pointerCount,
  ) {
    final from = focal - focalDelta;
    camera.dragGround(from.dx, from.dy, focal.dx, focal.dy);
    if (pointerCount > 1 && scale > 0) {
      camera.rig.zoomTo(_zoomStartDistance / scale);
    }
  }

  /// Mouse wheel / trackpad zoom (web and desktop debugging).
  void handleScroll(double dy) {
    camera.rig.zoomTo(camera.rig.distance * (1 + dy * 0.001));
  }

  @override
  void onRemove() {
    selectedCell.dispose();
    fps.dispose();
    super.onRemove();
  }
}
