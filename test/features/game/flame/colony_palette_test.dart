import 'package:bug_colony/features/game/flame/world/colony_palette.dart';
import 'package:bug_colony/features/game/flame/world/grid_material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every chapter colours every terrain material', () {
    for (final chapter in [1, 2, 3, 99]) {
      expect(
        ColonyPalette.gridColorsFor(chapter).keys.toSet(),
        GridMaterial.values.toSet(),
        reason: 'chapter $chapter',
      );
    }
  });

  test('chapters 2 and 3 change grass and soil, unknown keeps backyard', () {
    final yard = ColonyPalette.gridColorsFor(1);
    for (final chapter in [2, 3]) {
      final c = ColonyPalette.gridColorsFor(chapter);
      expect(c[GridMaterial.grass], isNot(yard[GridMaterial.grass]));
      expect(c[GridMaterial.soilTop], isNot(yard[GridMaterial.soilTop]));
      // Rooms stay the same warm floor so built rooms read alike.
      expect(c[GridMaterial.room], yard[GridMaterial.room]);
    }
    expect(ColonyPalette.gridColorsFor(99), yard);
  });
}
