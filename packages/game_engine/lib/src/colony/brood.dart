import 'package:game_engine/src/grid/grid_pos.dart';

/// Life stage of a young ant in a nursery (M4.5).
enum BroodStage { egg, larva }

/// One egg or larva, owned by the simulation. Each sits on its own
/// nursery cell, so a nursery holds as many brood as it has cells.
class Brood {
  Brood({required this.id, required this.nurseryId, required this.cell});

  final int id;
  final int nurseryId;
  final GridPos cell;

  BroodStage stage = BroodStage.egg;

  /// Ticks spent in the current stage.
  int age = 0;

  /// Feeding visits from nursery workers so far (larvae only).
  int fed = 0;
}
