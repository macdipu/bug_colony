import 'dart:async';

import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/flame/predators/spider_component.dart';
import 'package:flame_3d/components.dart';
import 'package:flame_3d/model.dart';
import 'package:game_engine/game_engine.dart';

/// One [SpiderComponent] per predator on the map, synced by id.
class PredatorsLayer extends Component3D {
  PredatorsLayer({required this.cubit});

  final SimulationCubit cubit;

  /// Generated spider GLB, or null for the primitive spider.
  Model? model;
  final Map<int, SpiderComponent> _spiders = {};

  @override
  void update(double dt) {
    super.update(dt);
    final predators = cubit.state.snapshot.predators;
    final alpha = cubit.alpha;
    final live = {for (final p in predators) p.id};
    _spiders.removeWhere((id, s) {
      if (live.contains(id)) return false;
      s.removeFromParent();
      return true;
    });
    for (final p in predators) {
      _spiders
          .putIfAbsent(p.id, () {
            final s = SpiderComponent(model: model);
            unawaited(addAll([s]));
            return s;
          })
          .show(
            x: p.x + (p.nextX - p.x) * alpha,
            z: p.y + (p.nextY - p.y) * alpha,
            dx: p.nextX - p.x,
            dz: p.nextY - p.y,
            fighting: p.state == PredatorState.fighting,
            dt: dt,
          );
    }
  }
}
