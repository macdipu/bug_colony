import 'package:game_engine/game_engine.dart';

/// Splits a [ColonyGrid] into square chunks and tells which chunk meshes a
/// dig or build made stale (M3.6), so only those are rebuilt.
///
/// A cell's mesh depends on its four neighbours (walls, tunnel kit piece),
/// so a change also dirties the chunks of those neighbours.
class GridChunkTracker {
  GridChunkTracker(this.grid, {this.chunkSize = 16})
    : assert(chunkSize > 0, 'chunks need cells'),
      columns = (grid.width + chunkSize - 1) ~/ chunkSize,
      rows = (grid.height + chunkSize - 1) ~/ chunkSize,
      _cells = List<CellType?>.filled(grid.width * grid.height, null);

  final ColonyGrid grid;
  final int chunkSize;
  final int columns;
  final int rows;

  /// Cell types as of the last [takeDirty]; null until first seen.
  final List<CellType?> _cells;

  int _revision = -1;

  int get chunkCount => columns * rows;

  /// Cell range of [chunk]: x0, y0 inclusive, x1, y1 exclusive.
  (int, int, int, int) bounds(int chunk) {
    final cx = chunk % columns * chunkSize;
    final cy = chunk ~/ columns * chunkSize;
    return (
      cx,
      cy,
      (cx + chunkSize).clamp(0, grid.width),
      (cy + chunkSize).clamp(0, grid.height),
    );
  }

  int chunkAt(int x, int y) => y ~/ chunkSize * columns + x ~/ chunkSize;

  /// True when the grid changed since the last [takeDirty]. Cheap enough to
  /// call every frame: one int compare, no allocation.
  bool get stale => grid.revision != _revision;

  /// Chunks whose mesh no longer matches the grid, in ascending order, and
  /// remembers the grid as seen now. The first call returns every chunk.
  List<int> takeDirty() {
    _revision = grid.revision;
    final dirty = <int>{};
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        final i = y * grid.width + x;
        final now = grid.at(x, y);
        if (_cells[i] == now) continue;
        _cells[i] = now;
        dirty.add(chunkAt(x, y));
        for (final d in GridPos.directions) {
          final nx = x + d.x;
          final ny = y + d.y;
          if (grid.at(nx, ny) != null) dirty.add(chunkAt(nx, ny));
        }
      }
    }
    return dirty.toList()..sort();
  }
}
