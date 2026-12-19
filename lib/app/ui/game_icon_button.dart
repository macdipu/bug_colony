import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Square chunky button with a painted [HudGlyph] (ADR-0004), for HUD
/// actions such as pause. Sinks while pressed like [GameButton].
class GameIconButton extends StatefulWidget {
  const GameIconButton({
    required this.glyph,
    required this.onPressed,
    required this.tooltip,
    this.style = GameButtonStyle.wood,
    this.size = 44,
    super.key,
  });

  final HudGlyph glyph;
  final VoidCallback? onPressed;
  final String tooltip;
  final GameButtonStyle style;

  /// Outer side length in logical pixels.
  final double size;

  @override
  State<GameIconButton> createState() => _GameIconButtonState();
}

class _GameIconButtonState extends State<GameIconButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final face = enabled ? widget.style.face : GameColors.locked;
    final edge = enabled ? widget.style.edge : GameColors.soilDeep;
    const depth = 4.0;
    final sink = _down ? depth - 1 : 0.0;
    return Tooltip(
      message: widget.tooltip,
      // The tooltip is the button's only name; a Semantics label too
      // would make screen readers say it twice.
      child: Semantics(
        button: true,
        enabled: enabled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _down = true) : null,
          onTapCancel: () => setState(() => _down = false),
          onTapUp: enabled ? (_) => setState(() => _down = false) : null,
          onTap: widget.onPressed,
          child: SizedBox.square(
            dimension: widget.size,
            child: Padding(
              padding: EdgeInsets.only(top: sink),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: edge,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.only(bottom: depth - sink),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color.lerp(face, Colors.white, 0.25)!, face],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: edge, width: 2),
                    ),
                    child: Center(
                      child: HudIcon(widget.glyph, size: widget.size * 0.5),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
