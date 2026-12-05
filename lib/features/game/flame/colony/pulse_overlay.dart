import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/build/overlay_meshes.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart' show Color;

/// Colony Pulse overlay (M4.8): tints every cell the colony reaches and
/// crosses out stuck dig orders and cut-off rooms, for a few seconds.
/// Meshes are built once per pulse, never per frame.
class PulseOverlay extends Component3D {
  PulseOverlay({required this.cubit});

  final SimulationCubit cubit;

  static const Color reach = Color(0x5550C8F0);

  /// How long the overlay stays, in simulation ticks (4 s).
  static const int showTicks = 40;

  /// Cells per mesh surface, to stay under 16-bit indices.
  static const int _cellsPerChunk = 8000;

  PulseReport? _shown;
  bool _visible = false;

  @override
  void update(double dt) {
    super.update(dt);
    final state = cubit.state;
    final report = state.lastPulse;
    if (report != _shown) {
      _shown = report;
      _rebuild(report);
    }
    final visible =
        report != null && state.snapshot.tick - report.tick < showTicks;
    if (visible != _visible) {
      _visible = visible;
      scale.setValues(visible ? 1 : 0, visible ? 1 : 0, visible ? 1 : 0);
    }
  }

  void _rebuild(PulseReport? report) {
    removeAll(children);
    if (report == null) return;
    final grid = cubit.grid;
    final parts = <Component3D>[];
    final cells = report.connected.toList();
    for (var i = 0; i < cells.length; i += _cellsPerChunk) {
      final g = Geometry();
      final end = i + _cellsPerChunk < cells.length
          ? i + _cellsPerChunk
          : cells.length;
      for (final c in cells.sublist(i, end)) {
        final y = GridMeshBuilder.heightOf(grid.at(c.x, c.y)) + 0.03;
        g.addQuad(
          Vector3(c.x + 0.05, y, c.y + 0.05),
          Vector3(c.x + 0.95, y, c.y + 0.05),
          Vector3(c.x + 0.95, y, c.y + 0.95),
          Vector3(c.x + 0.05, y, c.y + 0.95),
          Vector3(0, 1, 0),
        );
      }
      parts.add(
        MeshComponent(
          mesh: Mesh()..addSurface(g.toSurface(ColonyPalette.overlay(reach))),
        ),
      );
    }
    MeshComponent cross(GridPos c, double y) => MeshComponent(
      mesh: OverlayMeshes.invalidFill,
      position: Vector3(c.x.toDouble(), y, c.y.toDouble()),
    );
    for (final c in report.blockedDigs) {
      parts.add(cross(c, GridMeshBuilder.heightOf(grid.at(c.x, c.y)) + 0.03));
    }
    final cutOff = report.cutOff.toSet();
    for (final s in cubit.state.snapshot.structures) {
      if (!cutOff.contains(s.id)) continue;
      for (var dy = 0; dy < s.type.height; dy++) {
        for (var dx = 0; dx < s.type.width; dx++) {
          parts.add(cross(GridPos(s.origin.x + dx, s.origin.y + dy), 0.04));
        }
      }
    }
    unawaited(addAll(parts));
  }
}
