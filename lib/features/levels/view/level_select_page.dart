import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/app/ui/garden_background.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/game/view/game_page.dart';
import 'package:bug_colony/features/levels/data/chapters.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/levels/widgets/chapter_map.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// World map (M5.3, ADR-0004): each chapter is a tunnel winding through
/// the soil, with one round chamber per level showing its number, best
/// stars or a lock. The next level to play glows.
class LevelSelectPage extends StatefulWidget {
  const LevelSelectPage({super.key});

  @override
  State<LevelSelectPage> createState() => _LevelSelectPageState();
}

class _LevelSelectPageState extends State<LevelSelectPage> {
  // Loaded once; FutureBuilder must not restart it on rebuild.
  late final Future<List<LevelDefinition>> _levels = context
      .read<LevelRepository>()
      .loadAll();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GardenBackground(
        skyFraction: 0,
        seed: 11,
        child: SafeArea(
          child: Column(
            children: [
              _TopBar(onBack: () => Navigator.of(context).maybePop()),
              Expanded(
                child: FutureBuilder<List<LevelDefinition>>(
                  future: _levels,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return Center(
                        child: Text('Could not load levels: ${snap.error}'),
                      );
                    }
                    final levels = snap.data;
                    if (levels == null) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    return _map(context, levels);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _map(BuildContext context, List<LevelDefinition> levels) {
    final ids = [for (final l in levels) l.id];
    final progress = context.watch<ProgressCubit>().state;
    final numbers = {for (final l in levels) l.chapter}.toList()..sort();
    // First unlocked level without stars: where the player goes next.
    final next = [
      for (final (i, l) in levels.indexed)
        if (progress.isUnlocked(ids, i) && progress.starsFor(l.id) == 0) l.id,
    ].firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        for (final number in numbers)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _ChapterPath(
              number: number,
              nodes: [
                for (final (i, level) in levels.indexed)
                  if (level.chapter == number)
                    _LevelNode(
                      key: Key('level_${level.id}'),
                      level: level,
                      stars: progress.starsFor(level.id),
                      locked: !progress.isUnlocked(ids, i),
                      next: level.id == next,
                      onTap: () => _push(GamePage(levels: levels, index: i)),
                    ),
              ],
            ),
          ),
        Center(
          child: GameButton(
            key: const Key('level_sandbox'),
            label: 'Sandbox',
            icon: Icons.science,
            style: GameButtonStyle.wood,
            onPressed: () => _push(GamePage.sandbox()),
          ),
        ),
      ],
    );
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 4),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: 'Back',
            style: IconButton.styleFrom(backgroundColor: GameColors.wood),
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, color: GameColors.cream),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Choose a level',
              style: TextStyle(
                color: GameColors.cream,
                fontSize: 24,
                fontWeight: FontWeight.w900,
                shadows: [Shadow(blurRadius: 6)],
              ),
            ),
          ),
          BlocBuilder<ProgressCubit, PlayerProgress>(
            builder: (context, p) => Row(
              children: [
                _Counter(
                  icon: const Icon(
                    Icons.star_rounded,
                    color: GameColors.amber,
                    size: 22,
                  ),
                  text: ' ${p.totalStars}',
                  textKey: const Key('total_stars'),
                ),
                const SizedBox(width: 8),
                _Counter(
                  icon: const HudIcon(HudGlyph.amber, size: 22),
                  text: ' ${p.amber}',
                  textKey: const Key('amber'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stars or amber in a small wooden pill.
class _Counter extends StatelessWidget {
  const _Counter({
    required this.icon,
    required this.text,
    required this.textKey,
  });

  final Widget icon;
  final String text;
  final Key textKey;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: GameColors.panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: GameColors.wood, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          children: [
            icon,
            Text(
              text,
              key: textKey,
              style: const TextStyle(
                color: GameColors.cream,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One chapter: ribbon, story intro and its levels on a winding tunnel.
class _ChapterPath extends StatelessWidget {
  const _ChapterPath({required this.number, required this.nodes});

  final int number;
  final List<_LevelNode> nodes;

  static const double _height = 190;

  @override
  Widget build(BuildContext context) {
    final chapter = chapterOf(number);
    return GamePanel(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GameRibbon(
                key: Key('chapter_$number'),
                text: 'Chapter $number · ${chapter?.name ?? ''}',
                color: _ribbon(number),
              ),
              const SizedBox(width: 12),
              if (chapter != null)
                Expanded(
                  child: Text(
                    chapter.intro,
                    style: const TextStyle(
                      color: GameColors.creamDim,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: _height,
            child: LayoutBuilder(
              builder: (context, box) {
                final points = _points(nodes.length, box.maxWidth);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: ChapterMap(
                        key: Key('chapter_map_$number'),
                        chapter: number,
                        points: points,
                        keepOut: [
                          for (final p in points) ..._LevelNode.area(p),
                        ],
                        // Nothing to play here yet: the art fades to grey.
                        locked: nodes.every((n) => n.locked),
                      ),
                    ),
                    for (final (i, node) in nodes.indexed)
                      Positioned(
                        left: points[i].dx - _LevelNode.width / 2,
                        top: points[i].dy - _LevelNode.size / 2,
                        child: node,
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Color _ribbon(int chapter) => switch (chapter) {
    1 => GameColors.berry,
    2 => const Color(0xFF7A4FA8),
    _ => const Color(0xFF4F6E8A),
  };

  /// Node centres: evenly across, alternating high and low like a tunnel
  /// winding through the soil.
  static List<Offset> _points(int n, double width) => [
    for (var i = 0; i < n; i++)
      Offset(
        width * (i + 0.5) / n,
        i.isEven ? _LevelNode.size / 2 + 8 : _LevelNode.size / 2 + 62,
      ),
  ];
}

/// A level chamber on the map: number, name, best stars or a lock.
class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.level,
    required this.stars,
    required this.locked,
    required this.next,
    required this.onTap,
    super.key,
  });

  final LevelDefinition level;
  final int stars;
  final bool locked;

  /// The level to play next: highlighted.
  final bool next;
  final VoidCallback onTap;

  static const double size = 66;
  static const double width = 130;

  /// Map areas a node at [centre] covers (chamber, then stars and name),
  /// kept free of map props.
  static List<Rect> area(Offset centre) => [
    Rect.fromCircle(center: centre, radius: size / 2 + 6),
    Rect.fromLTWH(centre.dx - 48, centre.dy + size / 2, 96, 52),
  ];

  @override
  Widget build(BuildContext context) {
    final face = locked
        ? GameColors.locked
        : stars > 0
        ? GameColors.amber
        : GameColors.leaf;
    final edge = locked
        ? GameColors.soilDeep
        : stars > 0
        ? GameColors.amberDark
        : GameColors.leafDark;
    return GestureDetector(
      onTap: locked ? null : onTap,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.4),
                  colors: [Color.lerp(face, Colors.white, 0.35)!, face],
                ),
                border: Border.all(color: edge, width: 4),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0x99000000),
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
                  if (next)
                    const BoxShadow(
                      color: Color(0xCCFFE27A),
                      blurRadius: 18,
                      spreadRadius: 4,
                    ),
                ],
              ),
              child: Center(
                child: locked
                    ? const Icon(Icons.lock, color: GameColors.cream, size: 26)
                    : Text(
                        level.id,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          shadows: [Shadow(blurRadius: 3)],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 2),
            // Dark plate: stars and name stay readable on bright map art.
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xB82A1A0E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 1, 6, 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 3; i++)
                          Icon(
                            i < stars
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 16,
                            color: i < stars
                                ? GameColors.amber
                                : GameColors.creamDim,
                          ),
                      ],
                    ),
                    Text(
                      level.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: locked ? GameColors.creamDim : GameColors.cream,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        shadows: const [Shadow(blurRadius: 3)],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
