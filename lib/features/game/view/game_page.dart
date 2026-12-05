import 'package:bug_colony/features/game/cubit/score_cubit.dart';
import 'package:bug_colony/features/game/flame/bug_colony_game.dart';
import 'package:flame/game.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => ScoreCubit(), child: const GameView());
  }
}

class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  // Created once so rebuilds never restart the game.
  late final BugColonyGame _game = BugColonyGame(
    scoreCubit: context.read<ScoreCubit>(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(game: _game),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: BlocBuilder<ScoreCubit, Score>(
                builder: (context, score) => Text(
                  'Score ${score.value}',
                  key: const Key('score_text'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
