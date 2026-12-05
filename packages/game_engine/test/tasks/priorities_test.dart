import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  test('must sum to 100 and not be negative', () {
    expect(
      () => Priorities(const {TaskCategory.gather: 60}),
      throwsArgumentError,
    );
    expect(
      () => Priorities(const {
        TaskCategory.gather: 110,
        TaskCategory.defend: -10,
      }),
      throwsArgumentError,
    );
    expect(Priorities.standard()[TaskCategory.gather], 50);
    expect(Priorities.standard()[TaskCategory.explore], 0);
  });

  test('split always adds up and follows shares', () {
    final p = Priorities.standard();
    final all = TaskCategory.values.toSet();
    for (var n = 0; n < 40; n++) {
      final s = p.split(n, all);
      expect(s.values.fold(0, (a, b) => a + b), n);
    }
    final ten = p.split(10, all);
    expect(ten[TaskCategory.gather], 5);
    expect(ten[TaskCategory.construct], 3);
    expect(ten[TaskCategory.defend], 1);
    expect(ten[TaskCategory.nursery], 1);
  });

  test('inactive categories hand their share to active ones', () {
    final s = Priorities.standard().split(7, {TaskCategory.gather});
    expect(s[TaskCategory.gather], 7);
    expect(s[TaskCategory.construct], 0);
  });

  test('zero share on every active category shares equally', () {
    final p = Priorities(const {TaskCategory.defend: 100});
    final s = p.split(4, {TaskCategory.gather, TaskCategory.construct});
    expect(s[TaskCategory.gather], 2);
    expect(s[TaskCategory.construct], 2);
  });

  test('no workers or no work gives zeros', () {
    final p = Priorities.standard();
    expect(
      p.split(0, {TaskCategory.gather}).values.every((v) => v == 0),
      isTrue,
    );
    expect(p.split(5, {}).values.every((v) => v == 0), isTrue);
  });
}
