import 'package:bloc_test/bloc_test.dart';
import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:bug_colony/features/settings/cubit/settings_cubit.dart';
import 'package:bug_colony/features/settings/data/game_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('JSON round-trip; bad values fall back to defaults', () {
    const s = GameSettings(music: false, speed: 2);
    expect(GameSettings.fromJson(s.toJson()), s);
    expect(
      GameSettings.fromJson(const {'speed': 7, 'sfx': 'yes'}),
      const GameSettings(),
    );
  });

  group('SettingsCubit', () {
    late MemoryBlobStore store;
    setUp(() => store = MemoryBlobStore());

    blocTest<SettingsCubit, GameSettings>(
      'saves on change only',
      build: () => SettingsCubit(store),
      act: (c) async {
        await c.update(const GameSettings(sfx: false));
        await c.update(const GameSettings(sfx: false));
      },
      expect: () => [const GameSettings(sfx: false)],
      verify: (_) => expect(store.writes, 1),
    );

    blocTest<SettingsCubit, GameSettings>(
      'loads saved settings and ignores damaged ones',
      setUp: () => store.blobs['settings'] = '{"vibration": false}',
      build: () => SettingsCubit(store),
      act: (c) async {
        await c.load();
        store.blobs['settings'] = 'oops';
        await c.load();
      },
      expect: () => [const GameSettings(vibration: false)],
    );

    blocTest<SettingsCubit, GameSettings>(
      'nothing saved: stays default',
      build: () => SettingsCubit(store),
      act: (c) => c.load(),
      expect: () => <GameSettings>[],
    );
  });

  testWidgets('menu opens settings; toggles and speed persist', (t) async {
    final store = MemoryBlobStore();
    await t.pumpWidget(
      App(
        store: store,
        levels: FakeLevelRepository([]),
        audio: FakeAudioService(),
      ),
    );
    await t.tap(find.byKey(const Key('menu_settings')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('settings_music')));
    await t.pump();
    await t.tap(find.text('2x'));
    await t.pump();
    expect(store.blobs['settings'], contains('"music":false'));
    expect(store.blobs['settings'], contains('"speed":2.0'));
    // The label toggles too, like the old list tile.
    await t.tap(find.text('Sound effects'));
    await t.pump();
    expect(store.blobs['settings'], contains('"sfx":false'));
  });
}
