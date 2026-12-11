import 'package:bug_colony/app/ui/game_panel.dart';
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

  /// What to try next time, so a loss teaches something (M9.0).
  static String? tip(LevelOutcome outcome) => switch (outcome) {
    LevelLost(reason: LossReason.starved) =>
      'Tip: keep the Food slider high, and build a nursery only when food '
          'comes in steadily.',
    LevelLost(reason: LossReason.queenLost) =>
      'Tip: raise the Defend slider before the spider arrives; a barracks '
          'makes defenders bite harder.',
    LevelLost() =>
      'Tip: put more ants on the goal that is furthest behind, and use '
          'Pulse to speed them up.',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final won = outcome is LevelWon;
    final stars = outcome is LevelWon ? (outcome as LevelWon).stars : 0;
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: GamePanel(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                switch (outcome) {
                  LevelWon() => 'Colony thriving!',
                  LevelLost(reason: LossReason.starved) => 'The colony starved',
                  LevelLost(reason: LossReason.queenLost) =>
                    'The queen was lost',
                  _ => 'Out of time',
                },
                key: const Key('result_title'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (tip(outcome) case final t?) ...[
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Text(
                    t,
                    key: const Key('result_tip'),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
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
    );
  }
}
