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
    this.larvaTicks = 150,
    this.feedsPerLarva = 2,
    this.feedTicks = 15,
    this.maxPopulation = 80,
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

  /// Minimum ticks as a larva before hatching (also needs feeding).
  final int larvaTicks;

  /// Feeding visits a larva needs before it can hatch.
  final int feedsPerLarva;

  /// Ticks one feeding visit takes.
  final int feedTicks;

  /// Worker cap; keeps frame time bounded on low-end phones (NFR).
  final int maxPopulation;

  double get secondsPerTick => 1 / ticksPerSecond;
}
