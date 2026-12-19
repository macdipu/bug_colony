// Designer tool: plays level files headless, like the shipped-level test,
// and prints how each went. Use it to tune balance:
//   bash scripts/dart.sh run packages/game_engine/tool/play_level.dart \
//       assets/levels/2-1.json
// or every level at once: ... play_level.dart assets/levels/*.json
import 'dart:io';

import 'package:game_engine/game_engine.dart';

void main(List<String> args) {
  for (final path in args) {
    // A glob over assets/levels also matches index.json, which is the pack
    // list, not a level.
    if (path.endsWith('index.json')) continue;
    final level = LevelDefinition.parse(File(path).readAsStringSync());
    final errors = validateLevel(level);
    if (errors.isNotEmpty) {
      stdout.writeln('${level.id}: INVALID $errors');
      continue;
    }
    final session = LevelSession(level);
    final pending = [...level.solution]
      ..sort((a, b) => a.atSeconds.compareTo(b.atSeconds));
    final maxTicks = (level.timeLimitSeconds ?? 900) * 10;
    for (var t = 0; t < maxTicks && session.outcome is LevelRunning; t++) {
      while (pending.isNotEmpty &&
          pending.first.atSeconds <= session.simulation.seconds) {
        final c = pending.removeAt(0);
        if (!c.applyTo(session.simulation)) {
          stdout.writeln('${level.id}: step refused at ${c.at}');
        }
      }
      session.advance(0.1);
    }
    final s = session.simulation;
    String progress(List<ObjectiveProgress> list) =>
        [for (final p in list) '${p.current}/${p.target}'].join(', ');
    final outcome = switch (session.outcome) {
      LevelWon(:final stars) => 'WON $stars*',
      LevelLost(:final reason) => 'LOST ${reason.name}',
      LevelRunning() => 'UNFINISHED',
    };
    stdout.writeln(
      '${level.id}: $outcome at ${s.seconds.toStringAsFixed(0)}s, '
      'workers ${s.workerCount}, food ${s.inventory[ResourceType.food]}, '
      'repelled ${s.predatorsRepelled}, goals [${progress(session.primary)}], '
      'bonus [${progress(session.optional)}]',
    );
  }
}
