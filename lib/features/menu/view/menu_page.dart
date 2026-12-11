import 'dart:async';

import 'package:bug_colony/features/collection/view/collection_page.dart';
import 'package:bug_colony/features/levels/view/level_select_page.dart';
import 'package:bug_colony/features/menu/view/how_to_play_page.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:bug_colony/features/settings/view/settings_page.dart';
import 'package:bug_colony/features/shop/view/shop_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Main menu (M5.8): play and settings. Works fully offline.
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Bug Colony', style: theme.textTheme.displayMedium),
            const SizedBox(height: 8),
            Text(
              'Grow a colony. Keep the queen safe.',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              key: const Key('menu_play'),
              onPressed: () => _play(context),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play'),
            ),
            const SizedBox(height: 16),
            // One row: a landscape phone has little height.
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const Key('menu_howto'),
                  onPressed: () => open(
                    HowToPlayPage(onDone: () => Navigator.of(context).pop()),
                  ),
                  icon: const Icon(Icons.help_outline),
                  label: const Text('How to play'),
                ),
                OutlinedButton.icon(
                  key: const Key('menu_shop'),
                  onPressed: () => open(const ShopPage()),
                  icon: const Icon(Icons.upgrade),
                  label: const Text('Upgrades'),
                ),
                OutlinedButton.icon(
                  key: const Key('menu_collection'),
                  onPressed: () => open(const CollectionPage()),
                  icon: const Icon(Icons.collections_bookmark),
                  label: const Text('Collection'),
                ),
                OutlinedButton.icon(
                  key: const Key('menu_settings'),
                  onPressed: () => open(const SettingsPage()),
                  icon: const Icon(Icons.settings),
                  label: const Text('Settings'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Play opens the levels; the very first time it shows How to play first.
void _play(BuildContext context) {
  final navigator = Navigator.of(context);
  final settings = context.read<SettingsCubit>();
  Route<void> levels() =>
      MaterialPageRoute<void>(builder: (_) => const LevelSelectPage());
  if (settings.state.howToSeen) {
    navigator.push(levels());
    return;
  }
  navigator.push(
    MaterialPageRoute<void>(
      builder: (_) => HowToPlayPage(
        onDone: () {
          unawaited(settings.update(settings.state.copyWith(howToSeen: true)));
          navigator.pushReplacement(levels());
        },
      ),
    ),
  );
}
