import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/ants/ant_component.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// Keeps one [AntComponent] per simulated worker and moves them every
/// frame, interpolating between simulation ticks.
class AntsLayer extends Component3D {
  AntsLayer({required this.cubit, this.model, this.soldierModel});

  final SimulationCubit cubit;

  /// GLB ant, or null for primitive ants.
  Model? model;

  /// Soldier GLB for defenders; used only alongside [model].
  Model? soldierModel;

  /// Carried-item GLBs by resource type.
  final Map<ResourceType, Model> carriedModels = {};

  final Map<int, AntComponent> _ants = {};

  /// Drops all ants so the next frame recreates them (new model or count).
  void rebuild() {
    removeAll(_ants.values);
    _ants.clear();
  }

  bool _sameIds(List<WorkerView> workers) {
    for (final w in workers) {
      if (!_ants.containsKey(w.id)) return false;
    }
    return true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final workers = cubit.state.snapshot.workers;
    final alpha = cubit.alpha;
    // Sync by id: ants hatch and die during play.
    if (_ants.length != workers.length || !_sameIds(workers)) {
      final live = {for (final w in workers) w.id};
      _ants.removeWhere((id, ant) {
        if (live.contains(id)) return false;
        ant.removeFromParent();
        return true;
      });
      final born = [
        for (final w in workers)
          if (!_ants.containsKey(w.id)) w.id,
      ];
      for (final id in born) {
        _ants[id] = AntComponent(
          model: model,
          soldierModel: soldierModel,
          carriedModels: carriedModels,
        );
      }
      unawaited(addAll([for (final id in born) _ants[id]!]));
    }
    for (final w in workers) {
      final ant = _ants[w.id]!;
      // Spread ants sharing a cell so they do not stack exactly.
      final ox = ((w.id * 37) % 7 - 3) * 0.05;
      final oz = ((w.id * 53) % 7 - 3) * 0.05;
      final x = w.x + (w.nextX - w.x) * alpha + ox;
      final z = w.y + (w.nextY - w.y) * alpha + oz;
      ant.show(
        x: x,
        z: z,
        dx: w.nextX - w.x,
        dz: w.nextY - w.y,
        carrying: w.carrying,
        dt: dt,
        category: w.category,
        working: w.state == WorkerState.working,
      );
    }
  }
}
