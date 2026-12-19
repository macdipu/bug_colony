import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// Dressing for finished rooms (asset task A2.3): corner banks that round
/// the dug-out chamber, plus props, so each room type reads
/// by shape, not only by its floor. Types whose GLB failed to load show
/// the plain floor.
class RoomsLayer extends Component3D {
  RoomsLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Loaded room models; the GLB is `models/room_<type>.glb`.
  final Map<StructureType, Model> models = {};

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

  List<StructureView>? _seen;
  final Set<int> _shown = {};
  bool _startShown = false;

  /// Forces a rebuild next frame (after a restart).
  void rebuild() {
    _seen = null;
    _shown.clear();
    _startShown = false;
    removeAll(children);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_startShown) _showStartingStorage();
    final structures = cubit.state.snapshot.structures;
    if (identical(structures, _seen)) return;
    _seen = structures;
    // Progress changes every tick; only newly finished rooms add props.
    final added = <Component3D>[];
    for (final s in structures) {
      if (!s.complete || _shown.contains(s.id)) continue;
      _shown.add(s.id);
      final model = models[s.type];
      if (model == null) continue;
      added.add(
        ModelComponent(
          model: model,
          position: Vector3(
            s.origin.x + s.type.width / 2,
            0,
            s.origin.y + s.type.height / 2,
          ),
        ),
      );
    }
    if (added.isNotEmpty) unawaited(addAll(added));
  }

  /// Levels start with a storage area that is not a built structure;
  /// dress it too (corner banks and goods heaps), stretched over its
  /// rectangle (seen bare on the emulator).
  void _showStartingStorage() {
    _startShown = true;
    final model = models[StructureType.storage];
    final rect = startingStorageRect(cubit.level.storage);
    if (model == null || rect == null) return;
    final (GridPos(x: x0, y: y0), w, h) = rect;
    unawaited(
      addAll([
        ModelComponent(
          model: model,
          position: Vector3(x0 + w / 2, 0, y0 + h / 2),
          scale: Vector3(
            w / StructureType.storage.width,
            1,
            h / StructureType.storage.height,
          ),
        ),
      ]),
    );
  }
}
