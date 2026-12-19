import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('TunnelTile', () {
    TunnelTile tileAt(List<String> rows, int x, int y) =>
        TunnelTile.of(ColonyGrid.fromRows(rows), x, y)!;

    test('non-tunnel cells have no tile', () {
      final grid = ColonyGrid.fromRows(['.o#R']);
      for (var x = 0; x < 4; x++) {
        expect(TunnelTile.of(grid, x, 0), isNull);
      }
      expect(TunnelTile.of(grid, 9, 9), isNull);
    });

    test('every mask maps to one shape and turns back to itself', () {
      final counts = <TunnelShape, int>{};
      for (var mask = 0; mask < 16; mask++) {
        final t = TunnelTile.fromMask(mask);
        counts[t.shape] = (counts[t.shape] ?? 0) + 1;
        expect(t.rotation, inInclusiveRange(0, 3));
      }
      expect(counts, {
        TunnelShape.isolated: 1,
        TunnelShape.deadEnd: 4,
        TunnelShape.straight: 2,
        TunnelShape.corner: 4,
        TunnelShape.tee: 4,
        TunnelShape.cross: 1,
      });
    });

    test('rotate turns east to south and wraps north to east', () {
      expect(TunnelTile.rotate(TunnelTile.east, 1), TunnelTile.south);
      expect(TunnelTile.rotate(TunnelTile.north, 1), TunnelTile.east);
      expect(TunnelTile.rotate(TunnelTile.east | TunnelTile.south, 3), 9);
      expect(TunnelTile.rotate(5, 4), 5);
    });

    test('isolated pit, dead ends and straights', () {
      expect(tileAt(['###', '#t#', '###'], 1, 1).shape, TunnelShape.isolated);

      final east = tileAt(['###', '#tt', '###'], 1, 1);
      expect(east.shape, TunnelShape.deadEnd);
      expect(east.rotation, 0);
      final north = tileAt(['#t#', '#t#', '###'], 1, 1);
      expect(north.shape, TunnelShape.deadEnd);
      expect(north.rotation, 3);

      final horizontal = tileAt(['###', 'ttt', '###'], 1, 1);
      expect(horizontal.shape, TunnelShape.straight);
      expect(horizontal.rotation, 0);
      final vertical = tileAt(['#t#', '#t#', '#t#'], 1, 1);
      expect(vertical.shape, TunnelShape.straight);
      expect(vertical.rotation, 1);
    });

    test('corners, tees and crosses', () {
      final es = tileAt(['###', '#tt', '#t#'], 1, 1);
      expect(es.shape, TunnelShape.corner);
      expect(es.rotation, 0);
      final wn = tileAt(['#t#', 'tt#', '###'], 1, 1);
      expect(wn.shape, TunnelShape.corner);
      expect(wn.rotation, 2);
      expect(wn.isOpen(TunnelTile.west), isTrue);
      expect(wn.isOpen(TunnelTile.east), isFalse);
      expect(wn.isOpen(TunnelTile.north), isTrue);

      final tee = tileAt(['#t#', 'ttt', '###'], 1, 1);
      expect(tee.shape, TunnelShape.tee);
      expect(tee.rotation, 2);

      final cross = tileAt(['#t#', 'ttt', '#t#'], 1, 1);
      expect(cross.shape, TunnelShape.cross);
      expect(cross.rotation, 0);
    });

    test('rooms connect, rock and the map edge do not', () {
      final t = tileAt(['tRo'], 0, 0);
      expect(t.shape, TunnelShape.isolated);
      final r = tileAt(['to'], 0, 0);
      expect(r.mask, TunnelTile.east);
      expect(r.isRamp, isFalse);
    });

    test('a surface neighbour makes a ramp on that side', () {
      final t = tileAt(['#.#', '#t#', '#t#'], 1, 1);
      expect(t.shape, TunnelShape.straight);
      expect(t.isRamp, isTrue);
      expect(t.rampMask, TunnelTile.north);
      expect(tileAt(['#.#', '#t#', '#t#'], 1, 2).isRamp, isFalse);
    });

    test('value equality', () {
      expect(TunnelTile.fromMask(3), TunnelTile.fromMask(3));
      expect(TunnelTile.fromMask(3).hashCode, TunnelTile.fromMask(3).hashCode);
      expect(
        TunnelTile.fromMask(3),
        isNot(TunnelTile.fromMask(3, rampMask: 1)),
      );
      expect(TunnelTile.fromMask(5).toString(), contains('straight'));
    });
  });
}
