import 'package:game_engine/src/sim/sim_snapshot.dart';

/// How far the nest has grown (M9.8). Drives the look: entrance mound,
/// room dressing, traffic. Pure and derived, so it is never saved.
enum ColonyStage {
  /// A handful of ants and no rooms.
  seedling('Seedling nest'),

  /// First rooms or a crowd of ants.
  small('Small nest'),

  /// A real colony with several rooms.
  growing('Growing colony'),

  /// Big, busy and defended.
  established('Established colony'),

  /// Everything built; a thriving anthill.
  thriving('Thriving anthill');

  const ColonyStage(this.label);

  /// Name for the HUD.
  final String label;
}

/// Ants needed, and finished rooms needed, to reach each stage above
/// [ColonyStage.seedling]. A stage needs both numbers.
const _thresholds = <(int ants, int rooms)>[
  (8, 1), // small
  (14, 2), // growing
  (24, 3), // established
  (36, 5), // thriving
];

/// The stage of the colony in [snap].
ColonyStage colonyStage(SimSnapshot snap) {
  final ants = snap.workers.length;
  final rooms = snap.structures.where((s) => s.complete).length;
  var stage = 0;
  for (final (i, t) in _thresholds.indexed) {
    if (ants >= t.$1 && rooms >= t.$2) stage = i + 1;
  }
  return ColonyStage.values[stage];
}
