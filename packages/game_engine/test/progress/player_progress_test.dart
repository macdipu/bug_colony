import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  const ids = ['1-1', '1-2', '1-3'];

  test('only the first level starts unlocked', () {
    const p = PlayerProgress();
    expect(p.isUnlocked(ids, 0), isTrue);
    expect(p.isUnlocked(ids, 1), isFalse);
    expect(p.totalStars, 0);
  });

  test('a win unlocks the next level and keeps the best stars', () {
    final p = const PlayerProgress()
        .recordWin('1-1', 2, rewardAmber: 1)
        .recordWin('1-1', 1, rewardAmber: 1)
        .recordWin('1-1', 3, rewardAmber: 1);
    expect(p.starsFor('1-1'), 3);
    expect(p.amber, 1, reason: 'reward only on the first win');
    expect(p.isUnlocked(ids, 1), isTrue);
    expect(p.isUnlocked(ids, 2), isFalse);
    expect(p.isUnlocked(ids, 3), isFalse, reason: 'past the end');
  });

  test('round-trips through JSON', () {
    final p = const PlayerProgress().recordWin('1-1', 2, rewardAmber: 2);
    expect(PlayerProgress.fromJson(p.toJson()), p);
  });

  test('rejects unknown versions and cleans bad values', () {
    expect(
      () => PlayerProgress.fromJson(const {'version': 99}),
      throwsFormatException,
    );
    expect(() => PlayerProgress.fromJson(const {}), throwsFormatException);
    final p = PlayerProgress.fromJson(const {
      'version': 1,
      'bestStars': {'a': 7, 'b': 'x'},
      'amber': -5,
    });
    expect(p.bestStars, {'a': 3});
    expect(p.amber, 0);
  });
}
