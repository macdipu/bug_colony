import 'package:bug_colony/app/ui/game_icon_button.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Back button for game screens (ADR-0004): a wooden [GameIconButton] with
/// the painted back arrow instead of Material's thin one. The 'Back'
/// tooltip keeps `WidgetTester.pageBack` working.
class GameBackButton extends StatelessWidget {
  const GameBackButton({this.onPressed, super.key});

  /// Defaults to popping the current route.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return GameIconButton(
      key: const Key('game_back'),
      glyph: HudGlyph.back,
      tooltip: 'Back',
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}
