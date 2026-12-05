import 'dart:async';

import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/menu/view/menu_page.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:bug_colony/features/progress/data/progress_repository.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
  const App({required this.store, this.levels, super.key});

  /// Where progress is saved (a file store on device, memory in tests).
  final BlobStore store;

  /// Overrides the asset levels (tests).
  final LevelRepository? levels;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LevelRepository>(
          create: (_) => levels ?? AssetLevelRepository(),
        ),
        RepositoryProvider(create: (_) => ProgressRepository(store)),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) {
              final cubit = ProgressCubit(context.read<ProgressRepository>());
              unawaited(cubit.load());
              return cubit;
            },
          ),
          BlocProvider(
            create: (_) {
              final cubit = SettingsCubit(store);
              unawaited(cubit.load());
              return cubit;
            },
          ),
        ],
        child: MaterialApp(
          title: 'Bug Colony',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6B3FA0),
              brightness: Brightness.dark,
            ),
          ),
          home: const MenuPage(),
        ),
      ),
    );
  }
}
