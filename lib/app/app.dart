import 'dart:async';

import 'package:bug_colony/features/ads/ads_service.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/audio/flame_audio_service.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/menu/view/menu_page.dart';
import 'package:bug_colony/features/progress/cubit/progress_cubit.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:bug_colony/features/progress/data/progress_repository.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:bug_colony/features/settings/data/game_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
  const App({
    required this.store,
    this.levels,
    this.audio,
    this.ads,
    super.key,
  });

  /// Where progress is saved (a file store on device, memory in tests).
  final BlobStore store;

  /// Overrides the asset levels (tests).
  final LevelRepository? levels;

  /// Overrides real audio (tests).
  final AudioService? audio;

  /// Rewarded ads; none until an ad SDK is chosen (M8.1).
  final AdsService? ads;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LevelRepository>(
          create: (_) => levels ?? AssetLevelRepository(),
        ),
        RepositoryProvider(create: (_) => ProgressRepository(store)),
        RepositoryProvider<AdsService>(
          create: (_) => ads ?? const NoAdsService(),
        ),
        RepositoryProvider<AudioService>(
          create: (_) {
            final service = audio ?? FlameAudioService();
            unawaited(service.preload());
            service.music(MusicTrack.colony);
            return service;
          },
        ),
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
        child: BlocListener<SettingsCubit, GameSettings>(
          listener: (context, s) => context.read<AudioService>().configure(
            music: s.music,
            sfx: s.sfx,
            vibration: s.vibration,
          ),
          child: MaterialApp(
            title: 'Bug Colony',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF6B3FA0),
                brightness: Brightness.dark,
              ),
              // Floating and narrow: a full-width bar covered the build
              // tools and Pulse button (seen on the emulator).
              snackBarTheme: const SnackBarThemeData(
                behavior: SnackBarBehavior.floating,
                width: 460,
              ),
            ),
            home: const MenuPage(),
          ),
        ),
      ),
    );
  }
}
