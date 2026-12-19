import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_colors.dart';
import 'package:bug_colony/app/ui/game_panel.dart';
import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/levels/data/chapters.dart';
import 'package:material_ui/material_ui.dart';

/// One page of How to play.
class HowToStep {
  const HowToStep(this.title, this.text, this.portrait, this.glyph);

  final String title;
  final String text;

  /// Portrait id (assets/portraits) and its painted fallback.
  final String portrait;
  final HudGlyph glyph;
}

/// How to play (M9.0): the goal, the controls, and that ants act on their
/// own. Shown before the first level and from the menu. Swipe or tap Next.
class HowToPlayPage extends StatefulWidget {
  const HowToPlayPage({required this.onDone, super.key});

  /// Called when the player finishes or skips.
  final VoidCallback onDone;

  static const List<HowToStep> steps = [
    HowToStep(
      'Your colony',
      'You are the mind of the colony. $queenName lost her nest in a '
          'storm; help her build a new one. Your ants work on their own: '
          'they fetch food, dig and build. You decide what matters most.',
      'queen',
      HudGlyph.crown,
    ),
    HowToStep(
      'Send ants to work',
      'Move the sliders Food, Build, Defend and Nursery to send more ants '
          'to that job. More on Food brings food home faster; more on '
          'Defend makes ants fight spiders.',
      'worker',
      HudGlyph.colony,
    ),
    HowToStep(
      'Dig and build',
      'Pick Dig and tap soil next to a tunnel. Pick a room, tap where it '
          'goes, then tap again to build it. Rooms cost food, wood or '
          'leaves; storage takes deliveries, a nursery raises new ants.',
      'nursery',
      HudGlyph.build,
    ),
    HowToStep(
      'Survive',
      'Spiders, falling rocks and rain threaten the nest. The coloured '
          'line under the goals always tells you what to do next. Pulse '
          'shows which tunnels connect and speeds your ants up for a while.',
      'spider',
      HudGlyph.warning,
    ),
    HowToStep(
      'Look around',
      'Drag to move the camera, pinch to zoom. Finish the goals to win; '
          'bonus goals and a fast finish earn up to three stars.',
      'storage',
      HudGlyph.look,
    ),
  ];

  @override
  State<HowToPlayPage> createState() => _HowToPlayPageState();
}

class _HowToPlayPageState extends State<HowToPlayPage> {
  final PageController _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  bool get _last => _index == HowToPlayPage.steps.length - 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return GameScaffold(
      seed: 5,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  for (final s in HowToPlayPage.steps)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Row(
                        children: [
                          Portrait(
                            id: s.portrait,
                            fallback: s.glyph,
                            size: 140,
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            // Scrolls on short landscape phones (360 dp).
                            child: Center(
                              child: SingleChildScrollView(
                                child: GamePanel(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        s.title,
                                        style: theme.headlineMedium,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(s.text, style: theme.titleMedium),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Row(
                children: [
                  GameButton(
                    key: const Key('howto_skip'),
                    style: GameButtonStyle.wood,
                    small: true,
                    onPressed: widget.onDone,
                    label: 'Skip',
                  ),
                  const Spacer(),
                  for (var i = 0; i < HowToPlayPage.steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: CircleAvatar(
                        radius: 5,
                        backgroundColor: i == _index
                            ? GameColors.amber
                            : GameColors.woodDark,
                      ),
                    ),
                  const Spacer(),
                  GameButton(
                    key: const Key('howto_next'),
                    onPressed: _last
                        ? widget.onDone
                        : () => _pages.nextPage(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeOut,
                          ),
                    label: _last ? "Let's play" : 'Next',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
