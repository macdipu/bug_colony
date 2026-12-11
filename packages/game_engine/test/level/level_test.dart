import 'dart:convert';
import 'dart:io';

import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// Shipped levels live in the app's assets; tests run from the package dir.
final levelDir = Directory('../../assets/levels');

LevelDefinition minimal({
  List<String>? map,
  Map<String, Object?> extra = const {},
}) => LevelDefinition.fromJson({
  'id': 't',
  'name': 'Test',
  'chapter': 1,
  'map': map ?? ['oo..', '####'],
  'storage': [
    [0, 0],
  ],
  'workers': 2,
  'nodes': [
    {
      'type': 'food',
      'pos': [3, 0],
      'amount': 10,
    },
  ],
  'objectives': [
    {'kind': 'collect', 'resource': 'food', 'amount': 6},
  ],
  ...extra,
});

/// Plays a level headless: applies its solution, then runs with default
/// priorities until it ends or [maxSeconds] pass.
LevelOutcome play(LevelDefinition level, {int maxSeconds = 900}) {
  final session = LevelSession(level);
  final pending = [...level.solution]
    ..sort((a, b) => a.atSeconds.compareTo(b.atSeconds));
  for (var t = 0; t < maxSeconds * 10; t++) {
    while (pending.isNotEmpty &&
        pending.first.atSeconds <= session.simulation.seconds) {
      final c = pending.removeAt(0);
      expect(c.applyTo(session.simulation), isTrue, reason: 'step ${c.at}');
    }
    session.advance(0.1);
    if (session.outcome is! LevelRunning) break;
  }
  return session.outcome;
}

