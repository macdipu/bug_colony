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

  static const Map<Upgrade, HudGlyph> icons = {
    Upgrade.strongJaws: HudGlyph.jaws,
    Upgrade.busyHands: HudGlyph.hurry,
    Upgrade.biggerColony: HudGlyph.colony,
    Upgrade.sharpMandibles: HudGlyph.mandibles,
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
            HudIcon(icons[u]!, size: 32),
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
                          padding: const EdgeInsets.only(right: 3),
                          child: _TierPip(filled: i < tier),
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

/// One bought tier: a leaf-green seed when owned, an empty socket when not,
/// so the count reads by shape as well as colour.
class _TierPip extends StatelessWidget {
  const _TierPip({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? GameColors.leaf : GameColors.soilDeepest,
        border: Border.all(
          color: filled ? GameColors.leafDark : GameColors.woodDark,
          width: 1.5,
        ),
      ),
    );
  }
}
