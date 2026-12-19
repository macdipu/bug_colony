import 'dart:math' as math;

import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Icons drawn in code for the game HUD (A5.2), in the garden style of
/// ADR-0004: a bright fill with a dark outline so each reads on the dark
/// wooden panels. They replace Material icons that looked like a generic app.
enum HudGlyph {
  look,
  dig,
  seal,
  build,
  defend,
  explore,
  pulse,
  boost,
  pause,
  amber,
  pupa,

  /// Earned star (level select, result). Pair with [starEmpty].
  star,

  /// Star not yet earned: a hollow dark star, so it reads without colour.
  starEmpty,

  /// Objective done: a disc with a tick.
  check,

  /// Objective still open: an empty ring.
  todo,
  bulb,
  close,
  lock,

  /// Shop upgrades (M5.4): Strong Jaws, Busy Hands, Bigger Colony and
  /// Sharp Mandibles. Mandibles are red pincers so they do not repeat the
  /// defend shield.
  jaws,
  hurry,
  colony,
  mandibles,

  /// App-bar back arrow (GameBackButton).
  back,

  /// Play and Start buttons.
  play,

  /// How to play.
  help,

  /// Upgrades (shop) button.
  upgrade,

  /// Colony Collection button.
  book,

  /// Settings button.
  gear,

  /// Advice banners: danger, a threat coming soon, the next goal.
  warning,
  clock,
  flag,

  /// Build refused (a built room shows [check]).
  blocked,

  /// Opt-in rewarded ad (supply drop).
  video,

  /// Fallbacks for missing portraits and briefing rows.
  ant,
  crown,
  spider,
  crate,
  egg,
  chamber,
  food,
  wood,
  leaf,
  rock,
}

/// One [HudGlyph] at [size] logical pixels.
class HudIcon extends StatelessWidget {
  const HudIcon(this.glyph, {this.size = 20, this.color, super.key});

  final HudGlyph glyph;
  final double size;

  /// Fill colour; defaults to the HUD amber.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: HudIconPainter(glyph, color ?? GameColors.amber),
    );
  }
}

/// Paints a glyph on a 24 x 24 grid scaled to the canvas.
class HudIconPainter extends CustomPainter {
  HudIconPainter(this.glyph, this.fill);

  final HudGlyph glyph;
  final Color fill;

  static const Color _ink = Color(0xFF2A1A0E);
  static const Color _wood = Color(0xFFC08A52);
  static const Color _steel = Color(0xFFDCE3EA);
  static const Color _cream = Color(0xFFFFF4DC);
  static const Color _amberFace = Color(0xFFF4A72A);
  static const Color _amberDeep = Color(0xFFB8650C);

  static final Paint _fillPaint = Paint()..style = PaintingStyle.fill;
  static final Paint _linePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  void _shape(Canvas c, Path p, Color color) {
    c
      ..drawPath(
        p,
        _linePaint
          ..color = _ink
          ..strokeWidth = 2.6,
      )
      ..drawPath(p, _fillPaint..color = color);
  }

