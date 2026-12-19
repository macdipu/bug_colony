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

  @override
  bool shouldRepaint(HudIconPainter old) =>
      old.glyph != glyph || old.fill != fill;
}
