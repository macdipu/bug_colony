import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/game/widgets/briefing_line.dart';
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
  static List<BriefingLine> dangers(LevelDefinition level) => [
    if (level.predators.length == 1)
      BriefingLine(
        'A spider attacks after ${level.predators.first.atSeconds}s: '
        'use Defend.',
        portrait: 'spider',
        glyph: HudGlyph.spider,
      )
    else if (level.predators.length > 1)
      BriefingLine(
        '${level.predators.length} spiders attack: use Defend.',
        portrait: 'spider',
        glyph: HudGlyph.spider,
      ),
    if (level.flood != null)
      BriefingLine(
        'Rain after ${level.flood!.atSeconds}s: '
        'Seal the tunnels to the surface.',
        glyph: HudGlyph.seal,
      ),
    if (level.caveIns.isNotEmpty)
      const BriefingLine(
        'Tunnels may cave in: Dig around them.',
        glyph: HudGlyph.rock,
      ),
    if (level.starveSeconds != null)
      BriefingLine(
        'Keep food in store: empty for ${level.starveSeconds}s means '
        'starving.',
        portrait: 'food',
        glyph: HudGlyph.food,
      ),
  ];

  /// Who the player commands and faces: the starting workers, plus the
  /// spider when the level sends one, as (portrait id, count).
  static List<(String, int)> cast(LevelDefinition level) => [
    ('worker', level.workers),
    if (level.predators.isNotEmpty) ('spider', level.predators.length),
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
      // Keeps the panel off the status bar on short phones.
      child: SafeArea(
        minimum: const EdgeInsets.all(8),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: GamePanel(
              padding: EdgeInsets.zero,
              // Start stays pinned under the scrolling text so a long
              // briefing on a short screen never hides it.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              const Portrait(
                                id: 'queen',
                                fallback: HudGlyph.crown,
                                size: 96,
                              ),
                              Text(queenName, style: theme.labelMedium),
                              const SizedBox(height: 10),
                              for (final (id, count) in cast(level))
                                Padding(
                                  key: Key('briefing_cast_$id'),
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Portrait(
                                        id: id,
                                        fallback: id == 'spider'
                                            ? HudGlyph.spider
                                            : HudGlyph.ant,
                                        size: 40,
                                        backed: true,
                                      ),
                                      const SizedBox(width: 4),
                                      Text('×$count', style: theme.titleMedium),
                                    ],
                                  ),
                                ),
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
                                    'Chapter ${chapter.number} · '
                                    '${chapter.name}',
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
                                for (final o in level.objectives)
                                  _Row(BriefingLine.goal(o)),
                                if (level.optional.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text('Bonus star', style: theme.titleSmall),
                                  for (final o in level.optional)
                                    _Row(BriefingLine.goal(o)),
                                ],
                                if (threats.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text('Watch out', style: theme.titleSmall),
                                  for (final (i, d) in threats.indexed)
                                    _Row(d, key: Key('briefing_danger_$i')),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    // The time limit sits by Start: both must stay in view.
                    child: Row(
                      children: [
                        if (limit != null)
                          Text(
                            'Time limit: ${limit ~/ 60}:'
                            '${(limit % 60).toString().padLeft(2, '0')}',
                            key: const Key('briefing_limit'),
                            style: theme.titleSmall,
                          ),
                        const Spacer(),
                        GameButton(
                          key: const Key('briefing_start'),
                          onPressed: onStart,
                          leading: const HudIcon(HudGlyph.play, size: 20),
                          label: 'Start',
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

/// A [BriefingLine] laid out as art then text.
class _Row extends StatelessWidget {
  const _Row(this.line, {super.key});

  final BriefingLine line;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Row(
      children: [
        line.art(),
        const SizedBox(width: 8),
        Expanded(child: Text(line.text)),
      ],
    ),
  );
}
