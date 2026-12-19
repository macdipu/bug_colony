import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/levels/data/chapters.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Level briefing (screen 5) before the clock starts: the queen tells the
/// story, then the goals, bonus goals, time limit and the dangers ahead,
/// so the player knows what to do and why (M9.0, M9.3).
class BriefingCard extends StatelessWidget {
  const BriefingCard({required this.level, required this.onStart, super.key});

  final LevelDefinition level;
  final VoidCallback onStart;

  /// Threats this level holds, in plain words, so none comes as a
  /// surprise.
  static List<String> dangers(LevelDefinition level) => [
    if (level.predators.length == 1)
      'A spider attacks after ${level.predators.first.atSeconds}s: use Defend.'
    else if (level.predators.length > 1)
      '${level.predators.length} spiders attack: use Defend.',
    if (level.flood != null)
      'Rain after ${level.flood!.atSeconds}s: Seal the tunnels to the surface.',
    if (level.caveIns.isNotEmpty) 'Tunnels may cave in: Dig around them.',
    if (level.starveSeconds != null)
      'Keep food in store: empty for ${level.starveSeconds}s means starving.',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final limit = level.timeLimitSeconds;
    final chapter = chapterOf(level.chapter);
    // A chapter's first level opens with the chapter's intro.
    final intro = level.id.endsWith('-1') ? chapter?.intro : null;
    final threats = dangers(level);
    return ColoredBox(
      color: Colors.black54,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: GamePanel(
            padding: EdgeInsets.zero,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      const Portrait(
                        id: 'queen',
                        fallback: Icons.workspace_premium,
                        size: 96,
                      ),
                      Text(queenName, style: theme.labelMedium),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (chapter != null)
                          Text(
                            'Chapter ${chapter.number} · ${chapter.name}',
                            style: theme.labelLarge,
                          ),
                        Text(
                          'Level ${level.id}: ${level.name}',
                          key: const Key('briefing_title'),
                          style: theme.headlineSmall,
                        ),
                        if (intro != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            intro,
                            key: const Key('briefing_intro'),
                            style: theme.bodyMedium,
                          ),
                        ],
                        if (level.story != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            '"${level.story}"',
                            key: const Key('briefing_story'),
                            style: theme.bodyLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text('Goals', style: theme.titleSmall),
                        for (final o in level.objectives) Text('• ${o.label}'),
                        if (level.optional.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Bonus star', style: theme.titleSmall),
                          for (final o in level.optional) Text('• ${o.label}'),
                        ],
                        if (threats.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Watch out', style: theme.titleSmall),
                          for (final (i, d) in threats.indexed)
                            Text('• $d', key: Key('briefing_danger_$i')),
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
                          child: GameButton(
                            key: const Key('briefing_start'),
                            onPressed: onStart,
                            icon: Icons.play_arrow_rounded,
                            label: 'Start',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
