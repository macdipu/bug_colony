import 'dart:math' as math;

import 'package:game_engine/game_engine.dart';

/// Kinds of surface decor; the GLB is `models/<name>.glb` (assets A2.5,
/// A4.1, A4.2).
enum DecorKind {
  grassTuft('grass_tuft'),
  pebbles('pebbles'),
  daisy('daisy'),
  mushroom('mushroom'),
  moss('moss'),
  boulder('boulder'),
  crystal('crystal'),
  roots('roots');

  DecorKind(this.model);
  final String model;
}

/// Decor mix per chapter, most common first: Backyard, Mushroom Forest,
/// Rocky Underground. Unknown chapters use the first.
const Map<int, List<DecorKind>> chapterDecor = {
  1: [DecorKind.grassTuft, DecorKind.daisy, DecorKind.pebbles],
  2: [DecorKind.mushroom, DecorKind.moss, DecorKind.grassTuft],
  3: [DecorKind.pebbles, DecorKind.boulder, DecorKind.crystal, DecorKind.roots],
};

/// One decor prop on the surface, in world units (cell = 1).
class DecorSpot {
  const DecorSpot({
    required this.kind,
    required this.x,
    required this.z,
    required this.angle,
    required this.scale,
  });

  final DecorKind kind;
  final double x;
  final double z;
  final double angle;
  final double scale;
}

/// Picks decor for open surface cells. Pure and deterministic per cell,
/// so a restart or a rebuild after digging shows the same meadow. Cells
/// with a resource node stay clear so piles read cleanly.
List<DecorSpot> scatterDecor(
  ColonyGrid grid,
  Iterable<GridPos> occupied, {
  int chapter = 1,
}) {
  final skip = occupied.toSet();
  final mix = chapterDecor[chapter] ?? chapterDecor[1]!;
  final spots = <DecorSpot>[];
  for (var y = 0; y < grid.height; y++) {
    for (var x = 0; x < grid.width; x++) {
      if (grid.at(x, y) != CellType.surface) continue;
      if (skip.contains(GridPos(x, y))) continue;
      final h = _hash(x, y);
      // About half the cells get one prop, a few get two.
      final count = h % 8 < 3 ? 0 : (h % 8 < 7 ? 1 : 2);
      for (var i = 0; i < count; i++) {
        final r = _hash(x * 31 + i, y * 17 + i * 7);
        // First kind about half the time, the rest share the remainder.
        final roll = r % 10;
        final kind = roll < 5
            ? mix.first
            : mix[1 + (roll - 5) % (mix.length - 1)];
        // Near a corner: the cell centre is where ants walk.
        final cx = (r >> 4) & 1 == 0 ? 0.18 : 0.82;
        final cz = (r >> 5) & 1 == 0 ? 0.18 : 0.82;
        spots.add(
          DecorSpot(
            kind: kind,
            x: x + cx + (((r >> 6) & 7) - 3.5) * 0.015,
            z: y + cz + (((r >> 9) & 7) - 3.5) * 0.015,
            angle: ((r >> 12) & 63) / 64 * 2 * math.pi,
            scale: 0.8 + ((r >> 18) & 7) * 0.06,
          ),
        );
      }
    }
  }
  return spots;
}

/// Small integer hash (xorshift-multiply); stable across runs and
/// platforms, unlike Object.hash.
int _hash(int x, int y) {
  var h = (x * 73856093) ^ (y * 19349663);
  h = (h ^ (h >> 13)) * 0x5bd1e995;
  h &= 0x7fffffff;
  return h ^ (h >> 15);
}
