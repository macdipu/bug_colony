import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

/// The "what to do now" line (M9.0): always tells the player the next
/// step, so no one is left staring at the colony wondering what to do.
/// Danger is red, a coming threat amber, the next goal calm green.
class AdviceBanner extends StatelessWidget {
  const AdviceBanner({required this.advice, super.key});

  final Advice? advice;

  @override
  Widget build(BuildContext context) {
    final a = advice;
    if (a == null) return const SizedBox.shrink();
    final (color, icon) = switch (a.kind) {
      AdviceKind.danger => (const Color(0xE0B3261E), HudGlyph.warning),
      AdviceKind.warning => (const Color(0xE0C77C02), HudGlyph.clock),
      AdviceKind.goal => (const Color(0xE02E6B30), HudGlyph.flag),
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: DecoratedBox(
          key: ValueKey(a),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HudIcon(icon, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    a.text,
                    key: const Key('advice_text'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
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
