import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Chunky slider for the HUD (ADR-0004): a thick amber groove in a dark
/// slot and a round wooden knob, in place of the thin Material slider.
class GameSlider extends StatelessWidget {
  const GameSlider({
    required this.value,
    required this.onChanged,
    this.max = 100,
    this.divisions,
    this.label,
    super.key,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double max;
  final int? divisions;
  final String? label;

  static final SliderThemeData _theme = SliderThemeData(
    trackHeight: 9,
    activeTrackColor: GameColors.amber,
    inactiveTrackColor: GameColors.tunnel,
    disabledActiveTrackColor: GameColors.locked,
    disabledInactiveTrackColor: GameColors.tunnel,
    trackShape: const RoundedRectSliderTrackShape(),
    tickMarkShape: SliderTickMarkShape.noTickMark,
    thumbShape: const KnobThumbShape(),
    overlayColor: GameColors.amber.withValues(alpha: 0.18),
    overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
    valueIndicatorColor: GameColors.woodDark,
    valueIndicatorTextStyle: const TextStyle(
      color: GameColors.cream,
      fontWeight: FontWeight.w800,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: _theme,
      child: Slider(
        value: value,
        max: max,
        divisions: divisions,
        label: label,
        onChanged: onChanged,
      ),
    );
  }
}

/// Round wooden knob with a dark outline and a light top, so the thumb
/// reads as a thing to grab on the dark HUD.
class KnobThumbShape extends SliderComponentShape {
  const KnobThumbShape({this.radius = 10});

  final double radius;

  static final Paint _ink = Paint()..color = GameColors.tunnel;
  static final Paint _edge = Paint()..color = GameColors.woodDark;
  static final Paint _face = Paint()..color = GameColors.woodLight;
  static final Paint _shine = Paint()..color = const Color(0x80FFF4DC);

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final grow = 1 + 0.15 * activationAnimation.value;
    final r = radius * grow;
    context.canvas
      ..drawCircle(center + const Offset(0, 1.5), r + 1.5, _ink)
      ..drawCircle(center, r, _edge)
      ..drawCircle(center - const Offset(0, 1), r - 2.5, _face)
      ..drawCircle(center - Offset(r * 0.3, r * 0.4), r * 0.3, _shine);
  }
}
