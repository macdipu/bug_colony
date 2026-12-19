import 'package:bug_colony/app/ui/game_back_button.dart';
import 'package:bug_colony/app/ui/garden_background.dart';
import 'package:material_ui/material_ui.dart';

/// Scaffold for menu screens (ADR-0004): the painted underground behind a
/// transparent app bar, so no screen looks like a plain app page. With a
/// [title] it shows an app bar whose back button is a [GameBackButton].
class GameScaffold extends StatelessWidget {
  const GameScaffold({
    required this.body,
    this.title,
    this.actions,
    this.seed = 21,
    super.key,
  });

  /// App-bar title; null shows no app bar.
  final String? title;
  final List<Widget>? actions;
  final Widget body;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    return GardenBackground(
      skyFraction: 0,
      seed: seed,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: title == null
            ? null
            : AppBar(
                automaticallyImplyLeading: false,
                leading: canPop ? const Center(child: GameBackButton()) : null,
                title: Text(title),
                actions: actions,
              ),
        body: body,
      ),
    );
  }
}
