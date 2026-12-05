import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/camera/iso_camera_rig.dart';
import 'package:flame_3d/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  IsoCameraRig rig() =>
      IsoCameraRig(boundsMin: Vector2(0, 0), boundsMax: Vector2(24, 16));

  Matrix4 viewProjection(IsoCameraRig r, double w, double h) {
    final view = Matrix4.zero()
      ..setAsViewMatrix(r.eye, r.target3, Vector3(0, 1, 0));
    final proj = Matrix4.zero()..setAsPerspective(r.fovY, w / h, 0.01, 1000);
    return proj..multiply(view);
  }

  test('starts centred and eye sits at distance above target', () {
    final r = rig();
    expect(r.target, Vector2(12, 8));
    expect((r.eye - r.target3).length, closeTo(r.distance, 1e-4));
    expect(r.eye.y, closeTo(math.sin(r.pitch) * r.distance, 1e-4));
  });

  test('screen centre picks the target point', () {
    final r = rig();
    final hit = IsoCameraRig.groundHit(
      viewProjection(r, 800, 400),
      400,
      200,
      800,
      400,
    );
    expect(hit, isNotNull);
    expect(hit!.x, closeTo(12, 1e-2));
    expect(hit.z, closeTo(8, 1e-2));
    expect(hit.y, closeTo(0, 1e-4));
  });

  test('a point right of centre lands on screen-right of the target', () {
    final r = rig();
    final vp = viewProjection(r, 800, 400);
    final hit = IsoCameraRig.groundHit(vp, 600, 200, 800, 400)!;
    final right = Vector3(math.cos(r.yaw), 0, -math.sin(r.yaw));
    expect((hit - r.target3).dot(right), greaterThan(0));
  });

  test('panning drags the ground with the finger', () {
    final r = rig();
    final vp = viewProjection(r, 800, 400);
    final before = IsoCameraRig.groundHit(vp, 500, 250, 800, 400)!;
    r.pan(-100, -50, 400);
    final after = IsoCameraRig.groundHit(
      viewProjection(r, 800, 400),
      400,
      200,
      800,
      400,
    )!;
    // Approximate pan: the grabbed point lands within ~10% of the drag.
    expect(after.x, closeTo(before.x, 0.35));
    expect(after.z, closeTo(before.z, 0.35));
  });

  test('ground pan keeps the grabbed point under the finger', () {
    final r = rig();
    final from = IsoCameraRig.groundHit(
      viewProjection(r, 800, 400),
      500,
      250,
      800,
      400,
    )!;
    final to = IsoCameraRig.groundHit(
      viewProjection(r, 800, 400),
      400,
      200,
      800,
      400,
    )!;
    r.panGround(from, to);
    final now = IsoCameraRig.groundHit(
      viewProjection(r, 800, 400),
      400,
      200,
      800,
      400,
    )!;
    // 32-bit vector_math: exact up to float precision.
    expect(now.x, closeTo(from.x, 1e-2));
    expect(now.z, closeTo(from.z, 1e-2));
  });

  test('pan and zoom are clamped', () {
    final r = rig()..pan(-1000000, -1000000, 400);
    expect(r.target.x, inInclusiveRange(0, 24));
    expect(r.target.y, inInclusiveRange(0, 16));
    r.zoomTo(1);
    expect(r.distance, r.minDistance);
    r.zoomTo(1000);
    expect(r.distance, r.maxDistance);
  });

  test('ray parallel to the ground or a singular matrix misses', () {
    expect(IsoCameraRig.groundHit(Matrix4.zero(), 0, 0, 10, 10), isNull);
  });
}
