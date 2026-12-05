import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/build/overlay_meshes.dart';
import 'package:bug_colony/features/game/flame/world/grid_mesh_builder.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:game_engine/game_engine.dart';

/// Markers for pending dig orders and building sites in their stages
/// (A2.4): a marked footprint while digging, a twig scaffold once dug,
/// both growing with build progress until the room finishes. Components
/// are created when a site appears and updated in place each frame.
class OrdersLayer extends Component3D {
  OrdersLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Generated scaffold GLB, or null to show only the footprint.
  Model? scaffoldModel;

  List<GridPos> _digShown = const [];
  final List<MeshComponent> _digMarkers = [];
  final Map<int, _Site> _sites = {};

  /// Drops everything so the next frame rebuilds (after a restart).
  void rebuild() {
    _digShown = const [];
    removeAll(children);
    _digMarkers.clear();
    _sites.clear();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final snap = cubit.state.snapshot;
    if (!listEquals(snap.digOrders, _digShown)) _showDigs(snap.digOrders);
    _showSites(snap.structures);
  }

  void _showDigs(List<GridPos> orders) {
    _digShown = orders;
    removeAll(_digMarkers);
    _digMarkers.clear();
    final grid = cubit.grid;
    for (final cell in orders) {
      _digMarkers.add(
        MeshComponent(
          mesh: OverlayMeshes.digMarker,
          position: Vector3(
            cell.x.toDouble(),
            GridMeshBuilder.heightOf(grid.at(cell.x, cell.y)) + 0.02,
            cell.y.toDouble(),
          ),
        ),
      );
    }
    unawaited(addAll(_digMarkers));
  }

  void _showSites(List<StructureView> structures) {
    var building = 0;
    for (final s in structures) {
      var site = _sites[s.id];
      if (s.complete) {
        if (site != null) {
          site.removeFrom(this);
          _sites.remove(s.id);
        }
        continue;
      }
      building++;
      if (site == null) {
        site = _Site.create(s, scaffoldModel);
        _sites[s.id] = site;
        unawaited(addAll(site.parts));
      }
      site.show(s);
    }
    // A site that left the list (cancelled, or a restart) goes too.
    if (_sites.length > building) {
      _sites.removeWhere((id, site) {
        final gone = !structures.any((s) => s.id == id);
        if (gone) site.removeFrom(this);
        return gone;
      });
    }
  }
}

/// One building site's components.
class _Site {
  _Site(this.fill, this.scaffold);

  factory _Site.create(StructureView s, Model? scaffold) => _Site(
    MeshComponent(
      mesh: OverlayMeshes.siteFill,
      position: Vector3(s.origin.x.toDouble(), 0.015, s.origin.y.toDouble()),
    ),
    scaffold == null
        ? null
        : ModelComponent(
            model: scaffold,
            position: Vector3(
              s.origin.x + s.type.width / 2,
              0,
              s.origin.y + s.type.height / 2,
            ),
            scale: Vector3.zero(),
          ),
  );

  final MeshComponent fill;
  final ModelComponent? scaffold;

  List<Component3D> get parts => [fill, ?scaffold];

  void show(StructureView s) {
    final w = s.type.width.toDouble();
    final h = s.type.height.toDouble();
    // The fill grows with build progress so the player sees it advancing.
    fill.scale.setValues(w, 1, h * (0.15 + 0.85 * s.progress));
    // Scaffold appears once the footprint is dug and rises while building.
    final rise = s.dug ? 0.4 + 0.6 * s.progress : 0.0;
    scaffold?.scale.setValues(s.dug ? w : 0, rise, s.dug ? h : 0);
  }

  void removeFrom(Component3D parent) => parent.removeAll(parts);
}
