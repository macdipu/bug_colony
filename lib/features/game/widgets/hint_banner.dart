import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/app/ui/hud_panel.dart';
import 'package:material_ui/material_ui.dart';

/// Tutorial lines from the level file, one at a time; tap to advance.
class HintBanner extends StatefulWidget {
  const HintBanner({required this.hints, super.key});

  final List<String> hints;

  @override
  State<HintBanner> createState() => _HintBannerState();
}

class _HintBannerState extends State<HintBanner> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (_index >= widget.hints.length) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => setState(() => _index++),
      // Capped and wrapping: long hints ran under the resource bar and
      // were cut off (seen on the emulator).
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: HudPanel(
          fill: GameColors.parchment,
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            // Dark ink set explicitly: the app runs a dark theme, whose
            // light default text vanished on this pale card.
            child: IconTheme.merge(
              data: const IconThemeData(color: GameColors.ink),
              child: DefaultTextStyle.merge(
                style: const TextStyle(color: GameColors.ink, fontSize: 12.5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HudIcon(HudGlyph.bulb, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.hints[_index],
                        key: const Key('hint_text'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const HudIcon(
                      HudGlyph.close,
                      size: 16,
                      color: GameColors.creamDim,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
