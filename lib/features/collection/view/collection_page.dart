import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/collection/data/collection_entry.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Colony Collection (M5.5): insects and rooms met so far. Unmet cards
/// show as "???" so there is something to look forward to.
class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  late final Future<List<LevelDefinition>> _levels = context
      .read<LevelRepository>()
      .loadAll();

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressCubit>().state;
    return GameScaffold(
      appBar: AppBar(title: const Text('Colony Collection')),
      body: FutureBuilder<List<LevelDefinition>>(
        future: _levels,
        builder: (context, snap) {
          final levels = snap.data;
          if (levels == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final met = metEntries(levels, progress);
          return GridView.extent(
            maxCrossAxisExtent: 260,
            padding: const EdgeInsets.all(16),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.7,
            children: [
              for (final e in collectionEntries)
                _Card(entry: e, met: met.contains(e.id)),
            ],
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.entry, required this.met});

  final CollectionEntry entry;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Card(
      key: Key('collection_${entry.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (met)
                  Portrait(
                    id: entry.id,
                    fallback: entry.icon,
                    fallbackGlyph: entry.id == 'brood' ? HudGlyph.pupa : null,
                  )
                else
                  const Icon(Icons.help_outline, size: 40),
                const SizedBox(width: 8),
                Text(met ? entry.title : '???', style: theme.titleMedium),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                met ? entry.description : 'Keep playing to meet it.',
                style: theme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
