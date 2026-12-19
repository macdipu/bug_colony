@Tags(['golden'])
library;

import 'dart:io';

import 'package:bug_colony/app/ui/hud_icon.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Readability sheet (A6.1): every portrait and HUD icon at the sizes the HUD
/// uses, in colour and in greyscale, on the HUD panel colour. Review with
/// `bash scripts/golden.sh --update`; open test/goldens/readability.png.
const _ids = [
  'worker',
  'soldier',
  'queen',
  'spider',
  'brood',
  'food',
  'wood',
  'leaves',
  'amber',
  'storage',
  'nursery',
  'barracks',
  'queenChamber',
];

const _grey = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
]);

void main() {
  testWidgets('readability sheet', (t) async {
    t.view
      ..physicalSize = const Size(1600, 300)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final images = <String, MemoryImage>{
      for (final id in _ids)
        id: MemoryImage(
          Uint8List.fromList(
            File('assets/portraits/$id.png').readAsBytesSync(),
          ),
        ),
    };

    Widget row(double size, {required bool grey}) {
      final cells = Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final id in _ids)
            Image(image: images[id]!, width: size, height: size),
          for (final g in HudGlyph.values) HudIcon(g, size: size),
        ],
      );
      return grey ? ColorFiltered(colorFilter: _grey, child: cells) : cells;
    }

    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: const Color(0xFF2A1A0E),
          child: RepaintBoundary(
            key: const Key('sheet'),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                row(24, grey: false),
                row(24, grey: true),
                row(40, grey: false),
                row(40, grey: true),
              ],
            ),
          ),
        ),
      ),
    );
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await t.pump();
    await expectLater(
      find.byKey(const Key('sheet')),
      matchesGoldenFile('readability.png'),
    );
  });
}
