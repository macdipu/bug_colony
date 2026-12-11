import 'dart:math' as math;

import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Painted cross-section of the garden behind every menu screen
/// (ADR-0004): sky, grass edge, layered soil with pebbles and roots, and
/// an ant nest of tunnels and chambers. Seeded, so it is the same every
/// run; [skyFraction] 0 gives an all-underground scene.
class GardenBackground extends StatelessWidget {
  const GardenBackground({
    this.child,
    this.skyFraction = 0.22,
    this.seed = 7,
    super.key,
  });

  final Widget? child;
  final double skyFraction;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: GardenPainter(skyFraction: skyFraction, seed: seed),
      child: child ?? const SizedBox.expand(),
    );
  }
}

class GardenPainter extends CustomPainter {
  GardenPainter({required this.skyFraction, required this.seed});

  final double skyFraction;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rng = math.Random(seed);
    final ground = h * skyFraction;

    if (ground > 0) {
      // Sky, a soft sun and a few clouds.
      canvas
        ..drawRect(
          Rect.fromLTWH(0, 0, w, ground),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [GameColors.sky, GameColors.skyLow],
            ).createShader(Rect.fromLTWH(0, 0, w, ground)),
        )
        ..drawCircle(
          Offset(w * 0.85, ground * 0.35),
          ground * 0.22,
          Paint()..color = const Color(0x66FFF2B0),
        );
      final cloud = Paint()..color = const Color(0xB0FFFFFF);
      for (var i = 0; i < 3; i++) {
        final cx = w * (0.15 + 0.3 * i + rng.nextDouble() * 0.1);
        final cy = ground * (0.25 + rng.nextDouble() * 0.3);
        final r = ground * 0.12;
        canvas
          ..drawCircle(Offset(cx, cy), r, cloud)
          ..drawCircle(Offset(cx + r, cy + r * 0.2), r * 0.8, cloud)
          ..drawCircle(Offset(cx - r, cy + r * 0.25), r * 0.7, cloud);
      }
    }

    // Soil bands, lighter near the top.
    final soil = Rect.fromLTWH(0, ground, w, h - ground);
    canvas.drawRect(
      soil,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            GameColors.soilTop,
            GameColors.soilMid,
            GameColors.soilDeep,
            GameColors.soilDeepest,
          ],
          stops: [0, 0.3, 0.65, 1],
        ).createShader(soil),
    );

    // Pebbles scattered through the soil.
    final pebble = Paint();
    for (var i = 0; i < 60; i++) {
      final x = rng.nextDouble() * w;
      final y = ground + 20 + rng.nextDouble() * (h - ground - 20);
      final r = 2 + rng.nextDouble() * 6;
      pebble.color = GameColors.pebble.withValues(
        alpha: 0.25 + 0.35 * (1 - (y - ground) / (h - ground + 1)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: r * 2.2, height: r * 1.5),
        pebble,
      );
    }

    // Roots hanging from the grass.
    final root = Paint()
      ..color = GameColors.root.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      final x = rng.nextDouble() * w;
      final len = (h - ground) * (0.12 + rng.nextDouble() * 0.2);
      final path = Path()
        ..moveTo(x, ground)
        ..cubicTo(
          x + (rng.nextDouble() - 0.5) * 40,
          ground + len * 0.3,
          x + (rng.nextDouble() - 0.5) * 60,
          ground + len * 0.7,
          x + (rng.nextDouble() - 0.5) * 30,
          ground + len,
        );
      canvas.drawPath(path, root..strokeWidth = 2 + rng.nextDouble() * 2);
    }

    // The nest: a shaft from the surface, winding tunnels and chambers.
    final tunnel = Paint()
      ..color = GameColors.tunnel.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(10, h * 0.025);
    final rim = Paint()
      ..color = GameColors.soilTop.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = tunnel.strokeWidth + 4;
    final chamber = Paint()..color = GameColors.tunnel.withValues(alpha: 0.9);
    final shaftX = w * (0.12 + rng.nextDouble() * 0.1);
    var p = Offset(shaftX, ground);
    final nest = Path()..moveTo(p.dx, p.dy);
    final chambers = <Offset>[];
    for (var i = 0; i < 6; i++) {
      final next = Offset(
        (p.dx + w * (0.1 + rng.nextDouble() * 0.12)).clamp(0, w),
        (ground + (h - ground) * (0.2 + rng.nextDouble() * 0.7)).clamp(
          ground + 30,
          h - 30,
        ),
      );
      nest.quadraticBezierTo(
        (p.dx + next.dx) / 2 + (rng.nextDouble() - 0.5) * 60,
        (p.dy + next.dy) / 2 + 20,
        next.dx,
        next.dy,
      );
      chambers.add(next);
      p = next;
    }
    canvas
      ..drawPath(nest, rim)
      ..drawPath(nest, tunnel);
    for (final c in chambers) {
      final r = tunnel.strokeWidth * (1.4 + rng.nextDouble() * 0.8);
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 3, height: r * 1.8),
        chamber,
      );
    }

    // Grass edge on top of everything at the surface.
    if (ground > 0) {
      final grass = Paint()..color = GameColors.grass;
      final dark = Paint()..color = GameColors.grassDark;
      canvas.drawRect(Rect.fromLTWH(0, ground - 6, w, 12), dark);
      final blades = Path();
      for (var x = 0.0; x < w; x += 7) {
        final bh = 8 + rng.nextDouble() * 12;
        blades
          ..moveTo(x, ground)
          ..lineTo(x + 3, ground - bh)
          ..lineTo(x + 6, ground);
      }
      canvas.drawPath(blades, grass);
    }

    // Vignette so panels on top stay readable.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const RadialGradient(
          radius: 1.1,
          colors: [Color(0x00000000), Color(0x99000000)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(GardenPainter old) =>
      old.skyFraction != skyFraction || old.seed != seed;
}
