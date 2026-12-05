import 'package:bug_colony/features/game/cubit/score_cubit.dart';
import 'package:bug_colony/features/game/flame/tap_target_component.dart';
import 'package:flame/game.dart';
import 'package:flame_bloc/flame_bloc.dart';

class BugColonyGame extends FlameGame {
  BugColonyGame({required this.scoreCubit});

  final ScoreCubit scoreCubit;

  @override
  Future<void> onLoad() async {
    await world.add(
      FlameBlocProvider<ScoreCubit, dynamic>.value(
        value: scoreCubit,
        children: [TapTargetComponent(position: Vector2.zero())],
      ),
    );
  }
}
