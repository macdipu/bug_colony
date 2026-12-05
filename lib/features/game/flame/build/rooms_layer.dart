import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/game.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// Dressing for finished rooms (asset task A2.3), so each room type reads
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

  List<StructureView>? _seen;
  final Set<int> _shown = {};

  /// Forces a rebuild next frame (after a restart).
  void rebuild() {
    _seen = null;
    _shown.clear();
    removeAll(children);
  }

  @override
  void update(double dt) {
    super.update(dt);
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
}
