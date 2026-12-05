import 'package:game_engine/src/grid/grid_pos.dart';

/// Hazard (M4.7): tunnel cells fill back with soil at a set time. The
/// player re-digs them or routes around.
class CaveIn {
  const CaveIn({required this.atSeconds, required this.cells});

  factory CaveIn.fromJson(Map<String, Object?> json) => CaveIn(
    atSeconds: json['atSeconds']! as int,
    cells: [
      for (final c in json['cells']! as List<Object?>)
        GridPos(
          (c! as List<Object?>)[0]! as int,
          (c as List<Object?>)[1]! as int,
        ),
    ],
  );

  final int atSeconds;
  final List<GridPos> cells;
}
