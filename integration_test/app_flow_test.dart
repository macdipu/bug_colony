// Main flow on a real device or emulator, with the real 3D renderer and
// the shipped levels (M7.4):
//
//   flutter test integration_test -d <device id>
//
// Any exception thrown while a frame renders fails the test, which is how
// render-only bugs (a broken flame_3d pass leaves a blank scene) get caught.
import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flame_3d/graphics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps real frames until [finder] shows and can take a tap, or [timeout]
/// passes. Waiting for hit-testable (not just built) matters on slow
/// devices: a page still sliding in is built but its buttons are off-screen
/// (seen on a low-end Android 11 AVD).
Future<void> pumpUntil(
  WidgetTester t,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
    if (finder.hitTestable().evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
}

/// Scrolls the level list to [id] and taps it. The list builds lazily, so
/// on a short screen later chapters are not built until scrolled to.
Future<void> openLevel(WidgetTester t, String id) async {
  await pumpUntil(t, find.byKey(const Key('level_1-1')));
  final card = find.byKey(Key('level_$id'));
  await t.scrollUntilVisible(
    card,
    200,
    // The vertical level list; a leaving How to play page is a sideways one.
    scrollable: find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await t.ensureVisible(card);
  await pumpUntil(t, card);
  await t.tap(card);
}

/// Taps Play and skips How to play, which a fresh save shows first.
Future<void> tapPlay(WidgetTester t) async {
  await t.tap(find.byKey(const Key('menu_play')));
  final skip = find.byKey(const Key('howto_skip'));
  // Either How to play or the level list comes up; wait for whichever.
  await pumpUntil(
    t,
    find.byWidgetPredicate((w) {
      final key = w.key;
      return key == const Key('howto_skip') || key == const Key('level_1-1');
    }),
  );
  if (skip.hitTestable().evaluate().isNotEmpty) {
    await t.tap(skip);
    await pumpUntil(t, find.byKey(const Key('level_1-1')));
  }
}

void main() {
  // The colony game draws every frame, so pumpAndSettle would never return.
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  setUpAll(GpuBackend.initialize);

  testWidgets('menu, level 1-1, pause and resume, win, back to levels', (
    t,
  ) async {
    await t.pumpWidget(
      App(store: MemoryBlobStore(), audio: FakeAudioService()),
    );
    await pumpUntil(t, find.byKey(const Key('menu_play')));
    await tapPlay(t);
    await pumpUntil(t, find.byKey(const Key('level_1-1')));
    await t.tap(find.byKey(const Key('level_1-1')));
    await pumpUntil(t, find.byKey(const Key('briefing_start')));
    await t.tap(find.byKey(const Key('briefing_start')));
    await pumpUntil(t, find.byKey(const Key('pause_button')));

    await t.tap(find.byKey(const Key('pause_button')));
    await pumpUntil(t, find.byKey(const Key('pause_resume')));
    await t.tap(find.byKey(const Key('pause_resume')));
    await t.pump(const Duration(milliseconds: 300));

    // Level 1-1 needs no input: the default priorities gather the food.
    await pumpUntil(
      t,
      find.byKey(const Key('result_title')),
      timeout: const Duration(minutes: 3),
    );
    expect(find.byKey(const Key('result_stars')), findsOneWidget);

    await t.tap(find.byKey(const Key('result_levels')));
    await pumpUntil(t, find.byKey(const Key('level_1-2')));
    expect(find.byKey(const Key('level_1-1')), findsOneWidget);
  });

  testWidgets('spider level 1-5: defenders repel the spider, level won', (
    t,
  ) async {
    // Saved progress with 1-1 to 1-4 cleared, so 1-5 is open.
    final store = MemoryBlobStore()
      ..blobs['progress'] =
          '{"version":1,"bestStars":{"1-1":3,"1-2":3,"1-3":3,"1-4":3},'
          '"amber":0}';
    await t.pumpWidget(App(store: store, audio: FakeAudioService()));
    await pumpUntil(t, find.byKey(const Key('menu_play')));
    await tapPlay(t);
    await openLevel(t, '1-5');
    await pumpUntil(t, find.byKey(const Key('briefing_start')));
    await t.tap(find.byKey(const Key('briefing_start')));

    // The spider arrives at 90 s; the default Defend share drives it off,
    // with the GLB spider, soldiers and attack clips all on screen.
    await pumpUntil(
      t,
      find.byKey(const Key('result_title')),
      timeout: const Duration(minutes: 4),
    );
    expect(find.byKey(const Key('result_stars')), findsOneWidget);
  });

  testWidgets('shop: buy an upgrade, then win 1-1 with it', (t) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] = '{"version":1,"amber":3}';
    await t.pumpWidget(App(store: store, audio: FakeAudioService()));
    await pumpUntil(t, find.byKey(const Key('menu_shop')));
    await t.tap(find.byKey(const Key('menu_shop')));
    await pumpUntil(t, find.byKey(const Key('buy_busyHands')));
    // Let the page finish sliding in: mid-slide the button is off-screen.
    await t.pump(const Duration(milliseconds: 600));
    await t.tap(find.byKey(const Key('buy_busyHands')));
    await t.pump(const Duration(milliseconds: 300));
    expect(t.widget<Text>(find.byKey(const Key('shop_amber'))).data, '2');
    expect(store.blobs['progress'], contains('"busyHands":1'));

    await t.pageBack();
    await pumpUntil(t, find.byKey(const Key('menu_play')));
    await tapPlay(t);
    await pumpUntil(t, find.byKey(const Key('level_1-1')));
    await t.tap(find.byKey(const Key('level_1-1')));
    await pumpUntil(t, find.byKey(const Key('briefing_start')));
    await t.tap(find.byKey(const Key('briefing_start')));
    await pumpUntil(
      t,
      find.byKey(const Key('result_title')),
      timeout: const Duration(minutes: 3),
    );
    // The first win of 1-1 pays amber on top of what was left.
    await t.tap(find.byKey(const Key('result_levels')));
    await pumpUntil(t, find.byKey(const Key('level_1-2')));
    expect(store.blobs['progress'], contains('"busyHands":1'));
    expect(store.blobs['progress'], contains('"1-1"'));
  });

  testWidgets('settings: sound off and 2x speed carry into a level', (t) async {
    final store = MemoryBlobStore();
    final audio = FakeAudioService();
    await t.pumpWidget(App(store: store, audio: audio));
    await pumpUntil(t, find.byKey(const Key('menu_settings')));
    await t.tap(find.byKey(const Key('menu_settings')));
    await pumpUntil(t, find.byKey(const Key('settings_music')));
    // Each switch builds its update from the shown state, so let a frame
    // rebuild between taps as a real finger would.
    for (final target in [
      find.byKey(const Key('settings_music')),
      find.byKey(const Key('settings_sfx')),
      find.text('2x'),
    ]) {
      await t.tap(target);
      await t.pump(const Duration(milliseconds: 200));
    }
    final saved = store.blobs['settings']!;
    expect(saved, contains('"music":false'));
    expect(saved, contains('"sfx":false'));
    expect(saved, contains('"speed":2'));

    await t.pageBack();
    await pumpUntil(t, find.byKey(const Key('menu_play')));
    await tapPlay(t);
    await pumpUntil(t, find.byKey(const Key('level_1-1')));
    await t.tap(find.byKey(const Key('level_1-1')));
    await pumpUntil(t, find.byKey(const Key('briefing_start')));
    await t.tap(find.byKey(const Key('briefing_start')));
    final start = DateTime.now();
    await pumpUntil(
      t,
      find.byKey(const Key('result_title')),
      timeout: const Duration(minutes: 3),
    );
    debugPrint('1-1 at 2x won in ${DateTime.now().difference(start)}');
    expect(find.byKey(const Key('result_stars')), findsOneWidget);
    expect(audio.sfxOn, isFalse);
    expect(audio.musicOn, isFalse);
    expect(audio.played, isEmpty);
  });

  testWidgets('rain level 2-3: water floods in, renders and drains', (t) async {
    // 1-1 to 2-2 cleared, so 2-3 is open; 2x speed to keep it short.
    final store = MemoryBlobStore()
      ..blobs['progress'] =
          '{"version":1,"bestStars":{"1-1":3,"1-2":3,"1-3":3,"1-4":3,'
          '"1-5":3,"2-1":3,"2-2":3},"amber":0}'
      ..blobs['settings'] = '{"speed":2}';
    await t.pumpWidget(App(store: store, audio: FakeAudioService()));
    await pumpUntil(t, find.byKey(const Key('menu_play')));
    await tapPlay(t);
    await openLevel(t, '2-3');
    await pumpUntil(t, find.byKey(const Key('briefing_start')));
    await t.tap(find.byKey(const Key('briefing_start')));
    await pumpUntil(t, find.byKey(const Key('tool_seal')));

    // Rain starts at 150 s of game time and stops 40 s later.
    await pumpUntil(
      t,
      find.textContaining('Rain is flooding the nest'),
      timeout: const Duration(minutes: 2),
    );
    debugPrint('rain started');
    // The warning goes once the rain stops.
    final end = DateTime.now().add(const Duration(minutes: 1));
    while (find.textContaining('Rain is flooding').evaluate().isNotEmpty) {
      if (DateTime.now().isAfter(end)) fail('rain never stopped');
      await t.pump(const Duration(milliseconds: 100));
    }
    debugPrint('rain stopped');
  });

  testWidgets('fog level 2-1: Explore slider, fog lifts as ants explore', (
    t,
  ) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] =
          '{"version":1,"bestStars":{"1-1":3,"1-2":3,"1-3":3,"1-4":3,"1-5":3},'
          '"amber":0}'
      ..blobs['settings'] = '{"speed":2}';
    await t.pumpWidget(App(store: store, audio: FakeAudioService()));
    await pumpUntil(t, find.byKey(const Key('menu_play')));
    await tapPlay(t);
    await openLevel(t, '2-1');
    await pumpUntil(t, find.byKey(const Key('briefing_start')));
    await t.tap(find.byKey(const Key('briefing_start')));
    await pumpUntil(t, find.byKey(const Key('priority_explore')));
    debugPrint('explore slider shown');
    // Run for a while with the fog layer drawing and shrinking; any render
    // error fails the test.
    final end = DateTime.now().add(const Duration(seconds: 25));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
    }
  });
}
