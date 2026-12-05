// Times simulation ticks on a large busy colony (M2.3 perf check).
//   bash scripts/dart.sh run packages/game_engine/tool/bench.dart
import 'dart:io';

import 'package:game_engine/game_engine.dart';

void main() {
  final rows = [
    '................................',
    '................................',
    for (var y = 0; y < 4; y++) '###t########t########t##########',
    'ooootttttttttttttttttttttttttttt',
    'oooo####t#########t#########t###',
    'oooo####t#########t#########t###',
    for (var y = 0; y < 5; y++) '########t#########t#########t###',
    '########tttttttttttttttttttttttt',
  ];
  final level = LevelDefinition.fromJson({
    'id': 'bench',
    'name': 'Bench',
    'chapter': 0,
    'map': rows,
    'storage': [
      for (var y = 6; y <= 8; y++)
        for (var x = 0; x <= 3; x++) [x, y],
    ],
    'workers': 80,
    'nodes': [
      for (final (x, y) in [(5, 0), (20, 1), (30, 0), (31, 16), (15, 16)])
        {
          'type': 'food',
          'pos': [x, y],
          'amount': 100000,
          'maxGatherers': 20,
        },
    ],
    'objectives': [
      {'kind': 'survive', 'seconds': 9999},
    ],
  });
  final sim = level.createSimulation();
  for (var i = 0; i < 200; i++) {
    sim.step();
  }
  final watch = Stopwatch()..start();
  const ticks = 2000;
  for (var i = 0; i < ticks; i++) {
    sim.step();
  }
  watch.stop();
  final us = watch.elapsedMicroseconds / ticks;
  stdout.writeln(
    '80 workers: ${us.toStringAsFixed(0)} us/tick '
    '(budget at 10 Hz on a phone: well under 2000 us), '
    'delivered ${sim.collected.total}',
  );
}
