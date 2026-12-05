import 'package:bug_colony/features/game/flame/colony_game.dart';
import 'package:bug_colony/features/game/flame/prototype_map.dart';
import 'package:bug_colony/features/game/widgets/prototype_hud.dart';
import 'package:flame/game.dart';
import 'package:flutter/gestures.dart' show PointerScrollEvent;
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // Created once so rebuilds never restart the game.
  late final ColonyGame _game = ColonyGame(
    grid: ColonyGrid.fromRows(prototypeMap),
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
            child: ListenableBuilder(
              listenable: Listenable.merge([_game.fps, _game.selectedCell]),
              builder: (context, _) => PrototypeHud(
                fps: _game.fps.value,
                antCount: _game.antCount,
                selectedCell: _game.selectedCell.value,
                onAntCount: (n) => setState(() => _game.setAntCount(n)),
                glbAnts: _game.glbAnts,
                onGlbAnts: (on) =>
                    setState(() => _game.setGlbAnts(enabled: on)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
