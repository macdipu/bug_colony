import 'dart:io';
import 'dart:typed_data';

import 'package:bug_colony/features/game/flame/model/static_glb.dart';
import 'package:bug_colony/features/game/flame/world/decor_scatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads every decor GLB with in-range indices', () {
    for (final kind in DecorKind.values) {
      final g = parseStaticGlb(
        File('assets/models/${kind.model}.glb').readAsBytesSync(),
      );
      expect(g.vertexCount, greaterThan(0), reason: kind.model);
      expect(g.normals.length, g.positions.length, reason: kind.model);
      expect(g.uvs.length, g.vertexCount * 2, reason: kind.model);
      expect(g.indices.length % 3, 0, reason: kind.model);
      expect(
        g.indices.every((i) => i >= 0 && i < g.vertexCount),
        isTrue,
        reason: kind.model,
      );
    }
  });

  test('grass tuft has the vertex count of the generator report', () {
    final g = parseStaticGlb(
      File('assets/models/grass_tuft.glb').readAsBytesSync(),
    );
    expect(g.vertexCount, 126);
    // Props stand on the ground: nothing far below it.
    for (var i = 1; i < g.positions.length; i += 3) {
      expect(g.positions[i], greaterThan(-0.05));
    }
  });

  test('rejects bytes that are not a GLB', () {
    expect(
      () => parseStaticGlb(Uint8List(64)),
      throwsA(isA<FormatException>()),
    );
  });
}
