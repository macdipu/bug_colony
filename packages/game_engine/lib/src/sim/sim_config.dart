/// Balancing numbers for the simulation. Data, not code: levels may
/// override them later.
class SimConfig {
  const SimConfig({
    this.ticksPerSecond = 10,
    this.ticksPerCell = 4,
    this.gatherTicks = 15,
    this.carryCapacity = 2,
    this.digTicks = 20,
    this.buildTicksPerVisit = 20,
    this.maxBuilders = 3,
    this.layTicks = 250,
    this.eggFood = 3,
    this.eggTicks = 100,
    this.larvaTicks = 90,
    this.pupaTicks = 60,
    this.feedsPerLarva = 2,
    this.feedTicks = 15,
    this.maxPopulation = 80,
    this.chamberLayPercent = 60,
    this.predatorTicksPerCell = 6,
    this.biteTicks = 25,
    this.fightTicks = 5,
    this.guardLeadTicks = 300,
    this.tunnelCapacity = 3,
    this.defenderDamage = 1,
    this.barracksDamage = 1,
    this.retreatHealthPercent = 30,
    this.stealFood = 10,
    this.pulseFoodCost = 3,
    this.pulseCooldownTicks = 600,
    this.pulseBoostTicks = 150,
    this.pulseBoostPercent = 50,
    this.supplyFood = 15,
  });

  final int ticksPerSecond;

  /// Movement speed: ticks to cross one cell (4 at 10 Hz = 2.5 cells/s).
  final int ticksPerCell;

  /// Ticks spent picking up resources at a node.
  final int gatherTicks;

  /// Units one worker carries per trip.
  final int carryCapacity;

  /// Ticks one worker needs to dig out a soil cell.
  final int digTicks;

  /// Build work one worker adds per visit before re-planning.
  final int buildTicksPerVisit;

  /// Workers allowed on one structure at once.
  final int maxBuilders;

  /// Ticks between the queen's attempts to lay an egg.
  final int layTicks;

  /// Food spent from storage per egg.
  final int eggFood;

  /// Ticks an egg needs to become a larva.
  final int eggTicks;

  /// Minimum ticks as a larva before pupating (also needs feeding).
  /// Larva plus pupa time is the old 150-tick larva time split in two.
  /// Both stages count on one clock, so a larva fed late gets a shorter
  /// pupa stage instead of a later hatch.
  final int larvaTicks;

  /// Ticks a pupa spends in its cocoon before it hatches as a worker, when
  /// it was fed on time; shorter when feeding finished late.
  final int pupaTicks;

  /// Feeding visits a larva needs before it can pupate.
  final int feedsPerLarva;

  /// Ticks one feeding visit takes.
  final int feedTicks;

  /// Worker cap; keeps frame time bounded on low-end phones (NFR).
  final int maxPopulation;

  /// Laying interval with a finished queen chamber, as a share of
  /// [layTicks].
  final int chamberLayPercent;

  /// Predator speed: ticks to cross one cell (slower than ants).
  final int predatorTicksPerCell;

  /// Ticks between predator bites; each bite kills one ant on its cell.
  final int biteTicks;

  /// Ticks between a defender's hits.
  final int fightTicks;

  /// Defenders go to wait at the entrance a predator will use this many
  /// ticks before it appears (M9.4).
  final int guardLeadTicks;

  /// Ants a one-wide tunnel cell takes at full speed; a cell holding this
  /// many already makes the next ant crawl at half speed (M9.5). Rooms are
  /// wide and never slow anyone.
  final int tunnelCapacity;

  /// Damage per defender hit, plus [barracksDamage] per finished barracks.
  final int defenderDamage;
  final int barracksDamage;

  /// A predator at or below this share of its health runs away.
  final int retreatHealthPercent;

  /// Food a predator takes from storage before leaving.
  final int stealFood;

  /// Colony Pulse (M4.8): food per use, ticks before it can fire again,
  /// and a worker speed-up of [pulseBoostPercent] for [pulseBoostTicks].
  final int pulseFoodCost;
  final int pulseCooldownTicks;
  final int pulseBoostTicks;
  final int pulseBoostPercent;

  /// Food from the once-per-level supply drop (optional rewarded ad, M8.1).
  final int supplyFood;

  SimConfig copyWith({
    int? ticksPerSecond,
    int? ticksPerCell,
    int? gatherTicks,
    int? carryCapacity,
    int? digTicks,
    int? buildTicksPerVisit,
    int? maxBuilders,
    int? layTicks,
    int? eggFood,
    int? eggTicks,
    int? larvaTicks,
    int? pupaTicks,
    int? feedsPerLarva,
    int? feedTicks,
    int? maxPopulation,
    int? chamberLayPercent,
    int? predatorTicksPerCell,
    int? biteTicks,
    int? fightTicks,
    int? guardLeadTicks,
    int? tunnelCapacity,
    int? defenderDamage,
    int? barracksDamage,
    int? retreatHealthPercent,
    int? stealFood,
    int? pulseFoodCost,
    int? pulseCooldownTicks,
    int? pulseBoostTicks,
    int? pulseBoostPercent,
    int? supplyFood,
  }) => SimConfig(
    ticksPerSecond: ticksPerSecond ?? this.ticksPerSecond,
    ticksPerCell: ticksPerCell ?? this.ticksPerCell,
    gatherTicks: gatherTicks ?? this.gatherTicks,
    carryCapacity: carryCapacity ?? this.carryCapacity,
    digTicks: digTicks ?? this.digTicks,
    buildTicksPerVisit: buildTicksPerVisit ?? this.buildTicksPerVisit,
    maxBuilders: maxBuilders ?? this.maxBuilders,
    layTicks: layTicks ?? this.layTicks,
    eggFood: eggFood ?? this.eggFood,
    eggTicks: eggTicks ?? this.eggTicks,
    larvaTicks: larvaTicks ?? this.larvaTicks,
    pupaTicks: pupaTicks ?? this.pupaTicks,
    feedsPerLarva: feedsPerLarva ?? this.feedsPerLarva,
    feedTicks: feedTicks ?? this.feedTicks,
    maxPopulation: maxPopulation ?? this.maxPopulation,
    chamberLayPercent: chamberLayPercent ?? this.chamberLayPercent,
    predatorTicksPerCell: predatorTicksPerCell ?? this.predatorTicksPerCell,
    biteTicks: biteTicks ?? this.biteTicks,
    fightTicks: fightTicks ?? this.fightTicks,
    guardLeadTicks: guardLeadTicks ?? this.guardLeadTicks,
    tunnelCapacity: tunnelCapacity ?? this.tunnelCapacity,
    defenderDamage: defenderDamage ?? this.defenderDamage,
    barracksDamage: barracksDamage ?? this.barracksDamage,
    retreatHealthPercent: retreatHealthPercent ?? this.retreatHealthPercent,
    stealFood: stealFood ?? this.stealFood,
    pulseFoodCost: pulseFoodCost ?? this.pulseFoodCost,
    pulseCooldownTicks: pulseCooldownTicks ?? this.pulseCooldownTicks,
    pulseBoostTicks: pulseBoostTicks ?? this.pulseBoostTicks,
    pulseBoostPercent: pulseBoostPercent ?? this.pulseBoostPercent,
    supplyFood: supplyFood ?? this.supplyFood,
  );

  double get secondsPerTick => 1 / ticksPerSecond;
}