void main() {
  group('parsing', () {
    test('reads every field', () {
      final l = minimal(
        extra: {
          'environment': 'mushroom_forest',
          'inventory': {'wood': 3},
          'structures': ['nursery'],
          'optional': [
            {'kind': 'build', 'structure': 'nursery'},
            {'kind': 'survive', 'seconds': 30},
          ],
          'timeLimitSeconds': 100,
          'parSeconds': 60,
          'rewardAmber': 2,
          'hints': ['hi'],
          'seed': 9,
          'solution': [
            {
              'at': [1, 1],
            },
            {
              'place': 'nursery',
              'at': [0, 1],
            },
          ],
        },
      );
      expect(l.environment, 'mushroom_forest');
      expect(l.inventory[ResourceType.wood], 3);
      expect(l.structures, {StructureType.nursery});
      expect(l.optional, const [
        BuildObjective(StructureType.nursery, 1),
        SurviveObjective(30),
      ]);
      expect(l.timeLimitSeconds, 100);
      expect(l.parSeconds, 60);
      expect(l.rewardAmber, 2);
      expect(l.hints, ['hi']);
      expect(l.seed, 9);
      expect(l.solution[0].structure, isNull);
      expect(l.solution[1].structure, StructureType.nursery);
      expect(validateLevel(l), isEmpty);
    });

    test('parse() reads JSON text and unknown objective kinds fail', () {
      final l = LevelDefinition.parse(
        '{"id":"a","name":"A","chapter":1,"map":["o."],"storage":[[0,0]],'
        '"workers":1,"objectives":[{"kind":"survive","seconds":5}]}',
      );
      expect(l.objectives.single, const SurviveObjective(5));
      expect(
        () => Objective.fromJson(const {'kind': 'dance'}),
        throwsFormatException,
      );
    });

    test('objective labels read well', () {
      expect(
        const CollectObjective(ResourceType.food, 30).label,
        'Collect 30 food',
      );
      expect(
        const BuildObjective(StructureType.nursery, 1).label,
        'Build a nursery',
      );
      expect(
        const BuildObjective(StructureType.storage, 2).label,
        'Build 2 storage rooms',
      );
      expect(const SurviveObjective(60).label, 'Survive 60s');
      expect(const ObjectiveProgress(3, 0).fraction, 1);
    });
  });

  group('validation', () {
    test('catches designer mistakes', () {
      final bad = LevelDefinition.fromJson({
        'id': 'bad',
        'name': 'Bad',
        'chapter': 1,
        'map': ['o..#', '####'],
        'storage': [
          [1, 0],
          [9, 9],
        ],
        'workers': 0,
        'inventory': {'amber': 1},
        'nodes': [
          {
            'type': 'food',
            'pos': [3, 0],
            'amount': 0,
          },
          {
            'type': 'wood',
            'pos': [9, 9],
            'amount': 5,
          },
        ],
        'objectives': [
          {'kind': 'collect', 'resource': 'food', 'amount': 50},
          {'kind': 'build', 'structure': 'barracks'},
          {'kind': 'survive', 'seconds': 500},
        ],
        'timeLimitSeconds': 100,
        'parSeconds': 200,
      });
      final errors = validateLevel(bad).join('\n');
      expect(errors, contains('workers must be at least 1'));
      expect(errors, contains('storage (1, 0) is surface'));
      expect(errors, contains('storage (9, 9) is outside'));
      expect(errors, contains('node 1: amount must be positive'));
      expect(errors, contains('node 1 at (3, 0) sits on soil'));
      expect(errors, contains('node 2 at (9, 9) is outside'));
      expect(errors, contains('needs 50 food, map has 0'));
      expect(errors, contains('barracks is not buildable'));
      expect(errors, contains('longer than the time limit'));
      expect(errors, contains('parSeconds (200)'));
      expect(errors, contains('amber is reward-only'));
    });

    test('ragged maps, empty storage and unreachable nodes', () {
      expect(
        validateLevel(minimal(map: ['oo..', '###'])).single,
        startsWith('map:'),
      );
      final cut = minimal(map: ['ooR.', 'RRRR']);
      expect(validateLevel(cut).join(), contains('cannot reach storage'));
      final noGoals = LevelDefinition.fromJson({
        'id': 'n',
        'name': 'N',
        'chapter': 1,
        'map': ['.'],
        'storage': <Object>[],
        'workers': 1,
        'objectives': <Object>[],
      });
      expect(validateLevel(noGoals), hasLength(2));
    });
  });

  group('session', () {
    test('wins with stars when goals are met', () {
      final outcome = play(minimal());
      expect(outcome, isA<LevelWon>());
      expect((outcome as LevelWon).stars, 3);
    });

    test('loses when time runs out', () {
      final l = minimal(
        extra: {
          'objectives': [
            {'kind': 'survive', 'seconds': 50},
          ],
          'timeLimitSeconds': 20,
        },
      );
      // The validator would flag this; the rules still behave.
      expect(play(l), const LevelLost(LossReason.timeUp));
    });

    test('stops advancing once over', () {
      final session = LevelSession(minimal());
      while (session.outcome is LevelRunning) {
        session.advance(0.1);
      }
      expect(session.advance(1), 0);
      expect(session.primary.single.done, isTrue);
      expect(session.optional, isEmpty);
    });

    test('star rules', () {
      expect(starsFor(optionalDone: false, seconds: 100, parSeconds: 50), 1);
      expect(starsFor(optionalDone: true, seconds: 100, parSeconds: 50), 2);
      expect(starsFor(optionalDone: true, seconds: 40, parSeconds: 50), 3);
      expect(starsFor(optionalDone: false, seconds: 40, parSeconds: null), 2);
    });
  });

  test('levels only allow the rooms they list', () {
    final sim = minimal(
      map: ['oo..', '####', '####'],
      extra: {
        'inventory': {'food': 50, 'wood': 50, 'leaves': 50},
        'structures': ['nursery'],
      },
    ).createSimulation();
    expect(
      sim.checkPlacement(StructureType.barracks, const GridPos(0, 1)),
      contains(PlacementIssue.notAvailable),
    );
    expect(
      sim.checkPlacement(StructureType.nursery, const GridPos(0, 1)),
      isNot(contains(PlacementIssue.notAvailable)),
    );
  });

  group('shipped levels', () {
    final files = levelDir.existsSync()
        ? (levelDir
              .listSync()
              .whereType<File>()
              .where(
                (f) =>
                    f.path.endsWith('.json') && !f.path.endsWith('index.json'),
              )
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path)))
        : <File>[];

    test('the folder has levels', () => expect(files, isNotEmpty));

    test('index.json lists every level file exactly once', () {
      final index =
          jsonDecode(File('${levelDir.path}/index.json').readAsStringSync())
              as Map<String, Object?>;
      final ids = (index['levels']! as List<Object?>).cast<String>();
      expect(ids.toSet(), hasLength(ids.length), reason: 'duplicate ids');
      expect(ids.toSet(), {
        for (final f in files) f.uri.pathSegments.last.replaceAll('.json', ''),
      });
    });

    for (final f in files) {
      final name = f.uri.pathSegments.last;
      test('$name is valid and winnable without ads or upgrades', () {
        final level = LevelDefinition.parse(f.readAsStringSync());
        expect('${level.id}.json', name, reason: 'file name must match id');
        expect(validateLevel(level), isEmpty);
        expect(level.story, isNotEmpty, reason: 'every level tells its story');
        final outcome = play(level, maxSeconds: level.timeLimitSeconds ?? 900);
        expect(outcome, isA<LevelWon>(), reason: '$name was not won');
      });
    }
  });
}
