import 'dart:math' as math;
import 'dart:ui';

import 'package:bug_colony/features/levels/widgets/map_terrain.dart';

/// One painted prop on the chapter map.
class MapDecor {
  const MapDecor(this.kind, this.position, this.scale, this.variant);

  final MapDecorKind kind;
  final Offset position;

  /// Size factor around 1.
  final double scale;

  /// 0..1, picks colour and shape variations.
  final double variant;
}

/// The tunnel through [points]: an S-curve between each pair of level
/// chambers, so it winds like a dug tunnel.
Path tunnelPath(List<Offset> points) {
  final path = Path();
  if (points.isEmpty) return path;
  path.moveTo(points.first.dx, points.first.dy);
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    final mid = (a.dx + b.dx) / 2;
    path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
  }
  return path;
}

/// Points along [tunnelPath], [perSegment] per pair of chambers.
List<Offset> tunnelSamples(List<Offset> points, {int perSegment = 12}) {
  if (points.length < 2) return List.of(points);
  final out = <Offset>[points.first];
  for (var i = 1; i < points.length; i++) {
    final a = points[i - 1];
    final b = points[i];
    final mid = (a.dx + b.dx) / 2;
    final c1 = Offset(mid, a.dy);
    final c2 = Offset(mid, b.dy);
    for (var s = 1; s <= perSegment; s++) {
      final t = s / perSegment;
      final u = 1 - t;
      out.add(
        a * (u * u * u) +
            c1 * (3 * u * u * t) +
            c2 * (3 * u * t * t) +
            b * (t * t * t),
      );
    }
  }
  return out;
}

/// Props for a map of [size]: seeded, so the same every run, and kept off
/// the tunnel ([path] samples, [pathClearance]) and out of [keepOut]
/// (level chambers and their labels) so locks, stars and names stay
/// readable.
List<MapDecor> scatterMapDecor({
  required MapTerrain terrain,
  required Size size,
  required int seed,
  List<Offset> path = const [],
  double pathClearance = 26,
  List<Rect> keepOut = const [],
  double density = 1,
}) {
  if (size.width < 12 || size.height < 22) return const [];
  final rng = math.Random(seed);
  final target = (size.width * size.height / 1400 * density).round();
  final out = <MapDecor>[];
  final clear2 = pathClearance * pathClearance;
  for (var tries = 0; tries < target * 8 && out.length < target; tries++) {
    final p = Offset(
      6 + rng.nextDouble() * (size.width - 12),
      // Props grow up from their base point: keep their tops on the map.
      18 + rng.nextDouble() * (size.height - 22),
    );
    final kind = terrain.decor[rng.nextInt(terrain.decor.length)];
    final scale = 0.7 + rng.nextDouble() * 0.6;
    final variant = rng.nextDouble();
    if (keepOut.any((r) => r.inflate(4).contains(p))) continue;
    if (path.any((s) => (s - p).distanceSquared < clear2)) continue;
    // Spores float; everything else must not pile on a neighbour.
    if (kind != MapDecorKind.spore &&
        out.any(
          (d) =>
              d.kind != MapDecorKind.spore &&
              (d.position - p).distance < 14 * (d.scale + scale),
        )) {
      continue;
    }
    out.add(MapDecor(kind, p, scale, variant));
  }
  // Back to front, so lower props overlap the ones behind them.
  return out..sort((a, b) => a.position.dy.compareTo(b.position.dy));
}
