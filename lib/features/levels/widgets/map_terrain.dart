import 'package:material_ui/material_ui.dart';

/// Painted ground of one chapter on the world map (M5.3, ADR-0004),
/// matching the chapter's 3D environment (A4): lawn, damp mushroom
/// forest, grey rock.
enum MapTerrain {
  garden(
    top: Color(0xFF7FBF4E),
    bottom: Color(0xFF4E8F31),
    trail: Color(0xFF9A6A3C),
    tunnel: Color(0xFF3A2410),
    decor: [
      MapDecorKind.grassTuft,
      MapDecorKind.grassTuft,
      MapDecorKind.clover,
      MapDecorKind.daisy,
      MapDecorKind.pebble,
    ],
  ),
  mushroomForest(
    top: Color(0xFF3E5E3A),
    bottom: Color(0xFF263A26),
    trail: Color(0xFF6B4A2C),
    tunnel: Color(0xFF22150A),
    decor: [
      MapDecorKind.moss,
      MapDecorKind.mushroom,
      MapDecorKind.mushroom,
      MapDecorKind.spore,
      MapDecorKind.spore,
    ],
  ),
  rockyUnderground(
    top: Color(0xFF77706A),
    bottom: Color(0xFF4A4541),
    trail: Color(0xFF5E4A3A),
    tunnel: Color(0xFF1C1612),
    decor: [
      MapDecorKind.boulder,
      MapDecorKind.boulder,
      MapDecorKind.crystal,
      MapDecorKind.root,
      MapDecorKind.pebble,
    ],
  );

  MapTerrain({
    required this.top,
    required this.bottom,
    required this.trail,
    required this.tunnel,
    required this.decor,
  });

  /// Ground colours, top to bottom.
  final Color top;
  final Color bottom;

  /// Rim of the tunnel path and its dark inside.
  final Color trail;
  final Color tunnel;

  /// Props scattered on this ground; repeats make a kind more common.
  final List<MapDecorKind> decor;

  /// Terrain of campaign chapter [chapter]; chapters past the third reuse
  /// the rock (GAME_DESIGN §9 has three environments).
  static MapTerrain forChapter(int chapter) => switch (chapter) {
    1 => garden,
    2 => mushroomForest,
    _ => rockyUnderground,
  };
}

/// Small props painted on the map ground.
enum MapDecorKind {
  grassTuft,
  clover,
  daisy,
  pebble,
  moss,
  mushroom,
  spore,
  boulder,
  crystal,
  root,
}
