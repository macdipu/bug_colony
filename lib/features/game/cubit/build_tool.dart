import 'package:game_engine/game_engine.dart';

/// What a tap on the map does.
enum BuildTool {
  inspect(null),
  dig(null),
  seal(null),
  storage(StructureType.storage),
  nursery(StructureType.nursery),
  barracks(StructureType.barracks),
  queenChamber(StructureType.queenChamber);

  BuildTool(this.structure);

  /// Room this tool places, or null for inspect, dig and seal.
  final StructureType? structure;
}
