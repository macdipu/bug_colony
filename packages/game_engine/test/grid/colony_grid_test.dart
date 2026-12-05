import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('ColonyGrid', () {
    test('parses rows and round-trips', () {
      final rows = ['..##', 'ttoR'];
      final grid = ColonyGrid.fromRows(rows);
      expect(grid.width, 4);
      expect(grid.height, 2);
      expect(grid[const GridPos(2, 0)], CellType.soil);
      expect(grid[const GridPos(2, 1)], CellType.room);
      expect(grid[const GridPos(3, 1)], CellType.rock);
      expect(grid.toRows(), rows);
    });

    test('rejects ragged rows, empty input and unknown symbols', () {
      expect(() => ColonyGrid.fromRows(['..', '...']), throwsFormatException);
      expect(() => ColonyGrid.fromRows([]), throwsFormatException);
      expect(() => ColonyGrid.fromRows(['x']), throwsFormatException);
    });

    test('revision bumps only on real changes', () {
      final grid = ColonyGrid(3, 3);
      const p = GridPos(1, 1);
      grid[p] = CellType.soil;
      expect(grid.revision, 0);
      grid[p] = CellType.tunnel;
      expect(grid.revision, 1);
      expect(grid[p], CellType.tunnel);
    });

    test('bounds: contains, at and range errors', () {
      final grid = ColonyGrid(2, 2, fill: CellType.surface);
      expect(grid.contains(const GridPos(1, 1)), isTrue);
      expect(grid.contains(const GridPos(2, 0)), isFalse);
      expect(grid.contains(const GridPos(0, -1)), isFalse);
      expect(grid.at(-1, 0), isNull);
      expect(grid.at(0, 2), isNull);
      expect(grid.at(1, 1), CellType.surface);
      expect(() => grid[const GridPos(5, 5)], throwsRangeError);
      expect(
        () => grid[const GridPos(-1, 0)] = CellType.room,
        throwsRangeError,
      );
    });

    test('walkable neighbours skip solid and outside cells', () {
      final grid = ColonyGrid.fromRows(['#t#', 'ttR', '#.#']);
      expect(grid.walkableNeighbours(const GridPos(1, 1)).toList(), const [
        GridPos(1, 2),
        GridPos(0, 1),
        GridPos(1, 0),
      ]);
      expect(grid.walkableNeighbours(const GridPos(0, 1)).toList(), const [
        GridPos(1, 1),
      ]);
    });
  });

  group('GridPos', () {
    test('adds and measures', () {
      expect(const GridPos(1, 2) + const GridPos(3, -1), const GridPos(4, 1));
      expect(const GridPos(0, 0).manhattan(const GridPos(-2, 3)), 5);
      expect(const GridPos(1, 2).toString(), '(1, 2)');
    });
  });

  group('CellType', () {
    test('solid is the opposite of walkable', () {
      for (final t in CellType.values) {
        expect(t.solid, !t.walkable);
      }
      expect(CellType.fromSymbol('t'), CellType.tunnel);
    });
  });
}
