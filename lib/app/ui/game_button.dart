import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Colour sets for [GameButton].
enum GameButtonStyle {
  go(GameColors.leaf, GameColors.leafDark),
  gold(GameColors.amber, GameColors.amberDark),
  wood(GameColors.wood, GameColors.woodDark),
  danger(GameColors.berry, GameColors.berryDark);

  GameButtonStyle(this.face, this.edge);

  final Color face;
  final Color edge;
}

/// Chunky pressable button (ADR-0004): a coloured face on a darker edge
/// that sinks when pressed, like a toy key.
class GameButton extends StatefulWidget {
  const GameButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.style = GameButtonStyle.go,
    this.big = false,
    this.small = false,
    super.key,
  });

  final String label;
  final IconData? icon;

  /// Widget shown before the label instead of [icon], e.g. a painted
  /// HudIcon.
  final Widget? leading;
  final VoidCallback? onPressed;
  final GameButtonStyle style;

  /// The menu's Play button: larger text and padding.
  final bool big;

  /// HUD size: less padding and text, so it covers less of the colony.
  final bool small;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final face = enabled ? widget.style.face : GameColors.locked;
    final edge = enabled ? widget.style.edge : GameColors.soilDeep;
    const depth = 5.0;
    final sink = _down ? depth - 1 : 0.0;
    final fontSize = widget.big
        ? 26.0
        : widget.small
        ? 14.0
        : 16.0;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: () => setState(() => _down = false),
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: widget.onPressed,
        child: Padding(
          padding: EdgeInsets.only(top: sink),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 6,
                  offset: Offset(0, 3),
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
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: edge, width: 2),
                ),
                child: Padding(
                  padding: widget.big
                      ? const EdgeInsets.symmetric(horizontal: 40, vertical: 14)
                      : widget.small
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
                      : const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.leading != null) ...[
                        widget.leading!,
                        const SizedBox(width: 6),
                      ] else if (widget.icon != null) ...[
                        Icon(
                          widget.icon,
                          color: Colors.white,
                          size: fontSize + 4,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w900,
                          shadows: const [
                            Shadow(
                              color: Color(0x80000000),
                              offset: Offset(0, 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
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
