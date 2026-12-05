import 'package:game_engine/src/grid/colony_grid.dart';
import 'package:game_engine/src/grid/grid_pos.dart';

/// A* over walkable cells with 4-way moves and unit cost.
///
/// Deterministic: ties break by insertion order, neighbours come in a fixed
/// order, so the same grid always gives the same path.
class PathFinder {
  PathFinder(this.grid);

  final ColonyGrid grid;

  /// Cells from [start] to [goal], both included, or null when no route
  /// exists. A path to itself is just `[start]`.
  List<GridPos>? find(GridPos start, GridPos goal) {
    if (!grid.isWalkable(start) || !grid.isWalkable(goal)) return null;
    if (start == goal) return [start];

    final w = grid.width;
    int key(GridPos p) => p.y * w + p.x;

    final cameFrom = <int, GridPos>{};
    final gScore = <int, int>{key(start): 0};
    final closed = <int>{};
    final open = _MinHeap()..push(start, start.manhattan(goal), 0);

    while (open.isNotEmpty) {
      final current = open.pop();
      final ck = key(current);
      if (current == goal) return _rebuild(cameFrom, current, key);
      if (!closed.add(ck)) continue;

      final g = gScore[ck]! + 1;
      for (final n in grid.walkableNeighbours(current)) {
        final nk = key(n);
        if (closed.contains(nk)) continue;
        final known = gScore[nk];
        if (known != null && known <= g) continue;
        gScore[nk] = g;
        cameFrom[nk] = current;
        open.push(n, g + n.manhattan(goal), g);
      }
    }
    return null;
  }

  /// Shortest path from [start] to the closest of [goals] (breadth-first,
  /// unit cost), or null when none is reachable.
  List<GridPos>? findNearest(GridPos start, Set<GridPos> goals) {
    if (!grid.isWalkable(start) || goals.isEmpty) return null;
    if (goals.contains(start)) return [start];
    final w = grid.width;
    int key(GridPos p) => p.y * w + p.x;
    final cameFrom = <int, GridPos>{};
    final seen = <int>{key(start)};
    var frontier = [start];
    while (frontier.isNotEmpty) {
      final next = <GridPos>[];
      for (final current in frontier) {
        for (final n in grid.walkableNeighbours(current)) {
          if (!seen.add(key(n))) continue;
          cameFrom[key(n)] = current;
          if (goals.contains(n)) return _rebuild(cameFrom, n, key);
          next.add(n);
        }
      }
      frontier = next;
    }
    return null;
  }

  List<GridPos> _rebuild(
    Map<int, GridPos> cameFrom,
    GridPos end,
    int Function(GridPos) key,
  ) {
    final path = [end];
    var p = end;
    while (true) {
      final prev = cameFrom[key(p)];
      if (prev == null) break;
      path.add(prev);
      p = prev;
    }
    return path.reversed.toList();
  }
}

/// Binary heap keyed by f-score, then by larger g (prefers nodes closer to
/// the goal), then by insertion order for determinism.
class _MinHeap {
  final List<_Node> _items = [];
  int _counter = 0;

  bool get isNotEmpty => _items.isNotEmpty;

  void push(GridPos pos, int f, int g) {
    _items.add(_Node(pos, f, g, _counter++));
    var i = _items.length - 1;
    while (i > 0) {
      final parent = (i - 1) >> 1;
      if (!_less(_items[i], _items[parent])) break;
      _swap(i, parent);
      i = parent;
    }
  }

  GridPos pop() {
    final top = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      var i = 0;
      while (true) {
        final l = 2 * i + 1;
        final r = l + 1;
        var m = i;
        if (l < _items.length && _less(_items[l], _items[m])) m = l;
        if (r < _items.length && _less(_items[r], _items[m])) m = r;
        if (m == i) break;
        _swap(i, m);
        i = m;
      }
    }
    return top.pos;
  }

  static bool _less(_Node a, _Node b) {
    if (a.f != b.f) return a.f < b.f;
    if (a.g != b.g) return a.g > b.g;
    return a.order < b.order;
  }

  void _swap(int a, int b) {
    final t = _items[a];
    _items[a] = _items[b];
    _items[b] = t;
  }
}

class _Node {
  _Node(this.pos, this.f, this.g, this.order);
  final GridPos pos;
  final int f;
  final int g;
  final int order;
}
