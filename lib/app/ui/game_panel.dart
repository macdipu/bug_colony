import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Wooden-framed panel (ADR-0004), the game's stand-in for cards and
/// dialogs: light wood rim, dark wood frame, soil-dark inside.
class GamePanel extends StatelessWidget {
  const GamePanel({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.title,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Optional banner text set into the top of the frame.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final panel = DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [GameColors.woodLight, GameColors.wood, GameColors.woodDark],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: GameColors.panel,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: GameColors.woodDark, width: 2),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    final t = title;
    if (t == null) return panel;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(padding: const EdgeInsets.only(top: 16), child: panel),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(child: GameRibbon(text: t)),
        ),
      ],
    );
  }
}

/// Banner ribbon for panel and chapter titles.
class GameRibbon extends StatelessWidget {
  const GameRibbon({
    required this.text,
    this.color = GameColors.berry,
    super.key,
  });

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: GameColors.berryDark, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Text(
          text,
          style: const TextStyle(
            color: GameColors.cream,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
