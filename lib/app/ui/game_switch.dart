import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:material_ui/material_ui.dart';

/// On/off toggle for menu screens (ADR-0004), in place of a Material
/// Switch: a sunken soil slot with a cream knob. On turns the slot leaf
/// green and moves the knob right, and the slot says ON or OFF, so the
/// state reads without colour.
class GameSwitch extends StatelessWidget {
  const GameSwitch({
    required this.value,
    required this.onChanged,
    this.label,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Name read by screen readers.
  final String? label;

  static const double width = 64;
  static const double height = 32;

  @override
  Widget build(BuildContext context) {
    final on = value;
    final enabled = onChanged != null;
    final slot = !enabled
        ? GameColors.locked
        : on
        ? GameColors.leaf
        : GameColors.soilDeepest;
    return Semantics(
      toggled: on,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: enabled ? () => onChanged!(!on) : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!on) : null,
        child: SizedBox(
          width: width,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: slot,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                color: on ? GameColors.leafDark : GameColors.woodDark,
                width: 3,
              ),
              // Inner shadow look: the slot is cut into the wood.
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  offset: Offset(0, 2),
                  blurRadius: 2,
                ),
              ],
            ),
            child: Stack(
              children: [
                Align(
                  alignment: on
                      ? const Alignment(-0.5, 0)
                      : const Alignment(0.55, 0),
                  child: Text(
                    on ? 'ON' : 'OFF',
                    style: TextStyle(
                      color: on ? GameColors.cream : GameColors.creamDim,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                AnimatedAlign(
                  duration: const Duration(milliseconds: 120),
                  alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white, GameColors.creamDim],
                        ),
                        border: Border.all(
                          color: GameColors.woodDark,
                          width: 2,
                        ),
                      ),
                      child: const SizedBox.square(dimension: height - 10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
