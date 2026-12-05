import 'package:bug_colony/features/game/view/game_page.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// World map stand-in (M5.3 adds unlocks, stars and the real map art).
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
      appBar: AppBar(title: const Text('Bug Colony')),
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
          return GridView.extent(
            maxCrossAxisExtent: 240,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.6,
            children: [
              for (final (i, level) in levels.indexed)
                _LevelTile(
                  key: Key('level_${level.id}'),
                  title: '${level.id}  ${level.name}',
                  subtitle: [for (final o in level.objectives) o.label]
                      .join(' · '),
                  onTap: () => _push(GamePage(levels: levels, index: i)),
                ),
              _LevelTile(
                key: const Key('level_sandbox'),
                title: 'Sandbox',
                subtitle: 'Free play and stress test',
                onTap: () => _push(GamePage.sandbox()),
              ),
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
    super.key,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.fade,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
