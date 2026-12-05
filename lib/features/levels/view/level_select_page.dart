import 'package:bug_colony/features/game/view/game_page.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// World map stand-in (M5.3 adds unlocks, stars and the real map art).
class LevelSelectPage extends StatefulWidget {
  const LevelSelectPage({super.key});

  @override
  State<LevelSelectPage> createState() => _LevelSelectPageState();
}

/// Chapter titles (GAME_DESIGN: three environments).
const Map<int, String> chapterNames = {
  1: 'Backyard',
  2: 'Mushroom Forest',
  3: 'Rocky Underground',
};

class _LevelSelectPageState extends State<LevelSelectPage> {
  // Loaded once; FutureBuilder must not restart it on rebuild.
  late final Future<List<LevelDefinition>> _levels = context
      .read<LevelRepository>()
      .loadAll();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bug Colony'),
        actions: [
          BlocBuilder<ProgressCubit, PlayerProgress>(
            builder: (context, p) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber),
                  Text(' ${p.totalStars}', key: const Key('total_stars')),
                  const SizedBox(width: 16),
                  const Icon(Icons.diamond, color: Colors.orangeAccent),
                  Text(' ${p.amber}', key: const Key('amber')),
                ],
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<LevelDefinition>>(
        future: _levels,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Could not load levels: ${snap.error}'));
          }
          final levels = snap.data;
          if (levels == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final ids = [for (final l in levels) l.id];
          final progress = context.watch<ProgressCubit>().state;
          Widget grid(List<Widget> tiles) => GridView.extent(
            maxCrossAxisExtent: 240,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: tiles,
          );
          final chapters = {for (final l in levels) l.chapter}.toList()..sort();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final chapter in chapters) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Chapter $chapter · ${chapterNames[chapter] ?? ''}',
                    key: Key('chapter_$chapter'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                grid([
                  for (final (i, level) in levels.indexed)
                    if (level.chapter == chapter)
                      _LevelTile(
                        key: Key('level_${level.id}'),
                        title: '${level.id}  ${level.name}',
                        subtitle: [for (final o in level.objectives) o.label]
                            .join(' · '),
                        stars: progress.starsFor(level.id),
                        locked: !progress.isUnlocked(ids, i),
                        onTap: () => _push(GamePage(levels: levels, index: i)),
                      ),
                ]),
              ],
              const SizedBox(height: 16),
              grid([
                _LevelTile(
                  key: const Key('level_sandbox'),
                  title: 'Sandbox',
                  subtitle: 'Free play and stress test',
                  onTap: () => _push(GamePage.sandbox()),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.stars,
    this.locked = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Best stars so far, or null for tiles without stars (sandbox).
  final int? stars;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: locked ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (locked) const Icon(Icons.lock, size: 18),
                  if (locked) const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.fade,
                ),
              ),
              if (stars != null)
                Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < stars! ? Icons.star : Icons.star_border,
                        size: 18,
                        color: Colors.amber,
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
