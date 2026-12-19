import 'package:game_engine/src/grid/cell_type.dart';
import 'package:game_engine/src/grid/colony_grid.dart';
import 'package:game_engine/src/grid/grid_pos.dart';

/// Tunnel kit piece picked from a cell's open sides (A2.2).
enum TunnelShape {
  /// No open side: a pit dug with nothing around it yet.
  isolated,

  /// One open side.
  deadEnd,

  /// Two opposite open sides.
  straight,

  /// Two adjacent open sides.
  corner,

  /// Three open sides.
  tee,

  /// All four sides open.
  cross,
}

/// Auto-tile result for one tunnel cell: which kit piece and how it is
/// turned. Pure data so renderers (and tests) agree on the same rules.
///
/// Side bits follow [GridPos.directions]: east 1, south 2, west 4, north 8.
/// A quarter turn moves east to south (clockwise as the map is drawn).
class TunnelTile {
  const TunnelTile._(this.shape, this.rotation, this.mask, this.rampMask);

  /// Picks the piece for open sides [mask]. [rampMask] marks the open sides
  /// that lead onto the surface; it must be a subset of [mask].
  factory TunnelTile.fromMask(int mask, {int rampMask = 0}) {
    assert(mask >= 0 && mask <= 15, 'mask has 4 bits');
    assert(rampMask & ~mask == 0, 'ramp sides must be open');
    for (final (shape, canonical) in _canonical) {
      for (var r = 0; r < 4; r++) {
        if (rotate(canonical, r) == mask) {
          return TunnelTile._(shape, r, mask, rampMask);
        }
      }
    }
    throw StateError('unreachable: every 4-bit mask has a shape');
  }

  static const int east = 1;
  static const int south = 2;
  static const int west = 4;
  static const int north = 8;

  /// Unturned piece per shape: rotation 0 opens these sides.
  static const List<(TunnelShape, int)> _canonical = [
    (TunnelShape.isolated, 0),
    (TunnelShape.deadEnd, east),
    (TunnelShape.straight, east | west),
    (TunnelShape.corner, east | south),
    (TunnelShape.tee, east | south | west),
    (TunnelShape.cross, east | south | west | north),
  ];

  final TunnelShape shape;

  /// Quarter turns (0 to 3) applied to the canonical piece. The lowest
  /// matching turn wins, so a straight is 0 or 1 and a cross always 0.
  final int rotation;

  /// Open sides: walkable neighbours (tunnel, room or surface).
  final int mask;

  /// Open sides leading onto the surface; each gets a ramp mouth.
  final int rampMask;

  /// True when the tunnel climbs out onto the surface here.
  bool get isRamp => rampMask != 0;

  bool isOpen(int side) => mask & (1 << side) != 0;

  /// Turns side bits [bits] by [quarterTurns] clockwise.
  static int rotate(int bits, int quarterTurns) {
    final r = quarterTurns % 4;
    return ((bits << r) | (bits >> (4 - r))) & 15;
  }

  /// Auto-tiles the cell at ([x], [y]) from its four neighbours, or null when
  /// the cell is not a tunnel. Outside the grid counts as closed.
  static TunnelTile? of(ColonyGrid grid, int x, int y) {
    if (grid.at(x, y) != CellType.tunnel) return null;
    var mask = 0;
    var ramp = 0;
    for (var i = 0; i < GridPos.directions.length; i++) {
      final d = GridPos.directions[i];
      final n = grid.at(x + d.x, y + d.y);
      if (n == null || !n.walkable) continue;
      mask |= 1 << i;
      if (n == CellType.surface) ramp |= 1 << i;
    }
    return TunnelTile.fromMask(mask, rampMask: ramp);
  }

  @override
  bool operator ==(Object other) =>
      other is TunnelTile &&
      other.shape == shape &&
      other.rotation == rotation &&
      other.mask == mask &&
      other.rampMask == rampMask;

  @override
  int get hashCode => Object.hash(shape, rotation, mask, rampMask);

  @override
  String toString() =>
      'TunnelTile(${shape.name}, rot $rotation, mask $mask, ramp $rampMask)';
}
