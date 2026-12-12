import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/audio/sound_cues.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart';
import 'package:material_ui/material_ui.dart';

WorkerView _w(int id, {ResourceType? carrying}) => WorkerView(
  id: id,
  x: 0,
  y: 0,
  nextX: 0,
  nextY: 0,
  state: WorkerState.idle,
  carrying: carrying,
);

SimSnapshot _snap({
  int tick = 1,
  Inventory inventory = Inventory.empty,
  List<WorkerView>? workers,
  List<GridPos> digs = const [],
  List<StructureView> structures = const [],
  List<PredatorView> predators = const [],
  GridPos? guard,
}) => SimSnapshot(
  tick: tick,
  inventory: inventory,
  workers: workers ?? [_w(0), _w(1)],
  nodeAmounts: const {},
  digOrders: digs,
  structures: structures,
  predators: predators,
  guardEntrance: guard,
);

void main() {
  test('quiet tick, no cues', () {
    expect(soundCues(_snap(), _snap(tick: 2)), isEmpty);
  });

  test('each event maps to its sound', () {
    final before = _snap(
      digs: const [GridPos(1, 1)],
      structures: const [
        StructureView(
          id: 1,
          type: StructureType.nursery,
          origin: GridPos(0, 0),
          progress: 0.5,
          dug: true,
        ),
      ],
    );
    final after = _snap(
      tick: 2,
      inventory: Inventory.of(const {ResourceType.food: 2}),
      structures: const [
        StructureView(
          id: 1,
          type: StructureType.nursery,
          origin: GridPos(0, 0),
          progress: 1,
          dug: true,
        ),
      ],
      predators: const [
        PredatorView(
          id: 1,
          x: 0,
          y: 0,
          nextX: 0,
          nextY: 0,
          state: PredatorState.approaching,
          health: 1,
        ),
      ],
    );
    expect(soundCues(before, after), {
      Sfx.deliver,
      Sfx.dig,
      Sfx.buildDone,
      Sfx.spider,
    });
  });

  test('a ping when the guard post opens, once', () {
    const door = GridPos(4, 2);
    expect(soundCues(_snap(), _snap(tick: 2, guard: door)), {Sfx.pulse});
    expect(soundCues(_snap(guard: door), _snap(tick: 2, guard: door)), isEmpty);
  });

  test('pickups, hatches and bites', () {
    expect(
      soundCues(
        _snap(),
        _snap(
          workers: [
            _w(0, carrying: ResourceType.wood),
            _w(1),
          ],
        ),
      ),
      {Sfx.pickup},
    );
    expect(soundCues(_snap(), _snap(workers: [_w(0), _w(1), _w(2)])), {
      Sfx.hatch,
    });
    expect(soundCues(_snap(), _snap(workers: [_w(0)])), {Sfx.bite});
  });

  test('the fake honours settings', () {
    final audio = FakeAudioService()
      ..configure(music: true, sfx: false, vibration: false)
      ..play(Sfx.tap)
      ..vibrate();
    expect(audio.played, isEmpty);
    expect(audio.vibrations, 0);
    audio
      ..configure(music: true, sfx: true, vibration: true)
      ..play(Sfx.tap)
      ..vibrate();
    expect(audio.played, [Sfx.tap]);
    expect(audio.vibrations, 1);
  });

  testWidgets('app starts calm music and applies sound settings', (t) async {
    final audio = FakeAudioService();
    final store = MemoryBlobStore()..blobs['settings'] = '{"sfx": false}';
    await t.pumpWidget(
      App(store: store, levels: FakeLevelRepository([]), audio: audio),
    );
    await t.pump();
    expect(audio.tracks.first, MusicTrack.colony);
    expect(audio.sfxOn, isFalse);
    expect(find.byKey(const Key('menu_play')), findsOneWidget);
  });
}
