import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:game_engine/game_engine.dart';

/// Which sounds a tick deserves, read from two consecutive snapshots.
/// Pure, so it is unit-tested without audio.
Set<Sfx> soundCues(SimSnapshot prev, SimSnapshot next) {
  final cues = <Sfx>{};
  if (next.inventory.total > prev.inventory.total) cues.add(Sfx.deliver);
  if (next.digOrders.length < prev.digOrders.length) cues.add(Sfx.dig);
  final done = prev.structures.where((s) => s.complete).length;
  if (next.structures.where((s) => s.complete).length > done) {
    cues.add(Sfx.buildDone);
  }
  final prevIds = {for (final w in prev.workers) w.id};
  final nextIds = {for (final w in next.workers) w.id};
  if (nextIds.difference(prevIds).isNotEmpty) cues.add(Sfx.hatch);
  if (prevIds.difference(nextIds).isNotEmpty) cues.add(Sfx.bite);
  // The guard post opens 30 s before a spider: a ping tells the player the
  // ants are rallying (M9.6).
  if (prev.guardEntrance == null && next.guardEntrance != null) {
    cues.add(Sfx.pulse);
  }
  final seen = {for (final p in prev.predators) p.id};
  if (next.predators.any((p) => !seen.contains(p.id))) cues.add(Sfx.spider);
  if (prev.workers.length == next.workers.length) {
    final carrying = {
      for (final w in prev.workers)
        if (w.carrying != null) w.id,
    };
    if (next.workers.any(
      (w) => w.carrying != null && !carrying.contains(w.id),
    )) {
      cues.add(Sfx.pickup);
    }
  }
  return cues;
}
