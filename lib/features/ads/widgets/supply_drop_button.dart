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
    return OutlinedButton.icon(
      key: const Key('supply_drop_button'),
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white,
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.ondemand_video),
      label: Text('Watch ad: +$food food'),
    );
  }
}
