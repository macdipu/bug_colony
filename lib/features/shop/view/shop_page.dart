import 'dart:async';

import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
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
            const HudIcon(HudGlyph.amber, size: 24),
            Padding(
              padding: const EdgeInsets.only(left: 4, right: 16),
              child: Text(
                '${p.amber}',
                key: const Key('shop_amber'),
                style: const TextStyle(
                  color: GameColors.cream,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GamePanel(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icons[u], color: GameColors.amber, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    u.title,
                    style: const TextStyle(
                      color: GameColors.cream,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          u.perTier,
                          style: const TextStyle(color: GameColors.creamDim),
                        ),
                      ),
                      const SizedBox(width: 8),
                      for (var i = 0; i < Upgrade.maxTier; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 2),
                          child: Icon(
                            i < tier ? Icons.circle : Icons.circle_outlined,
                            size: 10,
                            color: GameColors.leaf,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (cost == null)
              const Text(
                'Max',
                style: TextStyle(
                  color: GameColors.amber,
                  fontWeight: FontWeight.w900,
                ),
              )
            else
              GameButton(
                key: Key('buy_${u.name}'),
                small: true,
                style: GameButtonStyle.gold,
                onPressed: cost <= p.amber
                    ? () => unawaited(context.read<ProgressCubit>().buy(u))
                    : null,
                leading: const HudIcon(HudGlyph.amber, size: 18),
                label: '$cost',
              ),
          ],
        ),
      ),
    );
  }
}
