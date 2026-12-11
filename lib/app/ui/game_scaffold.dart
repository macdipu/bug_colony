import 'package:bug_colony/app/ui/garden_background.dart';
import 'package:material_ui/material_ui.dart';

/// Scaffold for menu screens (ADR-0004): the painted underground behind a
/// transparent app bar, so no screen looks like a plain app page.
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    required this.body,
    this.appBar,
    this.seed = 21,
    super.key,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return GardenBackground(
      skyFraction: 0,
      seed: seed,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        body: body,
      ),
    );
  }
}
