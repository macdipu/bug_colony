import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Opt-in rewarded-ad offer (M8.1). The label says up front that it plays
/// an ad and what it gives, so nothing starts without the player asking.
class SupplyDropButton extends StatelessWidget {
  const SupplyDropButton({
    required this.food,
    required this.onPressed,
    super.key,
  });

  final int food;

  /// Null while an ad is loading or showing.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GameButton(
      key: const Key('supply_drop_button'),
      small: true,
      style: GameButtonStyle.wood,
      onPressed: onPressed,
      leading: const HudIcon(HudGlyph.video, size: 18),
      label: 'Watch ad: +$food food',
    );
  }
}
