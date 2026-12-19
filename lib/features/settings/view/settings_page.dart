import 'dart:async';

import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_chip.dart';
import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/app/ui/game_switch.dart';
import 'package:bug_colony/features/analytics/analytics_service.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:bug_colony/features/settings/data/game_settings.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Sound, vibration and speed (M5.6), drawn as rows on a wooden panel
/// (ADR-0004) with game toggles instead of Material list tiles.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GameScaffold(
      title: 'Settings',
      body: BlocBuilder<SettingsCubit, GameSettings>(
        builder: (context, s) {
          void set(GameSettings next) =>
              unawaited(context.read<SettingsCubit>().update(next));
          Widget toggle(
            String key,
            String label,
            bool value,
            GameSettings Function(bool) next,
          ) => _SettingRow(
            label: label,
            onTap: () => set(next(!value)),
            control: GameSwitch(
              key: Key(key),
              label: label,
              value: value,
              onChanged: (v) => set(next(v)),
            ),
          );
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            children: [
              GamePanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    toggle(
                      'settings_music',
                      'Music',
                      s.music,
                      (v) => s.copyWith(music: v),
                    ),
                    const _Groove(),
                    toggle(
                      'settings_sfx',
                      'Sound effects',
                      s.sfx,
                      (v) => s.copyWith(sfx: v),
                    ),
                    const _Groove(),
                    toggle(
                      'settings_vibration',
                      'Vibration',
                      s.vibration,
                      (v) => s.copyWith(vibration: v),
                    ),
                    const _Groove(),
                    _SettingRow(
                      label: 'Game speed',
                      control: Row(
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
                    if (kDebugMode) ...[
                      const _Groove(),
                      _SettingRow(
                        label: 'Playtest data (debug)',
                        note: 'Stays on this device',
                        control: GameButton(
                          key: const Key('settings_playtest'),
                          small: true,
                          style: GameButtonStyle.wood,
                          label: 'Show',
                          onPressed: () => unawaited(_showExport(context)),
                        ),
                      ),
                    ],
                  ],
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

/// One setting: cream label on the left, its control on the right.
class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.control,
    this.note,
    this.onTap,
  });

  final String label;

  /// Toggles the row from its label too, like a list tile. The control
  /// already carries the label for screen readers, so the text is
  /// hidden from them when this is set.
  final VoidCallback? onTap;
  final String? note;
  final Widget control;

  Widget _tappable(Widget child) => onTap == null
      ? child
      : GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: ExcludeSemantics(child: child),
        );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _tappable(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: GameColors.cream,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (note case final n?)
                    Text(
                      n,
                      style: const TextStyle(
                        color: GameColors.creamDim,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          control,
        ],
      ),
    );
  }
}

/// Carved line between rows: a dark cut with a light lip under it.
class _Groove extends StatelessWidget {
  const _Groove();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(
          height: 2,
          width: double.infinity,
          child: ColoredBox(color: GameColors.woodDark),
        ),
        SizedBox(
          height: 1,
          width: double.infinity,
          child: ColoredBox(color: Color(0x33D39A5C)),
        ),
      ],
    );
  }
}
