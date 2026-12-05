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

/// Pumps real frames until [finder] shows or [timeout] passes.
Future<void> pumpUntil(
  WidgetTester t,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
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
    await t.tap(find.byKey(const Key('menu_play')));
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
    await t.tap(find.byKey(const Key('menu_play')));
    final card = find.byKey(const Key('level_1-5'));
    await pumpUntil(t, card);
    await t.ensureVisible(card);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(card);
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
}
