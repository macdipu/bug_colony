import 'package:bug_colony/features/game/cubit/build_cubit.dart';
import 'package:bug_colony/features/game/cubit/build_state.dart';
import 'package:bug_colony/features/game/cubit/simulation_cubit.dart';
import 'package:bug_colony/features/game/cubit/simulation_state.dart';
import 'package:bug_colony/features/game/flame/colony_game.dart';
import 'package:bug_colony/features/game/level/prototype_level.dart';
import 'package:bug_colony/features/game/widgets/build_toolbar.dart';
import 'package:bug_colony/features/game/widgets/priority_panel.dart';
import 'package:bug_colony/features/game/widgets/prototype_hud.dart';
import 'package:bug_colony/features/game/widgets/resource_bar.dart';
import 'package:flame/game.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class GamePage extends StatelessWidget {
  const GamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SimulationCubit(PrototypeLevel.simulation),
      child: BlocProvider(
        create: (context) => BuildCubit(context.read<SimulationCubit>()),
        child: const GameView(),
      ),
    );
  }
}

class GameView extends StatefulWidget {
  const GameView({super.key});

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView> {
  // Created once so rebuilds never restart the game.
  late final ColonyGame _game = ColonyGame(
    cubit: context.read<SimulationCubit>(),
    build: context.read<BuildCubit>(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Listener(
            onPointerSignal: (e) {
              if (e is PointerScrollEvent) _game.handleScroll(e.scrollDelta.dy);
            },
            child: GestureDetector(
              onTapUp: (d) => _game.handleTap(d.localPosition),
              onScaleStart: (_) => _game.handleScaleStart(),
              onScaleUpdate: (d) => _game.handleScaleUpdate(
                d.localFocalPoint,
                d.focalPointDelta,
                d.scale,
                d.pointerCount,
              ),
              child: GameWidget(game: _game),
            ),
          ),
          SafeArea(
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: ListenableBuilder(
                    listenable: Listenable.merge([
                      _game.fps,
                      _game.selectedCell,
                    ]),
                    builder: (context, _) => PrototypeHud(
                      fps: _game.fps.value,
                      antCount: context
                          .read<SimulationCubit>()
                          .state
                          .snapshot
                          .workers
                          .length,
                      selectedCell: _game.selectedCell.value,
                      onAntCount: (n) async {
                        await _game.restart(
                          () => PrototypeLevel.simulation(workers: n),
                        );
                        setState(() {});
                      },
                      glbAnts: _game.glbAnts,
                      onGlbAnts: (on) =>
                          setState(() => _game.setGlbAnts(enabled: on)),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: BlocBuilder<SimulationCubit, SimulationState>(
                      buildWhen: (a, b) =>
                          a.snapshot.inventory != b.snapshot.inventory,
                      builder: (context, s) =>
                          ResourceBar(inventory: s.snapshot.inventory),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: BlocBuilder<BuildCubit, BuildState>(
                      builder: (context, s) => BuildToolbar(
                        tool: s.tool,
                        message: s.message,
                        messageIsError: s.issues.isNotEmpty,
                        onTool: context.read<BuildCubit>().selectTool,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: BlocBuilder<SimulationCubit, SimulationState>(
                    buildWhen: (a, b) => a.priorities != b.priorities,
                    builder: (context, s) => PriorityPanel(
                      priorities: s.priorities,
                      onChanged: (c, v) => context
                          .read<SimulationCubit>()
                          .setShare(c, v, PriorityPanel.categories),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
