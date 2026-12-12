import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// M1 debug HUD: frame rate, selected cell and ant-count presets for the
/// stress test.
class PrototypeHud extends StatelessWidget {
  const PrototypeHud({
    required this.fps,
    required this.antCount,
    required this.selectedCell,
    required this.onAntCount,
    this.draws = 0,
    this.stage,
    this.glbAnts = false,
    this.onGlbAnts,
    super.key,
  });

  static const presets = [10, 30, 60, 100];

  final double fps;
  final int antCount;
  final GridPos? selectedCell;
  final ValueChanged<int> onAntCount;

  /// 3D draw calls per frame.
  final int draws;

  /// Nest stage name (M9.8). Build rooms and raise the ant count to see
  /// all five stages.
  final String? stage;

  /// Whether ants use the generated model; null callback hides the toggle.
  final bool glbAnts;
  final ValueChanged<bool>? onGlbAnts;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium
        ?.copyWith(color: Colors.white, shadows: const [Shadow(blurRadius: 3)]);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${fps.toStringAsFixed(0)} fps · $antCount ants · $draws draws',
            key: const Key('hud_stats'),
            style: style,
          ),
          if (stage != null)
            Text(stage!, key: const Key('hud_stage'), style: style),
          Text(
            selectedCell == null ? 'Tap a cell' : 'Cell $selectedCell',
            key: const Key('hud_cell'),
            style: style,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final n in presets)
                ChoiceChip(
                  label: Text('$n'),
                  selected: antCount == n,
                  onSelected: (_) => onAntCount(n),
                ),
              if (onGlbAnts != null)
                FilterChip(
                  key: const Key('hud_glb'),
                  label: const Text('GLB ant'),
                  selected: glbAnts,
                  onSelected: onGlbAnts,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
