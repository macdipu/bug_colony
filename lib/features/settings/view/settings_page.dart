import 'dart:async';

import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:bug_colony/features/settings/data/game_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, GameSettings>(
        builder: (context, s) {
          void set(GameSettings next) =>
              unawaited(context.read<SettingsCubit>().update(next));
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            children: [
              SwitchListTile(
                key: const Key('settings_music'),
                title: const Text('Music'),
                value: s.music,
                onChanged: (v) => set(s.copyWith(music: v)),
              ),
              SwitchListTile(
                key: const Key('settings_sfx'),
                title: const Text('Sound effects'),
                value: s.sfx,
                onChanged: (v) => set(s.copyWith(sfx: v)),
              ),
              SwitchListTile(
                key: const Key('settings_vibration'),
                title: const Text('Vibration'),
                value: s.vibration,
                onChanged: (v) => set(s.copyWith(vibration: v)),
              ),
              ListTile(
                title: const Text('Game speed'),
                trailing: SegmentedButton<double>(
                  key: const Key('settings_speed'),
                  segments: [
                    for (final v in GameSettings.speeds)
                      ButtonSegment(value: v, label: Text('${_fmt(v)}x')),
                  ],
                  selected: {s.speed},
                  onSelectionChanged: (v) => set(s.copyWith(speed: v.single)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
