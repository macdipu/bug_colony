import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  test('tiers cost 1, 2, 3 amber and stop at 3', () {
    expect(Upgrade.costAfter(0), 1);
    expect(Upgrade.costAfter(2), 3);
    expect(Upgrade.costAfter(3), isNull);
  });

  test('buying spends amber and refuses when short or maxed', () {
    var p = const PlayerProgress(amber: 6);
    for (var i = 0; i < 3; i++) {
      p = p.buy(Upgrade.strongJaws)!;
    }
    expect(p.tier(Upgrade.strongJaws), 3);
    expect(p.amber, 0);
    expect(p.buy(Upgrade.strongJaws), isNull, reason: 'maxed');
    expect(p.buy(Upgrade.busyHands), isNull, reason: 'no amber');
  });

  test('upgrades survive wins and JSON', () {
    final p = const PlayerProgress(
      amber: 1,
    ).buy(Upgrade.biggerColony)!.recordWin('1-1', 2, rewardAmber: 1);
    expect(p.tier(Upgrade.biggerColony), 1);
    expect(PlayerProgress.fromJson(p.toJson()), p);
    final odd = PlayerProgress.fromJson(const {
      'version': 1,
      'upgrades': {'strongJaws': 9, 'flying': 1, 'busyHands': 'x'},
    });
    expect(odd.upgrades, {Upgrade.strongJaws: 3});
  });

  test('applied upgrades change the simulation', () {
    const base = SimConfig();
    final c = applyUpgrades(base, const {
      Upgrade.strongJaws: 2,
      Upgrade.busyHands: 2,
      Upgrade.sharpMandibles: 1,
    });
    expect(c.carryCapacity, base.carryCapacity + 2);
    expect(c.gatherTicks, lessThan(base.gatherTicks));
    expect(c.digTicks, 14);
    expect(c.defenderDamage, 2);
    expect(applyUpgrades(base, const {}).carryCapacity, base.carryCapacity);
    expect(Upgrade.busyHands.title, 'Busy Hands');
  });

  test('a session starts with the bonus workers', () {
    final level = LevelDefinition.fromJson(const {
      'id': 'u',
      'name': 'U',
      'chapter': 1,
      'map': ['oo..'],
      'storage': [
        [0, 0],
      ],
      'workers': 2,
      'objectives': [
        {'kind': 'survive', 'seconds': 5},
      ],
    });
    final s = LevelSession(level, upgrades: const {Upgrade.biggerColony: 3});
    expect(s.simulation.workerCount, 5);
    expect(LevelSession(level).simulation.workerCount, 2);
  });
}
