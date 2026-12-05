import 'package:game_engine/src/grid/grid_pos.dart';
import 'package:game_engine/src/resources/resource_type.dart';

/// A source of one resource on the map (a crumb pile, a twig...).
class ResourceNode {
  ResourceNode({
    required this.id,
    required this.pos,
    required this.type,
    required int amount,
    this.maxGatherers = 3,
  }) : _amount = amount;

  final int id;
  final GridPos pos;
  final ResourceType type;

  /// How many workers may gather here at once.
  final int maxGatherers;

  int _amount;
  int get amount => _amount;
  bool get depleted => _amount <= 0;

  /// Removes up to [want]; returns what was taken.
  int take(int want) {
    final got = want < _amount ? want : _amount;
    _amount -= got;
    return got;
  }
}
