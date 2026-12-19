import 'dart:io';

import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/collection/widgets/portrait.dart';
import 'package:bug_colony/features/game/widgets/advice_banner.dart';
import 'package:bug_colony/features/game/widgets/briefing_card.dart';
import 'package:bug_colony/features/game/widgets/briefing_line.dart';
import 'package:bug_colony/features/game/widgets/hint_banner.dart';
import 'package:bug_colony/features/game/widgets/objectives_panel.dart';
import 'package:bug_colony/features/game/widgets/result_overlay.dart';
import 'package:bug_colony/features/levels/data/chapters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/find_glyph.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

final _level = LevelDefinition.fromJson({
  'id': 'x',
  'name': 'Crumbs',
  'chapter': 1,
  'map': ['o.'],
  'storage': [
    [0, 0],
  ],
  'workers': 1,
  'objectives': [
    {'kind': 'collect', 'resource': 'food', 'amount': 10},
  ],
  'optional': [
    {'kind': 'survive', 'seconds': 30},
  ],
  'timeLimitSeconds': 120,
});

void main() {
  testWidgets('objectives show progress, bonus and time left', (t) async {
    await t.pumpWidget(
      _wrap(
        ObjectivesPanel(
          level: _level,
          primary: const [ObjectiveProgress(4, 10)],
          optional: const [ObjectiveProgress(30, 30)],
          seconds: 45.7,
        ),
      ),
    );
    expect(find.text('Crumbs · 1:14 left'), findsOneWidget);
    expect(find.text('Collect 10 food  4/10'), findsOneWidget);
    expect(find.text('Survive 30s (bonus)  30/30'), findsOneWidget);
    expect(findGlyph(HudGlyph.check), findsOneWidget);
    expect(findGlyph(HudGlyph.todo), findsOneWidget);
  });

  testWidgets('the nest stage shows under the title', (t) async {
    await t.pumpWidget(
      _wrap(
        ObjectivesPanel(
          level: _level,
          primary: const [ObjectiveProgress(4, 10)],
          optional: const [ObjectiveProgress(0, 30)],
          seconds: 1,
          stage: ColonyStage.growing,
        ),
      ),
    );
    expect(find.byKey(const Key('colony_stage')), findsOneWidget);
    expect(find.text('Growing colony'), findsOneWidget);
  });

  testWidgets('without a time limit the clock counts up', (t) async {
    final open = LevelDefinition.fromJson({
      'id': 'y',
      'name': 'Open',
      'chapter': 1,
      'map': ['o.'],
      'storage': [
        [0, 0],
      ],
      'workers': 1,
      'objectives': [
        {'kind': 'survive', 'seconds': 5},
      ],
    });
    await t.pumpWidget(
      _wrap(
        ObjectivesPanel(
          level: open,
          primary: const [],
          optional: const [],
          seconds: 65,
        ),
      ),
    );
    expect(find.text('Open · 1:05'), findsOneWidget);
    expect(find.text('Survive 5s'), findsOneWidget);
  });

  testWidgets('a win shows stars and every button', (t) async {
    var retried = 0;
    var next = 0;
    var levels = 0;
    await t.pumpWidget(
      _wrap(
        ResultOverlay(
          outcome: const LevelWon(stars: 2, seconds: 50),
          onRetry: () => retried++,
          onLevels: () => levels++,
          onNext: () => next++,
        ),
      ),
    );
    expect(find.text('2 of 3 stars'), findsOneWidget);
    expect(findGlyph(HudGlyph.star), findsNWidgets(2));
    expect(findGlyph(HudGlyph.starEmpty), findsOneWidget);
    await t.tap(find.byKey(const Key('result_next')));
    await t.tap(find.byKey(const Key('result_retry')));
    await t.tap(find.byKey(const Key('result_levels')));
    expect([retried, next, levels], [1, 1, 1]);
  });

  testWidgets('a loss offers retry but not next', (t) async {
    await t.pumpWidget(
      _wrap(
        ResultOverlay(
          outcome: const LevelLost(LossReason.timeUp),
          onRetry: () {},
          onLevels: () {},
          onNext: () {},
        ),
      ),
    );
    expect(find.text('Out of time'), findsOneWidget);
    await t.pumpWidget(
      _wrap(
        ResultOverlay(
          outcome: const LevelLost(LossReason.starved),
          onRetry: () {},
          onLevels: () {},
        ),
      ),
    );
    expect(find.text('The colony starved'), findsOneWidget);
    expect(find.byKey(const Key('result_next')), findsNothing);
    expect(find.byKey(const Key('result_stars')), findsNothing);
  });

  briefingTests();

  testWidgets('hints advance on tap and then disappear', (t) async {
    await t.pumpWidget(_wrap(const HintBanner(hints: ['one', 'two'])));
    expect(find.text('one'), findsOneWidget);
    await t.tap(find.byKey(const Key('hint_text')));
    await t.pump();
    expect(find.text('two'), findsOneWidget);
    await t.tap(find.byKey(const Key('hint_text')));
    await t.pump();
    expect(find.byKey(const Key('hint_text')), findsNothing);
  });
}

