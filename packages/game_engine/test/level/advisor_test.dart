import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Storage with the queen at top-left, tunnel to the surface, soil for
/// rooms; extra keys per test.
LevelSession session(
  List<Map<String, Object?>> objectives, {
  Map<String, Object?> extra = const {},
}) => LevelSession(
  LevelDefinition.fromJson({
    'id': 'a',
    'name': 'Advice',
    'chapter': 1,
    'map': ['......', 'ooot##', 'ooot##', '######', '######'],
    'storage': [
      [0, 1],
      [1, 1],
    ],
    'queen': [0, 2],
    'workers': 3,
    'inventory': {'food': 20, 'wood': 20, 'leaves': 20},
    'structures': ['nursery', 'barracks'],
    'nodes': [
      {
        'type': 'food',
        'pos': [5, 0],
        'amount': 100,
      },
    ],
    'objectives': objectives,
    ...extra,
  }),
);

void runTo(LevelSession s, double seconds) {
  while (s.simulation.seconds < seconds) {
    s.simulation.step();
  }
}

void main() {
  test('build goal: says how, then that ants are building', () {
    final s = session([
      {'kind': 'build', 'structure': 'nursery'},
    ]);
    final first = adviceFor(s)!;
    expect(first.kind, AdviceKind.goal);
    expect(first.text, contains('Pick Nursery'));
    expect(
      s.simulation.place(StructureType.nursery, const GridPos(1, 3)).ok,
      isTrue,
    );
    expect(adviceFor(s)!.text, contains('Ants are building the nursery'));
  });

  test('population goal asks for a nursery first', () {
    final s = session([
      {'kind': 'population', 'count': 9},
    ]);
    expect(adviceFor(s)!.text, contains('needs a nursery'));
    s.simulation.place(StructureType.nursery, const GridPos(1, 3));
    expect(adviceFor(s)!.text, contains('Larvae grow'));
  });

  test('collect and survive goals count down', () {
    expect(
      adviceFor(
        session([
          {'kind': 'collect', 'resource': 'food', 'amount': 12},
        ]),
      )!.text,
      contains('12 to go'),
    );
    expect(
      adviceFor(
        session([
          {'kind': 'survive', 'seconds': 60},
        ]),
      )!.text,
      contains('Hold out 60 more seconds'),
    );
  });

  test('a coming spider warns, an attacking one is danger', () {
    final s = session(
      [
        {'kind': 'repel', 'count': 1},
      ],
      extra: {
        'predators': [
          {
            'spawn': [5, 0],
            'atSeconds': 40,
          },
        ],
      },
    );
    expect(adviceFor(s)!.text, contains('Drive off the spider'));
    runTo(s, 15);
    final warn = adviceFor(s)!;
    expect(warn.kind, AdviceKind.warning);
    expect(warn.text, contains('A spider comes in 25s'));
    expect(warn.text, contains('tunnel'));
    runTo(s, 41);
    final danger = adviceFor(s)!;
    expect(danger.kind, AdviceKind.danger);
    expect(danger.text, contains('Keep Defend up'));
    s.simulation.priorities = Priorities(const {TaskCategory.gather: 100});
    expect(adviceFor(s)!.text, contains('Raise the Defend slider'));
  });

  test('rain warns before it starts and until a seal is ordered', () {
    final s = session(
      [
        {'kind': 'survive', 'seconds': 300},
      ],
      extra: {
        'flood': {'atSeconds': 40, 'durationSeconds': 30},
      },
    );
    expect(adviceFor(s)!.kind, AdviceKind.goal);
    runTo(s, 25);
    expect(adviceFor(s)!.text, contains('Rain in 15s'));
    runTo(s, 41);
    expect(adviceFor(s)!.kind, AdviceKind.danger);
    expect(adviceFor(s)!.text, contains('Pick Seal'));
  });

  test('rain advice stops once the player seals', () {
    final s = session(
      [
        {'kind': 'survive', 'seconds': 300},
      ],
      extra: {
        'flood': {'atSeconds': 40, 'durationSeconds': 30},
      },
    );
    expect(s.simulation.orderSeal(const GridPos(3, 2)).ok, isTrue);
    runTo(s, 25);
    expect(adviceFor(s)!.kind, AdviceKind.goal);
  });

  test('an empty food store is danger when a queen lives', () {
    final s = LevelSession(
      LevelDefinition.fromJson({
        'id': 'e',
        'name': 'Empty',
        'chapter': 1,
        'map': ['oo'],
        'storage': [
          [0, 0],
        ],
        'queen': [1, 0],
        'workers': 1,
        'objectives': [
          {'kind': 'survive', 'seconds': 300},
        ],
      }),
    );
    expect(adviceFor(s)!.text, contains('food store is empty'));
  });

  test('no advice once the level is over or all goals are done', () {
    final s = session([
      {'kind': 'survive', 'seconds': 1},
    ]);
    for (var i = 0; i < 30; i++) {
      s.advance(0.1);
    }
    expect(s.outcome, isA<LevelWon>());
    expect(adviceFor(s), isNull);
  });

  test('room names read well in goals', () {
    expect(StructureType.queenChamber.label, 'queen chamber');
    expect(
      const BuildObjective(StructureType.nursery, 2).label,
      'Build 2 nurseries',
    );
    for (final t in StructureType.values) {
      expect(t.plural, isNotEmpty);
    }
  });
  test('fog with Explore at zero: says to raise Explore', () {
    final s = session(
      [
        {'kind': 'build', 'structure': 'nursery'},
      ],
      extra: {
        'fog': {
          'radius': 2,
          'regions': [
            [4, 0, 5, 0],
          ],
        },
      },
    );
    s.simulation.priorities = Priorities(const {
      TaskCategory.gather: 60,
      TaskCategory.construct: 30,
      TaskCategory.defend: 10,
    });
    final a = adviceFor(s)!;
    expect(a.text, contains('Explore'));
  });
}
