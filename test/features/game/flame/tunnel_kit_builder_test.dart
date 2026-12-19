import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:bug_colony/features/game/flame/world/tunnel_kit_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  const kit = TunnelKitBuilder();

  Map<GridMaterial, Geometry> build(TunnelTile tile, {int x = 3, int y = 5}) {
    final out = <GridMaterial, Geometry>{};
    kit.add(tile, x, y, (m) => out.putIfAbsent(m, Geometry.new));
    return out;
  }

  // Rounded: Vector3 stores float32, so 0.12 comes back as 0.1199999.
  double r(double v) => (v * 1e4).roundToDouble() / 1e4;
  List<(double, double, double)> points(Geometry g) => [
    for (var i = 0; i < g.vertexCount; i++)
      (
        r(g.positions[i * 3]),
        r(g.positions[i * 3 + 1]),
        r(g.positions[i * 3 + 2]),
      ),
  ];

  // Side midpoints of cell (3, 5) in GridPos.directions order.
  const mids = [(4.0, 5.5), (3.5, 6.0), (3.0, 5.5), (3.5, 5.0)];

  test('trail reaches exactly the open sides for every mask', () {
    for (var mask = 0; mask < 16; mask++) {
      final trail = build(TunnelTile.fromMask(mask))[GridMaterial.tunnelTrail]!;
      final pts = points(trail);
      for (final (x, y, z) in pts) {
        expect(x, inInclusiveRange(3, 4), reason: 'mask $mask');
        expect(z, inInclusiveRange(5, 6), reason: 'mask $mask');
        expect(y, closeTo(TunnelKitBuilder.trailY, 0.002));
      }
      for (var side = 0; side < 4; side++) {
        final (mx, mz) = mids[side];
        // An open side has trail touching its edge near the middle.
        final touches = pts.any(
          (p) =>
              (side.isEven ? (p.$1 - mx).abs() : (p.$3 - mz).abs()) < 1e-6 &&
              (side.isEven ? (p.$3 - mz).abs() : (p.$1 - mx).abs()) <= 0.2,
        );
        expect(
          touches,
          mask & (1 << side) != 0,
          reason: 'mask $mask side $side',
        );
      }
    }
  });

  test('pieces have the expected trail size', () {
    int tris(int mask) => build(
      TunnelTile.fromMask(mask),
    )[GridMaterial.tunnelTrail]!.triangleCount;
    expect(tris(0), 8);
    expect(tris(TunnelTile.east), 10);
    expect(tris(5), 2);
    expect(tris(3), 2 * TunnelKitBuilder.cornerSegments);
    expect(tris(7), 4);
    expect(tris(15), 6);
  });

  test('one berm per closed side, rising towards the wall', () {
    for (var mask = 0; mask < 16; mask++) {
      final parts = build(TunnelTile.fromMask(mask));
      final closed = 4 - mask.toRadixString(2).replaceAll('0', '').length;
      expect(
        parts[GridMaterial.soilSide]?.triangleCount ?? 0,
        closed * 2,
        reason: 'mask $mask',
      );
    }
    final berm = build(TunnelTile.fromMask(5))[GridMaterial.soilSide]!;
    final ys = points(berm).map((p) => p.$2).toSet();
    expect(ys, {0.0, TunnelKitBuilder.bermHeight});
    // Normals lean away from the wall and up.
    for (var i = 0; i < berm.vertexCount; i++) {
      expect(berm.normals[i * 3 + 1], greaterThan(0));
    }
  });

  test('a ramp adds a mouth and flattens berms towards the surface', () {
    const north = TunnelTile.north;
    final plain = build(TunnelTile.fromMask(north | TunnelTile.south));
    final ramp = build(
      TunnelTile.fromMask(north | TunnelTile.south, rampMask: north),
    );
    expect(
      ramp[GridMaterial.tunnelTrail]!.triangleCount,
      plain[GridMaterial.tunnelTrail]!.triangleCount + 2,
    );
    // Mouth is wider than the trail at the surface edge (z = 5).
    final edge = points(ramp[GridMaterial.tunnelTrail]!)
        .where((p) => (p.$3 - 5).abs() < 1e-6)
        .map((p) => p.$1);
    expect(
      edge.reduce((a, b) => a > b ? a : b) -
          edge.reduce((a, b) => a < b ? a : b),
      closeTo(TunnelKitBuilder.mouthHalfWidth * 2, 1e-6),
    );
    // Berm tops on the north edge drop to 0; the south end keeps height.
    for (final (x, y, z) in points(ramp[GridMaterial.soilSide]!)) {
      final onWall = x == 3 || x == 4;
      final expected = onWall && z == 6 ? TunnelKitBuilder.bermHeight : 0;
      expect(y, expected, reason: '($x, $z)');
    }
    expect(
      points(ramp[GridMaterial.soilSide]!).map((p) => p.$2),
      contains(TunnelKitBuilder.bermHeight),
    );
  });
}
