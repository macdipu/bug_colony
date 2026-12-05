import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// End-of-level card (screen 7): stars or the reason for losing, then
/// retry / next / back to levels.
class ResultOverlay extends StatelessWidget {
  const ResultOverlay({
    required this.outcome,
    required this.onRetry,
    required this.onLevels,
    this.onNext,
    super.key,
  });

  final LevelOutcome outcome;
  final VoidCallback onRetry;
  final VoidCallback onLevels;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final won = outcome is LevelWon;
    final stars = outcome is LevelWon ? (outcome as LevelWon).stars : 0;
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  switch (outcome) {
                    LevelWon() => 'Colony thriving!',
                    LevelLost(reason: LossReason.starved) =>
                      'The colony starved',
                    LevelLost(reason: LossReason.queenLost) =>
                      'The queen was lost',
                    _ => 'Out of time',
                  },
                  key: const Key('result_title'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                if (won)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Icon(
                          i < stars ? Icons.star : Icons.star_border,
                          size: 40,
                          color: Colors.amber,
                        ),
                    ],
                  ),
                if (won)
                  Text('$stars of 3 stars', key: const Key('result_stars')),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      key: const Key('result_levels'),
                      onPressed: onLevels,
                      child: const Text('Levels'),
                    ),
                    OutlinedButton(
                      key: const Key('result_retry'),
                      onPressed: onRetry,
                      child: const Text('Retry'),
                    ),
                    if (won && onNext != null)
                      FilledButton(
                        key: const Key('result_next'),
                        onPressed: onNext,
                        child: const Text('Next'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
