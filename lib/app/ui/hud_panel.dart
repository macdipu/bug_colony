import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Small wooden-framed panel for the in-game HUD (ADR-0004): the
/// GamePanel look with a thin rim and a see-through fill, so it stays
/// small and the colony shows behind it.
class HudPanel extends StatelessWidget {
  const HudPanel({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    this.fill = GameColors.hud,
    this.radius = 12,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Inner colour; a light parchment for notes, see-through soil otherwise.
  final Color fill;
  final double radius;

  static const LinearGradient _rim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [GameColors.woodLight, GameColors.wood, GameColors.woodDark],
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(2),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: _rim,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(radius - 3),
              border: Border.all(color: GameColors.woodDark, width: 1.5),
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
