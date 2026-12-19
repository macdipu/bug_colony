import 'package:bug_colony/app/ui/game_back_button.dart';
import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/app/ui/game_chip.dart';
import 'package:bug_colony/app/ui/game_icon_button.dart';
import 'package:bug_colony/app/ui/game_scaffold.dart';
import 'package:bug_colony/app/ui/game_slider.dart';
import 'package:bug_colony/app/ui/game_switch.dart';
import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/app/ui/hud_panel.dart';
import 'package:bug_colony/features/shop/view/shop_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/find_glyph.dart';

Widget _wrap(Widget w) => MaterialApp(
  home: Scaffold(body: Center(child: w)),
);

void main() {
  testWidgets('every HUD glyph paints at HUD sizes', (t) async {
    await t.pumpWidget(
      _wrap(
        HudPanel(
          child: Wrap(
            children: [
              for (final g in HudGlyph.values) ...[
                HudIcon(g, size: 18),
                HudIcon(g, size: 40),
              ],
            ],
          ),
        ),
      ),
    );
    expect(find.byType(HudIcon), findsNWidgets(HudGlyph.values.length * 2));
    expect(t.takeException(), isNull);
  });

  test('glyph painter repaints only on a new glyph or colour', () {
    final a = HudIconPainter(HudGlyph.pause, Colors.red);
    expect(a.shouldRepaint(HudIconPainter(HudGlyph.pause, Colors.red)), false);
    expect(a.shouldRepaint(HudIconPainter(HudGlyph.pupa, Colors.red)), true);
    expect(a.shouldRepaint(HudIconPainter(HudGlyph.pause, Colors.blue)), true);
  });

  testWidgets('game chip reports taps and exposes its selection', (t) async {
    final handle = t.ensureSemantics();
    var taps = 0;
    await t.pumpWidget(
      _wrap(
        GameChip(
          key: const Key('chip'),
          label: 'Dig',
          selected: true,
          leading: const HudIcon(HudGlyph.dig),
          onTap: () => taps++,
        ),
      ),
    );
    await t.tap(find.byKey(const Key('chip')));
    expect(taps, 1);
    expect(
      t.getSemantics(find.byKey(const Key('chip'))),
      matchesSemantics(
        label: 'Dig',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );
    // A screen reader double-tap picks the chip.
    t.semantics.tap(find.semantics.byLabel('Dig'));
    expect(taps, 2);
    handle.dispose();
  });

  testWidgets('selected chip sits lower than an unselected one', (t) async {
    await t.pumpWidget(
      _wrap(
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GameChip(
              key: const Key('on'),
              label: 'A',
              selected: true,
              onTap: () {},
            ),
            GameChip(
              key: const Key('off'),
              label: 'B',
              selected: false,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
    final on = t.getTopLeft(find.text('A')).dy;
    final off = t.getTopLeft(find.text('B')).dy;
    expect(on, greaterThan(off));
  });

  testWidgets('game slider reports drags and draws the knob', (t) async {
    double? value;
    await t.pumpWidget(
      _wrap(
        SizedBox(
          width: 200,
          child: GameSlider(
            key: const Key('slider'),
            value: 20,
            divisions: 20,
            onChanged: (v) => value = v,
          ),
        ),
      ),
    );
    await t.drag(find.byKey(const Key('slider')), const Offset(60, 0));
    expect(value, greaterThan(20));
    final theme = SliderTheme.of(t.element(find.byType(Slider)));
    expect(theme.thumbShape, isA<KnobThumbShape>());
    expect(theme.trackHeight, greaterThan(4));
  });

  testWidgets('icon button taps, and does nothing when disabled', (t) async {
    final handle = t.ensureSemantics();
    var taps = 0;
    Widget button({required bool on}) => _wrap(
      GameIconButton(
        key: const Key('pause'),
        glyph: HudGlyph.pause,
        tooltip: 'Pause',
        onPressed: on ? () => taps++ : null,
      ),
    );
    await t.pumpWidget(button(on: true));
    expect(find.byTooltip('Pause'), findsOneWidget);
    // Named once: the tooltip does not repeat the label.
    expect(find.bySemanticsLabel('Pause'), findsNothing);
    await t.tap(find.byKey(const Key('pause')));
    expect(taps, 1);
    await t.pumpWidget(button(on: false));
    await t.tap(find.byKey(const Key('pause')));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('game button shows a leading widget in place of an icon', (
    t,
  ) async {
    await t.pumpWidget(
      _wrap(
        GameButton(
          label: '3',
          small: true,
          icon: Icons.star,
          leading: const HudIcon(HudGlyph.amber),
          onPressed: () {},
        ),
      ),
    );
    expect(find.byType(HudIcon), findsOneWidget);
    expect(find.byIcon(Icons.star), findsNothing);
  });

  testWidgets('game switch flips, says ON or OFF, and can be disabled', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    final changes = <bool>[];
    Widget sw({required bool value, bool enabled = true}) => _wrap(
      GameSwitch(
        key: const Key('sw'),
        label: 'Music',
        value: value,
        onChanged: enabled ? changes.add : null,
      ),
    );
    await t.pumpWidget(sw(value: true));
    expect(find.text('ON'), findsOneWidget);
    expect(
      t.getSemantics(find.byKey(const Key('sw'))),
      matchesSemantics(
        label: 'Music',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    await t.tap(find.byKey(const Key('sw')));
    expect(changes, [false]);
    await t.pumpWidget(sw(value: false));
    await t.pumpAndSettle();
    expect(find.text('OFF'), findsOneWidget);
    await t.tap(find.byKey(const Key('sw')));
    expect(changes, [false, true]);
    await t.pumpWidget(sw(value: false, enabled: false));
    await t.tap(find.byKey(const Key('sw')));
    expect(changes, [false, true]);
    handle.dispose();
  });

  test('every upgrade has its own glyph, none the defend shield', () {
    expect(ShopPage.icons.keys.toSet(), Upgrade.values.toSet());
    expect(ShopPage.icons.values.toSet(), hasLength(Upgrade.values.length));
    expect(ShopPage.icons.values, isNot(contains(HudGlyph.defend)));
  });

  testWidgets('game scaffold shows a painted back button only when it can '
      'pop', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: GameScaffold(title: 'Home', body: SizedBox()),
      ),
    );
    expect(find.text('Home'), findsOneWidget);
    expect(find.byType(GameBackButton), findsNothing);

    t
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const GameScaffold(
              title: 'Inner',
              actions: [Text('3', key: Key('action'))],
              body: SizedBox(),
            ),
          ),
        );
    await t.pumpAndSettle();
    expect(findGlyph(HudGlyph.back), findsOneWidget);
    expect(find.byKey(const Key('action')), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);

    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Inner'), findsNothing);
  });

  testWidgets('game back button runs its own callback when given', (t) async {
    var backs = 0;
    await t.pumpWidget(_wrap(GameBackButton(onPressed: () => backs++)));
    await t.tap(find.byType(GameBackButton));
    expect(backs, 1);
  });

  testWidgets('game scaffold without a title has no app bar', (t) async {
    await t.pumpWidget(const MaterialApp(home: GameScaffold(body: SizedBox())));
    expect(find.byType(AppBar), findsNothing);
  });
}
