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
    this.lastPulse,
    this.supplyUsed = false,
    this.advice,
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

  /// Report of the most recent Colony Pulse, for the overlay.
  final PulseReport? lastPulse;

  /// True once this attempt's supply drop was taken.
  final bool supplyUsed;

  /// What the player should do now (M9.0), or null.
  final Advice? advice;

  SimulationState copyWith({
    SimSnapshot? snapshot,
    Priorities? priorities,
    List<ObjectiveProgress>? primary,
    List<ObjectiveProgress>? optional,
    LevelOutcome? outcome,
    bool? paused,
    double? seconds,
    PulseReport? lastPulse,
    bool? supplyUsed,
    Advice? Function()? advice,
  }) => SimulationState(
    snapshot: snapshot ?? this.snapshot,
    priorities: priorities ?? this.priorities,
    primary: primary ?? this.primary,
    optional: optional ?? this.optional,
    outcome: outcome ?? this.outcome,
    paused: paused ?? this.paused,
    seconds: seconds ?? this.seconds,
    lastPulse: lastPulse ?? this.lastPulse,
    supplyUsed: supplyUsed ?? this.supplyUsed,
    advice: advice != null ? advice() : this.advice,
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
    lastPulse,
    supplyUsed,
    advice,
  ];
}
