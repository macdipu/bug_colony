import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Tells the player it is raining (M9.1): water is coming in through the
/// entrances, or draining away again. Empty while dry.
class RainBanner extends StatelessWidget {
  const RainBanner({required this.phase, super.key});

  final FloodPhase phase;

  @override
  Widget build(BuildContext context) {
    final text = switch (phase) {
      FloodPhase.dry => null,
      FloodPhase.raining => 'Rain! Water is pouring in. Seal the tunnels.',
      FloodPhase.draining => 'The rain stopped. Water is draining.',
    };
    if (text == null) return const SizedBox.shrink();
    return DecoratedBox(
      key: const Key('rain_banner'),
      decoration: BoxDecoration(
        color: phase == FloodPhase.raining
            ? const Color(0xE0245A9C)
            : Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              phase == FloodPhase.raining ? Icons.water_drop : Icons.waves,
              size: 18,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
