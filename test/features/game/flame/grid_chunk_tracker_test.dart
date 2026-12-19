import 'package:bug_colony/features/game/flame/world/grid_chunk_tracker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  test('splits the map into chunks with clamped bounds', () {
    final t = GridChunkTracker(ColonyGrid(10, 5), chunkSize: 4);
    expect((t.columns, t.rows, t.chunkCount), (3, 2, 6));
    expect(t.bounds(0), (0, 0, 4, 4));
    expect(t.bounds(2), (8, 0, 10, 4));
    expect(t.bounds(5), (8, 4, 10, 5));
    expect(t.chunkAt(9, 4), 5);
  });

  test('first call dirties every chunk, then nothing until a change', () {
    final grid = ColonyGrid(8, 8);
    final t = GridChunkTracker(grid, chunkSize: 4);
    expect(t.stale, isTrue);
    expect(t.takeDirty(), [0, 1, 2, 3]);
    expect(t.stale, isFalse);
    expect(t.takeDirty(), isEmpty);
  });

  test('a dig dirties its chunk only when away from chunk borders', () {
    final grid = ColonyGrid(8, 8);
    final t = GridChunkTracker(grid, chunkSize: 4)..takeDirty();
    grid[const GridPos(1, 1)] = CellType.tunnel;
    expect(t.stale, isTrue);
    expect(t.takeDirty(), [0]);
  });

  test('a dig on a chunk border also dirties the neighbour chunk', () {
    final grid = ColonyGrid(8, 8);
    final t = GridChunkTracker(grid, chunkSize: 4)..takeDirty();
    grid[const GridPos(3, 3)] = CellType.tunnel;
    expect(t.takeDirty(), [0, 1, 2]);
  });

  test('a change and its undo between checks rebuild nothing', () {
    final grid = ColonyGrid(8, 8);
    final t = GridChunkTracker(grid, chunkSize: 4)..takeDirty();
    grid[const GridPos(1, 1)] = CellType.tunnel;
    grid[const GridPos(1, 1)] = CellType.soil;
    expect(t.stale, isTrue);
    expect(t.takeDirty(), isEmpty);
  });
}
