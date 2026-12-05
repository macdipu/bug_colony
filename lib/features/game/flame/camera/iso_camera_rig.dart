import 'dart:math' as math;

import 'package:flame_3d/game.dart';

/// Pure camera math for the colony view: an orbit at fixed yaw/pitch around
/// a ground [target], with pan, zoom and bounds. No Flame types, so it is
/// unit-testable; `ColonyCamera` copies its result every frame.
class IsoCameraRig {
  IsoCameraRig({
    required this.boundsMin,
    required this.boundsMax,
    Vector2? target,
    this.yaw = math.pi / 4,
    this.pitch = 50 * math.pi / 180,
    this.fovY = 30,
    this.distance = 22,
    this.minDistance = 8,
    this.maxDistance = 40,
  }) : target = target ?? (boundsMin + boundsMax) / 2 {
    _clamp();
  }

  /// Ground point (x, z) the camera looks at.
  final Vector2 target;
  final Vector2 boundsMin;
  final Vector2 boundsMax;

  /// Radians around the vertical axis; pi/4 gives the classic diamond view.
  final double yaw;

  /// Radians above the ground plane.
  final double pitch;

  /// Vertical field of view in degrees.
  final double fovY;

  double distance;
  final double minDistance;
  final double maxDistance;

  final Vector3 _eye = Vector3.zero();
  final Vector3 _target3 = Vector3.zero();

  /// Camera position. Returns a cached vector; copy it if you keep it.
  Vector3 get eye {
    final c = math.cos(pitch);
    _eye.setValues(
      target.x + math.sin(yaw) * c * distance,
      math.sin(pitch) * distance,
      target.y + math.cos(yaw) * c * distance,
    );
    return _eye;
  }

  /// Target as a 3D point on the ground. Cached vector.
  Vector3 get target3 => _target3..setValues(target.x, 0, target.y);

  /// World units covered by one screen pixel at the target, for a viewport
  /// [screenHeight] pixels tall.
  double unitsPerPixel(double screenHeight) =>
      2 * distance * math.tan(fovY * math.pi / 360) / screenHeight;

  /// Moves so the ground follows a finger dragged by ([dx], [dy]) pixels.
  void pan(double dx, double dy, double screenHeight) {
    final k = unitsPerPixel(screenHeight);
    // Target moves opposite to the finger: screen right on the ground, and
    // screen down (towards the eye) projected onto the ground
    // (stretched by 1/sin(pitch) because the ground is tilted away).
    final rx = math.cos(yaw);
    final rz = -math.sin(yaw);
    final fx = -math.sin(yaw);
    final fz = -math.cos(yaw);
    final up = k / math.sin(pitch);
    target
      ..x += -dx * k * rx + dy * up * fx
      ..y += -dx * k * rz + dy * up * fz;
    _clamp();
  }

  /// Exact "grab" pan: moves the target so the ground point [from] ends up
  /// where [to] is now. Both come from [groundHit] on the same frame.
  void panGround(Vector3 from, Vector3 to) {
    target
      ..x += from.x - to.x
      ..y += from.z - to.z;
    _clamp();
  }

  void zoomTo(double newDistance) {
    distance = newDistance.clamp(minDistance, maxDistance);
  }

  void _clamp() {
    target
      ..x = target.x.clamp(boundsMin.x, boundsMax.x)
      ..y = target.y.clamp(boundsMin.y, boundsMax.y);
  }

  /// Where a screen point hits the plane y = [planeY], or null if the ray
  /// misses it. [viewProjection] is the camera's projection * view.
  static Vector3? groundHit(
    Matrix4 viewProjection,
    double sx,
    double sy,
    double width,
    double height, {
    double planeY = 0,
  }) {
    final inverse = Matrix4.copy(viewProjection);
    if (inverse.invert() == 0) return null;
    final ndcX = 2 * sx / width - 1;
    final ndcY = 1 - 2 * sy / height;
    // Two depths inside both GL (-1..1) and 0..1 clip conventions.
    final near = _unproject(inverse, ndcX, ndcY, 0);
    final far = _unproject(inverse, ndcX, ndcY, 0.5);
    final dir = far - near;
    if (dir.y.abs() < 1e-9) return null;
    final t = (planeY - near.y) / dir.y;
    if (t < 0) return null;
    return near + dir * t;
  }

  static Vector3 _unproject(Matrix4 inverse, double x, double y, double z) {
    final v = Vector4(x, y, z, 1);
    inverse.transform(v);
    return Vector3(v.x / v.w, v.y / v.w, v.z / v.w);
  }
}
