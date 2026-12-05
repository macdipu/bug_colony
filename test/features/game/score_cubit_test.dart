import 'package:bloc_test/bloc_test.dart';
import 'package:bug_colony/features/game/cubit/score_cubit.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  blocTest<ScoreCubit, Score>(
    'adds points on scored and clears on reset',
    build: ScoreCubit.new,
    act: (cubit) => cubit
      ..scored(2)
      ..scored(3)
      ..reset(),
    expect: () => const [Score(2), Score(5), Score.zero],
  );
}
