// Not a regression test: walks the app and pauses on each store
// screenshot so a script can capture the screen (docs/store/listing.md):
//
//   bash scripts/store_shots.sh
//
// Each pause prints `SHOT <name>`; the script takes the screenshot then.
import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flame_3d/graphics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpUntil(
  WidgetTester t,
  Finder finder, {
  int seconds = 30,
}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Timed out waiting for $finder');
}

Future<void> shot(WidgetTester t, String name, {int seconds = 4}) async {
  // The capture script reads this line from the test output.
  // ignore: avoid_print
  print('SHOT $name');
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  setUpAll(GpuBackend.initialize);

  testWidgets('store screenshots', (t) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] =
          '{"version":1,"bestStars":{"1-1":3,"1-2":3,"1-3":3,"1-4":2,'
          '"1-5":3,"2-1":3,"2-2":2},"amber":7}'
      ..blobs['settings'] = '{"speed":2,"howToSeen":true}';
    await t.pumpWidget(App(store: store, audio: FakeAudioService()));
    await pumpUntil(t, find.byKey(const Key('menu_play')));
    await shot(t, '1_menu');

    await t.tap(find.byKey(const Key('menu_play')));
    final card = find.byKey(const Key('level_2-3'));
    await pumpUntil(t, find.byKey(const Key('level_1-1')));
    // The list builds lazily: on a short phone chapter 2 is not built yet.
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
    await shot(t, '2_levels');

    await t.tap(card);
    await pumpUntil(t, find.byKey(const Key('briefing_start')));
    await shot(t, '3_briefing');

    await t.tap(find.byKey(const Key('briefing_start')));
    await pumpUntil(t, find.byKey(const Key('tool_seal')));
    await shot(t, '4_game', seconds: 25);
    // Rain starts at 150 s of game time (2x speed).
    await pumpUntil(t, find.textContaining('Rain is flooding'), seconds: 150);
    await shot(t, '5_rain', seconds: 12);
  });
}