void briefingTests() {
  testWidgets('briefing lists goals, bonus and limit; start calls back', (
    t,
  ) async {
    var started = 0;
    await t.pumpWidget(
      _wrap(BriefingCard(level: _level, onStart: () => started++)),
    );
    expect(find.text('Level x: Crumbs'), findsOneWidget);
    expect(find.text('Collect 10 food'), findsOneWidget);
    expect(find.text('Survive 30s'), findsOneWidget);
    expect(find.text('Time limit: 2:00'), findsOneWidget);
    await t.tap(find.byKey(const Key('briefing_start')));
    expect(started, 1);
  });

  testWidgets('briefing tells the story, chapter intro and dangers', (t) async {
    final level = LevelDefinition.fromJson({
      'id': '2-1',
      'name': 'Caps',
      'story': 'Rain is coming.',
      'chapter': 2,
      'map': ['o.'],
      'storage': [
        [0, 0],
      ],
      'queen': [0, 0],
      'workers': 1,
      'objectives': [
        {'kind': 'survive', 'seconds': 30},
      ],
      'predators': [
        {
          'spawn': [1, 0],
          'atSeconds': 90,
        },
      ],
      'flood': {'atSeconds': 60, 'durationSeconds': 20},
      'starveSeconds': 40,
    });
    await t.pumpWidget(_wrap(BriefingCard(level: level, onStart: () {})));
    expect(find.text('"Rain is coming."'), findsOneWidget);
    expect(find.byKey(const Key('briefing_intro')), findsOneWidget);
    expect(find.text('Chapter 2 · Mushroom Forest'), findsOneWidget);
    expect(find.text(queenName), findsOneWidget);
    expect(BriefingCard.dangers(level), hasLength(3));
    expect(find.byKey(const Key('briefing_danger_2')), findsOneWidget);
    expect(find.textContaining('A spider attacks after 90s'), findsOneWidget);
    expect(BriefingCard.dangers(level).map((d) => d.portrait), [
      'spider',
      null,
      'food',
    ]);
    expect(BriefingCard.cast(level), [('worker', 1), ('spider', 1)]);
    expect(find.byKey(const Key('briefing_cast_spider')), findsOneWidget);
  });

  testWidgets('a mid-chapter level has no intro and no dangers', (t) async {
    await t.pumpWidget(_wrap(BriefingCard(level: _level, onStart: () {})));
    expect(find.byKey(const Key('briefing_intro')), findsNothing);
    expect(find.byKey(const Key('briefing_story')), findsNothing);
    expect(find.text('Watch out'), findsNothing);
    expect(find.byKey(const Key('briefing_cast_worker')), findsOneWidget);
    expect(find.byKey(const Key('briefing_cast_spider')), findsNothing);
  });

  test('briefing goals show the resource, room or insect they name', () {
    String? art(Map<String, Object?> json) =>
        BriefingLine.goal(Objective.fromJson(json)).portrait;
    expect(
      art({'kind': 'collect', 'resource': 'leaves', 'amount': 5}),
      'leaves',
    );
    expect(art({'kind': 'build', 'structure': 'queenChamber'}), 'queenChamber');
    expect(art({'kind': 'population', 'count': 8}), 'worker');
    expect(art({'kind': 'repel', 'count': 1}), 'spider');
    expect(art({'kind': 'survive', 'seconds': 60}), isNull);
    expect(
      BriefingLine.goal(
        Objective.fromJson(const {'kind': 'survive', 'seconds': 60}),
      ).glyph,
      HudGlyph.clock,
    );
  });

  testWidgets('a briefing line without a portrait paints its glyph', (t) async {
    await t.pumpWidget(
      _wrap(const BriefingLine('Rain', glyph: HudGlyph.seal).art()),
    );
    expect(findGlyph(HudGlyph.seal), findsOneWidget);
  });

  test('every briefing portrait id has an asset', () {
    final ids = {
      for (final r in ResourceType.values) r.name,
      for (final s in StructureType.values) s.name,
      'worker',
      'spider',
    };
    for (final id in ids) {
      expect(File(Portrait.path(id)).existsSync(), isTrue, reason: id);
    }
  });

  testWidgets('advice banner: hidden without advice, text with it', (t) async {
    await t.pumpWidget(_wrap(const AdviceBanner(advice: null)));
    expect(find.byKey(const Key('advice_text')), findsNothing);
    for (final kind in AdviceKind.values) {
      await t.pumpWidget(
        _wrap(AdviceBanner(advice: Advice(kind, 'Do ${kind.name}'))),
      );
      await t.pumpAndSettle();
      expect(find.text('Do ${kind.name}'), findsOneWidget);
      expect(
        findGlyph(switch (kind) {
          AdviceKind.danger => HudGlyph.warning,
          AdviceKind.warning => HudGlyph.clock,
          AdviceKind.goal => HudGlyph.flag,
        }),
        findsOneWidget,
      );
    }
  });
}