  void _stroke(Canvas c, Path p, Color color, double width) {
    c
      ..drawPath(
        p,
        _linePaint
          ..color = _ink
          ..strokeWidth = width + 2.2,
      )
      ..drawPath(
        p,
        _linePaint
          ..color = color
          ..strokeWidth = width,
      );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24);
    switch (glyph) {
      case HudGlyph.look:
        _look(canvas);
      case HudGlyph.dig:
        _dig(canvas);
      case HudGlyph.seal:
        _seal(canvas);
      case HudGlyph.build:
        _build(canvas);
      case HudGlyph.defend:
        _defend(canvas);
      case HudGlyph.explore:
        _explore(canvas);
      case HudGlyph.pulse:
        _pulse(canvas);
      case HudGlyph.boost:
        _boost(canvas);
      case HudGlyph.pause:
        _pause(canvas);
      case HudGlyph.amber:
        _amber(canvas);
      case HudGlyph.pupa:
        _pupa(canvas);
      case HudGlyph.star:
        _star(canvas, filled: true);
      case HudGlyph.starEmpty:
        _star(canvas, filled: false);
      case HudGlyph.check:
        _check(canvas);
      case HudGlyph.todo:
        _todo(canvas);
      case HudGlyph.bulb:
        _bulb(canvas);
      case HudGlyph.close:
        _close(canvas);
      case HudGlyph.lock:
        _lock(canvas);
      case HudGlyph.jaws:
        _jaws(canvas);
      case HudGlyph.hurry:
        _hurry(canvas);
      case HudGlyph.colony:
        _colony(canvas);
      case HudGlyph.mandibles:
        _mandibles(canvas);
      case HudGlyph.back:
        _back(canvas);
      case HudGlyph.play:
        _play(canvas);
      case HudGlyph.help:
        _help(canvas);
      case HudGlyph.upgrade:
        _upgrade(canvas);
      case HudGlyph.book:
        _book(canvas);
      case HudGlyph.gear:
        _gear(canvas);
      case HudGlyph.warning:
        _warning(canvas);
      case HudGlyph.clock:
        _clock(canvas);
      case HudGlyph.flag:
        _flag(canvas);
      case HudGlyph.blocked:
        _blocked(canvas);
      case HudGlyph.video:
        _video(canvas);
      case HudGlyph.ant:
        _ant(canvas);
      case HudGlyph.crown:
        _crown(canvas);
      case HudGlyph.spider:
        _spider(canvas);
      case HudGlyph.crate:
        _crate(canvas);
      case HudGlyph.egg:
        _egg(canvas);
      case HudGlyph.chamber:
        _chamber(canvas);
      case HudGlyph.food:
        _food(canvas);
      case HudGlyph.wood:
        _log(canvas);
      case HudGlyph.leaf:
        _leaf(canvas);
      case HudGlyph.rock:
        _rock(canvas);
    }
    canvas.restore();
  }

  void _look(Canvas c) {
    _stroke(
      c,
      Path()
        ..moveTo(15.5, 15.5)
        ..lineTo(21, 21),
      _wood,
      3,
    );
    final lens = Path()
      ..addOval(Rect.fromCircle(center: const Offset(10, 10), radius: 6.5));
    _shape(c, lens, const Color(0xFFBFE6F5));
    c.drawCircle(
      const Offset(8, 8),
      1.6,
      _fillPaint..color = const Color(0xFFFFFFFF),
    );
  }

  void _dig(Canvas c) {
    _stroke(
      c,
      Path()
        ..moveTo(15, 9)
        ..lineTo(20.5, 3.5),
      _wood,
      2.6,
    );
    final blade = Path()
      ..moveTo(4, 20)
      ..lineTo(3.5, 14.5)
      ..quadraticBezierTo(8, 8, 15, 9)
      ..quadraticBezierTo(16, 16, 10, 20.5)
      ..close();
    _shape(c, blade, _steel);
    c.drawLine(
      const Offset(6, 17),
      const Offset(12, 12),
      _linePaint
        ..color = fill
        ..strokeWidth = 1.6,
    );
  }

  void _seal(Canvas c) {
    final drop = Path()
      ..moveTo(12, 2.5)
      ..cubicTo(12, 2.5, 19, 10, 19, 15)
      ..arcToPoint(const Offset(5, 15), radius: const Radius.circular(7))
      ..cubicTo(5, 10, 12, 2.5, 12, 2.5)
      ..close();
    _shape(c, drop, const Color(0xFF5DA9E9));
    final plug = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 13, 8, 5),
          const Radius.circular(1.5),
        ),
      );
    _shape(c, plug, fill);
  }

  void _build(Canvas c) {
    _stroke(
      c,
      Path()
        ..moveTo(7, 20)
        ..lineTo(15, 9.5),
      _wood,
      3,
    );
    final head = Path()
      ..moveTo(10, 4)
      ..lineTo(20, 4)
      ..lineTo(21, 10)
      ..lineTo(13, 10)
      ..close();
    _shape(c, head, _steel);
  }

  void _defend(Canvas c) {
    final shield = Path()
      ..moveTo(12, 2.5)
      ..lineTo(20, 5.5)
      ..lineTo(20, 12)
      ..quadraticBezierTo(20, 18.5, 12, 21.5)
      ..quadraticBezierTo(4, 18.5, 4, 12)
      ..lineTo(4, 5.5)
      ..close();
    _shape(c, shield, const Color(0xFF6FB36B));
    final cross = Path()
      ..moveTo(12, 6.5)
      ..lineTo(12, 17)
      ..moveTo(7.5, 11)
      ..lineTo(16.5, 11);
    _stroke(c, cross, const Color(0xFFFFF6DD), 2);
  }

  void _explore(Canvas c) {
    c
      ..drawCircle(
        const Offset(12, 12),
        9.5,
        _fillPaint..color = const Color(0xFFFFF1CF),
      )
      ..drawCircle(
        const Offset(12, 12),
        9.5,
        _linePaint
          ..color = _ink
          ..strokeWidth = 2.4,
      );
    final north = Path()
      ..moveTo(12, 4.5)
      ..lineTo(15, 12)
      ..lineTo(9, 12)
      ..close();
    final south = Path()
      ..moveTo(12, 19.5)
      ..lineTo(15, 12)
      ..lineTo(9, 12)
      ..close();
    _shape(c, north, const Color(0xFFE2563B));
    _shape(c, south, _steel);
  }

  void _pulse(Canvas c) {
    for (final (r, a) in [(9.5, 0.55), (6.0, 0.8)]) {
      c.drawCircle(
        const Offset(12, 12),
        r,
        _linePaint
          ..color = fill.withValues(alpha: a)
          ..strokeWidth = 2,
      );
    }
    c
      ..drawCircle(
        const Offset(12, 12),
        3.2,
        _linePaint
          ..color = _ink
          ..strokeWidth = 2.4,
      )
      ..drawCircle(const Offset(12, 12), 3.2, _fillPaint..color = fill)
      ..drawLine(
        const Offset(12, 12),
        Offset(12 + 9.5 * math.cos(-0.8), 12 + 9.5 * math.sin(-0.8)),
        _linePaint
          ..color = _ink
          ..strokeWidth = 2.4,
      );
  }

  void _boost(Canvas c) {
    final bolt = Path()
      ..moveTo(13.5, 2)
      ..lineTo(5, 13.5)
      ..lineTo(11, 13.5)
      ..lineTo(9.5, 22)
      ..lineTo(19, 9.5)
      ..lineTo(12.5, 9.5)
      ..close();
    _shape(c, bolt, fill);
  }

  void _pause(Canvas c) {
    for (final x in [5.5, 14.0]) {
      _shape(
        c,
        Path()..addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 4, 4.5, 16),
            const Radius.circular(1.8),
          ),
        ),
        _cream,
      );
    }
  }

  // Angular shards, not a round gem: round amber read like the food pile in
  // greyscale (A6.1).
  void _amber(Canvas c) {
    final small = Path()
      ..moveTo(16.5, 11)
      ..lineTo(21.5, 13.5)
      ..lineTo(20.5, 21)
      ..lineTo(15, 20.5)
      ..close();
    final big = Path()
      ..moveTo(11, 2.5)
      ..lineTo(17.5, 8)
      ..lineTo(15.5, 19.5)
      ..lineTo(7.5, 21.5)
      ..lineTo(3.5, 10)
      ..close();
    _shape(c, small, _amberDeep);
    _shape(c, big, _amberFace);
    c
      ..drawPath(
        Path()
          ..moveTo(11, 3.5)
          ..lineTo(11, 11.5)
          ..lineTo(4.8, 10)
          ..close(),
        _fillPaint..color = const Color(0xFFFFE08A),
      )
      ..drawLine(
        const Offset(11, 11.5),
        const Offset(15, 19),
        _linePaint
          ..color = _amberDeep
          ..strokeWidth = 1.2,
      );
  }

  void _pupa(Canvas c) {
    final body = Path()
      ..addOval(
        Rect.fromCenter(center: const Offset(12, 12.5), width: 11, height: 19),
      );
    _shape(c, body, const Color(0xFFF1DDB8));
    for (final (y, half) in [
      (8.0, 3.6),
      (11.5, 4.6),
      (15.0, 4.6),
      (18.5, 3.4),
    ]) {
      c.drawLine(
        Offset(12 - half, y),
        Offset(12 + half, y),
        _linePaint
          ..color = const Color(0xFFB48A5A)
          ..strokeWidth = 1.3,
      );
    }
    c.drawCircle(
      const Offset(10, 6.5),
      1.3,
      _fillPaint..color = const Color(0xFFFFFFFF),
    );
  }

  // Built once: stars are drawn on every level node and result screen.
  static final Path _starPath = () {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? 10.5 : 4.6;
      final a = -math.pi / 2 + i * math.pi / 5;
      final x = 12 + r * math.cos(a);
      final y = 12.8 + r * math.sin(a);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    return p..close();
  }();

  static final Path _starShine = Path()
    ..moveTo(12, 5)
    ..lineTo(13.4, 9.6)
    ..lineTo(10.2, 10.6)
    ..close();

  void _star(Canvas c, {required bool filled}) {
    if (filled) {
      _shape(c, _starPath, fill);
      c.drawPath(_starShine, _fillPaint..color = const Color(0xFFFFF0B0));
      return;
    }
    // Hollow: a dark star with a thin rim in [fill] (pass a dim colour).
    _shape(c, _starPath, const Color(0xFF4A3524));
    c.drawPath(
      _starPath,
      _linePaint
        ..color = fill
        ..strokeWidth = 1.1,
    );
  }

  void _check(Canvas c) {
    _shape(
      c,
      Path()..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9)),
      fill,
    );
    _stroke(
      c,
      Path()
        ..moveTo(7.5, 12.5)
        ..lineTo(10.8, 15.8)
        ..lineTo(16.8, 8.6),
      _cream,
      2.2,
    );
  }

  void _todo(Canvas c) {
    final ring = Path()
      ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 8));
    c
      ..drawPath(
        ring,
        _linePaint
          ..color = _ink
          ..strokeWidth = 5,
      )
      ..drawPath(
        ring,
        _linePaint
          ..color = fill
          ..strokeWidth = 2.2,
      );
  }

  void _bulb(Canvas c) {
    final glass = Path()
      ..moveTo(9, 16)
      ..cubicTo(9, 13.5, 5, 12, 5, 8.5)
      ..arcToPoint(const Offset(19, 8.5), radius: const Radius.circular(7))
      ..cubicTo(19, 12, 15, 13.5, 15, 16)
      ..close();
    _shape(c, glass, const Color(0xFFFFE27A));
    final base = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(8.8, 16, 6.4, 5),
          const Radius.circular(1.5),
        ),
      );
    _shape(c, base, const Color(0xFF9AA4AE));
    c
      ..drawLine(
        const Offset(9.4, 18.5),
        const Offset(14.6, 18.5),
        _linePaint
          ..color = _ink
          ..strokeWidth = 1,
      )
      ..drawCircle(
        const Offset(9.5, 7.5),
        1.6,
        _fillPaint..color = const Color(0xFFFFFFFF),
      );
  }

  void _close(Canvas c) {
    _stroke(
      c,
      Path()
        ..moveTo(6.5, 6.5)
        ..lineTo(17.5, 17.5)
        ..moveTo(17.5, 6.5)
        ..lineTo(6.5, 17.5),
      fill,
      2.8,
    );
  }

  void _lock(Canvas c) {
    _stroke(
      c,
      Path()
        ..moveTo(8, 11)
        ..lineTo(8, 8)
        ..arcToPoint(const Offset(16, 8), radius: const Radius.circular(4))
        ..lineTo(16, 11),
      _steel,
      2.2,
    );
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(5, 10.5, 14, 11),
          const Radius.circular(2.5),
        ),
      );
    _shape(c, body, fill);
    c
      ..drawCircle(const Offset(12, 15), 1.7, _fillPaint..color = _ink)
      ..drawLine(
        const Offset(12, 15),
        const Offset(12, 18.5),
        _linePaint
          ..color = _ink
          ..strokeWidth = 1.6,
      );
  }

  // Ant jaws gripping a big crumb: carry more per trip. The small head
  // below keeps the jaws from reading as a horseshoe.
  void _jaws(Canvas c) {
    _shape(
      c,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 9.5), radius: 4.4)),
      const Color(0xFFE7C07A),
    );
    for (final side in [-1.0, 1.0]) {
      final m = Path()
        ..moveTo(12 + side * 3.5, 17)
        ..quadraticBezierTo(12 + side * 11, 10, 12 + side * 2.6, 3.5)
        ..lineTo(12 + side * 4.4, 6.5)
        ..quadraticBezierTo(12 + side * 7, 11, 12 + side * 1.2, 17)
        ..close();
      _shape(c, m, const Color(0xFF8A4B2A));
    }
    _head(c, const Color(0xFFB0683A));
  }

  void _head(Canvas c, Color color) {
    _shape(
      c,
      Path()..addOval(
        Rect.fromCenter(center: const Offset(12, 19.5), width: 12, height: 6.5),
      ),
      color,
    );
    for (final x in [9.4, 14.6]) {
      c.drawCircle(Offset(x, 19), 1.1, _fillPaint..color = _cream);
    }
  }

  // Stopwatch with speed lines: work faster.
  void _hurry(Canvas c) {
    for (final y in [10.0, 14.0, 18.0]) {
      c.drawLine(
        Offset(1.5 + (y - 10) * 0.3, y),
        Offset(5.5, y),
        _linePaint
          ..color = fill
          ..strokeWidth = 1.6,
      );
    }
    _shape(
      c,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(12.2, 1.8, 3.6, 3.4),
          const Radius.circular(1),
        ),
      ),
      _steel,
    );
    _shape(
      c,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(14, 13.5), radius: 8)),
      _cream,
    );
    _stroke(
      c,
      Path()
        ..moveTo(14, 13.5)
        ..lineTo(14, 8.5)
        ..moveTo(14, 13.5)
        ..lineTo(17.5, 15.5),
      const Color(0xFFE2563B),
      1.2,
    );
  }

  // Three ant heads: a bigger starting colony.
  void _colony(Canvas c) {
    for (final (x, y, r) in [
      (6.5, 15.5, 4.2),
      (17.5, 15.5, 4.2),
      (12.0, 11.0, 5.0),
    ]) {
      _stroke(
        c,
        Path()
          ..moveTo(x - r * 0.4, y - r * 0.8)
          ..quadraticBezierTo(
            x - r * 0.7,
            y - r * 1.5,
            x - r * 1.1,
            y - r * 1.6,
          )
          ..moveTo(x + r * 0.4, y - r * 0.8)
          ..quadraticBezierTo(
            x + r * 0.7,
            y - r * 1.5,
            x + r * 1.1,
            y - r * 1.6,
          ),
        const Color(0xFF5A3420),
        0.9,
      );
      _shape(
        c,
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
        const Color(0xFFB0683A),
      );
      c.drawCircle(
        Offset(x - r * 0.35, y - r * 0.3),
        r * 0.22,
        _fillPaint..color = _cream,
      );
    }
  }

  // Long red pincers that cross at the tips, like the soldier's: defenders
  // hit harder.
  void _mandibles(Canvas c) {
    for (final side in [-1.0, 1.0]) {
      final m = Path()
        ..moveTo(12 + side * 4, 17.5)
        ..quadraticBezierTo(12 + side * 12, 8, 12 - side * 3, 2.5)
        ..quadraticBezierTo(12 + side * 6.5, 9, 12 + side * 1.2, 17.5)
        ..close();
      _shape(c, m, const Color(0xFFE2563B));
    }
    c.drawLine(
      const Offset(4.8, 12),
      const Offset(6.2, 8),
      _linePaint
        ..color = const Color(0xFFFFD0C0)
        ..strokeWidth = 1.1,
    );
    _head(c, const Color(0xFF6B3A24));
  }

  static const Color _leafGreen = Color(0xFF6FB36B);
  static const Color _red = Color(0xFFE2563B);
  static const Color _stone = Color(0xFF9AA4AE);

  // A solid arrow, not a thin chevron: it has to read on a small wooden
  // button.
  void _back(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(3, 12)
        ..lineTo(11.5, 3.8)
        ..lineTo(11.5, 8.6)
        ..lineTo(20.5, 8.6)
        ..lineTo(20.5, 15.4)
        ..lineTo(11.5, 15.4)
        ..lineTo(11.5, 20.2)
        ..close(),
      _cream,
    );
  }

  void _play(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(7, 3.5)
        ..lineTo(20.5, 12)
        ..lineTo(7, 20.5)
        ..close(),
      _cream,
    );
  }

  void _help(Canvas c) {
    _shape(
      c,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9.5)),
      _cream,
    );
    c
      ..drawPath(
        Path()
          ..moveTo(8.8, 9.2)
          ..cubicTo(8.8, 5.2, 15.2, 5.2, 15.2, 9.2)
          ..cubicTo(15.2, 11.8, 12, 11.6, 12, 14.4),
        _linePaint
          ..color = _ink
          ..strokeWidth = 2.6,
      )
      ..drawCircle(const Offset(12, 17.8), 1.6, _fillPaint..color = _ink);
  }

  void _upgrade(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(12, 2.5)
        ..lineTo(21, 12)
        ..lineTo(15.5, 12)
        ..lineTo(15.5, 21)
        ..lineTo(8.5, 21)
        ..lineTo(8.5, 12)
        ..lineTo(3, 12)
        ..close(),
      _leafGreen,
    );
  }

  void _book(Canvas c) {
    _shape(
      c,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(4, 3, 15.5, 18),
          const Radius.circular(2),
        ),
      ),
      const Color(0xFFC8553D),
    );
    _shape(
      c,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(6.5, 16.5, 13, 3.5),
          const Radius.circular(1),
        ),
      ),
      _cream,
    );
    c
      ..drawLine(
        const Offset(7.2, 4),
        const Offset(7.2, 16),
        _linePaint
          ..color = _ink
          ..strokeWidth = 1.2,
      )
      ..drawPath(
        Path()
          ..moveTo(13.5, 3.5)
          ..lineTo(17, 3.5)
          ..lineTo(17, 10)
          ..lineTo(15.25, 8.4)
          ..lineTo(13.5, 10)
          ..close(),
        _fillPaint..color = fill,
      );
  }

  // Built once: eight square teeth around a hub.
  static final Path _gearPath = () {
    final p = Path();
    for (var t = 0; t < 8; t++) {
      final a = t * math.pi / 4;
      for (final (r, da) in [
        (7.4, -0.36),
        (10.2, -0.2),
        (10.2, 0.2),
        (7.4, 0.36),
      ]) {
        final x = 12 + r * math.cos(a + da);
        final y = 12 + r * math.sin(a + da);
        if (t == 0 && da < -0.3) {
          p.moveTo(x, y);
        } else {
          p.lineTo(x, y);
        }
      }
    }
    return p..close();
  }();

  void _gear(Canvas c) {
    _shape(c, _gearPath, _steel);
    c
      ..drawCircle(const Offset(12, 12), 3.4, _fillPaint..color = _ink)
      ..drawCircle(const Offset(12, 12), 1.8, _fillPaint..color = fill);
  }

  void _warning(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(12, 2.5)
        ..lineTo(22, 20.5)
        ..lineTo(2, 20.5)
        ..close(),
      const Color(0xFFFFC93C),
    );
    c
      ..drawLine(
        const Offset(12, 8.5),
        const Offset(12, 13.8),
        _linePaint
          ..color = _ink
          ..strokeWidth = 2.6,
      )
      ..drawCircle(const Offset(12, 17.2), 1.5, _fillPaint..color = _ink);
  }

  void _clock(Canvas c) {
    _shape(
      c,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 9.5)),
      _cream,
    );
    c
      ..drawPath(
        Path()
          ..moveTo(12, 6)
          ..lineTo(12, 12)
          ..lineTo(16, 14),
        _linePaint
          ..color = _ink
          ..strokeWidth = 2.2,
      )
      ..drawCircle(const Offset(12, 12), 1.4, _fillPaint..color = _red);
  }

  void _flag(Canvas c) {
    _stroke(
      c,
      Path()
        ..moveTo(6, 21.5)
        ..lineTo(6, 3),
      _wood,
      2,
    );
    _shape(
      c,
      Path()
        ..moveTo(7, 3.5)
        ..quadraticBezierTo(13, 2, 20, 6)
        ..lineTo(20, 6.4)
        ..quadraticBezierTo(14, 10, 7, 12.5)
        ..close(),
      _red,
    );
  }

  // Ring and slash in [fill]: pass a light colour on the red message panel.
  void _blocked(Canvas c) {
    _stroke(
      c,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 8))
        ..moveTo(6.4, 6.4)
        ..lineTo(17.6, 17.6),
      fill,
      2.6,
    );
  }

  void _video(Canvas c) {
    _shape(
      c,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2.5, 4.5, 19, 15),
          const Radius.circular(3),
        ),
      ),
      const Color(0xFF5DA9E9),
    );
    _shape(
      c,
      Path()
        ..moveTo(9.5, 8.5)
        ..lineTo(16, 12)
        ..lineTo(9.5, 15.5)
        ..close(),
      _cream,
    );
  }

  static const Color _antBrown = Color(0xFFB0683A);

  // Side view: three segments and six legs, unlike the round colony heads.
  void _ant(Canvas c) {
    c.drawPath(
      Path()
        ..moveTo(9.5, 13)
        ..lineTo(6.5, 19.5)
        ..moveTo(11, 13.5)
        ..lineTo(11, 20.5)
        ..moveTo(12.5, 13)
        ..lineTo(15.5, 19.5)
        ..moveTo(5, 8)
        ..quadraticBezierTo(4.5, 5, 2.5, 3.5),
      _linePaint
        ..color = _ink
        ..strokeWidth = 1.7,
    );
    _shape(
      c,
      Path()..addOval(
        Rect.fromCenter(
          center: const Offset(17.2, 12.5),
          width: 9,
          height: 7.5,
        ),
      ),
      _antBrown,
    );
    _shape(
      c,
      Path()..addOval(
        Rect.fromCenter(center: const Offset(11, 12), width: 5, height: 4),
      ),
      _antBrown,
    );
    _shape(
      c,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(5.8, 10.5), radius: 3)),
      _antBrown,
    );
    c.drawCircle(const Offset(5, 9.8), 0.9, _fillPaint..color = _cream);
  }

  void _crown(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(3, 19)
        ..lineTo(3, 7)
        ..lineTo(8, 12)
        ..lineTo(12, 4.5)
        ..lineTo(16, 12)
        ..lineTo(21, 7)
        ..lineTo(21, 19)
        ..close(),
      fill,
    );
    c
      ..drawRect(
        const Rect.fromLTWH(4.2, 15.5, 15.6, 2.6),
        _fillPaint..color = _amberDeep,
      )
      ..drawCircle(const Offset(12, 11.8), 1.7, _fillPaint..color = _red);
  }

  // Eight legs bent at the knee around a round body, so it reads as a
  // spider and not as an ant.
  void _spider(Canvas c) {
    final legs = Path();
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 4; i++) {
        final y = 10.5 + i * 1.6;
        legs
          ..moveTo(12 + side * 2, y)
          ..lineTo(12 + side * 7, 4.5 + i * 3.2)
          ..lineTo(12 + side * 10.5, 9 + i * 4);
      }
    }
    _stroke(c, legs, const Color(0xFF8A6A50), 1.1);
    _shape(
      c,
      Path()..addOval(Rect.fromCircle(center: const Offset(12, 15), radius: 5)),
      const Color(0xFF9B6BB5),
    );
    _shape(
      c,
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(12, 8.6), radius: 3)),
      const Color(0xFF6B4A80),
    );
    c.drawCircle(const Offset(12, 15), 1.6, _fillPaint..color = _cream);
  }

  void _crate(Canvas c) {
    _shape(
      c,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(3, 5, 18, 15),
          const Radius.circular(2),
        ),
      ),
      _wood,
    );
    c.drawPath(
      Path()
        ..moveTo(3.6, 10)
        ..lineTo(20.4, 10)
        ..moveTo(3.6, 15)
        ..lineTo(20.4, 15)
        ..moveTo(5.5, 10)
        ..lineTo(18.5, 15),
      _linePaint
        ..color = _ink
        ..strokeWidth = 1.3,
    );
  }

  void _egg(Canvas c) {
    _shape(
      c,
      Path()..addOval(
        Rect.fromCenter(
          center: const Offset(12, 12.8),
          width: 12.5,
          height: 17,
        ),
      ),
      _cream,
    );
    c.drawCircle(
      const Offset(9.6, 8.8),
      1.6,
      _fillPaint..color = const Color(0xFFFFFFFF),
    );
  }

  // An arched room with a crown over the doorway: the Queen Chamber.
  void _chamber(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(2.5, 21)
        ..lineTo(2.5, 12)
        ..arcToPoint(const Offset(21.5, 12), radius: const Radius.circular(9.5))
        ..lineTo(21.5, 21)
        ..close(),
      const Color(0xFF8A5A34),
    );
    c.drawPath(
      Path()
        ..moveTo(8, 21)
        ..lineTo(8, 15.5)
        ..arcToPoint(const Offset(16, 15.5), radius: const Radius.circular(4))
        ..lineTo(16, 21)
        ..close(),
      _fillPaint..color = _ink,
    );
    _shape(
      c,
      Path()
        ..moveTo(8.5, 10)
        ..lineTo(8.5, 5.5)
        ..lineTo(10.3, 7.4)
        ..lineTo(12, 4.5)
        ..lineTo(13.7, 7.4)
        ..lineTo(15.5, 5.5)
        ..lineTo(15.5, 10)
        ..close(),
      fill,
    );
  }

  // A loaf with scored crust, so food is not one more round blob.
  void _food(Canvas c) {
    _shape(
      c,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2.5, 7.5, 19, 11.5),
          const Radius.circular(5.5),
        ),
      ),
      const Color(0xFFE0A85A),
    );
    for (final x in [7.0, 11.5, 16.0]) {
      c.drawLine(
        Offset(x, 10.5),
        Offset(x + 2, 15.5),
        _linePaint
          ..color = const Color(0xFFF6D59A)
          ..strokeWidth = 1.5,
      );
    }
  }

  void _log(Canvas c) {
    _shape(
      c,
      Path()..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(2.5, 7.5, 16, 10),
          const Radius.circular(3),
        ),
      ),
      const Color(0xFF9A6438),
    );
    _shape(
      c,
      Path()..addOval(
        Rect.fromCenter(center: const Offset(18.5, 12.5), width: 7, height: 10),
      ),
      const Color(0xFFE9C79A),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(18.5, 12.5), width: 3, height: 4.6),
      _linePaint
        ..color = _ink
        ..strokeWidth = 0.9,
    );
  }

  void _leaf(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(3.5, 20.5)
        ..quadraticBezierTo(3.5, 3.5, 20.5, 3.5)
        ..quadraticBezierTo(20.5, 20.5, 3.5, 20.5)
        ..close(),
      _leafGreen,
    );
    c.drawLine(
      const Offset(4.5, 19.5),
      const Offset(15.5, 8.5),
      _linePaint
        ..color = const Color(0xFF3E7A3A)
        ..strokeWidth = 1.4,
    );
  }

  // A rock pile with a stone still falling: tunnels may cave in.
  void _rock(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(2.5, 21)
        ..lineTo(5, 13)
        ..lineTo(11, 9.5)
        ..lineTo(17.5, 12)
        ..lineTo(21.5, 21)
        ..close(),
      _stone,
    );
    _shape(
      c,
      Path()
        ..moveTo(13.5, 2)
        ..lineTo(18, 2.8)
        ..lineTo(17.4, 6.8)
        ..lineTo(13, 6.2)
        ..close(),
      const Color(0xFFC3CBD2),
    );
    c.drawPath(
      Path()
        ..moveTo(9, 13)
        ..lineTo(11, 16)
        ..lineTo(9.5, 19),
      _linePaint
        ..color = _ink
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(HudIconPainter old) =>
      old.glyph != glyph || old.fill != fill;
}
