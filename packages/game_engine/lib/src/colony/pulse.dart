import 'package:equatable/equatable.dart';
import 'package:game_engine/src/grid/grid_pos.dart';

/// Why the Colony Pulse could not fire.
enum PulseIssue { coolingDown, cannotAfford }

/// What a Colony Pulse revealed (M4.8): where the colony reaches and what
/// is stuck. The UI shows it as an overlay for a few seconds.
class PulseReport extends Equatable {
  const PulseReport({
    required this.tick,
    required this.connected,
    required this.cutOff,
    required this.blockedDigs,
    required this.idleWorkers,
  });

  /// Tick the pulse fired.
  final int tick;

  /// Walkable cells joined to the colony core.
  final Set<GridPos> connected;

  /// Ids of finished rooms no longer joined to the core.
  final List<int> cutOff;

  /// Dig orders no worker can reach yet.
  final List<GridPos> blockedDigs;

  /// Workers with nothing to do when it fired.
  final int idleWorkers;

  @override
  List<Object?> get props => [
    tick,
    connected,
    cutOff,
    blockedDigs,
    idleWorkers,
  ];
}

/// Result of asking for a pulse.
class PulseResult extends Equatable {
  const PulseResult.fired(PulseReport this.report) : issue = null;
  const PulseResult.refused(PulseIssue this.issue) : report = null;

  final PulseReport? report;
  final PulseIssue? issue;

  bool get ok => report != null;

  @override
  List<Object?> get props => [report, issue];
}
