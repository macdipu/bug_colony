import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('PathFinder', () {
    test('finds the shortest route around walls', () {
      final grid = ColonyGrid.fromRows(['ttttt', 't###t', 't#tt.', 'tttR#']);
      final path = PathFinder(
        grid,
      ).find(const GridPos(0, 0), const GridPos(2, 2));
      expect(path, isNotNull);
      expect(path!.first, const GridPos(0, 0));
      expect(path.last, const GridPos(2, 2));
      // Left side: down 3, right 2, up 1 = 6 moves, 7 cells.
      expect(path.length, 7);
      for (var i = 1; i < path.length; i++) {
        expect(path[i].manhattan(path[i - 1]), 1);
        expect(grid.isWalkable(path[i]), isTrue);
      }
    });

    test('returns null when blocked or endpoints are solid', () {
      final grid = ColonyGrid.fromRows(['t#t']);
      final finder = PathFinder(grid);
      expect(finder.find(const GridPos(0, 0), const GridPos(2, 0)), isNull);
      expect(finder.find(const GridPos(1, 0), const GridPos(2, 0)), isNull);
      expect(finder.find(const GridPos(0, 0), const GridPos(9, 9)), isNull);
    });

    test('path to self is one cell', () {
      final grid = ColonyGrid.fromRows(['t']);
      expect(PathFinder(grid).find(const GridPos(0, 0), const GridPos(0, 0)), [
        const GridPos(0, 0),
      ]);
    });

    test('is deterministic and sees grid changes', () {
      final grid = ColonyGrid(8, 8, fill: CellType.tunnel);
      final finder = PathFinder(grid);
      final a = finder.find(const GridPos(0, 0), const GridPos(7, 7));
      final b = finder.find(const GridPos(0, 0), const GridPos(7, 7));
      expect(a, b);
      expect(a!.length, 15);

      for (var y = 0; y < 7; y++) {
        grid[GridPos(4, y)] = CellType.soil;
      }
      final c = finder.find(const GridPos(0, 0), const GridPos(7, 0))!;
      expect(c, contains(const GridPos(4, 7)));
    });

    test('64x48 open grid: 50 queries stay fast', () {
      final grid = ColonyGrid(64, 48, fill: CellType.tunnel);
      for (var y = 0; y < 44; y += 4) {
        for (var x = (y ~/ 4).isEven ? 0 : 4; x < 60; x++) {
          grid[GridPos(x, y + 2)] = CellType.soil;
        }
      }
      final finder = PathFinder(grid);
      final watch = Stopwatch()..start();
      for (var i = 0; i < 50; i++) {
        expect(
          finder.find(const GridPos(0, 0), const GridPos(63, 47)),
          isNotNull,
        );
      }
      watch.stop();
      // Loose bound for slow CI; real target is ~5 ms on device.
      expect(watch.elapsedMilliseconds, lessThan(1500));
    });

    test('findNearest picks the closest goal', () {
      final grid = ColonyGrid.fromRows(['ttttttt']);
      final finder = PathFinder(grid);
      final path = finder.findNearest(const GridPos(2, 0), {
        const GridPos(0, 0),
        const GridPos(6, 0),
      })!;
      expect(path.last, const GridPos(0, 0));
      expect(path.length, 3);
      expect(finder.findNearest(const GridPos(2, 0), {const GridPos(2, 0)}), [
        const GridPos(2, 0),
      ]);
      expect(finder.findNearest(const GridPos(2, 0), {}), isNull);
      final walled = PathFinder(ColonyGrid.fromRows(['t#t']));
      expect(
        walled.findNearest(const GridPos(0, 0), {const GridPos(2, 0)}),
        isNull,
      );
    });
  });
}
