import 'package:game_engine/src/grid/cell_type.dart';
import 'package:game_engine/src/grid/grid_pos.dart';

/// The level's cell map. Mutable: digging and building change cells, and
/// every change bumps [revision] so caches (paths, meshes) know to refresh.
class ColonyGrid {
  ColonyGrid(this.width, this.height, {CellType fill = CellType.soil})
    : assert(width > 0 && height > 0, 'grid needs at least one cell'),
      _cells = List.filled(width * height, fill),
      _flooded = List.filled(width * height, false);

  /// Builds a grid from text rows, one [CellType.symbol] per cell. Row 0 is
  /// the first string.
  factory ColonyGrid.fromRows(List<String> rows) {
    if (rows.isEmpty || rows.first.isEmpty) {
      throw const FormatException('no cells');
    }
    final width = rows.first.length;
    final grid = ColonyGrid(width, rows.length);
    for (var y = 0; y < rows.length; y++) {
      final row = rows[y];
      if (row.length != width) {
        throw FormatException('row $y has ${row.length} cells, not $width');
      }
      for (var x = 0; x < width; x++) {
        grid._cells[y * width + x] = CellType.fromSymbol(row[x]);
      }
    }
    return grid;
  }

  final int width;
  final int height;
  final List<CellType> _cells;

  /// Water overlay (M9.1). Kept apart from [CellType] so a drained cell is
  /// still the tunnel or room it was.
  final List<bool> _flooded;

  int _revision = 0;

  /// Increases on every cell change.
  int get revision => _revision;

  bool contains(GridPos p) =>
      p.x >= 0 && p.y >= 0 && p.x < width && p.y < height;

  CellType operator [](GridPos p) {
    _check(p);
    return _cells[p.y * width + p.x];
  }

  void operator []=(GridPos p, CellType type) {
    _check(p);
    final i = p.y * width + p.x;
    if (_cells[i] == type) return;
    _cells[i] = type;
    // Soil or rock holds no water.
    if (!type.walkable) _flooded[i] = false;
    _revision++;
  }

  /// True when water fills [p].
  bool isFlooded(GridPos p) => contains(p) && _flooded[p.y * width + p.x];

  /// Floods or drains [p]. Only walkable cells hold water.
  void setFlooded(GridPos p, {required bool flooded}) {
    _check(p);
    final i = p.y * width + p.x;
    if (_flooded[i] == flooded) return;
    if (flooded && !_cells[i].walkable) return;
    _flooded[i] = flooded;
    _revision++;
  }

  /// Cell type at ([x], [y]), or null outside the grid. Lets mesh builders
  /// look at neighbours without bounds checks.
  CellType? at(int x, int y) => x < 0 || y < 0 || x >= width || y >= height
      ? null
      : _cells[y * width + x];

  bool isWalkable(GridPos p) {
    if (!contains(p)) return false;
    final i = p.y * width + p.x;
    return _cells[i].walkable && !_flooded[i];
  }

  /// Walkable orthogonal neighbours of [p].
  Iterable<GridPos> walkableNeighbours(GridPos p) sync* {
    for (final d in GridPos.directions) {
      final n = p + d;
      if (isWalkable(n)) yield n;
    }
  }

  List<String> toRows() => [
    for (var y = 0; y < height; y++)
      [for (var x = 0; x < width; x++) _cells[y * width + x].symbol].join(),
  ];

  void _check(GridPos p) {
    if (!contains(p)) throw RangeError('$p outside ${width}x$height grid');
  }
}
