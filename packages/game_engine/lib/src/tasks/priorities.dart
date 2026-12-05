import 'package:equatable/equatable.dart';
import 'package:game_engine/src/tasks/task_category.dart';

/// Share of the workforce per [TaskCategory], in whole percent summing to
/// 100. The player edits these instead of steering single ants.
class Priorities extends Equatable {
  Priorities(Map<TaskCategory, int> shares)
    : _shares = Map.unmodifiable({
        for (final c in TaskCategory.values) c: shares[c] ?? 0,
      }) {
    if (_shares.values.any((v) => v < 0)) {
      throw ArgumentError('shares must not be negative');
    }
    if (_shares.values.fold(0, (a, b) => a + b) != 100) {
      throw ArgumentError('shares must sum to 100: $shares');
    }
  }

  /// GAME_DESIGN §7.3 example start.
  factory Priorities.standard() => Priorities(const {
    TaskCategory.gather: 50,
    TaskCategory.construct: 25,
    TaskCategory.defend: 15,
    TaskCategory.nursery: 10,
  });

  final Map<TaskCategory, int> _shares;

  int operator [](TaskCategory c) => _shares[c]!;

  /// Splits [workers] across the categories in [active] by share, using the
  /// largest-remainder method so counts always add up to [workers]. Shares
  /// of inactive categories (no work available) go to the active ones.
  Map<TaskCategory, int> split(int workers, Set<TaskCategory> active) {
    final result = {for (final c in TaskCategory.values) c: 0};
    if (workers <= 0 || active.isEmpty) return result;
    final cats = TaskCategory.values.where(active.contains).toList();
    var weight = cats.fold(0, (s, c) => s + this[c]);
    final weights = {for (final c in cats) c: this[c]};
    if (weight == 0) {
      // Player zeroed every active category: share equally rather than idle.
      for (final c in cats) {
        weights[c] = 1;
      }
      weight = cats.length;
    }
    var assigned = 0;
    final remainders = <(TaskCategory, int)>[];
    for (final c in cats) {
      final exact = workers * weights[c]!;
      result[c] = exact ~/ weight;
      assigned += result[c]!;
      remainders.add((c, exact % weight));
    }
    // Stable: ties keep enum order.
    remainders.sort((a, b) => b.$2.compareTo(a.$2));
    for (var i = 0; assigned < workers; i++, assigned++) {
      final c = remainders[i % remainders.length].$1;
      result[c] = result[c]! + 1;
    }
    return result;
  }

  @override
  List<Object?> get props => [for (final c in TaskCategory.values) _shares[c]];
}
