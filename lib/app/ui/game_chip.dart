import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Chunky toggle for HUD pickers (ADR-0004), in place of a Material chip:
/// a wooden key that turns leaf green and sinks in when [selected].
class GameChip extends StatelessWidget {
  const GameChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  /// Icon or portrait before the label.
  final Widget? leading;

  static const double _depth = 4;

  @override
  Widget build(BuildContext context) {
    final face = selected ? GameColors.leaf : GameColors.soilMid;
    final edge = selected ? GameColors.leafDark : GameColors.woodDark;
    // A picked key sits lower, like a pressed toy button.
    final sink = selected ? _depth - 1.5 : 0.0;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      enabled: onTap != null,
      // The child GestureDetector is excluded, so the tap action must be
      // given here or screen readers cannot pick the chip.
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.only(top: sink),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: edge,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: _depth - sink),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color.lerp(face, Colors.white, 0.18)!, face],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? GameColors.amber : edge,
                    width: 2,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 5),
                      ],
                      Text(
                        label,
                        style: const TextStyle(
                          color: GameColors.cream,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          shadows: [
                            Shadow(
                              color: Color(0x99000000),
                              offset: Offset(0, 1),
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
