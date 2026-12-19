import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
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

/// One entry on a wooden panel (ADR-0004). Met entries show the portrait
/// on a light disc, since soldier and spider art is dark on the dark panel
/// (A6.1); unmet ones show an empty socket with a question mark.
class _Card extends StatelessWidget {
  const _Card({required this.entry, required this.met});

  final CollectionEntry entry;
  final bool met;

  static const double _art = 44;

  @override
  Widget build(BuildContext context) {
    return GamePanel(
      key: Key('collection_${entry.id}'),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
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
                  size: _art,
                  backed: true,
                )
              else
                const _UnknownSocket(size: _art),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  met ? entry.title : '???',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: met ? GameColors.amber : GameColors.creamDim,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              met ? entry.description : 'Keep playing to meet it.',
              overflow: TextOverflow.fade,
              style: TextStyle(
                color: met ? GameColors.cream : GameColors.creamDim,
                fontSize: 12.5,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnknownSocket extends StatelessWidget {
  const _UnknownSocket({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: GameColors.soilDeepest,
        border: Border.all(color: GameColors.woodDark, width: 3),
      ),
      child: const Text(
        '?',
        style: TextStyle(
          color: GameColors.creamDim,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
