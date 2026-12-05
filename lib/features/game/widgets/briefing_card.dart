import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Level briefing (screen 5): goals, bonus goals and time limit before the
/// clock starts.
class BriefingCard extends StatelessWidget {
  const BriefingCard({required this.level, required this.onStart, super.key});

  final LevelDefinition level;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final limit = level.timeLimitSeconds;
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Level ${level.id}: ${level.name}',
                  key: const Key('briefing_title'),
                  style: theme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text('Goals', style: theme.titleSmall),
                for (final o in level.objectives) Text('• ${o.label}'),
                if (level.optional.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Bonus', style: theme.titleSmall),
                  for (final o in level.optional) Text('• ${o.label}'),
                ],
                if (limit != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Time limit: ${limit ~/ 60}:'
                    '${(limit % 60).toString().padLeft(2, '0')}',
                    key: const Key('briefing_limit'),
                  ),
                ],
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    key: const Key('briefing_start'),
                    onPressed: onStart,
                    child: const Text('Start'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
