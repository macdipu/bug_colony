import 'dart:math' as math;

import 'package:bug_colony/features/levels/widgets/map_layout.dart';
import 'package:bug_colony/features/levels/widgets/map_terrain.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Paints one chapter's map (M5.3, ADR-0004): painted ground for the
/// chapter's [terrain], seeded props kept clear of the tunnel and the
/// level chambers, the tunnel itself and a soft vignette. A [locked]
/// chapter is drawn faded to grey so it reads as "not yet".
class ChapterMapPainter extends CustomPainter {
  ChapterMapPainter({
    required this.terrain,
    required this.points,
    required this.keepOut,
    required this.seed,
    this.locked = false,
  });

  final MapTerrain terrain;

  /// Level chamber centres, in order along the tunnel.
  final List<Offset> points;

  /// Areas props must stay out of (chambers, stars and names).
  final List<Rect> keepOut;
  final int seed;
  final bool locked;

  static const List<double> _grey = [
    0.30, 0.59, 0.11, 0, 0, //
    0.30, 0.59, 0.11, 0, 0, //
    0.30, 0.59, 0.11, 0, 0, //
    0, 0, 0, 1, 0, //
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (locked) {
      canvas.saveLayer(
        rect,
        Paint()..colorFilter = const ColorFilter.matrix(_grey),
      );
    }
    _ground(canvas, rect);
    final decor = scatterMapDecor(
      terrain: terrain,
      size: size,
      seed: seed,
      path: tunnelSamples(points),
      keepOut: keepOut,
    );
    for (final d in decor) {
      _prop(canvas, d);
    }
    _tunnel(canvas);
    if (locked) {
      canvas
        ..restore()
        ..drawRect(rect, Paint()..color = const Color(0x66000000));
    }
    // Vignette: darker edges give the painted-map look.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          radius: 0.9,
          colors: [Color(0x00000000), Color(0x55000000)],
          stops: [0.6, 1],
        ).createShader(rect),
    );
  }

  void _ground(Canvas canvas, Rect rect) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [terrain.top, terrain.bottom],
        ).createShader(rect),
    );
    final rng = math.Random(seed * 31 + 5);
    final w = rect.width;
    final h = rect.height;
    switch (terrain) {
      case MapTerrain.garden:
        // Mowing stripes in the lawn.
        final stripe = Paint()..color = const Color(0x14FFFFFF);
        for (var x = -h; x < w; x += 44) {
          canvas.drawPath(
            Path()
              ..moveTo(x, h)
              ..lineTo(x + 22, h)
              ..lineTo(x + 22 + h * 0.6, 0)
              ..lineTo(x + h * 0.6, 0)
              ..close(),
            stripe,
          );
        }
      case MapTerrain.mushroomForest:
        // Soft pools of damp light under the canopy.
        for (var i = 0; i < 5; i++) {
          final c = Offset(rng.nextDouble() * w, rng.nextDouble() * h);
          final r = 30 + rng.nextDouble() * 40;
          canvas.drawCircle(
            c,
            r,
            Paint()
              ..shader = const RadialGradient(
                colors: [Color(0x2ECFE8A0), Color(0x00CFE8A0)],
              ).createShader(Rect.fromCircle(center: c, radius: r)),
          );
        }
      case MapTerrain.rockyUnderground:
        // Rock strata: wavy darker and lighter bands.
        for (var y = 18.0; y < h; y += 26) {
          final path = Path()..moveTo(0, y);
          for (var x = 0.0; x <= w; x += 40) {
            path.quadraticBezierTo(
              x + 20,
              y + (rng.nextDouble() - 0.5) * 10,
              x + 40,
              y,
            );
          }
          canvas.drawPath(
            path,
            Paint()
              ..color = (y ~/ 26).isEven
                  ? const Color(0x22000000)
                  : const Color(0x16FFFFFF)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 5,
          );
        }
    }
  }

  void _tunnel(Canvas canvas) {
    if (points.length < 2) return;
    final path = tunnelPath(points);
    canvas
      ..drawPath(
        path.shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0x55000000)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 32
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        path,
        Paint()
          ..color = terrain.trail
          ..style = PaintingStyle.stroke
          ..strokeWidth = 30
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        path,
        Paint()
          ..color = terrain.tunnel
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20
          ..strokeCap = StrokeCap.round,
      );
  }

  void _prop(Canvas canvas, MapDecor d) {
    canvas
      ..save()
      ..translate(d.position.dx, d.position.dy)
      ..scale(d.scale);
    switch (d.kind) {
      case MapDecorKind.grassTuft:
        _grassTuft(canvas, d.variant);
      case MapDecorKind.clover:
        _clover(canvas);
      case MapDecorKind.daisy:
        _daisy(canvas, d.variant);
      case MapDecorKind.pebble:
        _pebble(canvas, d.variant);
      case MapDecorKind.moss:
        _moss(canvas);
      case MapDecorKind.mushroom:
        _mushroom(canvas, d.variant);
      case MapDecorKind.spore:
        _spore(canvas);
      case MapDecorKind.boulder:
        _boulder(canvas, d.variant);
      case MapDecorKind.crystal:
        _crystal(canvas, d.variant);
      case MapDecorKind.root:
        _root(canvas, d.variant);
    }
    canvas.restore();
  }

  static final Paint _shadow = Paint()..color = const Color(0x40000000);

  void _dropShadow(Canvas canvas, double w) => canvas.drawOval(
    Rect.fromCenter(center: const Offset(0, 1), width: w, height: w * 0.35),
    _shadow,
  );

  void _grassTuft(Canvas canvas, double v) {
    final blade = Paint()
      ..color = Color.lerp(const Color(0xFF3F7F26), const Color(0xFF8FD05A), v)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var i = -2; i <= 2; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(i * 2.0, 0)
          ..quadraticBezierTo(i * 3.0, -6, i * 4.5, -10 + i.abs() * 2.0),
        blade,
      );
    }
  }

  void _clover(Canvas canvas) {
    final leaf = Paint()..color = const Color(0xFF2F8A3A);
    final light = Paint()..color = const Color(0x55FFFFFF);
    canvas.drawLine(
      Offset.zero,
      const Offset(0, -4),
      Paint()
        ..color = const Color(0xFF2F6E1E)
        ..strokeWidth = 1.5,
    );
    for (final a in const [-90.0, 30.0, 150.0]) {
      final r = a * math.pi / 180;
      final c = Offset(math.cos(r) * 3.4, -5 + math.sin(r) * 3.4);
      canvas
        ..drawCircle(c, 3.4, leaf)
        ..drawCircle(c - const Offset(0.8, 0.8), 1, light);
    }
  }

  void _daisy(Canvas canvas, double v) {
    final petal = Paint()
      ..color = v < 0.6 ? const Color(0xFFFFFBF0) : const Color(0xFFFFD1E0);
    for (var i = 0; i < 8; i++) {
      final r = i * math.pi / 4;
      canvas.drawCircle(
        Offset(math.cos(r) * 3.5, -4 + math.sin(r) * 3.5),
        2,
        petal,
      );
    }
    canvas.drawCircle(
      const Offset(0, -4),
      2.2,
      Paint()..color = const Color(0xFFF4B630),
    );
  }

  void _pebble(Canvas canvas, double v) {
    final base = Color.lerp(
      const Color(0xFF9C8B78),
      const Color(0xFFC2B29E),
      v,
    )!;
    _dropShadow(canvas, 10);
    canvas
      ..drawOval(
        Rect.fromCenter(center: const Offset(0, -2), width: 9, height: 6),
        Paint()..color = base,
      )
      ..drawOval(
        Rect.fromCenter(center: const Offset(-1.5, -3.5), width: 4, height: 2),
        Paint()..color = const Color(0x66FFFFFF),
      );
  }

  void _moss(Canvas canvas) {
    final a = Paint()..color = const Color(0xFF5E8F3A);
    final b = Paint()..color = const Color(0xFF7FB04C);
    canvas
      ..drawCircle(const Offset(-5, -2), 5, a)
      ..drawCircle(const Offset(3, -3), 6, a)
      ..drawCircle(const Offset(-1, -5), 4, b)
      ..drawCircle(const Offset(5, -5), 2.5, b);
  }

  void _mushroom(Canvas canvas, double v) {
    final cap = v < 0.5
        ? const Color(0xFFC8432F)
        : v < 0.8
        ? const Color(0xFFC9925A)
        : const Color(0xFF8E6AB8);
    _dropShadow(canvas, 16);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0, -5), width: 5, height: 10),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFF1E6CF),
      )
      ..drawPath(
        Path()
          ..moveTo(-9, -9)
          ..quadraticBezierTo(-8, -20, 0, -20)
          ..quadraticBezierTo(8, -20, 9, -9)
          ..close(),
        Paint()..color = cap,
      );
    if (v < 0.5) {
      final dot = Paint()..color = const Color(0xE6FFFFFF);
      canvas
        ..drawCircle(const Offset(-4, -14), 1.6, dot)
        ..drawCircle(const Offset(2, -17), 1.3, dot)
        ..drawCircle(const Offset(5, -12), 1.2, dot);
    }
  }

  void _spore(Canvas canvas) {
    canvas
      ..drawCircle(Offset.zero, 4, Paint()..color = const Color(0x22E8F7B0))
      ..drawCircle(Offset.zero, 1.4, Paint()..color = const Color(0xCCF2FFD0));
  }

  void _boulder(Canvas canvas, double v) {
    final base = Color.lerp(
      const Color(0xFF8D877F),
      const Color(0xFFADA59A),
      v,
    )!;
    _dropShadow(canvas, 20);
    final shape = Path()
      ..moveTo(-10, 0)
      ..lineTo(-11, -6)
      ..lineTo(-5, -13)
      ..lineTo(4, -14)
      ..lineTo(11, -7)
      ..lineTo(10, 0)
      ..close();
    canvas
      ..drawPath(shape, Paint()..color = base)
      ..drawPath(
        Path()
          ..moveTo(-5, -13)
          ..lineTo(4, -14)
          ..lineTo(1, -8)
          ..lineTo(-7, -8)
          ..close(),
        Paint()..color = const Color(0x40FFFFFF),
      )
      ..drawPath(
        Path()
          ..moveTo(10, 0)
          ..lineTo(11, -7)
          ..lineTo(5, -4)
          ..lineTo(3, 0)
          ..close(),
        Paint()..color = const Color(0x33000000),
      );
  }

  void _crystal(Canvas canvas, double v) {
    final color = v < 0.5 ? const Color(0xFF7FD6E8) : const Color(0xFFB98CE8);
    canvas.drawCircle(
      const Offset(0, -6),
      12,
      Paint()..color = color.withValues(alpha: 0.18),
    );
    for (final (dx, h, tilt) in const [
      (-4.0, 10.0, -0.35),
      (0.0, 15.0, 0.0),
      (4.0, 9.0, 0.4),
    ]) {
      canvas
        ..save()
        ..translate(dx, 0)
        ..rotate(tilt)
        ..drawPath(
          Path()
            ..moveTo(-2.5, 0)
            ..lineTo(-2.5, -h + 3)
            ..lineTo(0, -h)
            ..lineTo(2.5, -h + 3)
            ..lineTo(2.5, 0)
            ..close(),
          Paint()..color = color,
        )
        ..drawPath(
          Path()
            ..moveTo(-2.5, 0)
            ..lineTo(-2.5, -h + 3)
            ..lineTo(0, -h)
            ..lineTo(0, 0)
            ..close(),
          Paint()..color = const Color(0x55FFFFFF),
        )
        ..restore();
    }
  }

  void _root(Canvas canvas, double v) {
    final paint = Paint()
      ..color = const Color(0xFFA27B52)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final s = v < 0.5 ? 1.0 : -1.0;
    canvas
      ..drawPath(
        Path()
          ..moveTo(-12 * s, -6)
          ..cubicTo(-4 * s, -12, 2 * s, 2, 12 * s, -4),
        paint,
      )
      ..drawPath(
        Path()
          ..moveTo(0, -4)
          ..quadraticBezierTo(3 * s, 2, 1 * s, 6),
        paint..strokeWidth = 1.4,
      );
  }

  @override
  bool shouldRepaint(ChapterMapPainter old) =>
      old.terrain != terrain ||
      old.seed != seed ||
      old.locked != locked ||
      !listEquals(old.points, points) ||
      !listEquals(old.keepOut, keepOut);
}
