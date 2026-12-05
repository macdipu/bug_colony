import 'package:equatable/equatable.dart';

/// A cell coordinate on the colony grid. [x] is the column, [y] the row.
class GridPos extends Equatable {
  const GridPos(this.x, this.y);

  final int x;
  final int y;

  GridPos operator +(GridPos other) => GridPos(x + other.x, y + other.y);

  /// Grid distance with 4-way moves; the A* heuristic.
  int manhattan(GridPos other) => (x - other.x).abs() + (y - other.y).abs();

  /// The four orthogonal neighbours, in a fixed order so pathing is
  /// deterministic.
  static const List<GridPos> directions = [
    GridPos(1, 0),
    GridPos(0, 1),
    GridPos(-1, 0),
    GridPos(0, -1),
  ];

  @override
  List<Object?> get props => [x, y];

  @override
  String toString() => '($x, $y)';
}
