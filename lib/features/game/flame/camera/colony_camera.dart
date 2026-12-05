import 'package:bug_colony/features/game/flame/camera/iso_camera_rig.dart';
import 'package:flame_3d/camera.dart';
import 'package:flame_3d/game.dart';
import 'package:game_engine/game_engine.dart';

/// Fixed-angle colony camera. Gesture handling feeds [rig]; this component
/// only mirrors the rig into flame_3d each frame.
class ColonyCamera extends CameraComponent3D {
  ColonyCamera({required this.rig})
    : super(projection: CameraProjection.perspective, fovY: rig.fovY);

  final IsoCameraRig rig;

  @override
  void update(double dt) {
    super.update(dt);
    position.setFrom(rig.eye);
    target.setFrom(rig.target3);
  }

  /// Ground point under a screen point (widget pixels), or null.
  Vector3? groundAt(double sx, double sy) {
    final size = viewport.virtualSize;
    return IsoCameraRig.groundHit(viewProjectionMatrix, sx, sy, size.x, size.y);
  }

  /// Grid cell under a screen point (widget pixels), or null.
  GridPos? cellAt(double sx, double sy) {
    final hit = groundAt(sx, sy);
    if (hit == null) return null;
    return GridPos(hit.x.floor(), hit.z.floor());
  }

  /// Drags the ground with a finger that moved from [fromX],[fromY] to
  /// [toX],[toY]; falls back to the approximate pan when a ray misses.
  void dragGround(double fromX, double fromY, double toX, double toY) {
    final from = groundAt(fromX, fromY);
    final to = groundAt(toX, toY);
    if (from == null || to == null) {
      rig.pan(toX - fromX, toY - fromY, viewport.virtualSize.y);
      return;
    }
    rig.panGround(from, to);
    // Keep the view in step within the same gesture event.
    position.setFrom(rig.eye);
    target.setFrom(rig.target3);
  }
}
