import 'package:bug_colony/app/app.dart';
import 'package:bug_colony/app/ui/game_button.dart';
import 'package:bug_colony/features/audio/audio_service.dart';
import 'package:bug_colony/features/levels/data/level_repository.dart';
import 'package:bug_colony/features/progress/data/blob_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('buying spends amber, saves, and maxes out', (t) async {
    final store = MemoryBlobStore()
      ..blobs['progress'] = '{"version":1,"amber":7}';
    await t.pumpWidget(
      App(
        store: store,
        levels: FakeLevelRepository([]),
        audio: FakeAudioService(),
      ),
    );
    await t.pump();
    await t.tap(find.byKey(const Key('menu_shop')));
    await t.pumpAndSettle();
    expect(t.widget<Text>(find.byKey(const Key('shop_amber'))).data, '7');
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byKey(const Key('buy_strongJaws')));
      await t.pump();
    }
    expect(t.widget<Text>(find.byKey(const Key('shop_amber'))).data, '1');
    expect(find.text('Max'), findsOneWidget);
    expect(store.blobs['progress'], contains('"strongJaws":3'));
    // 1 amber left: tier 1 of another upgrade is affordable, tier 2 not.
    await t.tap(find.byKey(const Key('buy_busyHands')));
    await t.pump();
    final button = t.widget<GameButton>(
      find.ancestor(of: find.text('2'), matching: find.byType(GameButton)),
    );
    expect(button.onPressed, isNull);
  });
}
