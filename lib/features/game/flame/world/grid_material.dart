/// Material slots for the code-built grid mesh. Alternating variants give a
/// checkerboard so single cells stay readable.
enum GridMaterial {
  grass,
  grassAlt,
  soilTop,
  soilTopAlt,
  soilSide,
  rockTop,
  rockSide,
  tunnel,
  tunnelAlt,
  room,
  roomAlt,

  /// Soil tops in the middle and bottom thirds of the map (A2.1): earth
  /// darkens with depth so the player reads how far down a tunnel runs.
  soilTopMid,
  soilTopMidAlt,
  soilTopDeep,
  soilTopDeepAlt,

  /// Worn path on tunnel floors, shaped by the auto-tiled kit piece (A2.2).
  tunnelTrail,

  /// Cliff skirt round the map rim (A2.1): upper and lower strata.
  cliffUpper,
  cliffLower,
}
