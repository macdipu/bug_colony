import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Big outlined game title text (ADR-0004): amber fill, dark outline,
/// drop shadow, readable over the painted background.
class GameTitle extends StatelessWidget {
  const GameTitle(this.text, {this.size = 56, super.key});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      letterSpacing: 1.5,
      height: 1,
    );
    return Stack(
      children: [
        Text(
          text,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size / 8
              ..color = GameColors.soilDeepest,
            shadows: const [
              Shadow(
                color: Color(0xAA000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
        Text(text, style: style.copyWith(color: GameColors.amber)),
      ],
    );
  }
}
