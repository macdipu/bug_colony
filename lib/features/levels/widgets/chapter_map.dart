import 'package:bug_colony/features/levels/widgets/chapter_map_painter.dart';
import 'package:bug_colony/features/levels/widgets/map_terrain.dart';
import 'package:material_ui/material_ui.dart';

/// Painted map art behind one chapter's level path (M5.3): the chapter's
/// ground, props and tunnel, faded to grey while the chapter is [locked].
class ChapterMap extends StatelessWidget {
  const ChapterMap({
    required this.chapter,
    required this.points,
    this.keepOut = const [],
    this.locked = false,
    super.key,
  });

  final int chapter;

  /// Level chamber centres along the tunnel.
  final List<Offset> points;

  /// Areas kept free of props (chambers, stars, names).
  final List<Rect> keepOut;
  final bool locked;

  MapTerrain get terrain => MapTerrain.forChapter(chapter);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CustomPaint(
        painter: ChapterMapPainter(
          terrain: terrain,
          points: points,
          keepOut: keepOut,
          seed: 1000 + chapter * 17,
          locked: locked,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
