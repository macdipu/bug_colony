import 'package:bug_colony/features/levels/widgets/chapter_map.dart';
import 'package:bug_colony/features/levels/widgets/chapter_map_painter.dart';
import 'package:bug_colony/features/levels/widgets/map_layout.dart';
import 'package:bug_colony/features/levels/widgets/map_terrain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const size = Size(360, 190);
  const points = [
    Offset(36, 41),
    Offset(108, 95),
    Offset(180, 41),
    Offset(252, 95),
    Offset(324, 41),
  ];

  group('MapTerrain', () {
    test('one look per chapter, later chapters reuse the rock', () {
      expect(MapTerrain.forChapter(1), MapTerrain.garden);
      expect(MapTerrain.forChapter(2), MapTerrain.mushroomForest);
      expect(MapTerrain.forChapter(3), MapTerrain.rockyUnderground);
      expect(MapTerrain.forChapter(4), MapTerrain.rockyUnderground);
    });

    test('each chapter has its own props', () {
      expect(MapTerrain.garden.decor, contains(MapDecorKind.daisy));
      expect(MapTerrain.mushroomForest.decor, contains(MapDecorKind.mushroom));
      expect(MapTerrain.rockyUnderground.decor, contains(MapDecorKind.crystal));
      for (final t in MapTerrain.values) {
        expect(t.decor, isNotEmpty);
      }
    });
  });

  group('tunnelSamples', () {
    test('starts and ends at the chambers and passes through each', () {
      final s = tunnelSamples(points, perSegment: 4);
      expect(s, hasLength(1 + 4 * (points.length - 1)));
      expect(s.first, points.first);
      expect(s.last, points.last);
      expect(s[4], points[1]);
    });

    test('fewer than two chambers: just the chambers', () {
      expect(tunnelSamples(const [Offset(1, 2)]), [const Offset(1, 2)]);
      expect(tunnelSamples(const []), isEmpty);
    });
  });

  group('scatterMapDecor', () {
    List<MapDecor> scatter(MapTerrain t, {List<Rect> keepOut = const []}) =>
        scatterMapDecor(
          terrain: t,
          size: size,
          seed: 7,
          path: tunnelSamples(points),
          keepOut: keepOut,
        );

    test('same seed, same map', () {
      final a = scatter(MapTerrain.garden);
      final b = scatter(MapTerrain.garden);
      expect(a, isNotEmpty);
      expect([for (final d in a) d.position], [for (final d in b) d.position]);
      expect([for (final d in a) d.kind], [for (final d in b) d.kind]);
    });

    test('props stay inside, off the tunnel and out of node areas', () {
      final keepOut = [
        for (final p in points) Rect.fromCircle(center: p, radius: 39),
      ];
      final samples = tunnelSamples(points);
      for (final t in MapTerrain.values) {
        final decor = scatter(t, keepOut: keepOut);
        expect(decor, isNotEmpty, reason: '$t');
        for (final d in decor) {
          expect((Offset.zero & size).contains(d.position), isTrue);
          expect(t.decor, contains(d.kind));
          for (final r in keepOut) {
            expect(r.contains(d.position), isFalse);
          }
          for (final s in samples) {
            expect((s - d.position).distance, greaterThanOrEqualTo(26));
          }
        }
      }
    });

    test('sorted back to front', () {
      final decor = scatter(MapTerrain.rockyUnderground);
      for (var i = 1; i < decor.length; i++) {
        expect(
          decor[i].position.dy,
          greaterThanOrEqualTo(decor[i - 1].position.dy),
        );
      }
    });

    test('empty map: no props', () {
      expect(
        scatterMapDecor(terrain: MapTerrain.garden, size: Size.zero, seed: 1),
        isEmpty,
      );
    });
  });

  group('ChapterMap', () {
    Future<void> pump(WidgetTester t, Widget map) => t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(width: size.width, height: size.height, child: map),
        ),
      ),
    );

    for (final chapter in [1, 2, 3]) {
      testWidgets('chapter $chapter paints its terrain', (t) async {
        await pump(t, ChapterMap(chapter: chapter, points: points));
        final paint = t.widget<CustomPaint>(
          find.descendant(
            of: find.byType(ChapterMap),
            matching: find.byType(CustomPaint),
          ),
        );
        final painter = paint.painter! as ChapterMapPainter;
        expect(painter.terrain, MapTerrain.forChapter(chapter));
        expect(painter.locked, isFalse);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('locked chapter paints faded without errors', (t) async {
      await pump(t, const ChapterMap(chapter: 2, points: points, locked: true));
      final painter =
          t
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(ChapterMap),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as ChapterMapPainter;
      expect(painter.locked, isTrue);
      expect(t.takeException(), isNull);
    });

    test('repaints only when something visible changes', () {
      ChapterMapPainter p({bool locked = false, List<Offset> pts = points}) =>
          ChapterMapPainter(
            terrain: MapTerrain.garden,
            points: pts,
            keepOut: const [],
            seed: 1,
            locked: locked,
          );
      expect(p().shouldRepaint(p()), isFalse);
      expect(p().shouldRepaint(p(locked: true)), isTrue);
      expect(p().shouldRepaint(p(pts: points.sublist(1))), isTrue);
    });
  });
}
