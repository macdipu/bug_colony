import 'package:bug_colony/features/game/flame/world/decor_scatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  final grid = ColonyGrid.fromRows(['..........', '..........', '####tt####']);

  test('decor sits only on open surface, off occupied cells', () {
    const node = GridPos(3, 0);
    final spots = scatterDecor(grid, [node]);
    expect(spots, isNotEmpty);
    for (final s in spots) {
      final cell = GridPos(s.x.floor(), s.z.floor());
      expect(grid.at(cell.x, cell.y), CellType.surface);
      expect(cell, isNot(node));
      // Kept off the cell centre where ants walk.
      expect((s.x - cell.x - 0.5).abs(), greaterThan(0.2));
      expect((s.z - cell.y - 0.5).abs(), greaterThan(0.2));
    }
  });

  test('same grid, same meadow', () {
    List<(DecorKind, double, double)> key(List<DecorSpot> s) => [
      for (final d in s) (d.kind, d.x, d.z),
    ];
    expect(key(scatterDecor(grid, [])), key(scatterDecor(grid, [])));
  });

  test('each chapter uses exactly its own mix', () {
    final big = ColonyGrid.fromRows(List.filled(12, '.' * 20));
    for (final MapEntry(key: chapter, value: mix) in chapterDecor.entries) {
      final kinds = scatterDecor(
        big,
        [],
        chapter: chapter,
      ).map((s) => s.kind).toSet();
      expect(kinds, mix.toSet(), reason: 'chapter $chapter');
    }
    expect(
      scatterDecor(big, [], chapter: 9).map((s) => s.kind).toSet(),
      chapterDecor[1]!.toSet(),
      reason: 'unknown chapter falls back to the backyard',
    );
  });
}
