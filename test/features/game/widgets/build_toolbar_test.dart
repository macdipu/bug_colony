import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/game/cubit/build_tool.dart';
import 'package:bug_colony/features/game/widgets/build_toolbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/find_glyph.dart';

void main() {
  testWidgets('shows every tool and reports picks', (tester) async {
    BuildTool? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildToolbar(
            tool: BuildTool.inspect,
            onTool: (t) => picked = t,
            message: "Can't dig: only soil can be dug",
            messageIsError: true,
          ),
        ),
      ),
    );
    for (final t in BuildTool.values) {
      expect(find.byKey(Key('tool_${t.name}')), findsOneWidget);
    }
    expect(find.text("Can't dig: only soil can be dug"), findsOneWidget);
    expect(findGlyph(HudGlyph.blocked), findsOneWidget);
    await tester.tap(find.byKey(const Key('tool_dig')));
    expect(picked, BuildTool.dig);
  });

  test('cost text lists only needed resources', () {
    expect(BuildToolbar.cost(StructureType.barracks), '6 wood');
    expect(BuildToolbar.label(BuildTool.dig), 'Dig');
    expect(BuildToolbar.label(BuildTool.storage), 'Storage');
  });

  sealMain();

  testWidgets('shows only the tools it is given', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildToolbar(
            tools: const [BuildTool.inspect, BuildTool.dig, BuildTool.nursery],
            tool: BuildTool.inspect,
            onTool: (_) {},
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('tool_nursery')), findsOneWidget);
    expect(find.byKey(const Key('tool_barracks')), findsNothing);
    expect(BuildToolbar.label(BuildTool.queenChamber), 'Queen chamber');
  });

  testWidgets('a good build message shows a tick, not the block sign', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildToolbar(
            tool: BuildTool.dig,
            onTool: (_) {},
            message: 'Dig order placed',
          ),
        ),
      ),
    );
    expect(findGlyph(HudGlyph.check), findsOneWidget);
    expect(findGlyph(HudGlyph.blocked), findsNothing);
  });

  test('every tool has a painted icon for its portrait fallback', () {
    expect(BuildToolbar.glyphs.keys.toSet(), BuildTool.values.toSet());
  });
}

void sealMain() {
  test('the seal tool shows its price', () {
    expect(BuildToolbar.label(BuildTool.seal), 'Seal');
    expect(
      BuildToolbar.costText(const Inventory({ResourceType.leaves: 2})),
      '2 leaves',
    );
  });

  testWidgets('seal tooltip carries the level price', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BuildToolbar(
            tools: const [BuildTool.inspect, BuildTool.seal],
            tool: BuildTool.inspect,
            onTool: (_) {},
            sealCost: const Inventory({ResourceType.wood: 2}),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('tool_seal')), findsOneWidget);
    expect(find.byTooltip('Seal: 2 wood'), findsOneWidget);
  });
}
