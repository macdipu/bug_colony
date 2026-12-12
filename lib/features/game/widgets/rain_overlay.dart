import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Rain streaks over the game while it rains (M9.2). Drawn in 2D, no
/// input, one `CustomPaint` with cached paints and a fixed set of drops,
/// so nothing is allocated per frame. Fades in and out with the rain.
class RainOverlay extends StatefulWidget {
  const RainOverlay({required this.phase, super.key});

  final FloodPhase phase;

  @override
  State<RainOverlay> createState() => _RainOverlayState();
}

class _RainOverlayState extends State<RainOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<double> _time = ValueNotifier(0);
  double _fade = 0;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final target = widget.phase == FloodPhase.raining ? 1.0 : 0.0;
    // Fade over about a second, then stop repainting while dry.
    final step = dt.clamp(0, 0.1);
    final was = _fade;
    _fade = target > _fade
        ? math.min(target, _fade + step)
        : math.max(target, _fade - step);
    // One last repaint when the rain has just faded out.
    if (_fade > 0 || was > 0) _time.value += dt;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          key: const Key('rain_overlay'),
          painter: _RainPainter(_time, () => _fade),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _RainPainter extends CustomPainter {
  _RainPainter(this.time, this.fade) : super(repaint: time);

  final ValueNotifier<double> time;
  final double Function() fade;

  static const int drops = 90;
  static const double fallSpeed = 1.6;
  static const double slant = 0.18;

  /// Fixed pseudo-random start spots, made once.
  static final List<(double, double, double)> _seeds = () {
    final rng = math.Random(7);
    return [
      for (var i = 0; i < drops; i++)
        (rng.nextDouble(), rng.nextDouble(), 0.6 + rng.nextDouble() * 0.8),
    ];
  }();

  static final Paint _paint = Paint()
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final f = fade();
    if (f <= 0) return;
    final t = time.value;
    _paint.color = Color.fromRGBO(190, 215, 255, 0.45 * f);
    for (final (sx, sy, speed) in _seeds) {
      final y = ((sy + t * fallSpeed * speed) % 1.0) * (size.height + 40) - 20;
      final x = ((sx - t * fallSpeed * speed * slant) % 1.0) * size.width;
      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 18 * speed), _paint);
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => false;
}
