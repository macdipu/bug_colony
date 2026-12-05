import 'package:bug_colony/features/game/flame/prototype_map.dart';
import 'package:game_engine/game_engine.dart';

/// The M1/M2 sandbox as a level: big map, every room buildable, no time
/// limit. Used for the stress test (worker presets) and free play.
class PrototypeLevel {
  PrototypeLevel._();

  /// Room cells at rows 5-7, columns 4-6.
  static final List<List<int>> _storage = [
    for (var y = 5; y <= 7; y++)
      for (var x = 4; x <= 6; x++) [x, y],
  ];

  static LevelDefinition definition({int workers = 12}) =>
      LevelDefinition.fromJson({
        'id': 'sandbox',
        'name': 'Sandbox',
        'chapter': 0,
        'map': prototypeMap,
        'storage': _storage,
        'workers': workers,
        'inventory': {'wood': 10, 'leaves': 10, 'food': 10},
        'structures': ['storage', 'nursery', 'barracks', 'queenChamber'],
        'nodes': [
          {
            'type': 'food',
            'pos': [3, 0],
            'amount': 60,
          },
          {
            'type': 'food',
            'pos': [20, 1],
            'amount': 60,
          },
          {
            'type': 'wood',
            'pos': [7, 1],
            'amount': 30,
          },
          {
            'type': 'leaves',
            'pos': [16, 0],
            'amount': 40,
          },
        ],
        'objectives': [
          {'kind': 'survive', 'seconds': 3600},
        ],
      });

  static LevelSession session({int workers = 12}) =>
      LevelSession(definition(workers: workers));
}
