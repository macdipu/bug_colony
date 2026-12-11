import 'package:equatable/equatable.dart';

/// Why a build or dig order was refused. The UI shows these (M3.5).
enum PlacementIssue {
  /// Part of it lies outside the map.
  outOfBounds,

  /// A cell is rock, open surface or another room.
  blocked,

  /// Nothing connects it to the colony's tunnels.
  notConnected,

  /// The colony lacks the resources.
  cannotAfford,

  /// Dig order on something that is not diggable soil.
  notSoil,

  /// Cell already has a dig order.
  alreadyOrdered,

  /// This level does not offer that room (or has no rain to seal against).
  notAvailable,

  /// Water fills a cell.
  flooded,

  /// Seal order on something that is not a tunnel.
  notTunnel,
}

/// Outcome of a placement or dig request.
class PlacementResult extends Equatable {
  const PlacementResult.ok([this.id]) : issues = const {};
  const PlacementResult.refused(this.issues) : id = null;

  /// Id of the new structure, when one was created.
  final int? id;
  final Set<PlacementIssue> issues;

  bool get ok => issues.isEmpty;

  @override
  List<Object?> get props => [id, issues];
}
