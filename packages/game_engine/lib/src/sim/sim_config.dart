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

  double get secondsPerTick => 1 / ticksPerSecond;
}
