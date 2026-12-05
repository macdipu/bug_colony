import 'package:game_engine/src/sim/sim_config.dart';

/// Colony upgrades bought with earned amber (M5.4). Each makes play
/// easier; none is needed: every level is proven winnable without them.
enum Upgrade {
  /// +1 carried per trip per tier.
  strongJaws('Strong Jaws', 'Carry 1 more per trip'),

  /// Gathering, digging and feeding 15% faster per tier.
  busyHands('Busy Hands', 'Work 15% faster'),

  /// One more starting worker per tier.
  biggerColony('Bigger Colony', 'Start with 1 more worker'),

  /// Defenders bite 1 harder per tier.
  sharpMandibles('Sharp Mandibles', 'Defenders hit 1 harder');

  const Upgrade(this.title, this.perTier);

  final String title;

  /// What one tier adds, for the shop.
  final String perTier;

  static const int maxTier = 3;

  /// Amber for the next tier after [tier] (1, 2, 3); null when maxed.
  static int? costAfter(int tier) => tier >= maxTier ? null : tier + 1;
}

/// Applies owned upgrade tiers to a level's simulation settings.
SimConfig applyUpgrades(SimConfig base, Map<Upgrade, int> tiers) {
  int tier(Upgrade u) => (tiers[u] ?? 0).clamp(0, Upgrade.maxTier);
  final hands = tier(Upgrade.busyHands);
  int faster(int ticks) => (ticks * (100 - 15 * hands) / 100).ceil();
  return base.copyWith(
    carryCapacity: base.carryCapacity + tier(Upgrade.strongJaws),
    gatherTicks: faster(base.gatherTicks),
    digTicks: faster(base.digTicks),
    feedTicks: faster(base.feedTicks),
    defenderDamage: base.defenderDamage + tier(Upgrade.sharpMandibles),
  );
}

/// Extra starting workers from upgrades.
int extraWorkers(Map<Upgrade, int> tiers) =>
    (tiers[Upgrade.biggerColony] ?? 0).clamp(0, Upgrade.maxTier);
