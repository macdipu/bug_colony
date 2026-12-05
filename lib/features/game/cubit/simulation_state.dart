import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

class SimulationState extends Equatable {
  const SimulationState({
    required this.snapshot,
    required this.priorities,
    this.paused = false,
  });

  final SimSnapshot snapshot;
  final Priorities priorities;
  final bool paused;

  SimulationState copyWith({
    SimSnapshot? snapshot,
    Priorities? priorities,
    bool? paused,
  }) => SimulationState(
    snapshot: snapshot ?? this.snapshot,
    priorities: priorities ?? this.priorities,
    paused: paused ?? this.paused,
  );

  @override
  List<Object?> get props => [snapshot, priorities, paused];
}
