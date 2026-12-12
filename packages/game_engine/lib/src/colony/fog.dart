import 'package:game_engine/src/grid/grid_pos.dart';

/// Unexplored ground (M9.7). Cells inside [regions] stay hidden, and
/// anything in them (a food cache, say) cannot be used, until an ant comes
/// within [radius] cells. Ants with the Explore share walk there on
/// purpose; any ant passing by also reveals what it sees.
class Fog {
  const Fog({required this.regions, this.radius = 2});

  factory Fog.fromJson(Map<String, Object?> json) => Fog(
    regions: [
      for (final r in json['regions']! as List<Object?>)
        FogRegion.fromJson(r! as List<Object?>),
    ],
    radius: (json['radius'] as int?) ?? 2,
  );

  final List<FogRegion> regions;

  /// How far an ant sees, in cells (Manhattan distance).
  final int radius;

  bool hides(GridPos p) => regions.any((r) => r.contains(p));
}

/// Inclusive rectangle `[x0, y0, x1, y1]`.
class FogRegion {
  const FogRegion(this.x0, this.y0, this.x1, this.y1);

  factory FogRegion.fromJson(List<Object?> json) => FogRegion(
    json[0]! as int,
    json[1]! as int,
    json[2]! as int,
    json[3]! as int,
  );

  final int x0;
  final int y0;
  final int x1;
  final int y1;

  bool contains(GridPos p) => p.x >= x0 && p.x <= x1 && p.y >= y0 && p.y <= y1;
}
