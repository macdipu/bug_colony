import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  test('same seed gives the same sequence', () {
    final a = Rng(42);
    final b = Rng(42);
    expect(
      List.generate(20, (_) => a.nextInt(1000)),
      List.generate(20, (_) => b.nextInt(1000)),
    );
  });

  test('known first values pin the algorithm across platforms', () {
    final r = Rng(1);
    expect([r.nextInt(1 << 30), r.nextInt(1 << 30)], [270369, 67634689]);
  });

  test('ranges and zero seed', () {
    final r = Rng(0);
    for (var i = 0; i < 1000; i++) {
      expect(r.nextInt(7), inInclusiveRange(0, 6));
      final d = r.nextDouble();
      expect(d >= 0 && d < 1, isTrue);
    }
    expect(() => r.nextInt(0), throwsArgumentError);
    final bools = {for (var i = 0; i < 50; i++) r.nextBool()};
    expect(bools, {true, false});
  });
}
