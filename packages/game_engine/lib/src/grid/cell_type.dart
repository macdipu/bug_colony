/// What occupies one grid cell.
enum CellType {
  /// Open ground above the colony; walkable, holds resources.
  surface('.', walkable: true),

  /// Diggable earth; solid until dug into a tunnel.
  soil('#', walkable: false),

  /// Undiggable stone.
  rock('R', walkable: false),

  /// Dug passage.
  tunnel('t', walkable: true),

  /// Floor of a built room.
  room('o', walkable: true);

  const CellType(this.symbol, {required this.walkable});

  /// One-character code used by text maps in tests and level files.
  final String symbol;

  final bool walkable;

  bool get solid => !walkable;

  static CellType fromSymbol(String symbol) {
    for (final type in values) {
      if (type.symbol == symbol) return type;
    }
    throw FormatException('unknown cell symbol', symbol);
  }
}
