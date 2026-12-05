import 'package:bug_colony/features/levels/view/level_select_page.dart';
import 'package:bug_colony/features/settings/view/settings_page.dart';
import 'package:bug_colony/features/shop/view/shop_page.dart';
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
              onPressed: () => open(const LevelSelectPage()),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Play'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('menu_shop'),
              onPressed: () => open(const ShopPage()),
              icon: const Icon(Icons.upgrade),
              label: const Text('Upgrades'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('menu_settings'),
              onPressed: () => open(const SettingsPage()),
              icon: const Icon(Icons.settings),
              label: const Text('Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
