import 'package:game_engine/src/build/structure_type.dart';
import 'package:game_engine/src/grid/grid_pos.dart';

/// A placed room: dug out first, then built up by construct work.
class Structure {
  Structure({required this.id, required this.type, required this.origin})
    : cells = List.unmodifiable([
        for (var y = 0; y < type.height; y++)
          for (var x = 0; x < type.width; x++)
            GridPos(origin.x + x, origin.y + y),
      ]);

  final int id;
  final StructureType type;
  final GridPos origin;
  final List<GridPos> cells;

  /// Build work done so far, in worker-ticks.
  int progress = 0;

  bool get complete => progress >= type.buildTicks;

  double get progressFraction => (progress / type.buildTicks).clamp(0, 1);
}
