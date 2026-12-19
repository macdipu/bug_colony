import 'dart:async';

import 'package:bug_colony/app/ui/game_chip.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/features/analytics/analytics_service.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:bug_colony/features/settings/data/game_settings.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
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
              GamePanel(
                padding: const EdgeInsets.symmetric(vertical: 4),
                // List tiles paint their ink on the nearest Material; the
                // panel's fill would hide it otherwise.
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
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
                        trailing: Row(
                          key: const Key('settings_speed'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final v in GameSettings.speeds)
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: GameChip(
                                  label: '${_fmt(v)}x',
                                  selected: s.speed == v,
                                  onTap: () => set(s.copyWith(speed: v)),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (kDebugMode)
                        ListTile(
                          key: const Key('settings_playtest'),
                          title: const Text('Playtest data (debug)'),
                          subtitle: const Text('Stays on this device'),
                          trailing: const Icon(Icons.analytics_outlined),
                          onTap: () => unawaited(_showExport(context)),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static Future<void> _showExport(BuildContext context) async {
    final text = await context.read<AnalyticsService>().exportJson();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Playtest data'),
        content: SingleChildScrollView(
          child: SelectableText(text, key: const Key('playtest_json')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
