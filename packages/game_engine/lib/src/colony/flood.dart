import 'package:game_engine/src/resources/inventory.dart';
import 'package:game_engine/src/resources/resource_type.dart';

/// Hazard (M9.1): rain floods the nest through its entrances.
///
/// From [atSeconds], every [spreadSeconds] water enters each open
/// entrance (a tunnel or room cell next to the surface) and moves one cell
/// sideways or down from every flooded cell. Flooded cells cannot be
/// walked. After [durationSeconds] of rain the water drains again, one
/// wave per interval, newest first. Sealed tunnel cells stop it.
class Flood {
  const Flood({
    required this.atSeconds,
    required this.durationSeconds,
    this.spreadSeconds = 3,
    this.sealCost = defaultSealCost,
  });

  factory Flood.fromJson(Map<String, Object?> json) => Flood(
    atSeconds: json['atSeconds']! as int,
    durationSeconds: json['durationSeconds']! as int,
    spreadSeconds: (json['spreadSeconds'] as int?) ?? 3,
    sealCost: json['sealCost'] == null
        ? defaultSealCost
        : Inventory.of({
            for (final e in (json['sealCost']! as Map<String, Object?>).entries)
              ResourceType.values.byName(e.key): e.value! as int,
          }),
  );

  static const defaultSealCost = Inventory({ResourceType.wood: 2});

  final int atSeconds;
  final int durationSeconds;

  /// Seconds between two steps of the water (rising or draining).
  final int spreadSeconds;

  /// Paid when the player orders a seal.
  final Inventory sealCost;
}

/// Where the rain is in its run.
enum FloodPhase { dry, raining, draining }
