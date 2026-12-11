import 'dart:async';

import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Upgrade shop (M5.4). Amber comes only from winning levels; there is no
/// way to buy it (CLAUDE.md §5).
class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  static const Map<Upgrade, IconData> icons = {
    Upgrade.strongJaws: Icons.fitness_center,
    Upgrade.busyHands: Icons.speed,
    Upgrade.biggerColony: Icons.groups,
    Upgrade.sharpMandibles: Icons.shield,
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgressCubit, PlayerProgress>(
      builder: (context, p) => GameScaffold(
        appBar: AppBar(
          title: const Text('Upgrades'),
          actions: [
            const Icon(Icons.diamond, color: Colors.orangeAccent),
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 16),
              child: Text('${p.amber}', key: const Key('shop_amber')),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Earn amber by winning levels for the first time.'),
            const SizedBox(height: 8),
            for (final u in Upgrade.values) _row(context, p, u),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, PlayerProgress p, Upgrade u) {
    final tier = p.tier(u);
    final cost = Upgrade.costAfter(tier);
    return Card(
      child: ListTile(
        leading: Icon(icons[u]),
        title: Text(u.title),
        subtitle: Row(
          children: [
            Text(u.perTier),
            const SizedBox(width: 8),
            for (var i = 0; i < Upgrade.maxTier; i++)
              Icon(i < tier ? Icons.circle : Icons.circle_outlined, size: 10),
          ],
        ),
        trailing: cost == null
            ? const Text('Max')
            : FilledButton.icon(
                key: Key('buy_${u.name}'),
                onPressed: cost <= p.amber
                    ? () => unawaited(context.read<ProgressCubit>().buy(u))
                    : null,
                icon: const Icon(Icons.diamond, size: 16),
                label: Text('$cost'),
              ),
      ),
    );
  }
}
