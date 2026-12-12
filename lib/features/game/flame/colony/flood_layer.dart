import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Color;

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:game_engine/game_engine.dart';

/// Flood hazard look (M9.1/M9.2): water over flooded cells, a plug on
/// sealed tunnels and a marker on seal orders. M9.4 adds a red
/// marker on the entrance a spider will use, M9.5 an amber one on packed
/// one-wide tunnel cells. Each kind is one merged
/// mesh, rebuilt only when its cells change (every few seconds while it
/// rains), so a flood costs at most three draws.
class FloodLayer extends Component3D {
  FloodLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Water top above the tunnel floor, below an ant's back so ants on
  /// dry neighbours still read.
  static const double waterHeight = 0.07;

  List<GridPos> _floodShown = const [];
  List<GridPos> _sealShown = const [];
  List<GridPos> _orderShown = const [];
  List<GridPos> _guardShown = const [];
  List<GridPos> _crowdShown = const [];
  MeshComponent? _water;
  MeshComponent? _seals;
  MeshComponent? _orders;
  MeshComponent? _guard;
  MeshComponent? _crowd;
  double _time = 0;

  /// Drops everything so the next frame rebuilds (after a restart).
  void rebuild() {
    removeAll(children);
    _water = _seals = _orders = _guard = _crowd = null;
    _floodShown = _sealShown = _orderShown = const [];
    _guardShown = _crowdShown = const [];
  }

  @override
  void update(double dt) {
    super.update(dt);
    final snap = cubit.state.snapshot;
    if (!listEquals(snap.flooded, _floodShown)) {
      _floodShown = snap.flooded;
      _water = _replace(_water, snap.flooded, ColonyPalette.water, 0, 0);
    }
    if (!listEquals(snap.sealed, _sealShown)) {
      _sealShown = snap.sealed;
      _seals = _replace(_seals, snap.sealed, ColonyPalette.seal, 0.04, 0.1);
    }
    if (!listEquals(snap.sealOrders, _orderShown)) {
      _orderShown = snap.sealOrders;
      _orders = _replace(
        _orders,
        snap.sealOrders,
        ColonyPalette.sealOrder,
        0.02,
        0.25,
      );
    }
    final door = snap.guardEntrance;
    final guard = door == null ? const <GridPos>[] : [door];
    if (!listEquals(guard, _guardShown)) {
      _guardShown = guard;
      _guard = _replace(_guard, guard, ColonyPalette.guard, 0.03, 0.05);
    }
    if (!listEquals(snap.crowded, _crowdShown)) {
      _crowdShown = snap.crowded;
      _crowd = _replace(_crowd, snap.crowded, ColonyPalette.crowd, 0.02, 0.2);
    }
    // Gentle bob so still water reads as water, not a blue floor.
    _time += dt;
    _water?.position.y = waterHeight + math.sin(_time * 2) * 0.008;
  }

  MeshComponent? _replace(
    MeshComponent? old,
    List<GridPos> cells,
    Color color,
    double y,
    double inset,
  ) {
    if (old != null) remove(old);
    if (cells.isEmpty) return null;
    final g = Geometry();
    for (final c in cells) {
      g.addQuad(
        Vector3(c.x + inset, y, c.y + inset),
        Vector3(c.x + 1 - inset, y, c.y + inset),
        Vector3(c.x + 1 - inset, y, c.y + 1 - inset),
        Vector3(c.x + inset, y, c.y + 1 - inset),
        Vector3(0, 1, 0),
      );
    }
    final mesh = MeshComponent(
      mesh: Mesh()..addSurface(g.toSurface(ColonyPalette.overlay(color))),
      position: Vector3(0, y == 0 ? waterHeight : 0, 0),
    );
    unawaited(addAll([mesh]));
    return mesh;
  }
}
