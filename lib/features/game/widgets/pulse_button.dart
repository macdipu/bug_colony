import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Colony Pulse button with its cooldown and boost timer (M4.8). Shows
/// time as text, not only as a ring, so it reads without colour.
class PulseButton extends StatelessWidget {
  const PulseButton({
    required this.cooldownSeconds,
    required this.boostSeconds,
    required this.foodCost,
    required this.onPressed,
    super.key,
  });

  final int cooldownSeconds;
  final int boostSeconds;
  final int foodCost;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ready = cooldownSeconds == 0;
    final label = boostSeconds > 0
        ? 'Boost ${boostSeconds}s'
        : ready
        ? 'Pulse ($foodCost food)'
        : 'Pulse in ${cooldownSeconds}s';
    return FilledButton.icon(
      key: const Key('pulse_button'),
      onPressed: ready ? onPressed : null,
      icon: HudIcon(
        boostSeconds > 0 ? HudGlyph.boost : HudGlyph.pulse,
        size: 22,
      ),
      label: Text(label),
    );
  }
}
