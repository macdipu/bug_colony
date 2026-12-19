import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/build/room_dressing_baker.dart';
import 'package:bug_colony/features/game/flame/mesh/geometry.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/resources.dart';
import 'package:game_engine/game_engine.dart';

/// Dressing for finished rooms (asset task A2.3): corner banks that round
/// the dug-out chamber, plus props, so each room type reads
/// by shape, not only by its floor. Types whose GLB failed to read show
/// the plain floor.
///
/// Every room's dressing is baked into one mesh (RoomDressingBaker),
/// rebuilt only when a room finishes, so rooms cost one draw in total
/// instead of one skinned draw each (M7.2).
class RoomsLayer extends Component3D {
  RoomsLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Room dressing triangles by type, read with parseStaticGlb from
  /// `models/room_<type>.glb`.
  final Map<StructureType, Geometry> shapes = {};

  /// The shared palette material of the room GLBs; no dressing without it.
  Material? material;

  /// Model file name for [type].
  static String modelName(StructureType type) => switch (type) {
    StructureType.storage => 'room_storage',
    StructureType.nursery => 'room_nursery',
    StructureType.barracks => 'room_barracks',
    StructureType.queenChamber => 'room_queen_chamber',
  };

  /// Rectangle (origin, width, height in cells) to dress as a level's
  /// pre-built storage, or null when it gets no dressing: under 2x2 the
  /// goods heaps do not fit, and a storage that does not fill its bounding
  /// box would put banks and heaps on soil or tunnel cells.
  static (GridPos, int, int)? startingStorageRect(Set<GridPos> cells) {
    if (cells.isEmpty) return null;
    var x0 = cells.first.x;
    var x1 = x0;
    var y0 = cells.first.y;
    var y1 = y0;
    for (final c in cells) {
      if (c.x < x0) x0 = c.x;
      if (c.x > x1) x1 = c.x;
      if (c.y < y0) y0 = c.y;
      if (c.y > y1) y1 = c.y;
    }
    final w = x1 - x0 + 1;
    final h = y1 - y0 + 1;
    if (w < 2 || h < 2 || w * h != cells.length) return null;
    return (GridPos(x0, y0), w, h);
  }

  /// Dressing spots: the level's pre-built storage (stretched over its
  /// rectangle, seen bare on the emulator otherwise), then every finished
  /// room in [structures] order.
  static List<RoomPlacement> placements(
    List<StructureView> structures,
    Set<GridPos> startingStorage,
  ) {
    final rect = startingStorageRect(startingStorage);
    return [
      if (rect != null)
        RoomPlacement(
          type: StructureType.storage,
          x: rect.$1.x + rect.$2 / 2,
          z: rect.$1.y + rect.$3 / 2,
          scaleX: rect.$2 / StructureType.storage.width,
          scaleZ: rect.$3 / StructureType.storage.height,
        ),
      for (final s in structures)
        if (s.complete)
          RoomPlacement(
            type: s.type,
            x: s.origin.x + s.type.width / 2,
            z: s.origin.y + s.type.height / 2,
          ),
    ];
  }

  static const _baker = RoomDressingBaker();

  List<StructureView>? _seen;

  /// Finished rooms in the current mesh; -1 forces a rebuild.
  int _completeShown = -1;

  /// Forces a rebuild next frame (after a restart).
  void rebuild() {
    _seen = null;
    _completeShown = -1;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final structures = cubit.state.snapshot.structures;
    if (identical(structures, _seen)) return;
    _seen = structures;
    // Progress changes every tick; only a newly finished room (rooms are
    // never removed) changes the dressing. Index loop: no iterator per tick.
    var complete = 0;
    for (var i = 0; i < structures.length; i++) {
      if (structures[i].complete) complete++;
    }
    if (complete == _completeShown) return;
    _completeShown = complete;
    _rebuildMesh(structures);
  }

  void _rebuildMesh(List<StructureView> structures) {
    removeAll(children);
    final material = this.material;
    if (material == null || shapes.isEmpty) return;
    final mesh = Mesh();
    final spots = placements(structures, cubit.level.storage);
    for (final g in _baker.bake(spots, shapes)) {
      mesh.addSurface(g.toSurface(material));
    }
    if (mesh.surfaceCount > 0) unawaited(addAll([MeshComponent(mesh: mesh)]));
  }
}
