import 'dart:ui';

import 'package:bug_colony/features/game/cubit/score_cubit.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame_bloc/flame_bloc.dart';

/// Placeholder component: a circle that scores a point when tapped.
class TapTargetComponent extends CircleComponent
    with TapCallbacks, FlameBlocReader<ScoreCubit, dynamic> {
  TapTargetComponent({super.position})
    : super(radius: 60, anchor: Anchor.center, paint: _paint);

  // Cached once: no allocations in render.
  static final Paint _paint = Paint()..color = const Color(0xFFE0A030);

  @override
  void onTapDown(TapDownEvent event) => bloc.scored(1);
}
