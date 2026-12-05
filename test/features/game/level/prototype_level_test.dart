import 'package:bug_colony/features/game/level/prototype_level.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';

void main() {
  test('the sandbox is a valid level', () {
    expect(validateLevel(PrototypeLevel.definition()), isEmpty);
  });

  test('sessions honour the worker count and never end early', () {
    final session = PrototypeLevel.session(workers: 20);
    expect(session.simulation.workerCount, 20);
    for (var i = 0; i < 600; i++) {
      session.advance(0.1);
    }
    expect(session.outcome, isA<LevelRunning>());
    expect(session.simulation.inventory.total, greaterThan(0));
  });
}
