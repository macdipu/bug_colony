import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:bug_colony/features/ads/ads_service.dart';
import 'package:bug_colony/features/ads/widgets/supply_drop_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/find_glyph.dart';

void main() {
  test('no ads service never offers or rewards', () async {
    const ads = NoAdsService();
    expect(ads.available, isFalse);
    expect(await ads.showRewarded(AdPlacement.supplyDrop), isFalse);
  });

  test('fake ads record placements and answer as told', () async {
    final ads = FakeAdsService();
    expect(await ads.showRewarded(AdPlacement.supplyDrop), isTrue);
    ads.rewardNext = false;
    expect(await ads.showRewarded(AdPlacement.supplyDrop), isFalse);
    expect(ads.shown, [AdPlacement.supplyDrop, AdPlacement.supplyDrop]);
  });

  testWidgets('supply button names the ad and the reward', (t) async {
    var pressed = 0;
    Widget button({required bool busy}) => MaterialApp(
      home: Scaffold(
        body: SupplyDropButton(
          food: 15,
          onPressed: busy ? null : () => pressed++,
        ),
      ),
    );

    await t.pumpWidget(button(busy: false));
    expect(find.text('Watch ad: +15 food'), findsOneWidget);
    expect(findGlyph(HudGlyph.video), findsOneWidget);
    await t.tap(find.byKey(const Key('supply_drop_button')));
    expect(pressed, 1);

    await t.pumpWidget(button(busy: true));
    await t.tap(find.byKey(const Key('supply_drop_button')));
    expect(pressed, 1, reason: 'disabled while an ad is showing');
  });
}
