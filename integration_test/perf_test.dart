// Not a regression test: frame rate and draw calls in the sandbox at each
// ant preset (M7.1, M7.2). Run in profile mode on a device:
//
//   bash scripts/perf.sh [device id]
//
// Prints one `PERF <ants> ants: <fps> fps, <draws> draws` line per preset.
import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/game/widgets/prototype_hud.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flame_3d/graphics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> live(WidgetTester t, int seconds) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  setUpAll(GpuBackend.initialize);

  testWidgets('sandbox frame rate per ant preset', (t) async {
    final store = MemoryBlobStore()..blobs['settings'] = '{"howToSeen":true}';
    await t.pumpWidget(App(store: store, audio: FakeAudioService()));
    await live(t, 3);
    await t.tap(find.byKey(const Key('menu_play')));
    await live(t, 2);
    final sandbox = find.byKey(const Key('level_sandbox'));
    await t.scrollUntilVisible(
      sandbox,
      300,
      // The vertical level list; a leaving How to play page is a sideways one.
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await t.tap(sandbox);
    await live(t, 6);
    for (final n in PrototypeHud.presets) {
      await t.tap(find.widgetWithText(ChoiceChip, '$n'));
      // Let the restart settle, then let the fps window refill.
      await live(t, 10);
      final stats = t.widget<Text>(find.byKey(const Key('hud_stats'))).data;
      // The run script greps this line from the test output.
      // ignore: avoid_print
      print('PERF $stats');
    }
  });
}
