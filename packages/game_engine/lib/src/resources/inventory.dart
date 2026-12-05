import 'package:equatable/equatable.dart';
import 'package:game_engine/src/resources/resource_type.dart';

/// Immutable resource amounts.
class Inventory extends Equatable {
  const Inventory([this._amounts = const {}]);

  factory Inventory.of(Map<ResourceType, int> amounts) {
    for (final v in amounts.values) {
      if (v < 0) throw ArgumentError.value(v, 'amount', 'negative');
    }
    return Inventory(Map.unmodifiable(amounts));
  }

  static const empty = Inventory();

  final Map<ResourceType, int> _amounts;

  int operator [](ResourceType type) => _amounts[type] ?? 0;

  int get total => _amounts.values.fold(0, (a, b) => a + b);

  Inventory add(ResourceType type, int amount) {
    if (amount < 0) throw ArgumentError.value(amount, 'amount', 'negative');
    return Inventory.of({..._amounts, type: this[type] + amount});
  }

  bool canAfford(Inventory cost) =>
      ResourceType.values.every((t) => this[t] >= cost[t]);

  /// Removes [cost]; throws [StateError] when it cannot be afforded.
  Inventory spend(Inventory cost) {
    if (!canAfford(cost)) throw StateError('cannot afford $cost');
    return Inventory.of({
      for (final t in ResourceType.values)
        if (this[t] - cost[t] > 0) t: this[t] - cost[t],
    });
  }

  @override
  List<Object?> get props => [for (final t in ResourceType.values) this[t]];

  @override
  String toString() =>
      'Inventory(${[for (final t in ResourceType.values)
        if (this[t] > 0) '${t.name}: ${this[t]}'].join(', ')})';
}
