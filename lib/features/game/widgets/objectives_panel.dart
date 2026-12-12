import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Primary and optional objectives with progress (FR-003). Done goals get
/// a check icon, not just a colour change.
class ObjectivesPanel extends StatelessWidget {
  const ObjectivesPanel({
    required this.level,
    required this.primary,
    required this.optional,
    required this.seconds,
    this.stage,
    super.key,
  });

  final LevelDefinition level;
  final List<ObjectiveProgress> primary;
  final List<ObjectiveProgress> optional;
  final double seconds;

  /// How far the nest has grown (M9.8); null hides the line.
  final ColonyStage? stage;

  @override
  Widget build(BuildContext context) {
    final limit = level.timeLimitSeconds;
    final clock = limit == null
        ? _fmt(seconds)
        : '${_fmt((limit - seconds).clamp(0, limit.toDouble()))} left';
    return Card(
      color: GameColors.hud,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${level.name} · $clock',
              key: const Key('objectives_title'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (stage != null)
              Text(
                stage!.label,
                key: const Key('colony_stage'),
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
            for (final (i, o) in level.objectives.indexed)
              _row(o.label, i < primary.length ? primary[i] : null),
            for (final (i, o) in level.optional.indexed)
              _row(
                '${o.label} (bonus)',
                i < optional.length ? optional[i] : null,
              ),
          ],
        ),
      ),
    );
  }

  static String _fmt(double s) {
    final t = s.floor();
    return '${t ~/ 60}:${(t % 60).toString().padLeft(2, '0')}';
  }

  Widget _row(String label, ObjectiveProgress? p) {
    final done = p?.done ?? false;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          done ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 16,
          color: done ? Colors.lightGreenAccent : Colors.white70,
        ),
        const SizedBox(width: 6),
        Text(
          p == null ? label : '$label  ${p.current}/${p.target}',
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
