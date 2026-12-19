import 'dart:math' as math;

import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:flame_3d/game.dart';
import 'package:game_engine/game_engine.dart';

/// Code-built tunnel kit (A2.2): per auto-tiled [TunnelTile], a worn trail
/// on the floor shaped like the piece and low earth berms along the closed
/// sides. Pieces are authored once for the unturned shape in cell-local
/// space (centre 0, sides at +-0.5) and turned by the tile's rotation.
///
/// The walk plane stays at y 0 (ants, overlays and picking assume it), so
/// a ramp to the surface reads as a mouth: the trail fans out and the
/// berms slope away to nothing where the tunnel meets open ground.
class TunnelKitBuilder {
  const TunnelKitBuilder();

  static const double trailHalfWidth = 0.17;
  static const double trailY = 0.004;
  static const double bermHeight = 0.12;
  static const double bermWidth = 0.14;
  static const double mouthHalfWidth = 0.34;
  static const double mouthDepth = 0.3;
  static const int cornerSegments = 4;

  static final Vector3 _up = Vector3(0, 1, 0);

  /// Adds the piece for [tile] at cell ([x], [y]) into the geometry that
  /// [geo] returns per material.
  void add(TunnelTile tile, int x, int y, Geometry Function(GridMaterial) geo) {
    final cx = x + 0.5;
    final cz = y + 0.5;
    final trail = geo(GridMaterial.tunnelTrail);
    final r = tile.rotation;

    // Local point turned by r quarter turns and moved to the cell centre.
    Vector3 p(double lx, double ly, double lz, [int turns = -1]) {
      final t = turns < 0 ? r : turns;
      var px = lx;
      var pz = lz;
      for (var i = 0; i < t; i++) {
        final nx = -pz;
        pz = px;
        px = nx;
      }
      return Vector3(cx + px, ly, cz + pz);
    }

    const w = trailHalfWidth;
    const y0 = trailY;
    // Strip along the unturned piece's east axis, from x [from] to the side,
    // turned [turns] quarter turns.
    void arm(int turns, double from) => trail.addQuad(
      p(from, y0, -w, turns),
      p(0.5, y0, -w, turns),
      p(0.5, y0, w, turns),
      p(from, y0, w, turns),
      _up,
    );

    switch (tile.shape) {
      case TunnelShape.isolated:
        trail.addDisc(p(0, y0, 0), w, w, sides: 8);
      case TunnelShape.deadEnd:
        arm(r, 0);
        // Rounded end where the digging stopped.
        trail.addDisc(p(0, y0, 0), w, w, sides: 8);
      case TunnelShape.straight:
        arm(r, -0.5);
      case TunnelShape.corner:
        _addCornerArc(trail, p);
      case TunnelShape.tee:
        arm(r, -0.5);
        // Stem starts at the bar's edge so the strips do not overlap.
        arm(r + 1, w);
      case TunnelShape.cross:
        arm(r, -0.5);
        arm(r + 1, w);
        arm(r + 3, w);
    }

    for (var side = 0; side < 4; side++) {
      final bit = 1 << side;
      if (tile.rampMask & bit != 0) {
        // Mouth: trapezoid widening onto the surface, just above the trail.
        trail.addQuad(
          p(0.5 - mouthDepth, y0 + 0.001, -w, side),
          p(0.5, y0 + 0.001, -mouthHalfWidth, side),
          p(0.5, y0 + 0.001, mouthHalfWidth, side),
          p(0.5 - mouthDepth, y0 + 0.001, w, side),
          _up,
        );
      }
      if (tile.mask & bit != 0) continue;
      // Berm along a closed side; ends next to a ramp side slope to 0.
      final before = 1 << ((side + 3) % 4);
      final after = 1 << ((side + 1) % 4);
      final hBefore = tile.rampMask & before != 0 ? 0.0 : bermHeight;
      final hAfter = tile.rampMask & after != 0 ? 0.0 : bermHeight;
      final n = p(-bermHeight, bermWidth, 0, side) - p(0, 0, 0, side)
        ..normalize();
      geo(GridMaterial.soilSide).addQuad(
        p(0.5, hBefore, -0.5, side),
        p(0.5, hAfter, 0.5, side),
        p(0.5 - bermWidth, 0, 0.5, side),
        p(0.5 - bermWidth, 0, -0.5, side),
        n,
      );
    }
  }

  /// Quarter-circle trail from the east side to the south side, centred on
  /// the inner corner so the path bends instead of turning sharply.
  static void _addCornerArc(
    Geometry trail,
    Vector3 Function(double, double, double) p,
  ) {
    const inner = 0.5 - trailHalfWidth;
    const outer = 0.5 + trailHalfWidth;
    for (var i = 0; i < cornerSegments; i++) {
      final a0 = math.pi + math.pi / 2 * i / cornerSegments;
      final a1 = math.pi + math.pi / 2 * (i + 1) / cornerSegments;
      trail.addQuad(
        p(0.5 + inner * math.cos(a0), trailY, 0.5 + inner * math.sin(a0)),
        p(0.5 + outer * math.cos(a0), trailY, 0.5 + outer * math.sin(a0)),
        p(0.5 + outer * math.cos(a1), trailY, 0.5 + outer * math.sin(a1)),
        p(0.5 + inner * math.cos(a1), trailY, 0.5 + inner * math.sin(a1)),
        _up,
      );
    }
  }
}
