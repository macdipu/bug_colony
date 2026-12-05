import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

class SimulationState extends Equatable {
  const SimulationState({
    required this.snapshot,
    required this.priorities,
    this.primary = const [],
    this.optional = const [],
    this.outcome = const LevelRunning(),
    this.paused = false,
    this.seconds = 0,
  });

  final SimSnapshot snapshot;
  final Priorities priorities;

  /// Progress per primary / optional objective, in level order.
  final List<ObjectiveProgress> primary;
  final List<ObjectiveProgress> optional;

  final LevelOutcome outcome;
  final bool paused;

  /// Game-clock seconds of this attempt.
  final double seconds;

  SimulationState copyWith({
    SimSnapshot? snapshot,
    Priorities? priorities,
    List<ObjectiveProgress>? primary,
    List<ObjectiveProgress>? optional,
    LevelOutcome? outcome,
    bool? paused,
    double? seconds,
  }) => SimulationState(
    snapshot: snapshot ?? this.snapshot,
    priorities: priorities ?? this.priorities,
    primary: primary ?? this.primary,
    optional: optional ?? this.optional,
    outcome: outcome ?? this.outcome,
    paused: paused ?? this.paused,
    seconds: seconds ?? this.seconds,
  );

  @override
  List<Object?> get props => [
    snapshot,
    priorities,
    primary,
    optional,
    outcome,
    paused,
    seconds,
  ];
}
