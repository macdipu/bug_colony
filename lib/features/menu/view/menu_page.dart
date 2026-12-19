import 'dart:async';

import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/game_title.dart';
import 'package:bug_colony/app/ui/garden_background.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/analytics/analytics_event.dart';
import 'package:bug_colony/features/analytics/analytics_log.dart';
import 'package:bug_colony/features/analytics/analytics_service.dart';
import 'package:bug_colony/features/collection/view/collection_page.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/levels/view/level_select_page.dart';
import 'package:bug_colony/features/menu/view/how_to_play_page.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:bug_colony/features/settings/view/settings_page.dart';
import 'package:bug_colony/features/shop/view/shop_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Main menu (M5.8, ADR-0004): the garden cross-section with the title,
/// the colony's heroes and a big Play button. Works fully offline.
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    return Scaffold(
      body: GardenBackground(
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                flex: 5,
                // Short landscape phones (360 dp tall) cannot fit the menu
                // at full size; it scales down as one piece, not overflows.
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const FittedBox(
                          child: GameTitle('BUG COLONY', size: 64),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Build. Grow. Explore. Survive.',
                          style: TextStyle(
                            color: GameColors.cream,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            shadows: [Shadow(blurRadius: 6)],
                          ),
                        ),
                        const SizedBox(height: 24),
                        GameButton(
                          key: const Key('menu_play'),
                          label: 'PLAY',
                          leading: const HudIcon(HudGlyph.play, size: 30),
                          big: true,
                          onPressed: () => _play(context),
                        ),
                        const SizedBox(height: 18),
                        // One row (the FittedBox gives unbounded width): a
                        // landscape phone has little height.
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            GameButton(
                              key: const Key('menu_howto'),
                              label: 'How to play',
                              leading: const HudIcon(HudGlyph.help, size: 22),
                              style: GameButtonStyle.gold,
                              onPressed: () => open(
                                HowToPlayPage(
                                  onDone: () => Navigator.of(context).pop(),
                                ),
                              ),
                            ),
                            GameButton(
                              key: const Key('menu_shop'),
                              label: 'Upgrades',
                              leading: const HudIcon(
                                HudGlyph.upgrade,
                                size: 22,
                              ),
                              style: GameButtonStyle.wood,
                              onPressed: () => open(const ShopPage()),
                            ),
                            GameButton(
                              key: const Key('menu_collection'),
                              label: 'Collection',
                              leading: const HudIcon(HudGlyph.book, size: 22),
                              style: GameButtonStyle.wood,
                              onPressed: () => open(const CollectionPage()),
                            ),
                            GameButton(
                              key: const Key('menu_settings'),
                              label: 'Settings',
                              leading: const HudIcon(HudGlyph.gear, size: 22),
                              style: GameButtonStyle.wood,
                              onPressed: () => open(const SettingsPage()),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // The colony's heroes standing in their nest.
              const Expanded(
                flex: 3,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Portrait(
                          id: 'queen',
                          fallback: HudGlyph.crown,
                          size: 150,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Portrait(
                              id: 'worker',
                              fallback: HudGlyph.ant,
                              size: 90,
                            ),
                            Portrait(
                              id: 'soldier',
                              fallback: HudGlyph.mandibles,
                              size: 100,
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Play opens the levels; the very first time it shows How to play first.
void _play(BuildContext context) {
  final navigator = Navigator.of(context);
  final settings = context.read<SettingsCubit>();
  final analytics = context.read<AnalyticsService>();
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
          analytics.record(AnalyticsKind.tutorialDone);
          navigator.pushReplacement(levels());
        },
      ),
    ),
  );
}
