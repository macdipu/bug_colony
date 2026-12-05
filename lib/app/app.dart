import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/levels/view/level_select_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
  const App({this.levels, super.key});

  /// Overrides the asset levels (tests).
  final LevelRepository? levels;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<LevelRepository>(
      create: (_) => levels ?? AssetLevelRepository(),
      child: MaterialApp(
        title: 'Bug Colony',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6B3FA0),
            brightness: Brightness.dark,
          ),
        ),
        home: const LevelSelectPage(),
      ),
    );
  }
}
